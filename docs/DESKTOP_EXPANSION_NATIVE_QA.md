# Desktop expansion native QA delta (proposed)

Execution worksheet, not passing evidence. MANUAL_QA.md, S01_SOAK_QA.md and RELEASE.md remain authoritative. Baseline: main d13b69e2ae6d0f09a90dd7e1f8c0a23649505233. Run on a candidate containing the feature; a Draft PR build is not a release candidate. macOS 15 and 26 results are independent.

Record before test: source SHA / run ID / artifact ID / inner ZIP SHA-256 / version / build / OS build / CPU architecture / display topology / language / appearance / disposable fixture profile and pre-test verification. All NOT RUN.

| ID | Action | Expected | macOS 15 | macOS 26 |
| --- | --- | --- | --- | --- |
| AP-01 | Preview material/gradient/image; Cancel | Panel reverts; source and placement unchanged | NOT RUN | NOT RUN |
| AP-02 | Save PNG/JPEG; restart; invalid replacement | Wallpaper returns; invalid input retains previous background | NOT RUN | NOT RUN |
| AP-03 | Repeat same image; light/dark; Reduce Transparency; minimum panel | No unexpected asset growth; controls accessible | NOT RUN | NOT RUN |
| FX-01 | Select file; Quick Look; refresh/reorder/remove fixture | No wrong-target preview; scope balanced | NOT RUN | NOT RUN |
| FX-02 | Request thumbnails; hide/close/change snapshot | No stale thumbnail replacement or unbounded work | NOT RUN | NOT RUN |
| AI-01 | Export/import exact layout; approve; read back; Undo | Explicit confirmation; expected frames; unrelated Glass unchanged | NOT RUN | NOT RUN |
| AI-02 | Change layout/lock/topology after export; import stale plan | Reject without mutation | NOT RUN | NOT RUN |
| DEV-01 | Open disposable folder in external app; unavailable app/folder | Correct target or explicit failure | NOT RUN | NOT RUN |
| DEV-02 | Enable project hints; change marker; disconnect source | Positive hints only; unavailable is not absence | NOT RUN | NOT RUN |
| WS-01 | Save/restore visibility slot; remove member; Show All | Matching IDs only; safe fallback; only if feature included | NOT RUN | NOT RUN |
| WS-02 | List/tab/split; filter/remove; active copy/recovery; resize | Distinct valid IDs; controls reachable; only if feature included | NOT RUN | NOT RUN |

Repeat relevant UI flows in ja/en and light/dark, keyboard and VoiceOver. Record actual outcome, evidence reference, PASS/FAIL/BLOCKED/NOT RUN, issue and corrective action per OS and case. Use existing scope and watcher diagnostics where applicable. No personal folder names, paths, raw bookmarks, credentials or clipboard dumps in public evidence. Verify fixtures again after operations stop. No automatic repair or release approval. For absent features record NOT APPLICABLE with source/feature reason, not PASS. This worksheet does not replace release QA, S01 soak, #561 or #520.
