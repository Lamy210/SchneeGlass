# SchneeGlass Security Policy

SchneeGlassはユーザーのFileを扱うため、利便性よりFilesystem Safetyを優先します。

## 1. Public Repository

このRepositoryはPublicです。

Commitしてはいけません:

- API key
- Access token
- Private key
- Certificate private material
- `.env`
- Notarization credential
- Security-scoped bookmark raw data
- private diagnostics export
- 実在する会社・顧客の内部データ
- 個人/会社環境を示すTest Fixture

`.gitignore`だけをSecurity Boundaryとして信用しません。

`Scripts/verify-public-repo.sh`をCIで実行し、credential-like tracked fileと高確度Secret Patternを検出します。Tracked-file列挙またはrepository content scanを完了できない場合はfail-closedし、列挙不能を「検出なし」と解釈しません。

このGuardはGitHub側のSecret Scanning等を置き換えるものではなく、Repository内の追加防御です。

## 2. Test / Sample Data

Test dataは架空値のみ使用します。

良い例:

```text
ExampleProject
sample.txt
/tmp/SchneeGlassTests/<UUID>/
```

禁止:

```text
実在会社名
顧客名
社内Repository名
社内Server名
実際のHome Directory Path
```

## 3. v0.1 Entitlement Baseline

予定する最小Entitlement:

```text
com.apple.security.app-sandbox = true
com.apple.security.files.user-selected.read-write = true
```

`App/SchneeGlass.entitlements`をBaselineとします。

v0.1では以下を追加しません:

```text
network.client
不要なApple Events
Full Disk Access相当の要求
Accessibility Permission要求
```

Entitlement追加はArchitecture/Security Review対象です。

## 4. Filesystem Mutation Boundary

v0.1ではuser-owned sourceについて以下を禁止します。

```text
Move
Rename
Delete
Replace
Truncate
Write
```

Copy destinationへのmutationは `SchneeGlassFileSystemAdapter` 内に限定します。

Glass-owned staging fileのfinal commit Renameのみ、将来 `InternalStagingCommitter` へ限定して許可します。

`Scripts/verify-file-safety.sh` がallowlist外のmutation APIをCIで検出します。Source scanのno-matchとenumeration failureを区別し、grep status `1`以外の非0はfail-closedします。列挙不能を「違反なし」と解釈してはいけません。

### Source Copy Authority

Drop planningでacceptedとなるregular-file sourceは、`SourceFileLeaseRegistry`が`O_NOFOLLOW`でopenし、open descriptorをactor内に保持します。

```text
Drop inspection
→ O_NOFOLLOW open
→ fstat regular-file validation
→ DropPlanner operationIDへbind
→ pinned FDからfcopyfile
→ staging verification
→ final commit
```

Copy時にsource pathを再openしてauthorityを取り直してはいけません。これによりplanning後に同じpathへ別fileが置かれた場合でも、そのreplacementを誤ってcopyしません。

さらにcopy開始直前に、planning時のpinned descriptorと以下を比較します。

```text
size
mtime (nanosecond)
ctime (nanosecond)
device / inode
```

同じphysical fileがin-place変更されていた場合はcopyをfail-closedにします。

Source leaseは:

- rejected planでは即release、
- batch完了・preflight failure・not-attempted itemではrelease、
- 未実行planでもTTL後にrelease、
- user-owned sourceへxattrやその他metadataを書き込みません。

DescriptorそのものをDomain/Application modelへ渡さず、actor外ではopaque token / operation IDだけを扱います。

### Owned Metadata Topology

Configuration / Pending Copy metadataはSchneeGlass-ownedですが、「owned pathだからsymlinkをfollowしてよい」とは扱いません。

Application Support配下のowned rootとそのdescendant directoryは、`SchneeGlassPOSIXSupport.PhysicalStateStore`がdirectory FDから次の形で開きます。

```text
openat(parentFD, component, O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)
```

state leafは:

```text
openat(..., O_NOFOLLOW)
→ fstat
→ physical regular file
→ pinned FDからread
```

のみ許可します。

Atomic state writeは同一physical directory内にexclusive temporary regular fileを作り、`fsync`後に`renameat`でcommitします。既存final entryがsymlink / directory / non-regular fileなら置換せずfail-closedします。

対象:

```text
Configuration/config.json
Configuration/Backups/*
Configuration/Preserved/*
FileOperations/pending-copies.json
```

`Configuration` / `Backups` / `Preserved` / `FileOperations` directory自体がsymlinkの場合もリンク先へread/writeしません。

POSIX mutation primitive (`mkdirat` / `renameat` / `unlinkat` / state-file `O_CREAT`) は `PhysicalStateStore.swift`だけをFile Safety Guardでallowlistします。

この境界はuser-owned file mutation permissionを拡張しません。

## 5. Security-Scoped Access

Folder accessはSecurity-Scoped Bookmarkを使用します。

原則:

```text
resolve
→ startAccessing
→ use
→ stopAccessing
```

Acquire/Releaseを必ずbalanceします。

Bookmark raw dataをLog/Issue/Test Fixtureへ出してはいけません。

Drop sourceのpinned descriptorはSecurity-Scoped access中にopenし、その後のcopy authorityはopen済みdescriptorへ限定します。

## 6. Unknown Data Policy

SchneeGlassが所有していると証明できないFileを自動変更しません。

特に:

```text
.glass-* のような名前
```

だけを根拠にDelete/Renameしてはいけません。

Recovery cleanupにはSchneeGlassのOperation Metadataとの一致が必要です。

## 7. Logging Privacy

Public Logへ出してよい情報:

```text
operation category
item count
duration
generic error category
```

Defaultで出してはいけない情報:

```text
absolute path
filename
folder name
repository name
company/customer name
bookmark data
```

OSLog privacy機構を利用します。

## 8. Network / Telemetry

v0.1:

```text
Cloud backend   = none
Telemetry       = none
Runtime AI      = none
Account         = none
Network need    = none
```

Updater等でNetworkを導入する場合、別ADRでNetwork Boundaryを定義します。

## 9. Dependency Security

Runtime dependency追加には `DEPENDENCIES.md` 更新が必要です。

GitHub Actionsのrelease/CI supply chainでは、remote action / reusable workflowをmoving tagやbranchで参照せず、review済みのfull commit SHAへ固定します。`Scripts/verify-github-actions-pins.sh`をBootstrap CIで実行し、remote `uses:` referenceがfull SHA以外へ戻った場合はfail-closedします。Workflow referenceの列挙自体を完了できない場合もfail-closedし、partial scanを完全なpin証明として扱いません。

確認項目:

- maintainer activity
- license
- Swift compatibility
- transitive dependency
- security-sensitive codeへの侵入範囲
- removal strategy

## 10. Release Security

現行配布は [ADR-0011](docs/adr/0011-adhoc-distribution-without-developer-id.md) と [RELEASE.md](RELEASE.md#active-v02-ad-hoc-release-path-adr-0011) に従う。ad-hoc署名・Apple未公証であることを明示し、exact-main候補の署名/entitlement/Hardened Runtime、SHA-256、手動実機QA、由来と公開履歴、リポジトリ統制、owner-onlyの公開承認およびimmutable Release read-backを確認する。検証用Actions artifactを公開済み製品として扱わず、Appleによる真正性保証を主張しない。Gatekeeperのシステム全体無効化・quarantineの一括削除は要求しない。Developer IDやApple notarizationは現行必須条件ではない。

### Historical signed release policy (inactive)

以下は旧Developer ID署名経路の要件として保持する。現行配布に適用せず、旧workflowを起動しない。

Public stable binaryは旧署名経路では以下を満たす必要があった。

```text
Developer ID signed
Hardened Runtime
Notarized
Stapled
Entitlement verified
Smoke tested
```

現行経路でも完全未署名のCI artifactをtrusted releaseとして扱わず、ad-hoc署名をDeveloper ID署名やApple公証と同一視しない。

## 11. Security Incident

Public issueへSecretそのものを貼り付けてはいけません。

Secret漏洩を発見した場合は、値を再掲せず以下を優先します。

```text
credential revoke / rotate
history exposure assessment
affected release assessment
preventive guard update
```
