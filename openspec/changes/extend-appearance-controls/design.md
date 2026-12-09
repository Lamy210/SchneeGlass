# 画像・外観設定 設計

## Context
基準 c6f7c940c1fbe55b2483455052b399d4e64585b2。依存: なし。

## Goals / Non-Goals
#683/#687と重複を除く。画像自体のblur/明暗・角丸・枠線、個別設定を先行。継承・一括適用はWorkspace migration採用後の別変更、MIGRATION_POLICY準拠。任意背景blurは非保証。

## Decisions
[共通計画](../../planning/README.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)に従う。[移行契約](../../planning/MIGRATION_POLICY.md)。

## Risks / Trade-offs
不明・失敗はUnknown/Unavailable/Blocked。既存Folderを維持し、無断の権限拡張や安全性guard緩和を行わない。既存仕様との競合はowner review。

## Validation and rollout
依存の完了と必要なGO・ADR承認を確認してから実装。成功・異常・境界・復旧の証跡を記録。 全検証は未実施。
