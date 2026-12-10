# Context・Usage 設計

## Context
基準 c6f7c940c1fbe55b2483455052b399d4e64585b2。依存: add-agent-session-observation。

## Goals / Non-Goals
USAGE_DATA_CONTRACTとRESOURCE_BUDGETに従う。実課金と推定の分離。Compact履歴はメタデータのみ。

## Decisions
[共通計画](../../planning/README.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)に従う。[イベント契約](../../planning/AGENT_EVENT_CONTRACT.md)、[利用量契約](../../planning/USAGE_DATA_CONTRACT.md)。

## Risks / Trade-offs
不明・失敗はUnknown/Unavailable/Blocked。既存Folderを維持し、無断の権限拡張や安全性guard緩和を行わない。既存仕様との競合はowner review。

## Validation and rollout
依存の完了と必要なGO・ADR承認を確認してから実装。成功・異常・境界・復旧の証跡を記録。 全検証は未実施。
