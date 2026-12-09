# Live layout操作 設計

## Context
基準 c6f7c940c1fbe55b2483455052b399d4e64585b2。依存: evaluate-authenticated-local-ipc:GO, add-magnetic-layout, add-display-layout-recovery, add-privacy-mode。

## Goals / Non-Goals
初期read/preview/layoutのみ。ADR-0013の30秒/32/one-shotを実際のserialized mutation gateに接続。appearance/Workspace actionは後続独立変更。

## Decisions
[共通計画](../../planning/README.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)に従う。[脅威モデル](../../planning/THREAT_MODEL.md)、ADR-0013（操作のみ）。

## Risks / Trade-offs
不明・失敗はUnknown/Unavailable/Blocked。既存Folderを維持し、無断の権限拡張や安全性guard緩和を行わない。既存仕様との競合はowner review。

## Validation and rollout
依存の完了と必要なGO・ADR承認を確認してから実装。成功・異常・境界・復旧の証跡を記録。 全検証は未実施。

Privacy Modeと共通projectionを必須とする。初期live scopeはlayout only、GUI/clipboardの既存動作と原本保護は維持。
