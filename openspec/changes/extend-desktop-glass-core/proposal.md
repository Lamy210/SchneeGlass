# extend-desktop-glass-core

## Why
競合に必要な基本操作と常駐時の軽量性を整備する。既存Folder Glassを壊さず、外観・配置・閲覧を完成させる。

## What Changes
- 折りたたみ、Peek、Glass間スナップ、複数選択・整列、複数画面復元、画像調整、検索・閲覧、プライバシー表示、リソース管理。
- Priority: P1. Proposed only. Existing security, release and recovery contracts remain unchanged.
- Dependencies/gates: 既存main、#683 Fit/Fill・#685 planner・#687 presets の採否と最新diffを先に確認。#519/#547/#520/#561/#589は独立した既存公開条件。
- Exclusions: see ../../README.md. No new authority or production integration without required owner review.

## Capabilities

### New Capabilities
- `desktop-glass-core`: 競合に必要な基本操作と常駐時の軽量性を整備する。既存Folder Glassを壊さず、外観・配置・閲覧を完成させる。

### Modified Capabilities
None. No existing OpenSpec main specs at baseline; reconcile with any later main specs before application.

## Impact
Domain/Application/Presentation and applicable adapters only; respect AGENTS.md. Existing Folder behavior remains functional if this change is NO-GO. No implementation, dependency, entitlement, migration writer, CI or release changes in this proposal.
