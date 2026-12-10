# Git副作用隔離PoC 設計

## Context
基準 c6f7c940c1fbe55b2483455052b399d4e64585b2。依存: なし。

## Goals / Non-Goals
GIT_READONLY_CONTRACTに従う。GO/NO-GOの証跡を成果物とし製品への組込みを行わない。

## Decisions
[共通計画](../../planning/README.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)に従う。[Git契約](../../planning/GIT_READONLY_CONTRACT.md)。

## Risks / Trade-offs
不明・失敗はUnknown/Unavailable/Blocked。既存Folderを維持し、無断の権限拡張や安全性guard緩和を行わない。既存仕様との競合はowner review。

## Validation and rollout
隔離PoCの結果はGO/NO-GO/INCONCLUSIVEいずれでも証跡を提出して完了可能。本番adapterはGOとowner承認後の別変更。 全検証は未実施。
