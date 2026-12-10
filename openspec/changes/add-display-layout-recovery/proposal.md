# 複数画面復元

## Why
既存off-screen recoveryは維持。#685採否後にディスプレイidentity・topology revision・明示復元を設計する。

## What Changes
- 複数画面復元を独立した変更として扱う。優先度 P1。
- 依存: add-magnetic-layout。
- 既存安全性・公開契約を変更しない。計画文書のゲートを遵守。

## Capabilities

### New Capabilities
- `display-layout-recovery`: 複数画面復元。

### Modified Capabilities
なし。既存Baselineを変更しない。

## Impact
該当Domain/Application/Adapter/Presentationまたは開発時ツールのみ。既存PRの重複を先に除外。未承認権限・依存・schema writerの導入なし。
