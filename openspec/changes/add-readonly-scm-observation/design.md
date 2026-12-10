# PR・CI観測 設計

## Context
基準 c6f7c940c1fbe55b2483455052b399d4e64585b2。依存: add-git-status-observation。

## Goals / Non-Goals
SCM_CONTRACTに従う。ネットワーク・Keychain ADRとowner承認が開始条件。

## Decisions
[共通計画](../../planning/README.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)に従う。[SCM契約](../../planning/SCM_CONTRACT.md)。

## Risks / Trade-offs
不明・失敗はUnknown/Unavailable/Blocked。既存Folderを維持し、無断の権限拡張や安全性guard緩和を行わない。既存仕様との競合はowner review。

## Validation and rollout
依存の完了と必要なGO・ADR承認を確認してから実装。成功・異常・境界・復旧の証跡を記録。 全検証は未実施。
