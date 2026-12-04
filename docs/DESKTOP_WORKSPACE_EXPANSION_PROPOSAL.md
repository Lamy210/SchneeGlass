# SchneeGlass — Desktop Workspace 拡張提案

- Status: Proposed（実装済み・採用済みADR・公開承認を意味しない）
- Baseline: 2026-12-04 JST / main fddc070dce34ca45adf6a7b9bd54f5351ca6f741
- Related: [v1.0 roadmap](V1.0_RELEASE_ROADMAP.md), [AGENTS](../AGENTS.md), [Architecture](../ARCHITECTURE.md), [Security](../SECURITY.md), [Dependencies](../DEPENDENCIES.md), [ADR-0002](adr/0002-copy-only-v0.1.md), [ADR-0005](adr/0005-configuration-persistence-and-recovery.md), [ADR-0007](adr/0007-physical-owned-state-topology.md), [ADR-0009](adr/0009-optimistic-configuration-concurrency.md), [ADR-0011](adr/0011-adhoc-distribution-without-developer-id.md).
- 本文は既存ロードマップへの拡張候補。既存のR/U/F/S項目、公開条件、ADRは上書きしない。採用・実装時は変更単位でADR、受入条件、追跡Issueを確定する。

## 1. Product goal and scope

Finderを置き換えるのではなく、macOSデスクトップ上で必要なフォルダ・資料・開発ツールを安全かつ軽量に組み合わせる personal desktop workspace を目指す。優先価値は (1) 外観の自由度 (2) ファイルを探す/渡す操作の短縮 (3) 開発作業への導線 (4) 常駐時の信頼性。macOS 15+、SwiftUI/AppKit、オフライン、現行Sandbox、非破壊契約を維持する。クラウド、外部プラグイン、私的API、画面収録、Full Disk Access、Accessibility権限、Developer ID/notarizationの再導入は対象外。任意コマンド実行・ネットワーク・ユーザーファイルmutationの拡張は独立した承認が必要。

## 2. Baseline / gaps

- GlassModels.swift: GlassConfigurationはFolderSource必須。GlassID・bookmark・persistent identity・placementが既存の復元契約を担う。
- GlassRuntimeSessionFactory: snapshot/event/access/drop/copyを前提とする。Terminal/Noteにこのsessionを強制しない。
- DesktopGlassWindowPreferences: opacity/position lock/keep-on-top/compact/sort/folders-first/listはUserDefaults、フォルダ構成はJSON。これらを混同せず移行を設計する。
- DesktopGlassPanelCoordinator: NSPanel.alphaValueに70/80/90/100%を適用するため文字も透明になる。SchneeGlassDesktopGlassViewはregularMaterial固定。
- GlassInteractiveFileTile: double-click、context menu、Return/Spaceによるopen。選択/Quick Lookへの変更はアクセシビリティを含め回帰検証する。
- 500件直下snapshot、非破壊copy/recovery、既存日英リソースと診断基盤を再利用。
- #652は日本語描画レビュー待ち、#547はDraft publisher。#519/#520/#561/#589は既存管理・公開・翻訳・soakの追跡。CI成功のみで実機QAを完了扱いにしない。最新状態は各作業開始時に再確認する。

## 3. Proposed architecture decisions (not yet accepted)

| Decision | Options | Proposed | Revisit / reject |
| --- | --- | --- | --- |
| Container | 全面再設計 / incremental wrapper / separate app | 既存Folder Glassを包む最小Surfaceから開始。初期は単一contentのみ | 既存copy/restoreの挙動を変えるなら停止して再設計 |
| Appearance | panel alpha / native material+independent layers / custom GPU | 背景material・画像・tint・content・interactionを分離 | native backdrop品質/性能が不足した場合も画面収録による擬似ぼかしは禁止 |
| Persistence | UserDefaultsを増やす / versioned metadata / DB | 既存JSON/PhysicalStateStoreを活用する候補。既存設定のmigration/ownershipを先に決定 | 既存atomic/CAS/backup契約を保てない場合は別ストア案をレビュー |
| Terminal | external / embedded sandbox / unrestricted | external handoffを先行、SwiftTermを隔離PoC。libghosttyは代替候補 | Sandbox/非破壊契約と両立できなければ外部連携のみ出荷 |
| Extensions | static built-ins / runtime plugins | 内蔵コンポーネントの静的登録 | 利用実績と権限モデルが整うまでplugin不要 |

DomainにはSwiftUI/AppKit型を入れない。Window/appearance/layoutの状態をファイル操作のauthorityにしない。既存GlassID・source・session・copy/recoveryを保ち、UI描画の切替でwatcherやaccess scopeを再作成しない。将来のtyped contentはFolder/Terminal/Note等の明示的な種類ごとの設定とruntimeに分離し、未知のtype/schemaは破壊的なfallbackをしない。初期appearance実装に全種類対応のschema migrationは必須としない。schema変更は旧fixture・malformed/unknown・rollback/recovery testを伴う。

## 4. Appearance Studio / wallpaper

### MVP functional requirements

- AP01: panel alphaと背景の不透明度を分離。旧opacity値からの移行（旧見た目との差、default、再実行時の冪等性）を定義。文字・アイコン・drop/recovery/actionは読み取れる状態を保つ。
- AP02: clear / frosted / solid、色/tint、背景opacity、角丸/枠線/影。SwiftUI MaterialまたはNSVisualEffectViewの公開APIをmacOS 15/26で比較。背面blurの任意radiusを保証しない。Liquid Glassは26+の限定的装飾候補、15ではfallback。
- AP03: per-Glass設定とglobal default、継承解除、reset、個別適用/全体適用の対象範囲を明示。Profile/Group継承は後続。
- AP04: 実際の既存panelへのlive preview、Save/Cancel、reset。変更はdraft、commitは一度のvalidated transaction。閉じる/Escape/Glass削除/外部変更/保存失敗時を定義。編集中のdraftが配置やfolder identityを上書きしない。copy/scroll/focus/selection/runtimeを壊さない。保存に失敗しても成功表示しない。
- AP05: Glass内部壁紙（OS壁紙の書換とは別機能）、PNG/JPEGを先行、HEIC/WebPはdecoder/OS検証後。fit/fill、画像の明暗・画像自体のblur、静止画グラデーション。非同期downsample、request generation/cancel、古いload結果のdiscard。背景画像の欠落時はmaterialにfallback。
- AP06: アイコンサイズ、密度、名前の表示、アクセント色、system/light/dark、reduce transparency/motion、high contrast。小サイズでも復旧・cancelに到達でき、ヘッダー非表示でも設定に戻れる。
- AP07: 内蔵theme、個別/全体適用、後続でimport/export。共有物にbookmark、個人path、コマンド、credentialsを含めない。未知schemaと危険なpath/archiveを拒否。動画/GIF/動的壁紙は別PoC。

### Asset lifecycle and failure handling

ユーザー選択画像を明示importし、読み込み時のみscopeを保持。原本は変更しない。app-owned assetは既存physical topology/allowlistに従う（新しいmutation権限は別ADR）。拡張子ではなく内容を検証し、byte/pixel/decode budgetを決定、symlink/path traversal/巨大画像/破損を拒否する。staging→immutable asset ID→config commitの順序、commit失敗時の孤児回収、backupから参照中のassetの保全、restore時の欠落fallbackを明確化。削除は所有証明・全live/backup参照確認後に限る。初期PoCではGCを実装しなくてもよいが容量上限と手動復旧手順を用意する。診断には画像内容/path/bookmarkを出さない。

## 5. File Experience

| ID | Feature | Acceptance |
| --- | --- | --- |
| FX01 | 選択、Shift/Cmd、矢印、Return、Escape | exact displayed identityを使う。更新/並び替え後に別ファイルを誤選択しない |
| FX02 | Quick Look / thumbnails | Spaceでpreviewを開く新契約。対応外は明示fallback。表示中のみthumbnail、bounded cache、stale completion拒否、scope balance |
| FX03 | Drag-out / path copy | 明示操作、外部appへのhandoff、既存sourceは変更しない。source moveを許可しないdrag operationと実機検証 |
| FX04 | Navigation | root内の明示的なchild/parent/back/forward。現在のsnapshot/監視/コピー先identityを独立して検証。alias/symlinkでscopeを拡張しない |
| FX05 | Sort/filter/details | 昇降順、種類、名前/日付/容量、hidden設定の可否を明示。500件上限と検索範囲を誤認させない |
| FX06 | Pin/Shelf/Smart/Recent | 許可済みrootの参照だけを扱う。Shelfの消去は原本削除ではない。drop先不明のcollectionではcopyを無効化。イベント履歴は完全監査ログではない |

FX01-05は既存F01/F02/U03と照合し、不足分のみ実装。Move/Rename/Delete/recursive copy/Undoは現行scope外。対象変更を提案する場合はFile Safety ADR、操作journal、衝突・復旧・identity検証を別途設計する。

## 6. Terminal / Developer Glass

### D01 External launcher (first deliverable)

ユーザーの明示操作で、検証済みの現在folderをTerminal.appまたはユーザー選択済みの対応editor/terminalへ引き渡す。対象app未導入、folder unavailable/permission denied、handoff失敗は通知し、Finder表示/パスcopyをfallbackにする。外部appの権限・挙動はSchneeGlassの非破壊保証外と説明する。folder名をshell script/AppleScriptへ文字列連結しない。公開APIによるURL handoffを優先し、各appの起動方法とSandbox適合は実機PoCで確かめる。Automation等の新規権限はこの段階では要求しない。

### D02 Isolated embedded-terminal PoC

SwiftTermを第一候補、libghosttyを代替候補とし、version/license/SPM/Swift 6.1.2/Xcode 16.4/macOS 15とcanonical toolchainで解決可能か確認。pinとDEPENDENCIES.md、removal strategy、transitive dependenciesを記録する。未承認依存をproduction targetに入れない。
PoCは使い捨てfixture/専用branchで、production entitlements・File Safety guardを変更しない。任意シェルはSandbox内でも許可範囲のファイルを変更できるため、Sandboxと非破壊は同義ではない。一般shellを製品に搭載するには別ADRで権限境界・非破壊保証の適用範囲を明示し、承認する必要がある。子process経由のSandbox回避は禁止。

| Test | Evidence |
| --- | --- |
| PTY start/resize/input/output/exit | zsh/bash、fishは導入済み環境で検証。CWD・UTF-8/IME・ANSI・Ctrl+C・TUI (vim/tmux) |
| Sandbox/access | scopeの子process伝播は推測しない。許可外path/networkの拒否、許可内mutation可能性、token/env漏洩をfixtureで確認 |
| Lifecycle | hidden時は描画停止。close/quit/exit、process group/FD/PTYの解放、子/孫processの残存を観測、kill対象のidentityを確認 |
| Resource | scrollback上限、output flood、backpressure、非表示時CPU/RAM、複数session |
| Privacy | 診断にcommand/output/env/tokenを含めない。OSC clipboard/link等の動作は安全なdefaultと明示操作。paste/escape sequenceのリスク |
| Compatibility | Claude Code/OpenCode/Bun/Node/Nixは動作保証せず、ネットワークや権限でblockedなら明示。実ユーザーcredentialをfixtureに使わない |

PoC成果物は go/no-go report（採用version、証跡、制約、未検証、代替）。NO-GO時は外部ターミナルだけを提供し、本体開発を止めない。

### D03–D06 (gated)

- D03 Terminal Glass: ADR承認後に単一session、表示/閉じる、明示起動、CWD、copy/paste、font/theme、scrollback。ファイル操作のruntimeとは別。再起動時はレイアウトのみ復元、shell/commandの自動再実行なし。
- D04 Tabs/splits: session count制限、keyboard routing、close確認（実行中プロセス）、非表示時の継続/終了方針。
- D05 Developer Glass: Git branch/statusのread-only情報、worktree一覧、editor導線。Git subprocessの副作用（index refresh/hooks/config/helper）を検証し、無断変更なし。read-onlyを証明できなければ外部アプリ導線。
- D06 Agent/session status: Claude Code/OpenCode/SchneeEngineering等の明示起動・状態の可視化。未検出をidle扱いにしない。勝手なcommand実行・承認代行・ログ収集は対象外。Task Runner/SSH/Docker/任意networkは別権限ADR。

## 6A. AI-accessible SchneeGlass / desktop control — primary requirement

2026-12-04 JST clarification: 主目的はAIエージェントを管理することではなく、SchneeGlass自身の機能・外観・配置・デスクトップ操作を外部AIが直接発見、理解、操作、検証できるようにすること。Agent Console、approval inbox、provider monitoring、session orchestrationは必須から外してD06の将来候補に留める。任意の対応clientが同じ公開機能契約を利用し、特定AI/model/providerに依存しない。LLM、推論API、課金router、agent managerを本体に組み込まない。

### AI01 Shared application action contract (P1)

GUIで利用できる製品機能は再利用可能なApplication Use Caseへ分離し、GUI/CLI/MCP/App Intentsが同じvalidation、permission、identity、persistence、recoveryを通過する。GUI座標クリックやUserDefaults/JSONの直接書換は通常の連携契約にしない。各Featureで exposed / user-mediated / internal-only / deferred を記録し、安全な操作を優先して段階的に公開する。
- Stable IDs: GlassID、将来ProfileID/ComponentID、許可済みFile reference。表示名/index/path単独をmutation authorityにしない。
- Action catalog: stable ID、日英説明、typed input/output schema、required capability、read/write class、OS/feature/version availability、side effect、approval policy、examples、error/retry contract。実装済み機能のみadvertise。
- State: revision付きsnapshot、target ID、visibility、placement、appearance、source availability、copy/recovery busy state、observed_at、freshness/truncation。個人path・bookmark・credentialは既定で非公開。ファイル情報は別scope。
- Result: request ID、status、resulting revision、warnings、changed fields、typed error (unsupported, not_found, ambiguous, permission_denied, needs_user_action, conflict, busy, invalid_argument, unavailable, timeout, outcome_unknown)。安全にretry可能かを区別。
- query → plan/preview → apply → read-back。許可済み低リスクUI操作は個別確認不要でもよいが明示grant内だけ。mutationはexpected revision/対象IDにbinding、idempotency/replay防止。dry-runは設定・実ファイル・panelを変更しない。長時間operationはoperation ID/status/cancel可否を返す。
- 複合planは変更差分・対象・必要承認を先に提示。原子的にcommit可能な設定変更のみatomicを保証し、OS連携など非atomic操作は部分失敗・補償の可否を明示。

### AI02 Capability matrix (proposed names; not implemented)

| Area | Read / discover | Action / plan | Boundary |
| --- | --- | --- | --- |
| Core | capabilities, list_glasses, get_glass_state | focus_glass, set_visibility, refresh_glass | scoped grants, no file mutation |
| Folder | list_visible_items, get_item_metadata | request_add_folder_glass, rename_glass, remove_glass, reveal_item, open_item | native picker for new root; remove registration only, not source file |
| File view | get_view_options, list_visible_items | set_view_options, set_filter, select_items, navigate_folder, preview_item | feature availability, 500-item/scope contract |
| Appearance | get_appearance, list_themes, get_theme_schema | preview_appearance, apply_appearance, reset_appearance, apply_theme, request_wallpaper_import | validated asset ID, native picker, revision/rollback |
| Layout | get_layout, list_displays, get_layout_constraints | preview_layout, apply_layout, move_resize_glass, set_lock, snap_glass, arrange_glasses, move_to_display | AI03 contract below |
| Workspace | list_profiles, get_profile | preview_profile, switch_profile, create_profile, update_profile | future WS gate, active copy/recovery protection |
| Terminal | list_terminal_capabilities, get_session_metadata | request_open_terminal, request_create_terminal_glass | D01/D02/D03 gate; user-mediated launch; no arbitrary command injection |
| Shelf/Smart/Notes | list_supported_components, get_component_state | configure_component, update_note, pin_item | future capabilities, app-owned changes only |
| Recovery | get_recovery_summary, get_operation_status | request_recovery_ui, request_cancel_copy | existing authority, no automatic ambiguous recovery |

Existing safe copy can be evaluated via existing planning/approval/revalidation/recovery use cases later, not arbitrary filesystem tools. Never expose arbitrary shell, user-file move/rename/delete/overwrite, raw bookmark/secret read, unattended folder access grant, approval bypass, arbitrary mouse/keyboard injection. Remote agents/cloud clients are not part of initial local API.

### AI03 Desktop layout and semantic placement (P1, first write slice)

SchneeGlass-owned NSPanel placement is first-class functionality accessible from AI and GUI. Existing GlassPlacement (minimum 240x160 pt), position lock, snap, show/hide, screen recovery, persistence contract remain authoritative. Candidate Apple public APIs: [NSWindow.setFrame](https://developer.apple.com/documentation/appkit/nswindow/setframe(_:display:)), [NSScreen.visibleFrame](https://developer.apple.com/documentation/appkit/nsscreen/visibleframe). No new screen recording/Accessibility permission for own windows. Exact existing implementation and OS behavior must be verified.

- list_displays: session-scoped display ID, primary flag, available frame, scale, supported actions, topology revision. Avoid permanent reliance on display index, title or guessed resolution. Physical display serials not exposed by default.
- API geometry: logical points relative to selected display's usable frame, top-left origin, x right/y down; optionally normalized 0..1 fractions or semantic anchors. Explicit coordinate_space/unit required. Convert to AppKit coordinates inside adapter. Handle negative global coordinates, Retina scale, portrait, differing screen origins, menu bar/Dock, mirroring, display attach/detach, resolution changes. Do not mix physical pixels and points.
- Semantic layout: top_left/top_right/bottom_left/bottom_right/center/left_half/right_half/grid/row/column, margins/gaps, align_edges/align_centers/distribute, preserve_size/aspect, avoid_overlap where feasible. Relative placement by GlassID (left_of/right_of/above/below/align_with), detect dependency cycles, deterministic ordering. If insufficient space or ambiguous target, return conflict/constraints rather than promise success. Do not resize below minimum or silently move locked panel. Explicit override requires separately authorized unlock.
- preview_layout: input target set, display/topology revision, base state revision, constraints and desired positions; return before/after rects, conflicts, clipping/overlap warnings, actual feasible plan, plan ID/expiry/digest. Preview in GUI optional; dry-run no mutation. apply_layout: exact plan binding, current topology/revision/lock/copy/recovery revalidation. Serialize MainActor panel updates with human drags; reject stale plan instead of fighting user. Never recreate folder session merely to change appearance/placement.
- Commit: use existing placement persistence authority and CAS. Multi-Glass transaction needs separate validation and rollback semantics; do not claim atomic OS rendering. If panel operation or disk commit fails, compensate only where safe and report actual read-back state per target (partial/unknown if appropriate). Preserve unrelated windows and settings. Bounded undo/redo of app-owned layout only; no filesystem undo or reversal of external actions.
- Layout saved per profile; restoring with missing display requires explicit fallback policy and reported actual placements; user may reset/recover via existing reachability flow. No background move loop. Show/hide, focus, keep-on-top, lock, collapse (once supported) are separately discoverable. AI-created layout must remain human-editable and recoverable.
- Desktop-like file arrangement means app-owned virtual icon ordering/pinning within a Glass, not changing Finder desktop icon metadata or moving source files. Actual Finder/Dock/Spaces changes are out of scope initially.

Acceptance: synthetic 1/2/3-display topology including negative origins, portrait, scale differences and disconnected display; 240x160 minimum; plan with overlapping targets and impossible layout; lock, unknown ID, human drag after preview, concurrent AI requests, topology change during apply, failed persistence, partial update/undo/restart; verify actual panel frames, visibility, and retained runtime identity on macOS 15/26. Initial end-to-end scenario: list Glass/display → preview two-Glass left/right layout → scoped apply → read-back → undo; unchanged FolderSource/bookmark/watcher/copy state. Compare latency/resources with existing S01, no new fixed SLO without measurements.

### AI04 Interfaces and local authorization (P1 PoC; implementation gated)

| Surface | Role | Decision |
| --- | --- | --- |
| Native UI | human authority, review, preview, settings/recovery | required |
| CLI (schneeglassctl, provisional) | scriptable JSON state/actions; help, schema, version, exit code | first client candidate |
| MCP | typed tools/resources, same application actions | stdio candidate; local authenticated transport PoC |
| App Intents / Shortcuts | system-discoverable selected actions | later adapter; OS availability verify |
| URL scheme | deep link to specific app screen/Glass | no secrets or mutation/authorization via untrusted URL |
| Accessibility identifiers | stable UI test/navigation | retain VoiceOver, not a substitute for API |
| HTTP/remote API | broader integrations | deferred; no new listener/network entitlement |

CLI/MCP use same catalog and result schema, JSON stdout vs diagnostics stderr, bounded request/response/timeouts, pagination, rate/size limit, no shell interpolation. Local IPC trust design first: stdio is a transport, same-user/PID/self-asserted identity is not enough. Validate client identity and OS/Sandbox feasibility, user-approved scoped grants, expiration, revocation, secure storage, audit of operation metadata only. If no safe transport works under current entitlements, ship in-app/read-only export/manual integration until separate ADR; no unsandboxed helper workaround. MCP annotations do not grant authorization. No automatic install or agent config edits. App Intents candidate reference: https://developer.apple.com/documentation/appintents ; actual macOS 15/26 supported actions must be tested, no claim all actions are Siri-accessible.

Capability policy: default denied. User explicitly enables read_metadata, read_items (specific roots), control_layout (specific Glass/group), control_appearance, control_visibility separately. Narrow session grant permits repeated harmless UI edits without per-action prompts, with visible activity and revocation. New folder, asset import, external app/terminal launch, destructive registration removal or broad profile changes require native user-mediated confirmation as applicable. Grant does not override lock, file safety or OS permission. Confirmations bind exact operation/target/params digest/revision/expiry, not client self-approval. Malformed/untrusted inputs, prompt injection, replay, cross-profile access, expired/revoked grants, concurrent revisions, unauthorized local client, unavailable server and sensitive log redaction negative tests. No arbitrary filesystem/process access.

### AI05 Optional external desktop/window control (P2/P3, separate ADR)

Potential later user value: align SchneeGlass with editor/Terminal/Finder windows, arrange selected existing app windows, focus or move them across displays. Not required for first AI layout release. This crosses current AGENTS.md ban on adding Accessibility permission and may conflict with App Sandbox. Apple public AXUIElement and AXIsProcessTrustedWithOptions are evaluation candidates (https://developer.apple.com/documentation/applicationservices/axuielement_h, https://developer.apple.com/documentation/applicationservices/1459186-axisprocesstrustedwithoptions). Availability of AX APIs does not prove Sandbox compatibility or permissions. No permission changes in this proposal.

Options: (1) own Glass windows only (default); (2) explicit handoff to user-installed window manager/Shortcuts through supported interface (PoC); (3) separate opt-in external-window adapter only after owner-approved ADR, threat model and macOS 15/26 Sandbox/TCC tests. No private CGS API, screen recording, input injection, unrestricted system control, privileged helper or Sandbox bypass. Do not silently request permissions. If approved later, expose narrow list/move/resize/focus for explicit app/window allowlist only, minimized/fullscreen/unsupported windows and modal dialogs handled as unsupported/busy. No title/content collection unless separately granted, no password fields, no arbitrary clicks or typing, no close/quit/process kill or file mutations. Distinguish external window IDs as ephemeral; revalidate actual target and read-back. Permission denied/revoked, app exit, topology/Space changes, cross-app failure and rollback must be tested. If incompatible, keep first-party Glass layout and handoff as fallback. Whole desktop control and OS wallpaper changes are not implied by this proposal.

### AI06 Agent-ready UI / verification

Stable accessibilityIdentifier separate from localized label; architecture/feature index, deterministic synthetic workspace and test fixtures, existing snapshot harness, UI test launch mode only for test build. No unauthenticated debug endpoint or actual user data in production tests. UI actions and CLI/MCP action contract parity tests must assert same validation/error and committed state; capability catalog generated/checked against implemented handlers. Include usage examples and machine-readable schema for agent discovery. No requirement for provider adapters or agent management.

### AI rollout / gates

| Task | Delivery | Dependency |
| --- | --- | --- |
| AI01a | inventory existing Use Cases, stable IDs/catalog/error/revision contract | A |
| AI03a | pure semantic layout planner, display geometry, constraints and synthetic tests | AI01a |
| AI03b | in-app preview/apply/read-back/undo of own Glass placement, existing persistence | AI03a |
| AI04a | local IPC/client authorization PoC and read-only CLI | AI01a + independent ADR |
| AI04b | MCP read-only adapter and capability discovery | AI04a |
| AI03c | scoped layout/visibility write actions via CLI/MCP | AI03b/AI04a/b + grants |
| AI02a | appearance, file views, profiles action parity as features land | B/C/D, FX, WS |
| AI06 | agent-readable docs, stable IDs and UI fixtures | independent, A |
| AI05 | optional external window handoff/control evaluation | AI03c + separate owner decision |

Core/Design/Developer lanes coordinate action contract; shared file owner remains explicit. Prioritize AI03 layout and AI04 read-only/authorized interface without waiting for embedded terminal or all Glass types. Existing release gates remain intact; AI05 is not a dependency for v1.0. Actual CLI/MCP/App Intents/IPC, OS permissions, performance and native UI behavior are unverified until PoC/CI/manual QA. No agent config or provider changes authorized.

## 7. Workspace / differentiation

WS01 collapse/expand、可視性、簡単な整列。WS02 tabs/splits（最小サイズ、keyboard focus、content lifecycle）。WS03 groups/profiles、monitorごとの配置とatomic切替、失敗時は旧profileへ戻す。WS04 launcher/note/shelf、WS05 smart/recent/preview、WS06 developer/monitor。まず既存Folder Glass + 外観 + launcherを完成させ、2種類目の実用途が確定した段階でtyped containerへ拡張する。profile切替でcopy/recoveryを中断・誤接続しない。画面外panelは既存reachability recoveryへ委譲。外部widget/runtime plugin、Web/Calendar統合は初期scope外。

## 8. Implementation sequence and ownership

Priority denotes product sequencing, not existing v1.0 gate severity. Each task starts by checking live main/open PRs, existing tests, spec conflicts, then small PR with old-fail/new-pass where applicable.

| PR | Lane | Deliverable | Depends |
| --- | --- | --- | --- |
| A | Core | 本提案・裁定候補・追跡単位 | none |
| B | Core | Appearance model/validation/store contract、legacy migration fixtures | A |
| C | Design | background/content分離、default appearance保持、native material PoC | B |
| D | Design | live editor Save/Cancel/conflict、日英/UI tests | C |
| E | Core+Design | asset import/storage ADR、wallpaper MVP | B/C/D contract |
| F | Developer | external terminal/editor handoff、failure tests | A |
| G | Developer | isolated terminal PoC / report、dependency review | A |
| H | File UX | selection/keyboard regression | A |
| I | File UX | Quick Look/thumbnail/drag-outを個別PR | H |
| J | Core | typed containerの最小拡張、2nd content（Note等の非実行型から可） | B,C + concrete second use case |
| K | Developer | Terminal Glass | J,G + separate ADR |
| L | Workspace | groups/tabs/profiles and productivity surfaces, individual PRs | J |
| M | Core + Developer | AI01–AI06 shared actions, AI layout control, CLI/MCP (AI06 independent) | A / action contract / scoped IPC ADR; external windows separately gated |
| Q | Quality | #652/#561/#589、既存release tracks #547/#519/#520 | existing |

Lane owner: CoreはDomain/Persistence contractとschema migration、DesignはDesignSystemとappearance UI、File UXはfile interaction、Developerはexternal handoff/isolated PoC、Qualityはtests/CI/QA。共有ファイル（GlassModels.swift、CompositionRoot.swift、Package.swift、DesktopGlassPanelCoordinator.swift、SchneeGlassDesktopGlassView.swift）は明示owner/順次integration。複数laneから同時変更しない。別branch/worktree、対象ファイルallowlist、依存PRのHEAD固定、変更後のbase再照合。リリース候補生成中はmain凍結範囲を調整し、exact-mainが変わったら既存方針どおり候補/QAを再実施。管理者・実機のみblockedの場合は独立したタスクを継続。CI予算を無視した無関係な重複buildは避けるがrequired checksは省略しない。

## 9. Verification / acceptance gates

- 既存File Safety/Architecture/Public Repo guards、Swift format、package tests、canonical Debug/Release、macOS 15 compatibility、関連visual snapshots、ASan、必要なTSan/CodeQLを維持。UIの意図的差分は人のレビュー、baseline自動受理なし。
- 現行の500-item snapshot worst < 0.5s CI ceilingを維持。[S01](S01_SOAK_QA.md)を実機性能正本として、1/4/8/16 Glass、8h予備・24h soak、sleep/wake 10回、display/volume切断、restartを測定。
- 暫定の検討値: idle CPU median <=1%、4/16 Folder Glass physical footprint <=150/300 MB、UI/appearance p95 <=100ms、filesystem change-to-render p95 <=500ms。現時点では実測なし、確定SLOではない。既存baselineと同環境で比較し、描画完了とmodel deliveryを区別。terminal child CPU/RAMは本体と別に記録しGPU/energyも比較。
- 外観: 最小240x160、Workspace 520x420、日英、light/dark、reduce transparency/motion、VoiceOver/keyboard、multiple display、save failure、cancel、旧設定migration、画像読み込み競合/破損/欠落/上限、copy中の変更。
- File UX: stale identity、500/501、link、外部app拒否、selection/filter変更、copy cancel/recovery、scope/watchers解放。
- Release: ADR-0011、#519/#520/#547とexisting gatesを保持。v0.2公開の条件に本提案の新機能を追加しない。実機QA・管理者承認をAI/CIで代替しない。診断はローカル、絶対path/bookmark/terminal出力を公開しない。
- 完了状態: Proposed → Ready → In Progress → Verified → Merged → Released。PoCやCIのみでは実機受入を完了扱いしない。重大なdata loss、破損、権限逸脱、誤操作対象、配布不整合は0件を求める。

## 10. Versioning and scope control

v0.2既存公開、v0.3 appearance、v0.4 file experience、v0.5 developer、v0.6 workspace、v0.7 productivityを便宜上の候補とする。既存v1.0ロードマップのv0.4信頼性/互換性は延期しない。番号はrelease promiseではなく、独立laneは先行可。v1.0の必須範囲を勝手に広げず、追加機能は安全な段階で出荷する。

OpenSpecは現mainに未導入。導入の可否は別小規模PoCで検証し、採用時はproposal/design/specs/tasksから既存ADRと追跡Issueへ参照を張る。仕様の二重管理、既存docsの無断置換、新規ツール依存の無審査追加を禁止。まず本提案をレビューし、B/F/G/Hから独立着手する。

## 11. Review checklist

- [ ] Existing roadmap / ADR / release gates unchanged.
- [ ] Appearance storage authority, migration, cancellation, asset recovery agreed before production implementation.
- [ ] External launcher sandbox/hand-off verified on supported OS.
- [ ] Embedded terminal go/no-go and non-destructive boundary separately approved.
- [ ] Feature/lane ownership and shared file integration order agreed.
- [ ] Each feature's tests and real-device gaps recorded.
- [ ] Shared action catalog, scoped local API, semantic layout geometry, revision/undo, human approval boundary and fallback agreed before integration.
- [ ] External-window automation is separately gated and not required for own-Glass control.
- [ ] No automatic merge/release/credential/admin mutation authorized by this proposal.
