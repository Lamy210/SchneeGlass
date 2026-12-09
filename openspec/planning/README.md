# 正本・ゲート
基準 c6f7c940c1fbe55b2483455052b399d4e64585b2。優先順位: AGENTS/SECURITY/採用済みADR/RELEASEの安全性契約 → 検証済みmain spec → 採用レビュー済みdelta → 提案・epic。衝突は自動解決せず、ADRとdeltaを別途レビュー。READMEは実装の証跡の入口であり全仕様を保証しない。現行mainの観測済み既存契約は specs/existing-safety-baseline に記録、追加機能はchangesのみ。既存PR #683/#684/#685/#687/#688/#689/#690/#691 は採否・最新差分を各開始時に再確認。

全26変更は提案。依存表のGOは単なるmerge/CI successではなく、採用対象version、entitlement、環境、証跡SHA、ownerの明示決定を要する。PoCはGO/NO-GO/INCONCLUSIVEの結果と証跡・fallbackを提出すれば完了可能。NO-GO/INCONCLUSIVEでは製品変更をBlocked/Deferredにし、未完了タスクにチェックしない。未実装deltaをarchiveしてmain specへ入れない。廃止する場合は理由と代替を記録し別レビューで撤回する。Optional機能のNO-GOは既存Folderの公開条件を変更しない。

CLI: https://github.com/Fission-AI/OpenSpec/releases/tag/v2.1.1 / https://github.com/Fission-AI/OpenSpec/blob/v2.1.1/docs/cli.md 。CLI strict、依存DAG、正本/traceabilityを確認。native QAはmacOS15/26、ja/en、VoiceOver、scope、回復、S01測定。既存CIのskip/緩和禁止。owner承認が未取得の場合はPoC以降の本番権限・schema writer・network導入なし。
