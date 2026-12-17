# 拡張SDKの隔離評価 設計

## Context
基準 b8011aeadf7a6a7d67cea109486bb47e29583cba。依存: add-radial-launcher-core, add-privacy-mode。

## Goals / Non-Goals
SDKの採用可否をsynthetic fixtureのみで評価。第三者コードのロード、動的実行、本番IPC、新権限、Action Chainの実装は含まない。

## Decisions
比較: compile-time allowlist、宣言型descriptor、隔離外部process（設計評価のみ）。最初は宣言型固定Action IDを候補にし、任意shell・script・network・file権限・自動承認は拒否。schema/version/size/revocation/identity/unknown fieldを評価。GOはownerの対象SHA/OS/entitlements/version付き決定。将来の本番変更は独立OpenSpecと既存IPC gate、Action Chainは別の承認/失敗契約が必要。
共通の [Radial契約](../../planning/RADIAL_LAUNCHER_CONTRACT.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)を適用。

## Risks / Trade-offs
未知・失敗はfail closed。既存Folder/copy/recoveryと配布条件を維持。画面収録、Accessibility、Input Monitoring、Full Disk Access、private APIは追加しない。

## Validation and rollout
依存確認後に実装し、純粋fixture、exact-head CI、該当native QA、scenario証跡を記録。全scenarioはNOT RUN。未検証条件をPASSとせず、機能無効化をfallbackとする。

## 規範的追加契約
本変更のGOはsynthetic fixtureによる宣言型descriptorの解析・allowlist・拒否/失効・有界資源の評価に限る。compile-time allowlistは比較対象、外部processは設計比較のみで認証/隔離はINCONCLUSIVE（未評価）と記録する。descriptorが自己申告するidentityはauthorityでなく、既存登録済みActionKey参照のみ、任意コード、dynamic loading、credential、network、IPC、独自scopeを許可しない。fixture結果で第三者process、plugin配布、Action ChainのGOを発行しない。将来は独立変更と該当owner GO。
