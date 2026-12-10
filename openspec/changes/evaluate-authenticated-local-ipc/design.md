# 操作IPC PoC 設計

## Context
基準 c6f7c940c1fbe55b2483455052b399d4e64585b2。依存: なし。

## Goals / Non-Goals
ADR-0013/#689・THREAT_MODELを参照。XPC/private socket/clipboardの比較。権限拡張なし。

## Decisions
[共通計画](../../planning/README.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)に従う。[脅威モデル](../../planning/THREAT_MODEL.md)、ADR-0013（操作のみ）。

## Risks / Trade-offs
不明・失敗はUnknown/Unavailable/Blocked。既存Folderを維持し、無断の権限拡張や安全性guard緩和を行わない。既存仕様との競合はowner review。

## Validation and rollout
隔離PoCの結果はGO/NO-GO/INCONCLUSIVEいずれでも証跡を提出して完了可能。本番adapterはGOとowner承認後の別変更。 全検証は未実施。
