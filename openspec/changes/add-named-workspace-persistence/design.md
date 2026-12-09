# 名前付きWorkspace 設計

## Context
基準 c6f7c940c1fbe55b2483455052b399d4e64585b2。依存: introduce-typed-glass-schema, add-display-layout-recovery, extend-appearance-controls。

## Goals / Non-Goals
MIGRATION_POLICYの単一authority案を承認後に使用。#684の表示名と別のWorkspace ID。

## Decisions
[共通計画](../../planning/README.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)に従う。[移行契約](../../planning/MIGRATION_POLICY.md)。

## Risks / Trade-offs
不明・失敗はUnknown/Unavailable/Blocked。既存Folderを維持し、無断の権限拡張や安全性guard緩和を行わない。既存仕様との競合はowner review。

## Validation and rollout
依存の完了と必要なGO・ADR承認を確認してから実装。成功・異常・境界・復旧の証跡を記録。 全検証は未実施。

既存appearance fieldの移行表とwriter排他を確定する。P1 appearance完了（または正式に変更された依存）とschema採用を確認するまで新しいWorkspace writerは開始しない。
