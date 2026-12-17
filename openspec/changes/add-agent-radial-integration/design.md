# Agent Ring 設計

## Context
基準 b8011aeadf7a6a7d67cea109486bb47e29583cba。依存: add-radial-launcher-core, add-agent-session-observation, add-agent-attention-inbox, add-privacy-mode。

## Goals / Non-Goals
Claude Code/OpenCode等の認証済み観測sourceを既存Agent観測・Attention Inboxから表示。セッション制御や承認代行を追加しない。

## Decisions
Agent ingress GOを継承。session identity/generation/sourceとfreshnessを使い、running/waiting/failed/unknownなど既存状態のみ。通知に本文、prompt、path、credentialを含めない。選択は既存の登録済みappへのhandoffか自アプリの詳細表示。外部Terminal内の特定sessionへのfocusは証明済みcapabilityなしではUnavailable。新規poller/credential/IPCなし。
共通の [Radial契約](../../planning/RADIAL_LAUNCHER_CONTRACT.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)を適用。

## Risks / Trade-offs
未知・失敗はfail closed。既存Folder/copy/recoveryと配布条件を維持。画面収録、Accessibility、Input Monitoring、Full Disk Access、private APIは追加しない。

## Validation and rollout
依存確認後に実装し、純粋fixture、exact-head CI、該当native QA、scenario証跡を記録。全scenarioはNOT RUN。未検証条件をPASSとせず、機能無効化をfallbackとする。

## 規範的追加契約
Agentの状態はAGENT_EVENT_CONTRACTとAgent観測Use Caseを唯一の正本とする。Radialは独自のrunning/waiting/Done推論、heartbeat生成、event再分類を行わない。Stop=turn stoppedでtask完了ではない。PermissionRequestはAttention候補で承認結果ではない。無通信はLast observed/Unknown、契約済みheartbeatのみStale。順序/相関不明、sequence gap、Status Line単独は観測正本のUnknown/metrics扱いを維持。source epoch・generation更新、SessionEnd・失効で旧projectionと旧選択を破棄。source/version別のowner GOがないClaude Code/OpenCode等はUnsupported。Privacyは名称/件数/AX/通知/キャッシュを秘匿し、過負荷のPartialで代用しない。
