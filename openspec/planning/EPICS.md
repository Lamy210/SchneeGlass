# 上位構想（非実行）
旧6変更の全文は PR #692 初回HEAD 053653e48b529b1114fa8eda3da114755bde08f9 の openspec/changes に保存されている。Git履歴を参照し、旧変更をactive/archivesへ重複登録しない。
| 旧構想 | 実装変更 |
| --- | --- |
| extend-desktop-glass-core | add-glass-peek-and-collapse, add-magnetic-layout, add-display-layout-recovery, extend-appearance-controls, add-cross-glass-search, add-privacy-mode, optimize-glass-resource-lifecycle |
| add-typed-developer-workspace | introduce-typed-glass-schema, add-named-workspace-persistence, add-note-glass, add-session-shelf-glass, add-smart-glass, add-launcher-glass |
| add-readonly-git-observation | evaluate-git-readonly-adapter, add-git-status-observation, add-worktree-observation |
| add-agent-observation-hud | evaluate-agent-event-ingress, add-agent-session-observation, add-agent-attention-inbox, add-agent-context-and-usage |
| add-developer-workflow-views | add-spec-and-prompt-workflow, add-readonly-scm-observation |
| add-scoped-live-glass-actions | evaluate-authenticated-local-ipc, add-scoped-live-layout-actions |

主目的は外部AIがSchneeGlass自身を安全に操作できるデスクトップ。任意のAgent HUDは観測専用。永続Collection・汎用複合タブ/split・テーマ共有・動画/動的壁紙・Web/Monitor/Calendar/Clipboard/Media/Weather/Feed/Document/Timer・任意plugin・recursive index・外部provider/remote agent・process/port監視・advanced Git diff/history・GitLab/Enterprise・Team/Config・自動action・appearance/Workspace live actionは後続。階層Navigationはroot/identity/copy先ADRが必要な後続。埋め込みTerminalは現在raw-mode EPERM NO-GO、外部handoffを維持。原本破壊、任意shell、自動承認、Full Disk Access、Accessibility、private APIは禁止。元の構想から延期した項目は台帳で追跡する。

## Schnee Radial Launcher（追加構想）
- add-radial-launcher-core: 円形ランチャーの基本操作
- add-radial-launcher-customization: スロット・階層・複数Ring設定
- add-radial-launcher-gestures: 方向選択・階層ジェスチャー
- add-context-aware-radial-launcher: Context Ring・Smart Ring・検索
- add-developer-radial-actions: Developer Ring
- add-agent-radial-integration: Agent Ring
- add-radial-appearance-studio: Radial外観Studio
- evaluate-radial-plugin-sdk: 拡張SDKの隔離評価
既存Launcher Glassのhandoffを唯一の外部起動境界にする。単体製品化は将来の選択肢のみ。
