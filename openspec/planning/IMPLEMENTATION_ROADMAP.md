# 実装ロードマップ
P0既存公開条件は独立。Lane 0仕様管理、Lane 1 desktop、Lane 2 typed、Lane 3 Git、Lane 4 Agent、Lane 5 developer、Lane 6 action。先行: 仕様検証・既存PRの統合、独立3 PoC、desktopの純粋計画。次: typed migration承認、各GO後の観測、Workspace/Note/Shelf/Smart/Launcher。最後: SCM承認とlive layout。各laneは独立worktree、1PR=1責務、共有ファイルは統合担当が直列化。変更PRにRequirement IDとscenario/testを記載。NO-GO機能は延期し他laneを止めない。依存表を正とし、未定義の追加機能は新changeを作る。
