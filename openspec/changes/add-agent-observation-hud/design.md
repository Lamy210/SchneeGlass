# Design: add-agent-observation-hud

## Context
Baseline c6f7c940c1fbe55b2483455052b399d4e64585b2; 独立した観測用ingressのowner-reviewed ADRとsigned sandbox PoC。Git観測はworktree関連付けの拡張にのみ依存。Live MCPの権限を使い回さない。

## Goals / Non-Goals
Claude Code公式Hooks/Status Lineを起点とするopt-in Adapter、Session/Attention/Context/Usage、Worktree関連付け、macOS通知。Teamや他providerは拡張候補。
Not a permission grant; retain local-first, non-destructive safety, existing release and recovery rules. Deferred items are in ../../README.md.

## Decisions
公式Hooks/Status Lineの投影された最小イベントだけを外部ユーザー設定から受領。既存hook/statusline/managed settingsを自動変更・置換しない。PoCはsynthetic入力とuser-mediated import。実運用は認証済み送信元の明示pairing、専用read-observation capability、失効、bounded queue、schema version、source instance/session ID/sequence/event ID/observedAt、重複・順序逆転・generation、monotonic受領時刻で処理。payloadのtool入力・prompt・transcript・token・env・絶対pathを保存/ログ/転送しない。外部送信元の主張は観測情報であって操作権限でない。初期予算案64 active sessions、frame16KiB、queue256、履歴200 metadata entries、最長24hメモリ保持、120s freshnessは観測ストリームにheartbeatがある場合のみ；受動hooks無通信はUnknown/last observedとする。Hooksは観測専用、成功/失敗でもpermission decisionや追加contextを返さず既存hook結果に干渉しない。Status Lineはユーザーが明示設定した合成方法で表示を維持する。未確認quotaはUnknown、アカウント枠をsession間で合算しない。Stopはターン停止でタスク完了でない。承認は元clientのみ。Terminal/プロセス/ログ監視は別PoC。

## Risks / Trade-offs
- Unproven Sandbox or side effects: isolated synthetic signed proof, owner review; NO-GO retains current functionality.
- Stale or partial state: explicit Unknown/Unavailable, revalidation, no unsafe automatic retry.
- Performance and privacy: bounded resources and redacted diagnostics; measure macOS 15/26 and existing S01 baseline.
- Shared code or existing open PR conflicts: reconcile exact SHA and serialize common-file changes.
- Any schema change: old/new fixtures, explicit migration/rollback, physical ownership, CAS and backup; no destructive fallback.

## Validation and rollout
All gates initially NOT RUN. Domain tests first, isolated adapter PoC before new authority, native integration only after approval and exact-head CI. Test failures, cancellation, recovery, privacy, accessibility and resource usage. If an optional feature fails, leave it disabled rather than weaken security. Review decisions and measured limits before enabling. No release bypass.
