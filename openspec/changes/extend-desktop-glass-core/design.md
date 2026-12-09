# Design: extend-desktop-glass-core

## Context
Baseline c6f7c940c1fbe55b2483455052b399d4e64585b2; 既存main、#683 Fit/Fill・#685 planner・#687 presets の採否と最新diffを先に確認。#519/#547/#520/#561/#589は独立した既存公開条件。

## Goals / Non-Goals
折りたたみ、Peek、Glass間スナップ、複数選択・整列、複数画面復元、画像調整、検索・閲覧、プライバシー表示、リソース管理。
Not a permission grant; retain local-first, non-destructive safety, existing release and recovery rules. Deferred items are in ../../README.md.

## Decisions
Domainの純粋な配置計画、Applicationの状態/identity/revision、既存MainActor coordinatorの実行を分離する。画像調整はimport済み画像だけに適用しOS背後の任意blurを保証しない。表示を隠すと描画・サムネイルを休止するがcopy/recoveryのauthorityと必要監視は維持。選択・検索は既存Snapshotを利用する。設定の継承と一括適用はdraft→検証→CAS/read-back、失敗時の復旧を経る。新規Navigationは独立したscope/identity/コピー先のADRとfixtureが必要。画面共有自動検知やOS全体のキャプチャ遮断は保証しない。

## Risks / Trade-offs
- Unproven Sandbox or side effects: isolated synthetic signed proof, owner review; NO-GO retains current functionality.
- Stale or partial state: explicit Unknown/Unavailable, revalidation, no unsafe automatic retry.
- Performance and privacy: bounded resources and redacted diagnostics; measure macOS 15/26 and existing S01 baseline.
- Shared code or existing open PR conflicts: reconcile exact SHA and serialize common-file changes.
- Any schema change: old/new fixtures, explicit migration/rollback, physical ownership, CAS and backup; no destructive fallback.

## Validation and rollout
All gates initially NOT RUN. Domain tests first, isolated adapter PoC before new authority, native integration only after approval and exact-head CI. Test failures, cancellation, recovery, privacy, accessibility and resource usage. If an optional feature fails, leave it disabled rather than weaken security. Review decisions and measured limits before enabling. No release bypass.
