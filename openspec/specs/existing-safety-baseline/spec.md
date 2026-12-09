# 既存安全性Baseline
## Purpose

既存Folder Glassの安全性と復旧契約を記録する。出典は main c6f7c940c1fbe55b2483455052b399d4e64585b2 の README.md、AGENTS.md、SECURITY.md、docs/adr/0002-copy-only-v0.1.md。これは既存契約の転記であり新しいQA完了の主張ではない。

## Requirements

### Requirement: Existing source safety
原本のMove/Rename/Delete/Replace、silent overwriteは許可してはならない (SHALL NOT)。

#### Scenario: 既存ファイルへのCopy衝突
- **WHEN** コピー先に同名ファイルが存在する
- **THEN** 無断で上書きしない

### Requirement: Existing config recovery
破損構成は無断で上書きせず既存backupと明示復旧を維持しなければならない (SHALL)。

#### Scenario: 破損した構成
- **WHEN** 現在の構成を読み込めない
- **THEN** 自動空構成で上書きせず復旧を提示する

### Requirement: Existing scope
既存Folder accessはユーザーが選択したsecurity-scoped rootに限定しなければならない (SHALL)。

#### Scenario: 許可されないroot
- **WHEN** access authorityを取得できない
- **THEN** ファイルを操作せずUnavailableを示す
