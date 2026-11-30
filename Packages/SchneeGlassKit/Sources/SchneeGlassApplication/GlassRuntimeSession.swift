import FileDomain
import Foundation
import OSLog
import SchneeGlassDomain

public enum GlassRuntimeSessionError: Error, Hashable, Sendable {
  case alreadyStarted
  case stopped
}

public actor GlassRuntimeSession {
  enum SnapshotRefreshTrigger: String, Sendable {
    case manual
    case filesystemEvent
  }

  enum SnapshotRefreshOutcome: String, Sendable {
    case success
    case identityMismatch
    case failure
    case discarded
  }

  typealias SnapshotRefreshReporter =
    @Sendable (SnapshotRefreshTrigger, SnapshotRefreshOutcome, Duration) -> Void

  /// The monotonic timestamp belongs to this particular buffered state.
  /// Package-only: external consumers keep the existing untimed stream API.
  package struct StateDelivery: Sendable {
    package let state: GlassContentState
    package let emittedAt: ContinuousClock.Instant
  }

  private struct StateSink: Sendable {
    let yield: @Sendable (GlassContentState) -> Void
    let finish: @Sendable () -> Void
  }

  private enum Lifecycle: Equatable {
    case idle
    case running
    case stopping
    case stopped
  }

  public let configuration: GlassConfiguration

  private let access: FolderAccessHandle
  private let eventSubscription: FileEventSubscription
  private let eventStreaming: any FileEventStreaming
  private let snapshotReader: any FolderSnapshotReading
  private let accessController: any FolderAccessControlling
  private let dropPlanning: any DropPlanning
  private let fileCopying: any FileCopying
  private let initialSnapshot: FolderSnapshot
  private let reportSnapshotRefresh: SnapshotRefreshReporter

  private var generation: UInt64
  private var lifecycle: Lifecycle = .idle
  private var stateSink: StateSink?
  private var eventTask: Task<Void, Never>?
  private var activeCopyTask: Task<CopyBatchResult, Never>?
  private var isReadingSnapshot = false
  private var snapshotReadWaiters: [CheckedContinuation<Void, Never>] = []
  private var refreshRequiresStop = false
  private var activePlanningCount = 0
  private var planningWaiters: [CheckedContinuation<Void, Never>] = []
  private var pendingAuthoritativePlans: [UUID: CopyBatchPlan] = [:]
  private var pendingCopyCancellationBatchIDs: Set<UUID> = []
  private var activePlanCleanupCount = 0
  private var planCleanupWaiters: [CheckedContinuation<Void, Never>] = []
  private var stopWaiters: [CheckedContinuation<Void, Never>] = []
  private var accessReleased = false
  private var subscriptionStopped = false

  public init(
    seed: CreatedGlassRuntimeSeed,
    eventStreaming: any FileEventStreaming,
    snapshotReader: any FolderSnapshotReading,
    accessController: any FolderAccessControlling,
    dropPlanning: any DropPlanning,
    fileCopying: any FileCopying
  ) {
    let logger = Logger(
      subsystem: "io.github.lamy210.schneeglass", category: "snapshot-refresh")
    self.init(
      seed: seed,
      eventStreaming: eventStreaming,
      snapshotReader: snapshotReader,
      accessController: accessController,
      dropPlanning: dropPlanning,
      fileCopying: fileCopying,
      reportSnapshotRefresh: { trigger, outcome, duration in
        let components = duration.components
        let milliseconds =
          Double(components.seconds) * 1_000 + Double(components.attoseconds) / 1e15
        logger.notice(
          "trigger=\(trigger.rawValue, privacy: .public) outcome=\(outcome.rawValue, privacy: .public) elapsed_ms=\(milliseconds, privacy: .public)"
        )
      }
    )
  }

  init(
    seed: CreatedGlassRuntimeSeed,
    eventStreaming: any FileEventStreaming,
    snapshotReader: any FolderSnapshotReading,
    accessController: any FolderAccessControlling,
    dropPlanning: any DropPlanning,
    fileCopying: any FileCopying,
    reportSnapshotRefresh: @escaping SnapshotRefreshReporter
  ) {
    self.configuration = seed.configuration
    self.access = seed.access
    self.eventSubscription = seed.eventSubscription
    self.eventStreaming = eventStreaming
    self.snapshotReader = snapshotReader
    self.accessController = accessController
    self.dropPlanning = dropPlanning
    self.fileCopying = fileCopying
    self.initialSnapshot = seed.snapshot
    self.reportSnapshotRefresh = reportSnapshotRefresh
    self.generation = seed.snapshot.generation
  }

  public func start() throws -> AsyncStream<GlassContentState> {
    try startStream { $0 }
  }

  package func startTimed() throws -> AsyncStream<StateDelivery> {
    try startStream { state in
      StateDelivery(state: state, emittedAt: ContinuousClock().now)
    }
  }

  private func startStream<Element: Sendable>(
    transform: @escaping @Sendable (GlassContentState) -> Element
  ) throws -> AsyncStream<Element> {
    switch lifecycle {
    case .idle:
      break
    case .running:
      throw GlassRuntimeSessionError.alreadyStarted
    case .stopping, .stopped:
      throw GlassRuntimeSessionError.stopped
    }

    let pair = AsyncStream<Element>.makeStream(bufferingPolicy: .bufferingNewest(1))
    let continuation = pair.continuation
    stateSink = StateSink(
      yield: { state in
        _ = continuation.yield(transform(state))
      },
      finish: { continuation.finish() }
    )
    lifecycle = .running
    stateSink?.yield(Self.contentState(for: initialSnapshot))
    continuation.onTermination = { [weak self] _ in
      guard let self else {
        return
      }
      Task {
        await self.stop()
      }
    }

    eventTask = Task { [weak self] in
      await self?.consumeEvents()
    }

    return pair.stream
  }

  /// A manual refresh reuses the live security-scoped access and the same
  /// serialized snapshot path as filesystem events. Repeated requests while a
  /// snapshot is being read are coalesced; filesystem events are not discarded.
  public func refresh() async {
    guard lifecycle == .running, !Task.isCancelled, !isReadingSnapshot,
      !refreshRequiresStop, activeCopyTask == nil, activePlanningCount == 0,
      pendingAuthoritativePlans.isEmpty, activePlanCleanupCount == 0
    else {
      return
    }

    await readSnapshot(waitForExisting: false, trigger: .manual)
    if refreshRequiresStop {
      await stop()
    }
  }

  public func previewDrop(sourceURLs: [URL]) async -> DropPlan {
    guard lifecycle == .running, !refreshRequiresStop, !Task.isCancelled else {
      return .reject(.destinationUnavailable)
    }

    activePlanningCount += 1
    let plan = await dropPlanning.preview(
      sourceURLs: sourceURLs,
      destinationAccess: access
    )

    guard lifecycle == .running, !refreshRequiresStop, !Task.isCancelled else {
      finishPlanning()
      return .reject(.destinationUnavailable)
    }

    finishPlanning()
    return plan
  }

  public func planDrop(sourceURLs: [URL]) async -> DropPlan {
    guard lifecycle == .running, !refreshRequiresStop, !Task.isCancelled else {
      return .reject(.destinationUnavailable)
    }

    activePlanningCount += 1
    let plan = await dropPlanning.plan(
      sourceURLs: sourceURLs,
      destinationAccess: access
    )

    guard lifecycle == .running, !refreshRequiresStop, !Task.isCancelled else {
      if case .copy(let copyPlan) = plan {
        await dropPlanning.abandon(
          AuthorizedCopyBatchRequest(
            plan: copyPlan,
            destinationAccess: access
          )
        )
      }
      finishPlanning()
      return .reject(.destinationUnavailable)
    }

    if case .copy(let copyPlan) = plan {
      pendingAuthoritativePlans[copyPlan.batchID] = copyPlan
    }
    finishPlanning()
    return plan
  }

  /// Releases planning-time authority for a copy plan that the presentation layer no longer
  /// intends to execute. The operation is idempotent; stale or already-consumed plans are ignored.
  public func abandonCopyPlan(_ plan: CopyBatchPlan) async {
    await abandonPendingPlanIfOwned(plan)
  }

  public func executeCopy(_ plan: CopyBatchPlan) async throws -> CopyBatchResult {
    try await executeCopy(plan, onProgress: { _ in })
  }

  public func executeCopy(
    _ plan: CopyBatchPlan,
    onProgress: @escaping CopyProgressHandler
  ) async throws -> CopyBatchResult {
    guard lifecycle == .running, !refreshRequiresStop else {
      await abandonPendingPlanIfOwned(plan)
      throw GlassCopyExecutionError.sessionNotRunning
    }
    guard activeCopyTask == nil else {
      await abandonPendingPlanIfOwned(plan)
      throw GlassCopyExecutionError.copyInProgress
    }
    guard plan.destination.glassID == access.glassID,
      plan.destination.url.standardizedFileURL == access.url.standardizedFileURL
    else {
      await abandonPendingPlanIfOwned(plan)
      throw GlassCopyExecutionError.destinationMismatch
    }

    if pendingCopyCancellationBatchIDs.contains(plan.batchID),
      pendingAuthoritativePlans[plan.batchID] == plan
    {
      pendingCopyCancellationBatchIDs.remove(plan.batchID)
      await abandonPendingPlanIfOwned(plan)
      return Self.cancelledResult(for: plan)
    }

    guard transferPendingPlanIfOwned(plan) else {
      throw GlassCopyExecutionError.planNotPending
    }

    let request = AuthorizedCopyBatchRequest(
      plan: plan,
      destinationAccess: access
    )
    let fileCopying = self.fileCopying
    let task = Task {
      await fileCopying.copy(request, onProgress: onProgress)
    }
    activeCopyTask = task

    let result = await task.value
    activeCopyTask = nil
    return result
  }

  public func cancelCopy() {
    if let activeCopyTask {
      activeCopyTask.cancel()
      return
    }

    guard pendingAuthoritativePlans.count == 1,
      let batchID = pendingAuthoritativePlans.keys.first
    else {
      return
    }
    pendingCopyCancellationBatchIDs.insert(batchID)
  }

  public func stop() async {
    switch lifecycle {
    case .stopped:
      return
    case .stopping:
      // Every caller of this async API gets the same completion guarantee. A second stop must
      // join the in-progress shutdown instead of returning while security-scoped access or
      // copy/planning authority is still being released by the first caller.
      await withCheckedContinuation { continuation in
        stopWaiters.append(continuation)
      }
      return
    case .idle, .running:
      lifecycle = .stopping
    }

    let task = eventTask
    task?.cancel()

    await stopSubscriptionIfNeeded()

    if let task {
      await task.value
      eventTask = nil
    }

    await waitForSnapshotReadIfNeeded()
    await waitForPlanningIfNeeded()
    await abandonAllPendingPlans()
    await waitForPlanCleanupIfNeeded()
    await waitForActiveCopyIfNeeded()
    await releaseAccessIfNeeded()
    finishStop()
  }

  private func consumeEvents() async {
    for await event in eventSubscription.events {
      if Task.isCancelled || lifecycle != .running || refreshRequiresStop {
        return
      }

      switch event {
      case .rootChanged:
        stateSink?.yield(.unavailable(.sourceMissing))
        await stopFromEventLoop()
        return

      case .changed, .requiresFullRescan:
        // An event received while a manual read is active still needs a fresh
        // snapshot after that read completes; joining it could lose changes.
        await readSnapshot(waitForExisting: true, trigger: .filesystemEvent)
        if refreshRequiresStop {
          await stopFromEventLoop()
          return
        }
      }
    }

    if !Task.isCancelled, lifecycle == .running, !refreshRequiresStop {
      stateSink?.yield(.failed(.unexpected))
      await stopFromEventLoop()
    }
  }

  private func readSnapshot(
    waitForExisting: Bool, trigger: SnapshotRefreshTrigger
  ) async {
    while isReadingSnapshot {
      guard waitForExisting, !Task.isCancelled, lifecycle == .running, !refreshRequiresStop else {
        return
      }
      await withCheckedContinuation { continuation in
        snapshotReadWaiters.append(continuation)
      }
    }

    guard !Task.isCancelled, lifecycle == .running, !refreshRequiresStop else {
      return
    }
    // Claim the read in the same actor turn as the idle check. There is no
    // suspension point between observing idle and reserving the reader.
    isReadingSnapshot = true
    defer {
      isReadingSnapshot = false
      let waiters = snapshotReadWaiters
      snapshotReadWaiters.removeAll(keepingCapacity: false)
      for waiter in waiters {
        waiter.resume()
      }
    }

    // Measure only a claimed read through its state-production attempt. A coalesced
    // request, waiting for another read, or rendering by the UI is not measured.
    let clock = ContinuousClock()
    let started = clock.now
    var outcome = SnapshotRefreshOutcome.discarded
    defer {
      reportSnapshotRefresh(trigger, outcome, started.duration(to: clock.now))
    }

    generation &+= 1
    do {
      let snapshot = try await snapshotReader.snapshot(
        for: access,
        generation: generation
      )
      guard lifecycle == .running else {
        return
      }
      stateSink?.yield(Self.contentState(for: snapshot))
      outcome = .success
    } catch let error as FolderSnapshotReadError {
      guard lifecycle == .running else {
        return
      }
      switch error {
      case .rootIdentityMismatch:
        refreshRequiresStop = true
        stateSink?.yield(.unavailable(.replacementDetected))
        outcome = .identityMismatch
      }
    } catch {
      guard lifecycle == .running else {
        return
      }
      stateSink?.yield(.failed(.enumerationFailed))
      outcome = .failure
    }
  }

  private func waitForSnapshotReadIfNeeded() async {
    while isReadingSnapshot {
      await withCheckedContinuation { continuation in
        snapshotReadWaiters.append(continuation)
      }
    }
  }

  private func stopFromEventLoop() async {
    guard lifecycle == .running else {
      return
    }
    lifecycle = .stopping

    await stopSubscriptionIfNeeded()
    await waitForSnapshotReadIfNeeded()
    await waitForPlanningIfNeeded()
    await abandonAllPendingPlans()
    await waitForPlanCleanupIfNeeded()
    await waitForActiveCopyIfNeeded()
    await releaseAccessIfNeeded()

    eventTask = nil
    finishStop()
  }

  private func finishStop() {
    lifecycle = .stopped
    // Stream termination is the Presentation layer's signal that this runtime no longer needs to
    // stay registered. Do not publish that signal until all runtime-owned authority is released.
    stateSink?.finish()
    stateSink = nil

    let waiters = stopWaiters
    stopWaiters.removeAll(keepingCapacity: false)
    for waiter in waiters {
      waiter.resume()
    }
  }

  private func transferPendingPlanIfOwned(_ plan: CopyBatchPlan) -> Bool {
    guard pendingAuthoritativePlans[plan.batchID] == plan else {
      return false
    }
    pendingAuthoritativePlans.removeValue(forKey: plan.batchID)
    return true
  }

  private func abandonPendingPlanIfOwned(_ plan: CopyBatchPlan) async {
    guard pendingAuthoritativePlans[plan.batchID] == plan else {
      return
    }

    // Establish the lifecycle barrier before pending ownership is removed and before the first
    // external suspension. Shutdown can then observe either the pending plan or active cleanup,
    // but never a gap where neither protects destination access.
    activePlanCleanupCount += 1
    pendingAuthoritativePlans.removeValue(forKey: plan.batchID)
    pendingCopyCancellationBatchIDs.remove(plan.batchID)
    await abandonPlan(plan)
  }

  private func abandonPlan(_ plan: CopyBatchPlan) async {
    defer { finishPlanCleanup() }

    await dropPlanning.abandon(
      AuthorizedCopyBatchRequest(
        plan: plan,
        destinationAccess: access
      )
    )
  }

  private func finishPlanCleanup() {
    guard activePlanCleanupCount > 0 else {
      return
    }

    activePlanCleanupCount -= 1
    guard activePlanCleanupCount == 0 else {
      return
    }

    let waiters = planCleanupWaiters
    planCleanupWaiters.removeAll(keepingCapacity: false)
    for waiter in waiters {
      waiter.resume()
    }
  }

  private func waitForPlanCleanupIfNeeded() async {
    guard activePlanCleanupCount > 0 else {
      return
    }

    await withCheckedContinuation { continuation in
      planCleanupWaiters.append(continuation)
    }
  }

  private func finishPlanning() {
    guard activePlanningCount > 0 else {
      return
    }

    activePlanningCount -= 1
    guard activePlanningCount == 0 else {
      return
    }

    let waiters = planningWaiters
    planningWaiters.removeAll(keepingCapacity: false)
    for waiter in waiters {
      waiter.resume()
    }
  }

  private func waitForPlanningIfNeeded() async {
    guard activePlanningCount > 0 else {
      return
    }

    await withCheckedContinuation { continuation in
      planningWaiters.append(continuation)
    }
  }

  private func abandonAllPendingPlans() async {
    guard !pendingAuthoritativePlans.isEmpty else {
      pendingCopyCancellationBatchIDs.removeAll(keepingCapacity: false)
      return
    }

    let plans = Array(pendingAuthoritativePlans.values)
    pendingAuthoritativePlans.removeAll(keepingCapacity: false)
    pendingCopyCancellationBatchIDs.removeAll(keepingCapacity: false)
    for plan in plans {
      activePlanCleanupCount += 1
      await abandonPlan(plan)
    }
  }

  private func waitForActiveCopyIfNeeded() async {
    if let activeCopyTask {
      _ = await activeCopyTask.value
      self.activeCopyTask = nil
    }
  }

  private func stopSubscriptionIfNeeded() async {
    guard !subscriptionStopped else {
      return
    }
    subscriptionStopped = true
    await eventStreaming.stop(subscriptionID: eventSubscription.id)
  }

  private func releaseAccessIfNeeded() async {
    guard !accessReleased else {
      return
    }
    accessReleased = true
    await accessController.release(handleID: access.id)
  }

  private static func cancelledResult(for plan: CopyBatchPlan) -> CopyBatchResult {
    let first = plan.items[0]
    return CopyBatchResult(
      batchID: plan.batchID,
      succeeded: [],
      failed: CopyItemFailure(
        operationID: first.operationID,
        reason: .cancelled
      ),
      notAttempted: Array(plan.items.dropFirst())
    )
  }

  private static func contentState(for snapshot: FolderSnapshot) -> GlassContentState {
    snapshot.items.isEmpty ? .empty(snapshot) : .ready(snapshot)
  }
}
