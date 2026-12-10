"""Check structural planning consistency; never grants GO or validates implementation evidence."""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PLAN = ROOT / "planning"

def verify(graph, active, scenarios, accepted, catalog, matrix, tasks):
    errors = []
    rows = graph["changes"]
    ids = [r["id"] for r in rows]
    index = {r["id"]: r for r in rows}
    if len(index) != len(ids):
        errors.append("duplicate change id")
    expected = {r["id"] for r in rows if r["state"] == "active"}
    if expected != active:
        errors.append("active change directory mismatch")
    if graph["schema_version"] != 1:
        errors.append("unknown graph version")
    visiting, done = set(), set()
    def visit(cid):
        if cid in visiting:
            errors.append("dependency cycle: " + cid)
            return
        if cid in done:
            return
        visiting.add(cid)
        row = index[cid]
        if row["kind"] not in ("poc", "product", "tooling"):
            errors.append("invalid kind " + cid)
        if row["state"] not in ("active", "archived", "withdrawn"):
            errors.append("invalid state " + cid)
        if row["state"] == "archived" and not row.get("archive_dir"):
            errors.append("missing archive_dir " + cid)
        if row["state"] == "withdrawn" and not row.get("reason"):
            errors.append("missing withdrawal reason " + cid)
        ds = []
        for dep in row["dependencies"]:
            target, gate = dep["id"], dep["requires"]
            ds.append(target)
            if target not in index:
                errors.append("missing dependency " + target)
                continue
            if gate not in ("completed", "owner_go") or (gate == "owner_go" and index[target]["kind"] != "poc"):
                errors.append("invalid dependency gate " + cid)
            if row["state"] == "active" and index[target]["state"] == "withdrawn":
                errors.append("active change depends on withdrawn " + target)
            visit(target)
        if len(ds) != len(set(ds)):
            errors.append("duplicate dependency " + cid)
        visiting.remove(cid)
        done.add(cid)
    for cid in ids:
        visit(cid)
    expected_matrix = {r["id"]: (r["priority"], ", ".join(d["id"] + (":GO" if d["requires"] == "owner_go" else "") for d in r["dependencies"]) or "なし（共通条件のみ）") for r in rows if r["state"] == "active"}
    if matrix != expected_matrix:
        errors.append("dependency matrix mismatch")
    if len(scenarios) != len(set(scenarios)) or len(accepted) != len(set(accepted)) or set(scenarios) != set(accepted):
        missing = sorted(set(scenarios) - set(accepted))
        extra = sorted(set(accepted) - set(scenarios))
        errors.append(f"scenario/acceptance mismatch: missing={missing}, extra={extra}, duplicates={len(accepted) - len(set(accepted))}")
    for cid, rid in {(rid.rsplit("-", 1)[0].lower(), s.rsplit("-S", 1)[0]) for rid, s in scenarios}:
        if cid not in tasks or rid not in tasks[cid]:
            errors.append("requirement missing from tasks: " + rid)
    feature_ids = [fid for fid, _ in catalog]
    if len(feature_ids) != len(set(feature_ids)):
        errors.append("duplicate feature id")
    # Fixed legacy inventory; future features belong to a separate extension catalog.
    counts = {
        "CORE": 12, "WIN": 20, "AP": 24, "FILE": 27, "GLASS": 20,
        "WS": 16, "RULE": 16, "AI": 22, "DEV": 14, "UX": 18,
        "SEC": 16, "PERF": 18, "EXT": 8, "GIT": 15, "GF": 10,
        "WT": 15, "SCM": 16, "AG": 15, "AT": 12, "CTX": 10,
        "USG": 12, "TEAM": 10, "CFG": 14, "WF": 14, "RES": 10,
    }
    expected_features = {
        f"{prefix}-{i:02d}" for prefix, count in counts.items()
        for i in range(1, count + 1)
    }
    if set(feature_ids) != expected_features:
        errors.append("legacy feature id set mismatch")
    for fid, target in catalog:
        if target and target not in index:
            errors.append("unknown feature target: " + fid)
    return errors

def parse_acceptance(text):
    """Parse the canonical acceptance table, ignoring only its header and separator."""
    accepted = []
    for line in text.splitlines():
        if not line.startswith("|"):
            continue
        cells = [cell.strip() for cell in line.strip().strip("|").split("|")]
        if cells == ["Requirement", "Scenario", "状態"]:
            continue
        if len(cells) == 3 and all(re.fullmatch(r":?-{3,}:?", cell) for cell in cells):
            continue
        if len(cells) != 3:
            raise ValueError("invalid acceptance row: " + line)
        rid, sid, status = cells
        if (not re.fullmatch(r"[A-Z][A-Z0-9-]*-\d{2}", rid)
                or not re.fullmatch(re.escape(rid) + r"-S\d{2}", sid)
                or status not in ("NOT RUN", "PASS", "FAIL", "N/A")):
            raise ValueError("invalid acceptance row: " + line)
        accepted.append((rid, sid))
    return accepted

def dependency_text(row, empty):
    return ", ".join(d["id"] + (":GO" if d["requires"] == "owner_go" else "")
                     for d in row["dependencies"]) or empty

def check_declaration(text, row, empty, location):
    # The graph is authoritative; these human-facing copies must not diverge.
    matches = re.findall(r"依存: ([^。\n]+)。", text)
    expected = dependency_text(row, empty)
    if matches != [expected]:
        raise ValueError(f"dependency declaration mismatch: {location}: expected {expected!r}")

def parse_matrix(text):
    matrix = {}
    for line in text.splitlines():
        if not line.startswith("|"):
            continue
        if line.startswith("| 変更 |") or re.fullmatch(r"\|(?:\s*:?-{3,}:?\s*\|){3}", line):
            continue
        match = re.fullmatch(
            r"\| \[([a-z0-9-]+)\]\(\.\./changes/([a-z0-9-]+)/proposal\.md\) \| (P[0-3]) \| (.*?) \|",
            line,
        )
        if not match:
            raise ValueError("invalid dependency matrix row: " + line)
        cid, target, priority, deps = match.groups()
        if cid != target or cid in matrix:
            raise ValueError("duplicate or incorrect dependency matrix link: " + cid)
        matrix[cid] = (priority, deps)
    return matrix

def load():
    graph = json.loads((PLAN / "CHANGE_GRAPH.json").read_text())
    active = {p.name for p in (ROOT / "changes").iterdir() if p.is_dir() and p.name != "archive"}
    scenarios, tasks, seen_requirements = [], {}, set()
    index = {row["id"]: row for row in graph["changes"]}
    for cid in sorted(active):
        folder = ROOT / "changes" / cid
        for name in (".openspec.yaml", "proposal.md", "design.md", "tasks.md"):
            if not (folder / name).is_file():
                raise ValueError("missing " + cid + "/" + name)
        if cid not in index:
            raise ValueError("unregistered active change " + cid)
        row = index[cid]
        check_declaration((folder / "proposal.md").read_text(), row, "共通条件のみ", cid + "/proposal.md")
        check_declaration((folder / "design.md").read_text(), row, "なし", cid + "/design.md")
        tasks[cid] = (folder / "tasks.md").read_text()
        specs = list(folder.glob("specs/*/spec.md"))
        if not specs:
            raise ValueError("missing delta spec " + cid)
        for p in specs:
            text = p.read_text()
            parts = re.split(r"^### Requirement: (\S+).*?$", text, flags=re.M)
            for i in range(1, len(parts), 2):
                rid = parts[i]
                if rid in seen_requirements:
                    raise ValueError("duplicate requirement id " + rid)
                seen_requirements.add(rid)
                if not re.fullmatch(re.escape(cid.upper()) + r"-\d{2}", rid):
                    raise ValueError("bad requirement id " + rid)
                ss = re.findall(r"^#### Scenario: (\S+)$", parts[i+1], flags=re.M)
                if not ss or any(not re.fullmatch(re.escape(rid) + r"-S\d{2}", s) for s in ss):
                    raise ValueError("bad scenario id " + rid)
                scenarios.extend((rid, s) for s in ss)
    accepted = parse_acceptance((PLAN / "ACCEPTANCE_MATRIX.md").read_text())
    catalog = []
    for m in re.finditer(r"^\| ([A-Z]+-\d+) \| [^|]+ \| [^|]+ \| (.*?) \|$", (PLAN / "FEATURE_CATALOG.md").read_text(), flags=re.M):
        match = re.match(r"([a-z][a-z0-9-]+)（候補", m[2])
        catalog.append((m[1], match[1] if match else None))
    if len(catalog) != 384:
        raise ValueError("legacy feature ID count must remain 384; extensions use separate catalog")
    matrix = parse_matrix((PLAN / "DEPENDENCY_MATRIX.md").read_text())
    for row in graph["changes"]:
        if row["state"] == "archived":
            name = row.get("archive_dir", "")
            if not re.fullmatch(r"[a-z0-9-]+", name) or not (ROOT / "changes" / "archive" / name / "proposal.md").is_file():
                raise ValueError("archive path missing for " + row["id"])
    return graph, active, scenarios, accepted, catalog, matrix, tasks

def self_test(data):
    import copy
    graph, active, scenarios, accepted, catalog, matrix, tasks = data
    example = ("EXAMPLE-01", "EXAMPLE-01-S01")
    table = "| Requirement | Scenario | 状態 |\n| --- | --- | --- |\n| EXAMPLE-01 | EXAMPLE-01-S01 | NOT RUN |\n"
    if parse_acceptance(table) != [example]:
        raise AssertionError("acceptance separator regression")
    for invalid in ("| EXAMPLE-01 | OTHER-01-S01 | NOT RUN |", "| --- | EXAMPLE-01-S01 | NOT RUN |", "| EXAMPLE-01 | EXAMPLE-01-S01 | bogus |"):
        try:
            parse_acceptance(table + invalid)
        except ValueError:
            pass
        else:
            raise AssertionError("invalid acceptance row unexpectedly parsed")
    def rejects(label, action):
        try:
            action()
        except ValueError:
            return
        raise AssertionError("invalid declaration unexpectedly parsed: " + label)
    matrix_row = "| [example](../changes/example/proposal.md) | P1 | なし（共通条件のみ） |"
    matrix_fixture = "| 変更 | 優先 | 必須依存 |\n| --- | --- | --- |\n" + matrix_row
    if parse_matrix(matrix_fixture) != {"example": ("P1", "なし（共通条件のみ）")}:
        raise AssertionError("dependency matrix parser regression")
    rejects("duplicate matrix row", lambda: parse_matrix(matrix_fixture + "\n" + matrix_row))
    rejects("wrong link", lambda: parse_matrix(matrix_fixture.replace("changes/example/", "changes/other/")))
    rejects("malformed row", lambda: parse_matrix(matrix_fixture + "\n| missing |"))
    row = {"dependencies": [{"id": "probe", "requires": "owner_go"}]}
    check_declaration("依存: probe:GO。", row, "なし", "positive")
    rejects("lost GO gate", lambda: check_declaration("依存: probe。", row, "なし", "negative"))
    rejects("duplicate declarations", lambda: check_declaration("依存: probe:GO。\n依存: probe:GO。", row, "なし", "negative"))
    rejects("missing declaration", lambda: check_declaration("missing", row, "なし", "negative"))
    def expect(label, mutated, expected):
        if not any(expected in error for error in verify(*mutated)):
            raise AssertionError("negative fixture did not fail: " + label)
    bad = copy.deepcopy(graph)
    bad["changes"][0]["dependencies"].append({"id":"nonexistent","requires":"completed"})
    expect("unknown dependency", (bad,*data[1:]), "missing dependency")
    bad = copy.deepcopy(graph)
    bad["changes"][0]["dependencies"].append({"id":bad["changes"][0]["id"],"requires":"completed"})
    expect("cycle", (bad,*data[1:]), "dependency cycle")
    expect("missing acceptance", (graph,active,scenarios,accepted[:-1],catalog,matrix,tasks), "scenario/acceptance mismatch")
    expect("duplicate feature", (graph,active,scenarios,accepted,catalog+[catalog[0]],matrix,tasks), "duplicate feature id")
    expect("stale matrix", (graph,active,scenarios,accepted,catalog,{},tasks), "dependency matrix mismatch")
    expect("substituted legacy id", (graph,active,scenarios,accepted,[("CORE-99",None)]+catalog[1:],matrix,tasks), "legacy feature id set mismatch")
    expect("missing task", (graph,active,scenarios,accepted,catalog,matrix,{}), "requirement missing from tasks")

def main():
    data = load()
    errors = verify(*data)
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    self_test(data)
    print(f"Plan consistency OK: {len(data[1])} changes, {len(data[2])} scenarios, {len(data[4])} legacy IDs; 7 graph negative controls + acceptance and dependency parser regression fixtures")
    return 0

if __name__ == "__main__":
    sys.exit(main())
