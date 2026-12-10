# 吸着・整列 設計

## Context
基準 c6f7c940c1fbe55b2483455052b399d4e64585b2。依存: なし。

## Goals / Non-Goals
Domain計画と既存coordinatorのcommitを分離。#685等と重複確認。

## Decisions
[共通計画](../../planning/README.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)に従う。

## Risks / Trade-offs
不明・失敗はUnknown/Unavailable/Blocked。既存Folderを維持し、無断の権限拡張や安全性guard緩和を行わない。既存仕様との競合はowner review。

## Validation and rollout
依存の完了と必要なGO・ADR承認を確認してから実装。成功・異常・境界・復旧の証跡を記録。 全検証は未実施。

## 単一Glassの吸着計画（先行実装）
MagneticGlassLayoutPlannerは移動候補の矩形と同一display内の最大63近傍を受け取り、直交軸の正の重なりがある辺だけを候補にする。初期閾値12pt、許可範囲0–64pt、同距離は小さい座標で決定。候補は元矩形基準で両軸独立、画面内のみに限定。非有限/過大座標、重複ID、ロック済み移動対象を拒否。近傍のロックは読み取りのみで移動しない。サイズ・display hintは保持。大域非重複、複数選択、Undo、revision/CAS、native apply、ドラッグ時の実機性能を保証しない。既存の画面端スナップ/配置適用経路との統合は後続。許可済みpure modelのみ、scenarioの製品PASSは未記録。
