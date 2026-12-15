## Purpose
方向選択・階層ジェスチャーの観測可能な契約を定義する。既存の非破壊・権限・復旧条件を維持する。

## ADDED Requirements

### Requirement: ADD-RADIAL-LAUNCHER-GESTURES-01 誤起動防止
システムは以下の各scenarioの結果を満たさなければならない (SHALL)。クリック/Enterを既定の確定方法とする。release-to-launchは既定無効、署名済みSandboxで起動/押下/解除の確実な対応をPoCで確認できた場合のみ採用。

#### Scenario: ADD-RADIAL-LAUNCHER-GESTURES-01-S01
- **WHEN** カーソルが中心または境界付近で揺れる
- **THEN** dead zoneは未選択、境界で不要に選択を切替えず起動しない

#### Scenario: ADD-RADIAL-LAUNCHER-GESTURES-01-S02
- **WHEN** submenuへ方向移動する
- **THEN** 子Ringを展開するが親を実行せず、戻る操作を提供する

#### Scenario: ADD-RADIAL-LAUNCHER-GESTURES-01-S03
- **WHEN** release確定の実機検証が成功し利用者がopt-inする
- **THEN** 同一sessionの有効leafだけを一回確定する

#### Scenario: ADD-RADIAL-LAUNCHER-GESTURES-01-S04
- **WHEN** release欠損・二重release・key repeat・shortcut競合が生じる
- **THEN** 確定を拒否しクリック/Enterへfallbackする

#### Scenario: ADD-RADIAL-LAUNCHER-GESTURES-01-S05
- **WHEN** 権限なしでrelease契約を証明できない
- **THEN** release機能を無効のまま維持し、追加権限を要求しない
