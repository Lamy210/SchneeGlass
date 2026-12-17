# Radial拡張機能台帳
旧384 IDとは独立。全件Proposedで実装・採用・実機QA未完了。
| 拡張ID | 機能 | 状態 | Change | Requirement |
| --- | --- | --- | --- | --- |
| RADIAL-01 | 円形ランチャーの基本操作 | Proposed | add-radial-launcher-core | ADD-RADIAL-LAUNCHER-CORE-01 |
| RADIAL-02 | スロット・階層・複数Ring設定 | Proposed | add-radial-launcher-customization | ADD-RADIAL-LAUNCHER-CUSTOMIZATION-01 |
| RADIAL-03 | 方向選択・階層ジェスチャー | Proposed | add-radial-launcher-gestures | ADD-RADIAL-LAUNCHER-GESTURES-01 |
| RADIAL-04 | Context Ring・Smart Ring・検索 | Proposed | add-context-aware-radial-launcher | ADD-CONTEXT-AWARE-RADIAL-LAUNCHER-01 |
| RADIAL-05 | Developer Ring | Proposed | add-developer-radial-actions | ADD-DEVELOPER-RADIAL-ACTIONS-01 |
| RADIAL-06 | Agent Ring | Proposed | add-agent-radial-integration | ADD-AGENT-RADIAL-INTEGRATION-01 |
| RADIAL-07 | Radial外観Studio | Proposed | add-radial-appearance-studio | ADD-RADIAL-APPEARANCE-STUDIO-01 |
| RADIAL-08 | 拡張SDKの隔離評価 | Proposed | evaluate-radial-plugin-sdk | EVALUATE-RADIAL-PLUGIN-SDK-01 |

Action Chain、外部ウィンドウ操作、サムネイル、単体製品配布はDeferred。独立OpenSpec・安全レビューなしに実行しない。

GuardはRADIAL-01〜08と各active ChangeのRequirementを一対一照合する。新規拡張やarchive時は明示的にGuardと台帳の対象範囲をレビューし更新する。旧384 IDへの混入は禁止。
