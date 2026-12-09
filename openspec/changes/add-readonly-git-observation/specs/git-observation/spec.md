## ADDED Requirements

### Requirement: Explicit repository scope
Git観測は明示登録されたrootと個別に許可されたmetadata領域だけを使用しなければならない (SHALL)。

#### Scenario: Explicit repository scope boundary
- **WHEN** linked worktreeのgitdirが許可範囲外を参照する
- **THEN** 追加読取を拒否してUnavailableを示し自動scope拡張しない

### Requirement: Read only proof
Git adapterは観測に伴う原本・index・refs・configの変更、任意command、通信を起こしてはならない (SHALL NOT)。

#### Scenario: Read only proof boundary
- **WHEN** 悪意あるfsmonitor、config include、external helperを設定したfixtureを観測する
- **THEN** 外部実行・通信・ファイル変化がないことを検証し証明不能なら外部handoffのみ

### Requirement: Accurate status
branch、HEAD、staged/unstaged/untracked/conflictを区別しなければならない (SHALL)。

#### Scenario: Accurate status boundary
- **WHEN** detached HEAD、unborn branch、unmerged indexまたは解析失敗がある
- **THEN** 状態を区別して表示し失敗をClean扱いしない

### Requirement: Worktree association
Worktreeは共通repositoryと独立したworking tree identityに関連付けなければならない (SHALL)。

#### Scenario: Worktree association boundary
- **WHEN** 同じbranch名を持つ別repositoryまたは消失したworktreeがある
- **THEN** 誤って統合せず消失はUnavailableとする

### Requirement: File decorations
Git badgeは現在のSnapshotと一致する項目だけに適用しなければならない (SHALL)。

#### Scenario: File decorations boundary
- **WHEN** 更新中にファイルidentityまたはGit revisionが変わる
- **THEN** 古いbadgeを破棄し確認済み結果のみ表示する

### Requirement: Bounded observation
観測処理は時間、出力、同時数を制限し状態の鮮度を表示しなければならない (SHALL)。

#### Scenario: Bounded observation boundary
- **WHEN** 大規模repoがtimeoutまたは出力上限を超える
- **THEN** 子processを回収しStale/Partial/Unknownを示し無制限再試行しない
