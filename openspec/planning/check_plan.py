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
    # Minimum authority gates cannot be removed merely by editing all declarations.
    # Intentional policy changes require a separately reviewed guard/contract change.
    required_gates = {
        "add-git-status-observation": ("evaluate-git-readonly-adapter", "owner_go"),
        "add-agent-session-observation": ("evaluate-agent-event-ingress", "owner_go"),
        "add-scoped-live-layout-actions": ("evaluate-authenticated-local-ipc", "owner_go"),
    }
    for cid, (target, gate) in required_gates.items():
        if cid not in index or index[cid]["state"] == "withdrawn":
            continue
        candidate = index.get(target)
        if (not candidate or candidate["kind"] != "poc" or candidate["state"] == "withdrawn"
                or {"id": target, "requires": gate} not in index[cid]["dependencies"]):
            errors.append("mandatory authority gate missing: " + cid)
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
        if cid not in tasks or not re.search(r"(?<![A-Z0-9-])" + re.escape(rid) + r"(?![A-Z0-9-])", tasks[cid]):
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

def parse_acceptance(text, *, include_status=False):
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
        accepted.append((rid, sid, status) if include_status else (rid, sid))
    return accepted

def check_evidence(acceptance, evidence):
    """Validate evidence linkage only; never assert that evidence is authentic or sufficient."""
    if evidence.get("schema_version") != 1 or not isinstance(evidence.get("results"), list):
        raise ValueError("invalid evidence schema")
    records = {}
    for record in evidence["results"]:
        key = (record.get("requirement"), record.get("scenario"))
        if key in records:
            raise ValueError("duplicate acceptance evidence: " + str(key))
        records[key] = record
    expected = {(rid, sid): status for rid, sid, status in acceptance if status != "NOT RUN"}
    if set(records) != set(expected):
        raise ValueError("acceptance evidence coverage mismatch")
    for key, status in expected.items():
        record = records[key]
        if record.get("status") != status:
            raise ValueError("acceptance evidence status mismatch: " + str(key))
        fields = ("source_sha", "reference", "environment", "expected", "actual", "reviewer")
        if any(not isinstance(record.get(name), str) or not record[name].strip() for name in fields):
            raise ValueError("incomplete acceptance evidence: " + str(key))
        if not re.fullmatch(r"[0-9a-f]{40}", record["source_sha"]):
            raise ValueError("invalid acceptance evidence SHA: " + str(key))
        if status == "N/A" and (not isinstance(record.get("owner_decision"), str)
                                or not record["owner_decision"].strip()):
            raise ValueError("N/A requires owner decision reference: " + str(key))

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


# The Radial extension catalog is separate from the immutable legacy inventory.
RADIAL_CATALOG_MAP = {
    "RADIAL-01": "add-radial-launcher-core",
    "RADIAL-02": "add-radial-launcher-customization",
    "RADIAL-03": "add-radial-launcher-gestures",
    "RADIAL-04": "add-context-aware-radial-launcher",
    "RADIAL-05": "add-developer-radial-actions",
    "RADIAL-06": "add-agent-radial-integration",
    "RADIAL-07": "add-radial-appearance-studio",
    "RADIAL-08": "evaluate-radial-plugin-sdk",
}

def check_radial_catalog(text, graph, requirements):
    rows = {}
    for line in text.splitlines():
        if not line.startswith("|"):
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if cells == ["拡張ID", "機能", "状態", "Change", "Requirement"]:
            continue
        if len(cells) == 5 and all(re.fullmatch(r":?-{3,}:?", c) for c in cells):
            continue
        if len(cells) != 5:
            raise ValueError("invalid radial catalog row: " + line)
        fid, title, state, cid, rid = cells
        if fid in rows or not title or state != "Proposed":
            raise ValueError("invalid/duplicate radial catalog ID: " + fid)
        rows[fid] = (cid, rid)
    expected = {fid: (cid, cid.upper() + "-01") for fid, cid in RADIAL_CATALOG_MAP.items()}
    if rows != expected:
        raise ValueError("radial catalog ID/change/requirement mismatch")
    active = {row["id"] for row in graph["changes"] if row["state"] == "active"}
    radial_ids = {cid for cid in active if "radial" in cid.split("-")}
    if radial_ids != set(RADIAL_CATALOG_MAP.values()):
        raise ValueError("radial active change coverage mismatch")
    if any(rid not in requirements for _, rid in rows.values()):
        raise ValueError("radial catalog requirement missing")
    by_change = {row["id"]: row for row in graph["changes"]}
    required = {
        "add-radial-launcher-core": {"add-launcher-glass", "add-privacy-mode"},
        "add-radial-launcher-gestures": {"add-radial-launcher-core", "add-radial-launcher-customization"},
        "add-radial-launcher-customization": {"add-radial-launcher-core", "introduce-typed-glass-schema"},
        "add-context-aware-radial-launcher": {"add-radial-launcher-customization", "add-cross-glass-search", "add-privacy-mode"},
        "add-developer-radial-actions": {"add-radial-launcher-core", "add-worktree-observation", "add-spec-and-prompt-workflow", "add-named-workspace-persistence", "add-privacy-mode"},
        "add-agent-radial-integration": {"add-radial-launcher-core", "add-agent-session-observation", "add-agent-attention-inbox", "add-privacy-mode"},
        "add-radial-appearance-studio": {"add-radial-launcher-customization", "extend-appearance-controls"},
        "evaluate-radial-plugin-sdk": {"add-radial-launcher-core", "add-privacy-mode"},
    }
    for cid, deps in required.items():
        row = by_change[cid]
        actual = {d["id"] for d in row["dependencies"] if d["requires"] == "completed"}
        if not deps <= actual:
            raise ValueError("radial mandatory dependency missing: " + cid)
    if by_change["evaluate-radial-plugin-sdk"]["kind"] != "poc":
        raise ValueError("radial SDK must remain an evaluation")

def self_test_radial(text, graph, requirements):
    import copy
    check_radial_catalog(text, graph, requirements)
    first = next(line for line in text.splitlines() if line.startswith("| RADIAL-01 |"))
    def reject(label, candidate, g=graph, reqs=requirements):
        try:
            check_radial_catalog(candidate, g, reqs)
        except ValueError:
            return
        raise AssertionError("radial negative fixture unexpectedly passed: " + label)
    reject("missing row", text.replace(first + "\n", ""))
    reject("duplicate row", text + "\n" + first + "\n")
    reject("incorrect requirement", text.replace("ADD-RADIAL-LAUNCHER-CORE-01", "ADD-RADIAL-LAUNCHER-CORE-99"))
    reject("missing requirement", text, reqs=set(requirements) - {"ADD-RADIAL-LAUNCHER-CORE-01"})
    bad = copy.deepcopy(graph)
    row = next(r for r in bad["changes"] if r["id"] == "add-radial-launcher-gestures")
    row["dependencies"] = [d for d in row["dependencies"] if d["id"] != "add-radial-launcher-customization"]
    reject("missing gesture dependency", text, g=bad)
    bad = copy.deepcopy(graph)
    next(r for r in bad["changes"] if r["id"] == "evaluate-radial-plugin-sdk")["kind"] = "product"
    reject("SDK promoted", text, g=bad)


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
    radial_catalog = (PLAN / "RADIAL_FEATURE_CATALOG.md").read_text()
    self_test_radial(radial_catalog, graph, seen_requirements)
    acceptance_text = (PLAN / "ACCEPTANCE_MATRIX.md").read_text()
    with_status = parse_acceptance(acceptance_text, include_status=True)
    check_evidence(with_status, json.loads((PLAN / "ACCEPTANCE_EVIDENCE.json").read_text()))
    accepted = [(rid, sid) for rid, sid, _ in with_status]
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
    no_evidence = {"schema_version": 1, "results": []}
    check_evidence([(*example, "NOT RUN")], no_evidence)
    rejects("unsupported PASS", lambda: check_evidence([(*example, "PASS")], no_evidence))
    record = {"requirement": example[0], "scenario": example[1], "status": "PASS",
              "source_sha": "a" * 40, "reference": "synthetic fixture", "environment": "fixture",
              "expected": "expected", "actual": "actual", "reviewer": "fixture reviewer"}
    proof = {"schema_version": 1, "results": [record]}
    check_evidence([(*example, "PASS")], proof)
    rejects("duplicate proof", lambda: check_evidence([(*example, "PASS")], {"schema_version": 1, "results": [record, record]}))
    rejects("wrong result", lambda: check_evidence([(*example, "FAIL")], proof))
    rejects("N/A without owner", lambda: check_evidence([(*example, "N/A")], {"schema_version": 1, "results": [{**record, "status": "N/A"}]}))
    rejects("invalid SHA", lambda: check_evidence([(*example, "PASS")], {"schema_version": 1, "results": [{**record, "source_sha": "invalid"}]}))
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
    if scenarios:
        rid = scenarios[0][0]
        cid = rid.rsplit("-", 1)[0].lower()
        bad_tasks = dict(tasks)
        bad_tasks[cid] = bad_tasks[cid].replace(rid, rid + "-EXTRA")
        expect("substring task", (graph,active,scenarios,accepted,catalog,matrix,bad_tasks), "requirement missing from tasks")
    bad = copy.deepcopy(graph)
    guarded = next(r for r in bad["changes"] if r["id"] == "add-git-status-observation")
    guarded["dependencies"][0]["requires"] = "completed"
    expect("downgraded mandatory gate", (bad,*data[1:]), "mandatory authority gate missing")

def main():
    data = load()
    errors = verify(*data)
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    self_test(data)
    print(f"Plan consistency OK: {len(data[1])} changes, {len(data[2])} scenarios, {len(data[4])} legacy IDs; Radial catalog + 6 negative controls; 9 graph/task negative controls + acceptance, evidence and dependency parser fixtures")
    return 0

if __name__ == "__main__":
    sys.exit(main())
