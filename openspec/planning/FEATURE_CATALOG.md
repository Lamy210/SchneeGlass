# 機能台帳
旧会話の機能IDを保持した初期トレーサビリティ。GLASS-01〜20は旧無IDの順に新規割当。状態は保守的な計画分類であり、各Implemented/Partialは基準README等による暫定分類、ソース/テストの個別照合はLane 0未完了タスク。Proposedは変更内の全細目を確約せず、実装時にscope外部分を明示延期する。原本の破壊、無断Git mutation、自動承認、任意shellはRejected（既存契約）。PR/テスト証跡は実装時追記。旧IDと名称（表記を一部短縮）を全件対応付けた。要件の全細目の対応が未確認な場合は scope要照合 とする。既存の実装状態は基準READMEの記載に基づく暫定値で、ソース単位の実装・テスト証拠は未確認。
| 旧ID | 名称 | 状態 | 変更/証跡 |
| --- | --- | --- | --- |
| CORE-01 | 共通ライフサイクル | Proposed / scope要照合 | introduce-typed-glass-schema / INTRODUCE-TYPED-GLASS-SCHEMA-01 |
| CORE-02 | 型付きコンポーネント管理 | Proposed / scope要照合 | introduce-typed-glass-schema / INTRODUCE-TYPED-GLASS-SCHEMA-01 |
| CORE-03 | イベント・状態管理 | Proposed / scope要照合 | introduce-typed-glass-schema / INTRODUCE-TYPED-GLASS-SCHEMA-01 |
| CORE-04 | 設定永続化・スキーマ移行 | Proposed / scope要照合 | introduce-typed-glass-schema / INTRODUCE-TYPED-GLASS-SCHEMA-01 |
| CORE-05 | 共通操作API・Use Case | Proposed / scope要照合 | add-scoped-live-layout-actions / ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01 |
| CORE-06 | 権限・Capability管理 | Proposed / scope要照合 | evaluate-authenticated-local-ipc / EVALUATE-AUTHENTICATED-LOCAL-IPC-01 |
| CORE-07 | トランザクション・排他制御 | Proposed / scope要照合 | add-named-workspace-persistence / ADD-NAMED-WORKSPACE-PERSISTENCE-01 |
| CORE-08 | Undo / Redo管理 | Proposed / scope要照合 | add-magnetic-layout / ADD-MAGNETIC-LAYOUT-01 |
| CORE-09 | リソース・キャッシュ管理 | Proposed / scope要照合 | optimize-glass-resource-lifecycle / OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01 |
| CORE-10 | コンポーネント登録機構 | Proposed / scope要照合 | introduce-typed-glass-schema / INTRODUCE-TYPED-GLASS-SCHEMA-01 |
| CORE-11 | 障害復旧・バックアップ | Proposed / scope要照合 | establish-openspec-baseline / ESTABLISH-OPENSPEC-BASELINE-01 |
| CORE-12 | ローカル診断・性能計測 | Proposed / scope要照合 | optimize-glass-resource-lifecycle / OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01 |
| WIN-01 | 自由移動・リサイズ | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| WIN-02 | 位置・サイズ固定 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| WIN-03 | 画面端スナップ | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| WIN-04 | Glass同士の吸着 | Proposed / scope要照合 | add-magnetic-layout / ADD-MAGNETIC-LAYOUT-01 |
| WIN-05 | 自動グリッド配置 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| WIN-06 | 等間隔配置・整列 | Proposed / scope要照合 | add-magnetic-layout / ADD-MAGNETIC-LAYOUT-01 |
| WIN-07 | 最前面・デスクトップ層管理 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| WIN-08 | Spaces対応 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| WIN-09 | 複数ディスプレイ対応 | Proposed / scope要照合 | add-display-layout-recovery / ADD-DISPLAY-LAYOUT-RECOVERY-01 |
| WIN-10 | 切断・再接続時の復元 | Proposed / scope要照合 | add-display-layout-recovery / ADD-DISPLAY-LAYOUT-RECOVERY-01 |
| WIN-11 | 折りたたみ・展開 | Proposed / scope要照合 | add-glass-peek-and-collapse / ADD-GLASS-PEEK-AND-COLLAPSE-01 |
| WIN-12 | Peek | Proposed / scope要照合 | add-glass-peek-and-collapse / ADD-GLASS-PEEK-AND-COLLAPSE-01 |
| WIN-13 | マウスクリック透過 | Deferred | 後続change未作成 |
| WIN-14 | マウスホバー表示 | Deferred | 後続change未作成 |
| WIN-15 | 複数選択・一括操作 | Proposed / scope要照合 | add-magnetic-layout / ADD-MAGNETIC-LAYOUT-01 |
| WIN-16 | Glassグループ化 | Deferred | 後続change未作成 |
| WIN-17 | タブコンテナ | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| WIN-18 | 水平・垂直分割コンテナ | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| WIN-19 | 画面端Drawer | Deferred | 後続change未作成 |
| WIN-20 | 空き領域への自動配置 | Deferred | 後続change未作成 |
| AP-01 | すりガラスMaterial | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| AP-02 | 背景透明度 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| AP-03 | 背景色・グラデーション | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| AP-04 | 画像壁紙 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| AP-05 | 壁紙Fit / Fill | Proposed / scope要照合 | extend-appearance-controls / EXTEND-APPEARANCE-CONTROLS-01 |
| AP-06 | 壁紙ぼかし | Proposed / scope要照合 | extend-appearance-controls / EXTEND-APPEARANCE-CONTROLS-01 |
| AP-07 | 壁紙明るさ・彩度・コントラスト | Proposed / scope要照合 | extend-appearance-controls / EXTEND-APPEARANCE-CONTROLS-01 |
| AP-08 | 角丸 | Proposed / scope要照合 | extend-appearance-controls / EXTEND-APPEARANCE-CONTROLS-01 |
| AP-09 | 枠線・影 | Proposed / scope要照合 | extend-appearance-controls / EXTEND-APPEARANCE-CONTROLS-01 |
| AP-10 | アイコンサイズ | Deferred | 後続change未作成 |
| AP-11 | フォント・文字サイズ・色 | Deferred | 後続change未作成 |
| AP-12 | アイコン間隔・余白 | Deferred | 後続change未作成 |
| AP-13 | ヘッダーカスタマイズ | Deferred | 後続change未作成 |
| AP-14 | Light / Dark / System | Deferred | 後続change未作成 |
| AP-15 | リアルタイムプレビュー | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| AP-16 | 内蔵テーマ | Proposed / scope要照合 | extend-appearance-controls / EXTEND-APPEARANCE-CONTROLS-01 |
| AP-17 | カスタムテーマ | Deferred | 後続change未作成 |
| AP-18 | 全Glass一括適用 | Proposed / scope要照合 | extend-appearance-controls / EXTEND-APPEARANCE-CONTROLS-01 |
| AP-19 | Workspaceテーマ | Proposed / scope要照合 | add-named-workspace-persistence / ADD-NAMED-WORKSPACE-PERSISTENCE-01 |
| AP-20 | テーマ継承・個別上書き | Proposed / scope要照合 | extend-appearance-controls / EXTEND-APPEARANCE-CONTROLS-01 |
| AP-21 | テーマImport / Export | Deferred | 後続change未作成 |
| AP-22 | Liquid Glass | Deferred | 後続change未作成 |
| AP-23 | 動画・GIF壁紙 | Deferred | 後続change未作成 |
| AP-24 | アニメーション設定 | Deferred | 後続change未作成 |
| FILE-01 | 実フォルダ連動 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| FILE-02 | リアルタイム変更監視 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| FILE-03 | グリッド・リスト・詳細表示 | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| FILE-04 | サムネイル生成 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| FILE-05 | Quick Look | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| FILE-06 | ファイル名検索 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| FILE-07 | 全Glass横断検索 | Proposed / scope要照合 | add-cross-glass-search / ADD-CROSS-GLASS-SEARCH-01 |
| FILE-08 | 名前・種類・更新日・容量ソート | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| FILE-09 | ファイル形式フィルタ | Proposed / scope要照合 | add-smart-glass / ADD-SMART-GLASS-01 |
| FILE-10 | 隠しファイル表示切替 | Deferred | 後続change未作成 |
| FILE-11 | フォルダ階層移動 | Deferred | 後続change未作成 |
| FILE-12 | 戻る・進む・親フォルダ | Deferred | 後続change未作成 |
| FILE-13 | パンくずリスト | Deferred | 後続change未作成 |
| FILE-14 | 複数ファイル選択 | Deferred | 後続change未作成 |
| FILE-15 | キーボード選択操作 | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| FILE-16 | Drag & Drop | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| FILE-17 | 安全なファイルコピー | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| FILE-18 | Finder表示 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| FILE-19 | ファイルパスコピー | Deferred | 後続change未作成 |
| FILE-20 | アプリ指定で開く | Deferred | 後続change未作成 |
| FILE-21 | 詳細・メタデータ | Deferred | 後続change未作成 |
| FILE-22 | Finderタグフィルタ | Deferred | 後続change未作成 |
| FILE-23 | 仮想ファイルグループ | Deferred | 後続change未作成 |
| FILE-24 | 手動アイコン並べ替え | Deferred | 後続change未作成 |
| FILE-25 | お気に入り・ピン留め | Proposed / scope要照合 | add-session-shelf-glass / ADD-SESSION-SHELF-GLASS-01 |
| FILE-26 | 最近使用したファイル | Deferred | 後続change未作成 |
| FILE-27 | Spotlight連携 | Deferred | 後続change未作成 |
| GLASS-01 | Folder | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| GLASS-02 | Smart | Proposed / scope要照合 | add-smart-glass / ADD-SMART-GLASS-01 |
| GLASS-03 | Collection | Deferred | 後続change未作成 |
| GLASS-04 | Shelf | Proposed / scope要照合 | add-session-shelf-glass / ADD-SESSION-SHELF-GLASS-01 |
| GLASS-05 | Note | Proposed / scope要照合 | add-note-glass / ADD-NOTE-GLASS-01 |
| GLASS-06 | Launcher | Proposed / scope要照合 | add-launcher-glass / ADD-LAUNCHER-GLASS-01 |
| GLASS-07 | Developer | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| GLASS-08 | Image | Deferred | 後続change未作成 |
| GLASS-09 | Task | Proposed / scope要照合 | add-spec-and-prompt-workflow / ADD-SPEC-AND-PROMPT-WORKFLOW-01 |
| GLASS-10 | Clipboard | Deferred | 後続change未作成 |
| GLASS-11 | Timer | Deferred | 後続change未作成 |
| GLASS-12 | Calendar | Deferred | 後続change未作成 |
| GLASS-13 | Web | Deferred | 後続change未作成 |
| GLASS-14 | Monitor | Deferred | 後続change未作成 |
| GLASS-15 | Terminal | Deferred | 後続change未作成 |
| GLASS-16 | Document | Deferred | 後続change未作成 |
| GLASS-17 | Feed | Deferred | 後続change未作成 |
| GLASS-18 | Media | Deferred | 後続change未作成 |
| GLASS-19 | Weather | Deferred | 後続change未作成 |
| GLASS-20 | Composite | Deferred | 後続change未作成 |
| WS-01 | 名前付きWorkspace | Proposed / scope要照合 | add-named-workspace-persistence / ADD-NAMED-WORKSPACE-PERSISTENCE-01 |
| WS-02 | 新規作成・複製 | Proposed / scope要照合 | add-named-workspace-persistence / ADD-NAMED-WORKSPACE-PERSISTENCE-01 |
| WS-03 | Glass所属管理 | Proposed / scope要照合 | add-named-workspace-persistence / ADD-NAMED-WORKSPACE-PERSISTENCE-01 |
| WS-04 | 表示・非表示状態保存 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| WS-05 | 位置・サイズ保存 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| WS-06 | ディスプレイ別配置保存 | Proposed / scope要照合 | add-named-workspace-persistence / ADD-NAMED-WORKSPACE-PERSISTENCE-01 |
| WS-07 | タブ・分割状態保存 | Deferred | 後続change未作成 |
| WS-08 | 外観・テーマ保存 | Proposed / scope要照合 | add-named-workspace-persistence / ADD-NAMED-WORKSPACE-PERSISTENCE-01 |
| WS-09 | 一括切替 | Proposed / scope要照合 | add-named-workspace-persistence / ADD-NAMED-WORKSPACE-PERSISTENCE-01 |
| WS-10 | 切替ショートカット | Deferred | 後続change未作成 |
| WS-11 | 内蔵テンプレート | Deferred | 後続change未作成 |
| WS-12 | Workspace履歴 | Deferred | 後続change未作成 |
| WS-13 | 復元・Undo | Proposed / scope要照合 | add-named-workspace-persistence / ADD-NAMED-WORKSPACE-PERSISTENCE-01 |
| WS-14 | 時間・Focus自動切替 | Deferred | 後続change未作成 |
| WS-15 | テンプレートImport / Export | Deferred | 後続change未作成 |
| WS-16 | AIによるWorkspace生成 | Deferred | 後続change未作成 |
| RULE-01 | ファイル名条件 | Proposed / scope要照合 | add-smart-glass / ADD-SMART-GLASS-01 |
| RULE-02 | 拡張子・種類条件 | Proposed / scope要照合 | add-smart-glass / ADD-SMART-GLASS-01 |
| RULE-03 | 作成日時・更新日時条件 | Proposed / scope要照合 | add-smart-glass / ADD-SMART-GLASS-01 |
| RULE-04 | 容量条件 | Proposed / scope要照合 | add-smart-glass / ADD-SMART-GLASS-01 |
| RULE-05 | Finderタグ条件 | Deferred | 後続change未作成 |
| RULE-06 | AND / OR / NOT | Proposed / scope要照合 | add-smart-glass / ADD-SMART-GLASS-01 |
| RULE-07 | 条件グループ化 | Proposed / scope要照合 | add-smart-glass / ADD-SMART-GLASS-01 |
| RULE-08 | 条件プレビュー | Proposed / scope要照合 | add-smart-glass / ADD-SMART-GLASS-01 |
| RULE-09 | 仮想分類 | Proposed / scope要照合 | add-smart-glass / ADD-SMART-GLASS-01 |
| RULE-10 | ファイル変更で自動更新 | Proposed / scope要照合 | add-smart-glass / ADD-SMART-GLASS-01 |
| RULE-11 | 自動表示・非表示 | Deferred | 後続change未作成 |
| RULE-12 | 自動配置 | Deferred | 後続change未作成 |
| RULE-13 | 自動テーマ切替 | Deferred | 後続change未作成 |
| RULE-14 | ルール実行履歴 | Deferred | 後続change未作成 |
| RULE-15 | ルールImport / Export | Deferred | 後続change未作成 |
| RULE-16 | AI条件生成 | Deferred | 後続change未作成 |
| AI-01 | CLI操作 | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| AI-02 | オフラインMCP | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| AI-03 | 認証付きローカルIPC | Proposed / scope要照合 | evaluate-authenticated-local-ipc / EVALUATE-AUTHENTICATED-LOCAL-IPC-01 |
| AI-04 | Live MCP Server | Proposed / scope要照合 | add-scoped-live-layout-actions / ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01 |
| AI-05 | 共通Action Catalog | Proposed / scope要照合 | add-scoped-live-layout-actions / ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01 |
| AI-06 | Glass一覧・状態 | Proposed / scope要照合 | add-scoped-live-layout-actions / ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01 |
| AI-07 | ディスプレイ情報 | Proposed / scope要照合 | add-scoped-live-layout-actions / ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01 |
| AI-08 | 配置計画・プレビュー | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| AI-09 | 移動・サイズ変更 | Proposed / scope要照合 | add-scoped-live-layout-actions / ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01 |
| AI-10 | 表示・非表示操作 | Deferred | 後続change未作成 |
| AI-11 | 外観・テーマ変更 | Deferred | 後続change未作成 |
| AI-12 | Glass作成要求 | Deferred | 後続change未作成 |
| AI-13 | Workspace切替 | Deferred | 後続change未作成 |
| AI-14 | Workspace一括生成 | Deferred | 後続change未作成 |
| AI-15 | 許可済みファイル検索 | Deferred | 後続change未作成 |
| AI-16 | Note・Task編集 | Deferred | 後続change未作成 |
| AI-17 | クライアント別権限 | Proposed / scope要照合 | evaluate-authenticated-local-ipc / EVALUATE-AUTHENTICATED-LOCAL-IPC-01 |
| AI-18 | 操作承認・Dry Run | Proposed / scope要照合 | add-scoped-live-layout-actions / ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01 |
| AI-19 | Read-back | Proposed / scope要照合 | add-scoped-live-layout-actions / ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01 |
| AI-20 | AI操作Undo | Proposed / scope要照合 | add-scoped-live-layout-actions / ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01 |
| AI-21 | App Intents・Shortcuts | Deferred | 後続change未作成 |
| AI-22 | Raycast連携 | Deferred | 後続change未作成 |
| DEV-01 | プロジェクト種類識別 | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| DEV-02 | Gitブランチ | Proposed / scope要照合 | add-git-status-observation / ADD-GIT-STATUS-OBSERVATION-01 |
| DEV-03 | Git変更状態 | Proposed / scope要照合 | add-git-status-observation / ADD-GIT-STATUS-OBSERVATION-01 |
| DEV-04 | Git Worktree一覧 | Proposed / scope要照合 | add-worktree-observation / ADD-WORKTREE-OBSERVATION-01 |
| DEV-05 | VS Code・Cursor等で開く | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| DEV-06 | 外部Terminal | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| DEV-07 | プロジェクト別Workspace | Proposed / scope要照合 | add-named-workspace-persistence / ADD-NAMED-WORKSPACE-PERSISTENCE-01 |
| DEV-08 | READMEプレビュー | Proposed / scope要照合 | add-spec-and-prompt-workflow / ADD-SPEC-AND-PROMPT-WORKFLOW-01 |
| DEV-09 | Open PR・Issue一覧 | Proposed / scope要照合 | add-readonly-scm-observation / ADD-READONLY-SCM-OBSERVATION-01 |
| DEV-10 | GitHub Actions状態 | Proposed / scope要照合 | add-readonly-scm-observation / ADD-READONLY-SCM-OBSERVATION-01 |
| DEV-11 | ローカルサービス状態 | Deferred | 後続change未作成 |
| DEV-12 | 開発サーバーリンク | Deferred | 後続change未作成 |
| DEV-13 | AIセッション状態 | Proposed / scope要照合 | add-agent-session-observation / ADD-AGENT-SESSION-OBSERVATION-01 |
| DEV-14 | 埋め込みTerminal | Deferred | 後続change未作成 |
| UX-01 | 統合Glass管理画面 | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| UX-02 | メニューバー | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| UX-03 | グローバルショートカット | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| UX-04 | コンテキストメニュー | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| UX-05 | Command Palette | Deferred | 後続change未作成 |
| UX-06 | 初回起動ガイド | Deferred | 後続change未作成 |
| UX-07 | Glass追加ウィザード | Deferred | 後続change未作成 |
| UX-08 | 一括設定エディタ | Proposed / scope要照合 | extend-appearance-controls / EXTEND-APPEARANCE-CONTROLS-01 |
| UX-09 | 検索可能設定 | Deferred | 後続change未作成 |
| UX-10 | Drag & DropでGlass作成 | Deferred | 後続change未作成 |
| UX-11 | Finder連携・共有メニュー | Deferred | 後続change未作成 |
| UX-12 | VoiceOver | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| UX-13 | Reduce Motion | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| UX-14 | Reduce Transparency | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| UX-15 | 多言語対応 | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| UX-16 | プライバシーモード | Proposed / scope要照合 | add-privacy-mode / ADD-PRIVACY-MODE-01 |
| UX-17 | 操作履歴・通知センター | Deferred | 後続change未作成 |
| UX-18 | 復旧ガイド | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| SEC-01 | App Sandbox | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| SEC-02 | Security-scoped Bookmark | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| SEC-03 | ファイルIdentity検証 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| SEC-04 | 原本非破壊 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| SEC-05 | 上書き防止 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| SEC-06 | コピー中断・crash復旧 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| SEC-07 | 設定backup・復元 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| SEC-08 | 不正設定・入力検証 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| SEC-09 | 権限取消 | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| SEC-10 | AIクライアント認証 | Proposed / scope要照合 | evaluate-authenticated-local-ipc / EVALUATE-AUTHENTICATED-LOCAL-IPC-01 |
| SEC-11 | リプレイ防止 | Proposed / scope要照合 | evaluate-authenticated-local-ipc / EVALUATE-AUTHENTICATED-LOCAL-IPC-01 |
| SEC-12 | レート制限 | Proposed / scope要照合 | add-scoped-live-layout-actions / ADD-SCOPED-LIVE-LAYOUT-ACTIONS-01 |
| SEC-13 | 個人情報ログ防止 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| SEC-14 | Keychain | Proposed / scope要照合 | add-readonly-scm-observation / ADD-READONLY-SCM-OBSERVATION-01 |
| SEC-15 | テンプレート・外部設定検証 | Deferred | 後続change未作成 |
| SEC-16 | ネットワーク通信制御 | Proposed / scope要照合 | add-readonly-scm-observation / ADD-READONLY-SCM-OBSERVATION-01 |
| PERF-01 | 監視イベント集約 | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| PERF-02 | 同一フォルダWatcher共有 | Proposed / scope要照合 | optimize-glass-resource-lifecycle / OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01 |
| PERF-03 | 差分レンダリング | Proposed / scope要照合 | optimize-glass-resource-lifecycle / OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01 |
| PERF-04 | 非表示描画休止 | Proposed / scope要照合 | optimize-glass-resource-lifecycle / OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01 |
| PERF-05 | Lazy Loading | Proposed / scope要照合 | optimize-glass-resource-lifecycle / OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01 |
| PERF-06 | サムネイルcache | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| PERF-07 | 壁紙cache・重複排除 | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| PERF-08 | 画像Downsampling | Baseline documented / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| PERF-09 | バックプレッシャー | Proposed / scope要照合 | optimize-glass-resource-lifecycle / OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01 |
| PERF-10 | コンポーネント別上限 | Proposed / scope要照合 | optimize-glass-resource-lifecycle / OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01 |
| PERF-11 | 省電力モード | Deferred | 後続change未作成 |
| PERF-12 | Memory Pressure | Proposed / scope要照合 | optimize-glass-resource-lifecycle / OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01 |
| PERF-13 | 起動最適化 | Proposed / scope要照合 | optimize-glass-resource-lifecycle / OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01 |
| PERF-14 | メモリリーク検査 | Proposed / scope要照合 | optimize-glass-resource-lifecycle / OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01 |
| PERF-15 | 長時間稼働 | Proposed / scope要照合 | optimize-glass-resource-lifecycle / OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01 |
| PERF-16 | CPU・RAM・FD診断 | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| PERF-17 | 性能回帰 | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| PERF-18 | スリープ・復帰 | Proposed / scope要照合 | optimize-glass-resource-lifecycle / OPTIMIZE-GLASS-RESOURCE-LIFECYCLE-01 |
| EXT-01 | 宣言型Glass定義 | Deferred | 後続change未作成 |
| EXT-02 | Glass SDK | Deferred | 後続change未作成 |
| EXT-03 | カスタムGlassエディタ | Deferred | 後続change未作成 |
| EXT-04 | テーマカタログ | Deferred | 後続change未作成 |
| EXT-05 | Workspaceテンプレートカタログ | Deferred | 後続change未作成 |
| EXT-06 | 外部データソース | Deferred | 後続change未作成 |
| EXT-07 | ローカルAPI拡張 | Deferred | 後続change未作成 |
| EXT-08 | plugin Capability | Deferred | 後続change未作成 |
| GIT-01 | Gitリポジトリ自動識別 | Partial / 要再照合 | 基準README/旧PR、個別実装証跡は要確認 |
| GIT-02 | 複数repo登録・管理 | Proposed / scope要照合 | add-git-status-observation / ADD-GIT-STATUS-OBSERVATION-01 |
| GIT-03 | 現在branch | Proposed / scope要照合 | add-git-status-observation / ADD-GIT-STATUS-OBSERVATION-01 |
| GIT-04 | HEAD・commit SHA | Proposed / scope要照合 | add-git-status-observation / ADD-GIT-STATUS-OBSERVATION-01 |
| GIT-05 | Remote・Upstream | Deferred | 後続change未作成 |
| GIT-06 | Ahead / Behind | Deferred | 後続change未作成 |
| GIT-07 | 未commit変更 | Proposed / scope要照合 | add-git-status-observation / ADD-GIT-STATUS-OBSERVATION-01 |
| GIT-08 | Staged / Unstaged / Untracked | Proposed / scope要照合 | add-git-status-observation / ADD-GIT-STATUS-OBSERVATION-01 |
| GIT-09 | Merge Conflict | Proposed / scope要照合 | add-git-status-observation / ADD-GIT-STATUS-OBSERVATION-01 |
| GIT-10 | Submodule識別 | Proposed / scope要照合 | add-worktree-observation / ADD-WORKTREE-OBSERVATION-01 |
| GIT-11 | repoお気に入り | Deferred | 後続change未作成 |
| GIT-12 | repoグループ | Deferred | 後続change未作成 |
| GIT-13 | 最近使用repo | Deferred | 後続change未作成 |
| GIT-14 | commit履歴 | Deferred | 後続change未作成 |
| GIT-15 | ファイルdiff | Deferred | 後続change未作成 |
| GF-01 | ファイルGit状態badge | Proposed / scope要照合 | add-git-status-observation / ADD-GIT-STATUS-OBSERVATION-01 |
| GF-02 | フォルダ変更件数 | Proposed / scope要照合 | add-git-status-observation / ADD-GIT-STATUS-OBSERVATION-01 |
| GF-03 | 変更ファイルのみ表示 | Proposed / scope要照合 | add-git-status-observation / ADD-GIT-STATUS-OBSERVATION-01 |
| GF-04 | gitignore考慮 | Deferred | 後続change未作成 |
| GF-05 | Git管理対象のみ表示 | Deferred | 後続change未作成 |
| GF-06 | 変更状態ソート | Deferred | 後続change未作成 |
| GF-07 | Diff表示 | Deferred | 後続change未作成 |
| GF-08 | ファイルcommit履歴 | Deferred | 後続change未作成 |
| GF-09 | branch変更時更新 | Proposed / scope要照合 | add-git-status-observation / ADD-GIT-STATUS-OBSERVATION-01 |
| GF-10 | 非Gitフォルダ通常表示 | Proposed / scope要照合 | add-git-status-observation / ADD-GIT-STATUS-OBSERVATION-01 |
| WT-01 | Worktree一覧 | Proposed / scope要照合 | add-worktree-observation / ADD-WORKTREE-OBSERVATION-01 |
| WT-02 | Main Worktree識別 | Proposed / scope要照合 | add-worktree-observation / ADD-WORKTREE-OBSERVATION-01 |
| WT-03 | Worktree branch | Proposed / scope要照合 | add-worktree-observation / ADD-WORKTREE-OBSERVATION-01 |
| WT-04 | Worktree変更状態 | Proposed / scope要照合 | add-worktree-observation / ADD-WORKTREE-OBSERVATION-01 |
| WT-05 | WorktreeとGlass関連付け | Proposed / scope要照合 | add-worktree-observation / ADD-WORKTREE-OBSERVATION-01 |
| WT-06 | 切替によるWorkspace復元 | Deferred | 後続change未作成 |
| WT-07 | Locked・Prunable | Proposed / scope要照合 | add-worktree-observation / ADD-WORKTREE-OBSERVATION-01 |
| WT-08 | 欠損・切断検出 | Proposed / scope要照合 | add-worktree-observation / ADD-WORKTREE-OBSERVATION-01 |
| WT-09 | IDE・Terminalで開く | Proposed / scope要照合 | add-worktree-observation / ADD-WORKTREE-OBSERVATION-01 |
| WT-10 | 作成の外部連携 | Deferred | 後続change未作成 |
| WT-11 | AIによる選択 | Deferred | 後続change未作成 |
| WT-12 | Lane metadata | Deferred | 後続change未作成 |
| WT-13 | 変更ファイル重複 | Deferred | 後続change未作成 |
| WT-14 | マージ前状態確認 | Deferred | 後続change未作成 |
| WT-15 | 完了Worktree整理候補 | Deferred | 後続change未作成 |
| SCM-01 | Remoteからprovider識別 | Proposed / scope要照合 | add-readonly-scm-observation / ADD-READONLY-SCM-OBSERVATION-01 |
| SCM-02 | GitHub repoリンク | Proposed / scope要照合 | add-readonly-scm-observation / ADD-READONLY-SCM-OBSERVATION-01 |
| SCM-03 | Open PR一覧 | Proposed / scope要照合 | add-readonly-scm-observation / ADD-READONLY-SCM-OBSERVATION-01 |
| SCM-04 | branchとPR関連付け | Proposed / scope要照合 | add-readonly-scm-observation / ADD-READONLY-SCM-OBSERVATION-01 |
| SCM-05 | CI状態 | Proposed / scope要照合 | add-readonly-scm-observation / ADD-READONLY-SCM-OBSERVATION-01 |
| SCM-06 | Review状態 | Proposed / scope要照合 | add-readonly-scm-observation / ADD-READONLY-SCM-OBSERVATION-01 |
| SCM-07 | Draft PR | Proposed / scope要照合 | add-readonly-scm-observation / ADD-READONLY-SCM-OBSERVATION-01 |
| SCM-08 | Mergeability | Proposed / scope要照合 | add-readonly-scm-observation / ADD-READONLY-SCM-OBSERVATION-01 |
| SCM-09 | Issue一覧 | Deferred | 後続change未作成 |
| SCM-10 | Release・Tag | Deferred | 後続change未作成 |
| SCM-11 | CI失敗通知 | Deferred | 後続change未作成 |
| SCM-12 | 横断PR | Deferred | 後続change未作成 |
| SCM-13 | GitHub Enterprise | Deferred | 後続change未作成 |
| SCM-14 | GitLab | Deferred | 後続change未作成 |
| SCM-15 | Rate Limit・cache | Proposed / scope要照合 | add-readonly-scm-observation / ADD-READONLY-SCM-OBSERVATION-01 |
| SCM-16 | アカウント・認証情報 | Proposed / scope要照合 | add-readonly-scm-observation / ADD-READONLY-SCM-OBSERVATION-01 |
| AG-01 | 接続済みsession一覧 | Proposed / scope要照合 | add-agent-session-observation / ADD-AGENT-SESSION-OBSERVATION-01 |
| AG-02 | プロジェクト別管理 | Proposed / scope要照合 | add-agent-session-observation / ADD-AGENT-SESSION-OBSERVATION-01 |
| AG-03 | Worktree・branch関連付け | Proposed / scope要照合 | add-worktree-observation / ADD-WORKTREE-OBSERVATION-01 |
| AG-04 | リアルタイム稼働状態 | Proposed / scope要照合 | add-agent-session-observation / ADD-AGENT-SESSION-OBSERVATION-01 |
| AG-05 | 最終活動時刻 | Proposed / scope要照合 | add-agent-session-observation / ADD-AGENT-SESSION-OBSERVATION-01 |
| AG-06 | model・Effort | Proposed / scope要照合 | add-agent-context-and-usage / ADD-AGENT-CONTEXT-AND-USAGE-01 |
| AG-07 | session名・色 | Deferred | 後続change未作成 |
| AG-08 | お気に入り | Deferred | 後続change未作成 |
| AG-09 | Terminal・IDEへの移動 | Proposed / scope要照合 | add-agent-attention-inbox / ADD-AGENT-ATTENTION-INBOX-01 |
| AG-10 | session履歴 | Deferred | 後続change未作成 |
| AG-11 | 中断session再開支援 | Deferred | 後続change未作成 |
| AG-12 | session検索 | Deferred | 後続change未作成 |
| AG-13 | session別Note | Deferred | 後続change未作成 |
| AG-14 | remote session | Deferred | 後続change未作成 |
| AG-15 | sessionグループ | Deferred | 後続change未作成 |
| AT-01 | 権限確認待ち | Proposed / scope要照合 | add-agent-attention-inbox / ADD-AGENT-ATTENTION-INBOX-01 |
| AT-02 | ユーザー入力待ち | Proposed / scope要照合 | add-agent-attention-inbox / ADD-AGENT-ATTENTION-INBOX-01 |
| AT-03 | ターン終了 | Proposed / scope要照合 | add-agent-session-observation / ADD-AGENT-SESSION-OBSERVATION-01 |
| AT-04 | エラー | Proposed / scope要照合 | add-agent-attention-inbox / ADD-AGENT-ATTENTION-INBOX-01 |
| AT-05 | 利用上限到達 | Proposed / scope要照合 | add-agent-context-and-usage / ADD-AGENT-CONTEXT-AND-USAGE-01 |
| AT-06 | 通知優先順位 | Deferred | 後続change未作成 |
| AT-07 | 重複排除 | Proposed / scope要照合 | add-agent-attention-inbox / ADD-AGENT-ATTENTION-INBOX-01 |
| AT-08 | 長時間待機 | Proposed / scope要照合 | add-agent-attention-inbox / ADD-AGENT-ATTENTION-INBOX-01 |
| AT-09 | 対象Terminalフォーカス | Proposed / scope要照合 | add-agent-attention-inbox / ADD-AGENT-ATTENTION-INBOX-01 |
| AT-10 | 通知一時停止 | Deferred | 後続change未作成 |
| AT-11 | 通知履歴 | Deferred | 後続change未作成 |
| AT-12 | macOS通知 | Proposed / scope要照合 | add-agent-attention-inbox / ADD-AGENT-ATTENTION-INBOX-01 |
| CTX-01 | Context使用率 | Proposed / scope要照合 | add-agent-context-and-usage / ADD-AGENT-CONTEXT-AND-USAGE-01 |
| CTX-02 | 入出力tokens | Proposed / scope要照合 | add-agent-context-and-usage / ADD-AGENT-CONTEXT-AND-USAGE-01 |
| CTX-03 | Context残量警告 | Proposed / scope要照合 | add-agent-context-and-usage / ADD-AGENT-CONTEXT-AND-USAGE-01 |
| CTX-04 | Compact検出 | Proposed / scope要照合 | add-agent-context-and-usage / ADD-AGENT-CONTEXT-AND-USAGE-01 |
| CTX-05 | Compact履歴 | Proposed / scope要照合 | add-agent-context-and-usage / ADD-AGENT-CONTEXT-AND-USAGE-01 |
| CTX-06 | Prompt Cache統計 | Proposed / scope要照合 | add-agent-context-and-usage / ADD-AGENT-CONTEXT-AND-USAGE-01 |
| CTX-07 | 長時間session警告 | Deferred | 後続change未作成 |
| CTX-08 | Context消費推移 | Deferred | 後続change未作成 |
| CTX-09 | 引き継ぎメモ支援 | Proposed / scope要照合 | add-spec-and-prompt-workflow / ADD-SPEC-AND-PROMPT-WORKFLOW-01 |
| CTX-10 | 新session移行支援 | Deferred | 後続change未作成 |
| USG-01 | 5時間・週間利用枠 | Proposed / scope要照合 | add-agent-context-and-usage / ADD-AGENT-CONTEXT-AND-USAGE-01 |
| USG-02 | reset時刻 | Proposed / scope要照合 | add-agent-context-and-usage / ADD-AGENT-CONTEXT-AND-USAGE-01 |
| USG-03 | 日次・月次tokens | Deferred | 後続change未作成 |
| USG-04 | model別利用量 | Deferred | 後続change未作成 |
| USG-05 | project別利用量 | Deferred | 後続change未作成 |
| USG-06 | API推定cost | Proposed / scope要照合 | add-agent-context-and-usage / ADD-AGENT-CONTEXT-AND-USAGE-01 |
| USG-07 | Prompt Cache使用量 | Proposed / scope要照合 | add-agent-context-and-usage / ADD-AGENT-CONTEXT-AND-USAGE-01 |
| USG-08 | 予算超過警告 | Deferred | 後続change未作成 |
| USG-09 | 複数provider統合 | Deferred | 後続change未作成 |
| USG-10 | Router集計 | Deferred | 後続change未作成 |
| USG-11 | Rate Limit履歴 | Deferred | 後続change未作成 |
| USG-12 | 利用可能model状態 | Deferred | 後続change未作成 |
| TEAM-01 | Team Lead | Deferred | 後続change未作成 |
| TEAM-02 | Teammate一覧 | Deferred | 後続change未作成 |
| TEAM-03 | Subagent階層 | Deferred | 後続change未作成 |
| TEAM-04 | 担当task | Deferred | 後続change未作成 |
| TEAM-05 | task進捗 | Deferred | 後続change未作成 |
| TEAM-06 | task依存 | Deferred | 後続change未作成 |
| TEAM-07 | Idle・Blocked | Deferred | 後続change未作成 |
| TEAM-08 | 変更ファイル重複 | Deferred | 後続change未作成 |
| TEAM-09 | agent別tokens | Deferred | 後続change未作成 |
| TEAM-10 | agent終了状態 | Deferred | 後続change未作成 |
| CFG-01 | CLAUDE.md | Deferred | 後続change未作成 |
| CFG-02 | AGENTS.md | Deferred | 後続change未作成 |
| CFG-03 | Skills一覧 | Deferred | 後続change未作成 |
| CFG-04 | Subagent定義 | Deferred | 後続change未作成 |
| CFG-05 | MCP Server一覧 | Deferred | 後続change未作成 |
| CFG-06 | MCP接続状態 | Deferred | 後続change未作成 |
| CFG-07 | Plugin一覧 | Deferred | 後続change未作成 |
| CFG-08 | Hooks設定 | Deferred | 後続change未作成 |
| CFG-09 | 設定scope | Deferred | 後続change未作成 |
| CFG-10 | project間設定差分 | Deferred | 後続change未作成 |
| CFG-11 | 設定不整合 | Deferred | 後続change未作成 |
| CFG-12 | OpenSpec検出 | Deferred | 後続change未作成 |
| CFG-13 | 設定template | Deferred | 後続change未作成 |
| CFG-14 | 開発ruleアクセス | Deferred | 後続change未作成 |
| WF-01 | prompt template保存 | Proposed / scope要照合 | add-spec-and-prompt-workflow / ADD-SPEC-AND-PROMPT-WORKFLOW-01 |
| WF-02 | project別prompt | Proposed / scope要照合 | add-spec-and-prompt-workflow / ADD-SPEC-AND-PROMPT-WORKFLOW-01 |
| WF-03 | 変数埋め込み | Proposed / scope要照合 | add-spec-and-prompt-workflow / ADD-SPEC-AND-PROMPT-WORKFLOW-01 |
| WF-04 | 選択fileからcontext作成 | Proposed / scope要照合 | add-spec-and-prompt-workflow / ADD-SPEC-AND-PROMPT-WORKFLOW-01 |
| WF-05 | file参照Clipboard | Proposed / scope要照合 | add-spec-and-prompt-workflow / ADD-SPEC-AND-PROMPT-WORKFLOW-01 |
| WF-06 | PRレビューtemplate | Proposed / scope要照合 | add-spec-and-prompt-workflow / ADD-SPEC-AND-PROMPT-WORKFLOW-01 |
| WF-07 | bug修正template | Proposed / scope要照合 | add-spec-and-prompt-workflow / ADD-SPEC-AND-PROMPT-WORKFLOW-01 |
| WF-08 | OpenSpec template | Proposed / scope要照合 | add-spec-and-prompt-workflow / ADD-SPEC-AND-PROMPT-WORKFLOW-01 |
| WF-09 | 引継ぎtemplate | Proposed / scope要照合 | add-spec-and-prompt-workflow / ADD-SPEC-AND-PROMPT-WORKFLOW-01 |
| WF-10 | 開発checklist | Proposed / scope要照合 | add-spec-and-prompt-workflow / ADD-SPEC-AND-PROMPT-WORKFLOW-01 |
| WF-11 | 受入条件表示 | Proposed / scope要照合 | add-spec-and-prompt-workflow / ADD-SPEC-AND-PROMPT-WORKFLOW-01 |
| WF-12 | CI失敗context化 | Deferred | 後続change未作成 |
| WF-13 | agent別指示分割 | Deferred | 後続change未作成 |
| WF-14 | Lane関連付け | Deferred | 後続change未作成 |
| RES-01 | session別CPU | Deferred | 後続change未作成 |
| RES-02 | session別メモリ | Deferred | 後続change未作成 |
| RES-03 | 子process関連付け | Deferred | 後続change未作成 |
| RES-04 | 高負荷警告 | Deferred | 後続change未作成 |
| RES-05 | 長時間process | Deferred | 後続change未作成 |
| RES-06 | Worktree別disk | Deferred | 後続change未作成 |
| RES-07 | build cache容量 | Deferred | 後続change未作成 |
| RES-08 | 開発server・Port | Deferred | 後続change未作成 |
| RES-09 | Port競合 | Deferred | 後続change未作成 |
| RES-10 | process終了候補 | Deferred | 後続change未作成 |
