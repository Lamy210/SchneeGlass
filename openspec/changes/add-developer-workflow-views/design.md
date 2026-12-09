# Design: add-developer-workflow-views

## Context
Baseline c6f7c940c1fbe55b2483455052b399d4e64585b2; add-typed-developer-workspace、add-readonly-git-observation、add-agent-observation-hud の該当機能がGOの場合のみ表示。SCM通信・credentialの別ADR。SchneeEngineeringは外部providerとして将来候補。

## Goals / Non-Goals
Repository/Worktree/Changes・Attention/Contextの合成表示、Spec/Prompt/Taskのローカル補助、GitHub PR/CIのread-only連携を別gateで追加。Team/Subagentは公式に提供される観測情報のみ。
Not a permission grant; retain local-first, non-destructive safety, existing release and recovery rules. Deferred items are in ../../README.md.

## Decisions
Developer Glassのモードを再利用、個別の同種runtimeを乱造しない。Specは選択済みrootの明示対象のみ、markdownは非実行。Promptはapp-owned plain text、テンプレート展開は明示previewとClipboardのみ、自動送信なし。GitHub APIは別adapter、read-only最小権限、Keychain、owner-approved network entitlement、ユーザー選択host/allowlist/redirect拒否、Rate Limitとbackoff、CI/PR head SHA一致。repo remoteのuserinfo/secretを表示・送信しない。API不可なら外部リンク。CI成功はexact headで判定、PR mergeability unknownを成功扱いしない。Team/タスク進捗はproviderの正式イベントだけ、変更ファイル重複は競合可能性として表示。OS process metrics、remote agent、GitLab、任意プロンプト実行は後続。

## Risks / Trade-offs
- Unproven Sandbox or side effects: isolated synthetic signed proof, owner review; NO-GO retains current functionality.
- Stale or partial state: explicit Unknown/Unavailable, revalidation, no unsafe automatic retry.
- Performance and privacy: bounded resources and redacted diagnostics; measure macOS 15/26 and existing S01 baseline.
- Shared code or existing open PR conflicts: reconcile exact SHA and serialize common-file changes.
- Any schema change: old/new fixtures, explicit migration/rollback, physical ownership, CAS and backup; no destructive fallback.

## Validation and rollout
All gates initially NOT RUN. Domain tests first, isolated adapter PoC before new authority, native integration only after approval and exact-head CI. Test failures, cancellation, recovery, privacy, accessibility and resource usage. If an optional feature fails, leave it disabled rather than weaken security. Review decisions and measured limits before enabling. No release bypass.
