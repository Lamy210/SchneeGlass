# 方向選択・階層ジェスチャー 設計

## Context
基準 b8011aeadf7a6a7d67cea109486bb47e29583cba。依存: add-radial-launcher-core, add-radial-launcher-customization。

## Goals / Non-Goals
クリック/Enterを既定の確定方法とする。release-to-launchは既定無効、署名済みSandboxで起動/押下/解除の確実な対応をPoCで確認できた場合のみ採用。

## Decisions
押下sessionを一つだけ保持し、dead zone、境界hysteresis、submenuへの移動は選択にとどめる。releaseは同一sessionの有効なleafが明示的に選択された場合のみ。ショートカット衝突・key repeat・イベント欠損・focus変化はcancel。グローバルkeylogger、入力監視権限、Accessibility、イベント注入は禁止。
共通の [Radial契約](../../planning/RADIAL_LAUNCHER_CONTRACT.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)を適用。

## Risks / Trade-offs
未知・失敗はfail closed。既存Folder/copy/recoveryと配布条件を維持。画面収録、Accessibility、Input Monitoring、Full Disk Access、private APIは追加しない。

## Validation and rollout
依存確認後に実装し、純粋fixture、exact-head CI、該当native QA、scenario証跡を記録。全scenarioはNOT RUN。未検証条件をPASSとせず、機能無効化をfallbackとする。

## 規範的追加契約
編集可能なsubmenu treeはCustomizationを必須依存とする。releaseは独立した隔離PoCとownerの対象SHA/OS/署名配布形態/shortcut version/entitlements/証跡付きGOまでdefault off。通常Coreは既存visibilityとは異なる登録名とcontrollerで、KeyUp起動を消費して確定に転用しない。releaseモードは証明済みkeydownからpress tokenを発行し、起動eventのrepeatを無視、presented前のreleaseはcancel、表示後に方向選択が成立して初めてarmed。別token/timeout/lock/sleep/focus loss/画面変更/登録解除でcancel。押下継続上限は初期5秒、欠損時は確定しない。direction hoverのみでは起動しない。NO-GO/INCONCLUSIVEならreleaseを未提供のまま通常クリック/Enterを完成可能とし、release成功scenarioはowner承認付きN/A以外PASSにしない。入力監視・Accessibility・イベント注入を要求しない。
