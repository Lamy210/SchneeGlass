# Peek・折りたたみ

## Why
Peekは一時表示、折りたたみは表示状態のみ。処理中のcopy/recoveryと永続配置を独立させる。

## What Changes
- Peek・折りたたみを独立した変更として扱う。優先度 P1。
- 依存: 共通条件のみ。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `glass-peek-and-collapse`: Peek・折りたたみ。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
