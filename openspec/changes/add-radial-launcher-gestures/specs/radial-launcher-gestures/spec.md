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
- **THEN** 承認済み環境の同一press tokenで、表示後に明示選択された有効leafだけを一回確定する

#### Scenario: ADD-RADIAL-LAUNCHER-GESTURES-01-S04
- **WHEN** release欠損・二重release・key repeat・shortcut競合が生じる
- **THEN** release tokenを失効し、必要なら新規クリック/Enter sessionへfallbackする

#### Scenario: ADD-RADIAL-LAUNCHER-GESTURES-01-S05
- **WHEN** 権限なしでrelease契約を証明できない
- **THEN** release機能を無効のまま維持し、追加権限を要求しない

#### Scenario: ADD-RADIAL-LAUNCHER-GESTURES-01-S06
- **WHEN** KeyUp起動のイベントをrelease確定へ再配送する
- **THEN** 確定を拒否しdispatch回数は0

#### Scenario: ADD-RADIAL-LAUNCHER-GESTURES-01-S07
- **WHEN** keydown後にoverlay表示前のkeyupが届く
- **THEN** sessionをcancelしdispatch回数は0

#### Scenario: ADD-RADIAL-LAUNCHER-GESTURES-01-S08
- **WHEN** key repeatまたは古いtokenのkeyupが届く
- **THEN** 新規sessionを作らず旧tokenで確定しない

#### Scenario: ADD-RADIAL-LAUNCHER-GESTURES-01-S09
- **WHEN** focus loss・画面lock・timeout・shortcut解除を別fixtureで発生させる
- **THEN** press tokenを失効しdispatch回数は0

#### Scenario: ADD-RADIAL-LAUNCHER-GESTURES-01-S10
- **WHEN** PoC結果がNO-GOまたは対象環境のGOが失効する
- **THEN** release無効とし通常クリック/Enterを維持する
