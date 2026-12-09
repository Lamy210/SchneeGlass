# 観測専用IPC PoC 設計

## Context
基準 c6f7c940c1fbe55b2483455052b399d4e64585b2。依存: なし。

## Goals / Non-Goals
THREAT_MODELとAGENT_EVENT_CONTRACTの観測専用境界。署名済み合成fixture、設定自動編集なし。

## Decisions
[共通計画](../../planning/README.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)に従う。[イベント契約](../../planning/AGENT_EVENT_CONTRACT.md)、[利用量契約](../../planning/USAGE_DATA_CONTRACT.md)。[脅威モデル](../../planning/THREAT_MODEL.md)、ADR-0013（操作のみ）。

## Risks / Trade-offs
不明・失敗はUnknown/Unavailable/Blocked。既存Folderを維持し、無断の権限拡張や安全性guard緩和を行わない。既存仕様との競合はowner review。

## Validation and rollout
隔離PoCの結果はGO/NO-GO/INCONCLUSIVEいずれでも証跡を提出して完了可能。本番adapterはGOとowner承認後の別変更。 全検証は未実施。
