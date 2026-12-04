# SchneeGlass — Desktop Workspace 拡張提案

- Status: Proposed（実装済み・採用済みADR・公開承認を意味しない）
- Baseline: 2026-12-04 JST / main fddc070dce34ca45adf6a7b9bd54f5351ca6f741
- Related: [v1.0 roadmap](V1.0_RELEASE_ROADMAP.md), [AGENTS](../AGENTS.md), [Architecture](../ARCHITECTURE.md), [Security](../SECURITY.md), [Dependencies](../DEPENDENCIES.md), [ADR-0002](adr/0002-copy-only-v0.1.md), [ADR-0005](adr/0005-configuration-persistence-and-recovery.md), [ADR-0007](adr/0007-physical-owned-state-topology.md), [ADR-0009](adr/0009-optimistic-configuration-concurrency.md), [ADR-0011](adr/0011-adhoc-distribution-without-developer-id.md).
- 本文は既存ロードマップへの拡張候補。既存のR/U/F/S項目、公開条件、ADRは上書きしない。採用・実装時は変更単位でADR、受入条件、追跡Issueを確定する。

## 1. Product goal and scope

Finderを置き換えるのではなく、macOSデスクトップ上で必要なフォルダ・資料・開発ツールを安全かつ軽量に組み合わせる personal desktop workspace を目指す。優先価値は (1) 外観の自由度 (2) ファイルを探す/渡す操作の短縮 (3) 開発作業への導線 (4) 常駐時の信頼性。macOS 15+、SwiftUI/AppKit、オフライン、現行Sandbox、非破壊契約を維持する。クラウド、外部プラグイン、私的API、画面収録、Full Disk Access、Accessibility権限、Developer ID/notarizationの再導入は対象外。任意コマンド実行・ネットワーク・ユーザーファイルmutationの拡張は独立した承認が必要。

## 2. Baseline / gaps

- GlassModels.swift: GlassConfigurationはFolderSource必須。GlassID・bookmark・persistent identity・placementが既存の復元契約を担う。
- GlassRuntimeSessionFactory: snapshot/event/access/drop/copyを前提とする。Terminal/Noteにこのsessionを強制しない。
- DesktopGlassWindowPreferences: opacity/position lock/keep-on-top/compact/sort/folders-first/listはUserDefaults、フォルダ構成はJSON。これらを混同せず移行を設計する。
- DesktopGlassPanelCoordinator: NSPanel.alphaValueに70/80/90/100%を適用するため文字も透明になる。SchneeGlassDesktopGlassViewはregularMaterial固定。
- GlassInteractiveFileTile: double-click、context menu、Return/Spaceによるopen。選択/Quick Lookへの変更はアクセシビリティを含め回帰検証する。
- 500件直下snapshot、非破壊copy/recovery、既存日英リソースと診断基盤を再利用。
- #652は日本語描画レビュー待ち、#547はDraft publisher。#519/#520/#561/#589は既存管理・公開・翻訳・soakの追跡。CI成功のみで実機QAを完了扱いにしない。最新状態は各作業開始時に再確認する。

## 3. Proposed architecture decisions (not yet accepted)

| Decision | Options | Proposed | Revisit / reject |
| --- | --- | --- | --- |
| Container | 全面再設計 / incremental wrapper / separate app | 既存Folder Glassを包む最小Surfaceから開始。初期は単一contentのみ | 既存copy/restoreの挙動を変えるなら停止して再設計 |
| Appearance | panel alpha / native material+independent layers / custom GPU | 背景material・画像・tint・content・interactionを分離 | native backdrop品質/性能が不足した場合も画面収録による擬似ぼかしは禁止 |
| Persistence | UserDefaultsを増やす / versioned metadata / DB | 既存JSON/PhysicalStateStoreを活用する候補。既存設定のmigration/ownershipを先に決定 | 既存atomic/CAS/backup契約を保てない場合は別ストア案をレビュー |
| Terminal | external / embedded sandbox / unrestricted | external handoffを先行、SwiftTermを隔離PoC。libghosttyは代替候補 | Sandbox/非破壊契約と両立できなければ外部連携のみ出荷 |
| Extensions | static built-ins / runtime plugins | 内蔵コンポーネントの静的登録 | 利用実績と権限モデルが整うまでplugin不要 |

DomainにはSwiftUI/AppKit型を入れない。Window/appearance/layoutの状態をファイル操作のauthorityにしない。既存GlassID・source・session・copy/recoveryを保ち、UI描画の切替でwatcherやaccess scopeを再作成しない。将来のtyped contentはFolder/Terminal/Note等の明示的な種類ごとの設定とruntimeに分離し、未知のtype/schemaは破壊的なfallbackをしない。初期appearance実装に全種類対応のschema migrationは必須としない。schema変更は旧fixture・malformed/unknown・rollback/recovery testを伴う。

## 4. Appearance Studio / wallpaper

### MVP functional requirements

- AP01: panel alphaと背景の不透明度を分離。旧opacity値からの移行（旧見た目との差、default、再実行時の冪等性）を定義。文字・アイコン・drop/recovery/actionは読み取れる状態を保つ。
- AP02: clear / frosted / solid、色/tint、背景opacity、角丸/枠線/影。SwiftUI MaterialまたはNSVisualEffectViewの公開APIをmacOS 15/26で比較。背面blurの任意radiusを保証しない。Liquid Glassは26+の限定的装飾候補、15ではfallback。
- AP03: per-Glass設定とglobal default、継承解除、reset、個別適用/全体適用の対象範囲を明示。Profile/Group継承は後続。
- AP04: 実際の既存panelへのlive preview、Save/Cancel、reset。変更はdraft、commitは一度のvalidated transaction。閉じる/Escape/Glass削除/外部変更/保存失敗時を定義。編集中のdraftが配置やfolder identityを上書きしない。copy/scroll/focus/selection/runtimeを壊さない。保存に失敗しても成功表示しない。
- AP05: Glass内部壁紙（OS壁紙の書換とは別機能）、PNG/JPEGを先行、HEIC/WebPはdecoder/OS検証後。fit/fill、画像の明暗・画像自体のblur、静止画グラデーション。非同期downsample、request generation/cancel、古いload結果のdiscard。背景画像の欠落時はmaterialにfallback。
- AP06: アイコンサイズ、密度、名前の表示、アクセント色、system/light/dark、reduce transparency/motion、high contrast。小サイズでも復旧・cancelに到達でき、ヘッダー非表示でも設定に戻れる。
- AP07: 内蔵theme、個別/全体適用、後続でimport/export。共有物にbookmark、個人path、コマンド、credentialsを含めない。未知schemaと危険なpath/archiveを拒否。動画/GIF/動的壁紙は別PoC。

### Asset lifecycle and failure handling

ユーザー選択画像を明示importし、読み込み時のみscopeを保持。原本は変更しない。app-owned assetは既存physical topology/allowlistに従う（新しいmutation権限は別ADR）。拡張子ではなく内容を検証し、byte/pixel/decode budgetを決定、symlink/path traversal/巨大画像/破損を拒否する。staging→immutable asset ID→config commitの順序、commit失敗時の孤児回収、backupから参照中のassetの保全、restore時の欠落fallbackを明確化。削除は所有証明・全live/backup参照確認後に限る。初期PoCではGCを実装しなくてもよいが容量上限と手動復旧手順を用意する。診断には画像内容/path/bookmarkを出さない。

## 5. File Experience

| ID | Feature | Acceptance |
| --- | --- | --- |
| FX01 | 選択、Shift/Cmd、矢印、Return、Escape | exact displayed identityを使う。更新/並び替え後に別ファイルを誤選択しない |
| FX02 | Quick Look / thumbnails | Spaceでpreviewを開く新契約。対応外は明示fallback。表示中のみthumbnail、bounded cache、stale completion拒否、scope balance |
| FX03 | Drag-out / path copy | 明示操作、外部appへのhandoff、既存sourceは変更しない。source moveを許可しないdrag operationと実機検証 |
| FX04 | Navigation | root内の明示的なchild/parent/back/forward。現在のsnapshot/監視/コピー先identityを独立して検証。alias/symlinkでscopeを拡張しない |
| FX05 | Sort/filter/details | 昇降順、種類、名前/日付/容量、hidden設定の可否を明示。500件上限と検索範囲を誤認させない |
| FX06 | Pin/Shelf/Smart/Recent | 許可済みrootの参照だけを扱う。Shelfの消去は原本削除ではない。drop先不明のcollectionではcopyを無効化。イベント履歴は完全監査ログではない |

FX01-05は既存F01/F02/U03と照合し、不足分のみ実装。Move/Rename/Delete/recursive copy/Undoは現行scope外。対象変更を提案する場合はFile Safety ADR、操作journal、衝突・復旧・identity検証を別途設計する。

## 6. Terminal / Developer Glass

### D01 External launcher (first deliverable)

ユーザーの明示操作で、検証済みの現在folderをTerminal.appまたはユーザー選択済みの対応editor/terminalへ引き渡す。対象app未導入、folder unavailable/permission denied、handoff失敗は通知し、Finder表示/パスcopyをfallbackにする。外部appの権限・挙動はSchneeGlassの非破壊保証外と説明する。folder名をshell script/AppleScriptへ文字列連結しない。公開APIによるURL handoffを優先し、各appの起動方法とSandbox適合は実機PoCで確かめる。Automation等の新規権限はこの段階では要求しない。

### D02 Isolated embedded-terminal PoC

SwiftTermを第一候補、libghosttyを代替候補とし、version/license/SPM/Swift 6.1.2/Xcode 16.4/macOS 15とcanonical toolchainで解決可能か確認。pinとDEPENDENCIES.md、removal strategy、transitive dependenciesを記録する。未承認依存をproduction targetに入れない。
PoCは使い捨てfixture/専用branchで、production entitlements・File Safety guardを変更しない。任意シェルはSandbox内でも許可範囲のファイルを変更できるため、Sandboxと非破壊は同義ではない。一般shellを製品に搭載するには別ADRで権限境界・非破壊保証の適用範囲を明示し、承認する必要がある。子process経由のSandbox回避は禁止。

| Test | Evidence |
| --- | --- |
| PTY start/resize/input/output/exit | zsh/bash、fishは導入済み環境で検証。CWD・UTF-8/IME・ANSI・Ctrl+C・TUI (vim/tmux) |
| Sandbox/access | scopeの子process伝播は推測しない。許可外path/networkの拒否、許可内mutation可能性、token/env漏洩をfixtureで確認 |
| Lifecycle | hidden時は描画停止。close/quit/exit、process group/FD/PTYの解放、子/孫processの残存を観測、kill対象のidentityを確認 |
| Resource | scrollback上限、output flood、backpressure、非表示時CPU/RAM、複数session |
| Privacy | 診断にcommand/output/env/tokenを含めない。OSC clipboard/link等の動作は安全なdefaultと明示操作。paste/escape sequenceのリスク |
| Compatibility | Claude Code/OpenCode/Bun/Node/Nixは動作保証せず、ネットワークや権限でblockedなら明示。実ユーザーcredentialをfixtureに使わない |

PoC成果物は go/no-go report（採用version、証跡、制約、未検証、代替）。NO-GO時は外部ターミナルだけを提供し、本体開発を止めない。

### D03–D06 (gated)

- D03 Terminal Glass: ADR承認後に単一session、表示/閉じる、明示起動、CWD、copy/paste、font/theme、scrollback。ファイル操作のruntimeとは別。再起動時はレイアウトのみ復元、shell/commandの自動再実行なし。
- D04 Tabs/splits: session count制限、keyboard routing、close確認（実行中プロセス）、非表示時の継続/終了方針。
- D05 Developer Glass: Git branch/statusのread-only情報、worktree一覧、editor導線。Git subprocessの副作用（index refresh/hooks/config/helper）を検証し、無断変更なし。read-onlyを証明できなければ外部アプリ導線。
- D06 Agent/session status: Claude Code/OpenCode/SchneeEngineering等の明示起動・状態の可視化。未検出をidle扱いにしない。勝手なcommand実行・承認代行・ログ収集は対象外。Task Runner/SSH/Docker/任意networkは別権限ADR。

## 6A. Agent-friendly workspace and integration (D06 detail)

Goal: 人間が複数の既存AI開発エージェントを扱いやすくする (Agent Console)、外部エージェントが許可済みのGlass操作を機械可読に利用する (Agent Control API)、本リポジトリの開発エージェントがUI/仕様/テストを理解しやすくする (Agent-ready development)。SchneeGlass自身はLLM、課金router、自律開発scheduler、承認brokerを再実装しない。SchneeEngineering等の既存orchestratorがtask/lane/approvalの正本、各harnessがsession/permissionの正本、SchneeGlassがローカル表示・明示的handoffを担う。既存契約・CLI設定・providerを変更しない。

### AG01 Agent Console / first usable slice (P1)

- Project/Glass/Worktreeごとに登録済みagent profile（表示名、harness種別、明示選択した外部app/launch preset、利用可能機能）を作る。Claude Code/OpenCode/Cursor/Codex等は候補、generic terminal/manual profileを必須fallback。特定モデルやproviderの使用を強制しない。実行ファイル、バージョン、cwd、起動方式は事前検証。secret/env値は設定・exportへ含めない。
- Session一覧: project、worktree、branch（取得できた場合）、agent名、task/role、状態、更新時刻、接続状態、操作導線。状態は unknown/starting/working/waiting-for-input/waiting-for-approval/idle/completed/failed/disconnected など、providerが提供した意味のみmapping。process存在だけではworking/idle/完了を推定しない。状態取得不可はunknown、古い状態はstale。
- 最初は外部terminal/editorへの明示handoff、登録済みsessionの一覧・focus/再接続導線、通知のみ。外部terminalの任意コマンド注入、入力の横取り、全process監視、勝手なhook設定、権限付与は行わない。embedded terminal/interactive controlはD02/D03と別ADRを通過した後。
- 承認待ち/入力待ちをまとめたInbox、通知の重複排除/抑制、対象sessionに移動。実際の承認はharnessの正規画面で人が行う。SchneeGlassの通知操作で承認したことにしない。AI間の自動入力broadcast/一括approveは対象外。
- 明示的なsession resume候補表示。providerが対応する場合のみresumeし、再起動後は自動launch/prompt再送/command replayをしない。session identityを確認できない場合は再接続を提案する。消去は登録解除であり、外部process/worktreeの削除ではない。
- 将来: projectごとの役割別session（frontend/backend/test/review）、taskとのbinding、branch/worktreeの競合警告、進捗/テスト/PRリンク。作業実績はprovider/orchestratorの明示eventに限定し、会話内容から完了/成功を推測しない。model/token/costはproviderが正規に提供する場合だけ表示、未取得はunknown。

### AG02 Provider adapter / normalized events

| Adapter | 入力候補 | 初期方針 |
| --- | --- | --- |
| Claude Code | official lifecycle hooks (SessionStart, Notification, Stop等) | opt-in observer。hookはdecisionを返さず、既存approvalに介入しない。hook failureがagent作業を阻害しない方式をバージョンごとに検証 |
| OpenCode | official plugin / session events | 対応バージョンのeventを検証。既存契約の利用を維持。server/network新設は別ADR |
| Cursor/Codex/others | supported CLI/events/SDK (version dependent) | 対応可否を確認後adapter。非対応はmanual/launcher fallback |
| SchneeEngineering | documented task/lane/run state | read-only integrationを先行。orchestratorのtask/approvalをSchneeGlassで置換しない |
| Generic | explicit registration / user-operated terminal | unknownを許容、terminal screen scrapingを正本にしない |

参考 (2026-12-04): [Claude Code hooks](https://code.claude.com/docs/en/hooks)、[OpenCode server plugins](https://opencode.ai/docs/build/plugins/server)、[MCP transport specification 2025-11-25](https://modelcontextprotocol.io/specification/2025-11-25/basic/transports)。具体的なCLI version、schema互換、Sandbox適合は未検証。各providerの公開契約をpinしfixtureを作り、非公開内部ファイル/DB形式には依存しない。

Normalized metadata候補: schema_version, provider_id, installation_instance_id, provider_session_id, workspace_id, worktree_id (optional), run_id (optional), event_id, sequence (when supported), observed_at, received_at, status, capability flags, source/trust, freshness. session keyはprovider/instance/sessionの組で衝突防止。未知enumはunknown、schema不明は拒否/隔離。重複・順序逆転・遅延・disconnect・reconnect・session reuse・producer restartをテスト。event inputはuntrusted data、自由文は命令扱いしない。最小メタデータのみ受理し、prompt/tool input/output/terminal transcript/credential/raw environment/bookmarkの保存・転送なし。既定でopt-out（連携は明示有効化）。通知に機密テキストを含めず、既存設定を変更する場合はdiff表示/明示承認/rollback、無断上書きなし。保存件数/サイズ/TTL/処理頻度を上限化。

### AG03 Agent Control API (P2, separate capability ADR)

CLI (仮称 schneeglassctl) とMCPを共通のtyped application use-caseに接続する。GUI座標クリックや画面認識を通常の操作手段にせず、stable GlassID、schema-versioned JSON、明示的なerror code、request ID、capability discovery、dry-run、idempotency/revision conflictを契約にする。CLIのJSON出力とstderrを分離、MCPはstdio候補（HTTP listener/remote APIは初期scope外）。stdioは認可そのものではない。実行主体の認証、ユーザー承認済みclient/対象scope/expiry/revocation、実際のSandbox/IPC境界を先に検証。same-user/PIDやクライアント自己申告だけをtrustしない。実現可能な権限境界がない場合はread-only export/手動UIまでに縮小し、直接設定ファイル書換やunsandboxed helperで迂回しない。

| Use case (proposed names, not commands yet) | Policy |
| --- | --- |
| capabilities / list_glasses / list_profiles | opt-in, granted scope only, paths/credentials redacted |
| get_glass_state / list_agent_sessions | read-only metadata, timestamps/freshness |
| list_visible_items | explicit per-root grant, bounded/paged result, metadata minimization, 500-item contract |
| preview_layout / preview_appearance | dry-run, no disk/FS mutation, return normalized change |
| focus_glass / set_visibility | separately granted low-risk UI action; explicit scope and error semantics |
| apply_appearance / switch_profile | preview plus user-approved exact diff/revision/target, rollback; no hidden file operations |
| request_folder_access / launch_agent | user-mediated native flow only; no background grant/auto-run |
| arbitrary shell / write/delete/move user file / approve agent / read secrets | not exposed |

APIは初期read-onlyでdefault-deny、writeは別ADR後。MCP tool annotationsは権限境界にしない。承認は外部agentの引数ではなくユーザーの正規UIにbindingし、対象ID/operation/params digest/revision/expiryに限定。一回限りの承認を他の操作へ流用できない。prompt injection、malformed/oversized JSON、unknown fields、stale ID、cross-profile access、replay、concurrent updates、revoked grants、IPC unauthenticated client、log redactionをnegative fixtureにする。API/CLIから既存File Safety/Recoveryを迂回しない。

### AG04 Agent-ready repository / UI validation (P1 independent)

既存AGENTS.mdを正本として、機能index、architecture map、担当ファイル/禁止領域、関連ADR、変更ごとの受入条件/実行コマンド/必要環境/失敗時rollbackをtaskに記録。SwiftUI/AppKitの主要controlにstable accessibilityIdentifierを導入する候補（日本語/英語labelと分離、既存VoiceOver semanticsを維持）。テスト向けsynthetic demo workspaceとdeterministic state fixture、既存snapshot harness、macOS UI test/launch argumentのPoC。production buildに無認証debug endpoint・自動許可・実ユーザーデータを入れない。Linuxで可能なstatic checksとmacOS実機/CIが必要な検証を分離。UI操作/画像生成/visual review/機能testの証跡を混同しない。OpenSpec導入は既存提案どおり別PoC。

### AG rollout / gates

| Task | Delivery | Dependency |
| --- | --- | --- |
| AG04 | agent navigation/testability inventory, test fixture contract | A |
| AG01a | generic profile + session registry + external handoff | F, A |
| AG02a | normalized event contract and synthetic fixtures | A |
| AG02b | opt-in Claude Code observer PoC | AG02a, IPC/permissions review |
| AG02c | OpenCode adapter PoC | AG02a, IPC/permissions review |
| AG01b | dashboard/inbox with real metadata | AG01a, AG02b/c or manual fallback |
| AG03a | CLI/MCP read-only contract and authenticated transport PoC | AG02a, independent ADR |
| AG03b | UI-only scoped mutations | AG03a, explicit approval ADR |
| AG05 | embedded session and worktree/orchestrator integrations | G/K and approved relevant boundaries |

初期受入: 4 session synthetic fixtureで対象を誤らず一覧/検索/focusでき、waiting-for-approvalを通知し、unknown/stale/disconnectを明示、再起動で外部commandを自動実行しない。1/4/8/16 sessionのevent floodとメモリ/CPU/latencyを測定、agent子processを本体と分ける。既存File Safety・release gates・macOS 15/26の実機QA維持。AG02/03の権限/IPCがblockedでも外部launcher/appearance/file UX/AG04は継続。Claude Code/Cursor等の実セッションと課金はユーザーの既存契約下での明示実行に限定する。

## 7. Workspace / differentiation

WS01 collapse/expand、可視性、簡単な整列。WS02 tabs/splits（最小サイズ、keyboard focus、content lifecycle）。WS03 groups/profiles、monitorごとの配置とatomic切替、失敗時は旧profileへ戻す。WS04 launcher/note/shelf、WS05 smart/recent/preview、WS06 developer/monitor。まず既存Folder Glass + 外観 + launcherを完成させ、2種類目の実用途が確定した段階でtyped containerへ拡張する。profile切替でcopy/recoveryを中断・誤接続しない。画面外panelは既存reachability recoveryへ委譲。外部widget/runtime plugin、Web/Calendar統合は初期scope外。

## 8. Implementation sequence and ownership

Priority denotes product sequencing, not existing v1.0 gate severity. Each task starts by checking live main/open PRs, existing tests, spec conflicts, then small PR with old-fail/new-pass where applicable.

| PR | Lane | Deliverable | Depends |
| --- | --- | --- | --- |
| A | Core | 本提案・裁定候補・追跡単位 | none |
| B | Core | Appearance model/validation/store contract、legacy migration fixtures | A |
| C | Design | background/content分離、default appearance保持、native material PoC | B |
| D | Design | live editor Save/Cancel/conflict、日英/UI tests | C |
| E | Core+Design | asset import/storage ADR、wallpaper MVP | B/C/D contract |
| F | Developer | external terminal/editor handoff、failure tests | A |
| G | Developer | isolated terminal PoC / report、dependency review | A |
| H | File UX | selection/keyboard regression | A |
| I | File UX | Quick Look/thumbnail/drag-outを個別PR | H |
| J | Core | typed containerの最小拡張、2nd content（Note等の非実行型から可） | B,C + concrete second use case |
| K | Developer | Terminal Glass | J,G + separate ADR |
| L | Workspace | groups/tabs/profiles and productivity surfaces, individual PRs | J |
| M | Developer + Core | AG01–AG05 agent integration (AG04 independent) | F / G / K / approved capability ADR, per AG rollout |
| Q | Quality | #652/#561/#589、既存release tracks #547/#519/#520 | existing |

Lane owner: CoreはDomain/Persistence contractとschema migration、DesignはDesignSystemとappearance UI、File UXはfile interaction、Developerはexternal handoff/isolated PoC、Qualityはtests/CI/QA。共有ファイル（GlassModels.swift、CompositionRoot.swift、Package.swift、DesktopGlassPanelCoordinator.swift、SchneeGlassDesktopGlassView.swift）は明示owner/順次integration。複数laneから同時変更しない。別branch/worktree、対象ファイルallowlist、依存PRのHEAD固定、変更後のbase再照合。リリース候補生成中はmain凍結範囲を調整し、exact-mainが変わったら既存方針どおり候補/QAを再実施。管理者・実機のみblockedの場合は独立したタスクを継続。CI予算を無視した無関係な重複buildは避けるがrequired checksは省略しない。

## 9. Verification / acceptance gates

- 既存File Safety/Architecture/Public Repo guards、Swift format、package tests、canonical Debug/Release、macOS 15 compatibility、関連visual snapshots、ASan、必要なTSan/CodeQLを維持。UIの意図的差分は人のレビュー、baseline自動受理なし。
- 現行の500-item snapshot worst < 0.5s CI ceilingを維持。[S01](S01_SOAK_QA.md)を実機性能正本として、1/4/8/16 Glass、8h予備・24h soak、sleep/wake 10回、display/volume切断、restartを測定。
- 暫定の検討値: idle CPU median <=1%、4/16 Folder Glass physical footprint <=150/300 MB、UI/appearance p95 <=100ms、filesystem change-to-render p95 <=500ms。現時点では実測なし、確定SLOではない。既存baselineと同環境で比較し、描画完了とmodel deliveryを区別。terminal child CPU/RAMは本体と別に記録しGPU/energyも比較。
- 外観: 最小240x160、Workspace 520x420、日英、light/dark、reduce transparency/motion、VoiceOver/keyboard、multiple display、save failure、cancel、旧設定migration、画像読み込み競合/破損/欠落/上限、copy中の変更。
- File UX: stale identity、500/501、link、外部app拒否、selection/filter変更、copy cancel/recovery、scope/watchers解放。
- Release: ADR-0011、#519/#520/#547とexisting gatesを保持。v0.2公開の条件に本提案の新機能を追加しない。実機QA・管理者承認をAI/CIで代替しない。診断はローカル、絶対path/bookmark/terminal出力を公開しない。
- 完了状態: Proposed → Ready → In Progress → Verified → Merged → Released。PoCやCIのみでは実機受入を完了扱いしない。重大なdata loss、破損、権限逸脱、誤操作対象、配布不整合は0件を求める。

## 10. Versioning and scope control

v0.2既存公開、v0.3 appearance、v0.4 file experience、v0.5 developer、v0.6 workspace、v0.7 productivityを便宜上の候補とする。既存v1.0ロードマップのv0.4信頼性/互換性は延期しない。番号はrelease promiseではなく、独立laneは先行可。v1.0の必須範囲を勝手に広げず、追加機能は安全な段階で出荷する。

OpenSpecは現mainに未導入。導入の可否は別小規模PoCで検証し、採用時はproposal/design/specs/tasksから既存ADRと追跡Issueへ参照を張る。仕様の二重管理、既存docsの無断置換、新規ツール依存の無審査追加を禁止。まず本提案をレビューし、B/F/G/Hから独立着手する。

## 11. Review checklist

- [ ] Existing roadmap / ADR / release gates unchanged.
- [ ] Appearance storage authority, migration, cancellation, asset recovery agreed before production implementation.
- [ ] External launcher sandbox/hand-off verified on supported OS.
- [ ] Embedded terminal go/no-go and non-destructive boundary separately approved.
- [ ] Feature/lane ownership and shared file integration order agreed.
- [ ] Each feature's tests and real-device gaps recorded.
- [ ] Agent event provenance/freshness, human approval boundary, scoped local API and fallback agreed before integration.
- [ ] No automatic merge/release/credential/admin mutation authorized by this proposal.
