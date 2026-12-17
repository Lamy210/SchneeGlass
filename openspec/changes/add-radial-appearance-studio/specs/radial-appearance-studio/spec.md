## Purpose
Radial外観Studioの観測可能な契約を定義する。既存の非破壊・権限・復旧条件を維持する。

## ADDED Requirements

### Requirement: ADD-RADIAL-APPEARANCE-STUDIO-01 表示と操作の整合
システムは以下の各scenarioの結果を満たさなければならない (SHALL)。既存外観編集契約を再利用し、透過率、色、アイコンサイズ、形状、アニメーションを選択。テーマ共有・任意画像・plugin描画なし。

#### Scenario: ADD-RADIAL-APPEARANCE-STUDIO-01-S01
- **WHEN** テーマ・透過率・サイズ・形状をpreviewする
- **THEN** 描画とhit-testを同一geometry revisionに揃え、geometry変更時は未確定選択を失効し未保存設定を永続化しない

#### Scenario: ADD-RADIAL-APPEARANCE-STUDIO-01-S02
- **WHEN** SaveまたはCancelを行う
- **THEN** Saveは検証済み値のみ、Cancelは以前の外観へ戻す

#### Scenario: ADD-RADIAL-APPEARANCE-STUDIO-01-S03
- **WHEN** macOS 15または利用不可のmaterialで起動する
- **THEN** 既存対応materialへfallbackし操作を維持する

#### Scenario: ADD-RADIAL-APPEARANCE-STUDIO-01-S04
- **WHEN** Reduce Motion/Transparency・VoiceOver・高contrastで使用する
- **THEN** OS設定に従い文字・選択・リスト代替を維持する

#### Scenario: ADD-RADIAL-APPEARANCE-STUDIO-01-S05
- **WHEN** 設定破損・描画過負荷・画面サイズ不足が発生する
- **THEN** 安全な既定外観/リストへ縮退し不正な設定を自動上書きしない

#### Scenario: ADD-RADIAL-APPEARANCE-STUDIO-01-S06
- **WHEN** pointer選択中にサイズまたは形状を変更する
- **THEN** 旧選択を失効し描画とhit-testとAXを同一revisionへ更新する

#### Scenario: ADD-RADIAL-APPEARANCE-STUDIO-01-S07
- **WHEN** opacity・色・文字拡大で判読性を維持できない
- **THEN** OS設定を優先して等価listまたは安全materialへ縮退する
