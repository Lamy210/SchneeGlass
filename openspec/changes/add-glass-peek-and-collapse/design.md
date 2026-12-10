# Peek・折りたたみ 設計

## Context
基準 c6f7c940c1fbe55b2483455052b399d4e64585b2。依存: なし。

## Goals / Non-Goals
Peekは一時表示、折りたたみは表示状態のみ。処理中のcopy/recoveryと永続配置を独立させる。

## Decisions
[共通計画](../../planning/README.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)に従う。

## Risks / Trade-offs
不明・失敗はUnknown/Unavailable/Blocked。既存Folderを維持し、無断の権限拡張や安全性guard緩和を行わない。既存仕様との競合はowner review。

## Validation and rollout
依存の完了と必要なGO・ADR承認を確認してから実装。成功・異常・境界・復旧の証跡を記録。 全検証は未実施。

## 純粋モデルの先行実装
DesktopGlassTransientPresentation は既存 DesktopGlassVisibilityState を変更せず、session-local collapse と単一Peek overlayを扱う。base visibilityを保存・復元する方式ではなく、その時点のbaseとeligibilityを入力にする。beginは明示選択されたcurrent/eligible IDsに限定し、空/未知/既存Peekを拒否。tokenの一致するreleaseのみ解除する。retainで消失IDを捨て、再登録で古いPeek/collapseを復活させない。native coordinatorは削除/権限失効の際に直ちにreconcileし、global hide/profile切替/focus喪失/privacy開始/停止でcancelする。Peek中も既存copy/recovery UIと操作権限を変えない。collapseは見た目だけで既存最小placementや永続配置を縮小しない。copy完了とnative描画の受入条件は後続UI接続で確認。新しいAppKit操作、global shortcut、store、権限の追加なし。現段階ではモデルのみ、全scenarioの製品PASSを主張しない。
権限・eligibilityの失効は reconcileEligibility で該当Peek対象を取り除き、同一IDが再びeligibleになっても古いPeekを自動復活させない。UI統合時に権限遷移を取りこぼさないことをテストする。
