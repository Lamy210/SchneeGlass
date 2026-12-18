# 横断検索・閲覧 設計

## Context
基準 c6f7c940c1fbe55b2483455052b399d4e64585b2。依存: なし。

## Goals / Non-Goals
許可済み直下Snapshotのみ。階層移動はroot/identity/copy先変更の別ADR後に限定的な後続変更。

## Decisions
[共通計画](../../planning/README.md)、[権限表](../../planning/CAPABILITY_MATRIX.md)、[予算](../../planning/RESOURCE_BUDGET.md)に従う。

## Risks / Trade-offs
不明・失敗はUnknown/Unavailable/Blocked。既存Folderを維持し、無断の権限拡張や安全性guard緩和を行わない。既存仕様との競合はowner review。

## Validation and rollout
依存の完了と必要なGO・ADR承認を確認してから実装。成功・異常・境界・復旧の証跡を記録。 全検証は未実施。

## Snapshot検索モデル（先行実装）
既存WorkspaceGlassSearchはGlassのタイトル検索であり、本モデルは選択済み現在Snapshot内のファイル名検索を担当する。純粋Application処理のみ、64 source/各500 item/200 result/256 UTF-8 query byteを初期上限、空queryは結果なし。case/width insensitive、固定locale、source/snapshot順を維持、hidden項目は初期除外。許可外sourceとPrivacy Modeは検索対象外。truncated・result cap・曖昧identityをPartialとして扱い、結果はGlass/Folder/Item identity、runtime-only access UUID/identity bindingとgeneration/observedAtを伴う内部観測のみ。既存URL-only openは認可されたlive再検証ではないため、UI接続前に明示的なsession/root/item/scope/Privacy再検証とnative open境界を実装する。Snapshot更新時は旧resultを無効にして再検索。未許可rootへのアクセス、外部公開、階層移動は行わない。UI側の認可されたsnapshot一覧、freshness表示、結果の失効、実際のlive access再検証、native QAは後続であり製品scenarioは未完了。

### Native Snapshotのidentity契約
NativeFolderSnapshotReaderの通常POSIX経路は認可済みRuntimeDirectoryIdentityを列挙前後に検証し、Foundationのroot resourceIdentifierを意図的にnilとする。SearchSourceの作成はApplication内部に限定し、将来のruntime session ownerが同じlive FolderAccessHandleを用いて成功した直近Snapshotの組から作る。GlassIDはhandleから導出し、同じfile URLおよびruntime identity（POSIX経路はnil Foundation root ID）または一致する非空の取得済みlegacy fingerprintを要求。未証明・不一致はPartialとして除外。handle UUIDとroot proofをhitに内部保持し、再取得・世代更新・観測時刻差・別rootを拒否する。これは認可・live再検証の代用ではなく、永続化や外部公開を行わない。実際のsource factory／UI接続／live open認可は後続である。
privacyModeは明示引数とし、入力source 64件は信頼済みcallerへの総admission上限（callerは許可済みscopeを先に絞る）。未許可sourceの内容を検証・結果化しない。現段階の対象はregular/directoryのみで、その他のkindまたはidentity不明の一致はPartial。native受入scenarioはNOT RUNを維持。
