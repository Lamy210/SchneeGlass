## Purpose

Spec・Prompt・Taskの観測可能な契約を定義する。既存の非破壊・復旧・権限条件を維持する。

## ADDED Requirements

### Requirement: ADD-SPEC-AND-PROMPT-WORKFLOW-01 指示組立
SpecとPromptは明示選択された内容のみを表示・組み立て、ユーザーが確認してCopyしなければならない (SHALL)。

#### Scenario: ADD-SPEC-AND-PROMPT-WORKFLOW-01-S01
- **WHEN** 有効なファイルを選択
- **THEN** previewを表示

#### Scenario: ADD-SPEC-AND-PROMPT-WORKFLOW-01-S02
- **WHEN** Cancel
- **THEN** Clipboardを変更しない

#### Scenario: ADD-SPEC-AND-PROMPT-WORKFLOW-01-S03
- **WHEN** 対象が置換または失効
- **THEN** Copyを拒否

#### Scenario: ADD-SPEC-AND-PROMPT-WORKFLOW-01-S04
- **WHEN** 自動送信要求
- **THEN** 非対応
