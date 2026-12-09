# Workspace・Typed構成の永続化契約（採用前）
現行JSON configとUserDefaultsは別authorityであり、CASやAtomic Write単独で複数storeを原子的に確定できない。ADR-0005/0007/0009、#690を照合する。候補: A 単一versioned owned configurationを確定authorityとする（推奨）、B 複数store journal/CAS＋復旧、C 機能を別保存のまま限定。Aは移行/互換コスト、Bは複雑なcrash recovery、CはWorkspace全体のatomic guaranteeを提供できない。採用ADRは未承認。
Aの場合: 既存FolderID/Bookmark/配置/既存appearance/visibilityを検証して新envelopeへstage → 完全decode/read-back → CASで一つのmanifest/config generationをcommit pointとして確定 → OS表示を反映 → actual read-back。UserDefaultsは移行済み項目のauthorityにしない。移行後の旧writer/旧版との同時利用は拒否可能性を証明し、証明できなければwriterを有効化しない。asset/Note参照はcommit前に存在・ownership・容量を検証。旧版復元は旧backupを別途明示選択、未知schemaを空にして上書きしない。旧readerが書き換えるリスクは隔離fixtureで評価。
| 障害 | 処理 |
| --- | --- |
| commit前crash/validation失敗 | 旧確定世代のみ有効、app-owned stagingは所有証明後のみ処理 |
| CAS競合 | 書き込まず再計画 |
| commit後/OS反映前crash | 確定desiredを読み、actualとの差を表示し安全な復旧 |
| OS反映一部失敗 | partial/degraded、確認済みactualを表示、無断成功や無条件rollbackなし |
| unknown kind/schema | read-only recovery、元bytes/backup保存 |
| rollback | CASで新しい確定世代として実施、他操作の変更を上書きしない |
Noteの未保存draftはメモリ保持のみ、crash復元保証なし。Shelfは永続化しない。各段階にfault injection、旧新fixture、idempotency、物理topology、backup asset保全、concurrent writer、downgrade test。owner reviewまでproduction writer変更なし。
