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
        errors.append("scenario/acceptance mismatch")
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

def load():
    graph = json.loads((PLAN / "CHANGE_GRAPH.json").read_text())
    active = {p.name for p in (ROOT / "changes").iterdir() if p.is_dir() and p.name != "archive"}
    scenarios, tasks, seen_requirements = [], {}, set()
    for cid in sorted(active):
        folder = ROOT / "changes" / cid
        for name in (".openspec.yaml", "proposal.md", "design.md", "tasks.md"):
            if not (folder / name).is_file():
                raise ValueError("missing " + cid + "/" + name)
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
    accepted = re.findall(r"^\| ([A-Z0-9-]+) \| ([A-Z0-9-]+) \| [^|]+ \|$", (PLAN / "ACCEPTANCE_MATRIX.md").read_text(), flags=re.M)
    catalog = []
    for m in re.finditer(r"^\| ([A-Z]+-\d+) \| [^|]+ \| [^|]+ \| (.*?) \|$", (PLAN / "FEATURE_CATALOG.md").read_text(), flags=re.M):
        match = re.match(r"([a-z][a-z0-9-]+)（候補", m[2])
        catalog.append((m[1], match[1] if match else None))
    if len(catalog) != 384:
        raise ValueError("legacy feature ID count must remain 384; extensions use separate catalog")
    matrix = {m[1]: (m[2], m[3]) for m in re.finditer(r"^\| \[([a-z0-9-]+)\]\(\.\./changes/[^)]+\) \| (P[0-3]) \| (.*?) \|$", (PLAN / "DEPENDENCY_MATRIX.md").read_text(), flags=re.M)}
    for row in graph["changes"]:
        if row["state"] == "archived":
            name = row.get("archive_dir", "")
            if not re.fullmatch(r"[a-z0-9-]+", name) or not (ROOT / "changes" / "archive" / name / "proposal.md").is_file():
                raise ValueError("archive path missing for " + row["id"])
    return graph, active, scenarios, accepted, catalog, matrix, tasks

def self_test(data):
    import copy
    graph, active, scenarios, accepted, catalog, matrix, tasks = data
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
    print(f"Plan consistency OK: {len(data[1])} changes, {len(data[2])} scenarios, {len(data[4])} legacy IDs; 7 negative controls")
    return 0

if __name__ == "__main__":
    sys.exit(main())
