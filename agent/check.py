#!/usr/bin/env python3
"""Thunderskin checker.

  python3 check.py <project>                      structure, dependencies, links
  python3 check.py <project> --confirm ID [ID…]   record that every link touching these
                                                  points was re-checked
  python3 check.py <project> --confirm-all        bootstrap only: record the current state
  python3 check.py <project> --hand-over NAME     preserve NAME's Narrative, Formal and prompt files
  python3 check.py <project> --revise NAME        unfreeze NAME for revision, allowed only before its report exists

Three layers (narrative, formal, Lean) are made of points: narrative sections, formal items,
Lean declarations. Points link to points. Each point has a signature, a hash of its content
computed here. agent/links.lock records, for each link, the signatures of both ends when the
link was last confirmed; a link whose end has changed since is stale. Standard library only.
"""
THUNDERSKIN_CHECK_VERSION = "4.0"

import argparse
import hashlib
import json
import os
import re
import sys
from pathlib import Path

KINDS = ("Def", "Std", "Lit", "Obs", "Asm", "Clm")
LEAVES = ("Std", "Lit", "Obs", "Asm")
ITEM = r"(" + "|".join(KINDS) + r")\s+([A-Za-z][A-Za-z0-9_]*)\b"
HEAD = re.compile(r"^###\s+" + ITEM)
REF = re.compile(r"@([a-z0-9_\-]+\.)?([A-Za-z][A-Za-z0-9_]*)")
FIELD = re.compile(r"^(uses|source|status|regime|proof|signature|lean|lean-status):\s*(.*)$", re.I)
TARGET = re.compile(r"^Target:\s*(.*)$", re.I)
SIG_FIELDS = ("uses", "signature", "regime", "source", "status")
LEAN_DECL = re.compile(
    r"^(?:@\[[^\]]*\]\s*)?(?:(?:noncomputable|private|protected)\s+)*"
    r"(theorem|lemma|def|abbrev|structure|class|instance)\s+([A-Za-z_][A-Za-z0-9_.']*)")

errors, warnings = [], []


def err(where, msg):
    errors.append(f"{where}: {msg}")


def warn(where, msg):
    warnings.append(f"{where}: {msg}")


def sig(text):
    return hashlib.sha1(" ".join(text.split()).encode("utf-8")).hexdigest()[:12]


def slug(text):
    return re.sub(r"[^a-z0-9]+", "-", text.lower()).strip("-")


def strip_code(text):
    return re.sub(r"```.*?```", "", text, flags=re.S)


# Obsidian links to a formal item: [[<path/>topic.formal#Kind ID — title|shown text]]
LINK = re.compile(r"\[\[([^\]|#]*)#([^\]|]+)(?:\|[^\]]*)?\]\]")
LINK_HEAD = re.compile(ITEM)
links_seen = []  # (file part, heading, where) for validation


def refs_in(text, stem, where=None):
    out = []
    text = strip_code(text)
    for m in REF.finditer(LINK.sub("", text)):
        ns = (m.group(1) or "").rstrip(".") or stem
        out.append(f"{ns}.{m.group(2)}")
    for m in LINK.finditer(text):
        base = m.group(1).rsplit("/", 1)[-1]
        h = LINK_HEAD.match(m.group(2).strip())
        if (base.endswith(".formal") or base == "") and h:
            ns = base[: -len(".formal")] if base else stem
            out.append(f"{ns}.{h.group(2)}")
            if where:
                links_seen.append((ns, m.group(2).strip(), where))
    return out


# ---------------------------------------------------------------- formal layer
def parse_formal(path):
    stem = path.name[: -len(".formal.md")]
    items, targets, cur = {}, [], None
    for ln, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        t = TARGET.match(line)
        if t and cur is None:
            targets += refs_in(t.group(1), stem)
            continue
        h = HEAD.match(line)
        if h:
            kind, iid = h.group(1), h.group(2)
            fid = f"{stem}.{iid}"
            if fid in items:
                err(f"{path.name}:{ln}", f"duplicate id {iid}")
            cur = {"kind": kind, "id": fid, "file": path.name, "line": ln, "heading": line[4:].strip(),
                   "fields": {}, "body": [], "last": None}
            items[fid] = cur
            continue
        if line.startswith("### "):
            err(f"{path.name}:{ln}", "expected a Formal item (" + ", ".join(KINDS) + ") and ID")
            cur = None
            continue
        if line.startswith("#"):
            cur = None if line.startswith(("# ", "## ")) else cur
            continue
        if cur is None:
            continue
        f = FIELD.match(line.strip())
        if f:
            key = f.group(1).lower()
            cur["fields"][key] = f.group(2)
            cur["last"] = key
        elif cur["last"] == "proof":
            cur["fields"]["proof"] += "\n" + line
        else:
            cur["body"].append(line)
    for it in items.values():
        parts = [it["kind"], it["id"]] + [f"{k}:{it['fields'].get(k, '')}" for k in SIG_FIELDS]
        if it["fields"].get("proof"):
            parts.append("proof:" + it["fields"]["proof"].strip())
        it["sig"] = sig("\n".join(parts + it["body"]))
    return stem, items, targets


# ------------------------------------------------------------- narrative layer
def narrative_points(path, prefix, stem, level_re, nested=False):
    """Sections of a markdown file, split at headings matching level_re. With nested=True the
    id is the path of headings (e.g. roadmap#narrative.open.step-4), so the same item name
    can appear in both halves of a file."""
    pts, cur_id, buf, path_ = {}, f"{prefix}#_top", [], []
    def close():
        if buf:
            if cur_id in pts:
                err(path.name, f"two sections with the same id {cur_id}; rename one")
            text = "\n".join(buf)
            pts[cur_id] = {"sig": sig(text), "refs": refs_in(text, stem, cur_id), "text": text}
    for line in path.read_text(encoding="utf-8").splitlines():
        if re.match(level_re, line):
            close()
            level = len(line) - len(line.lstrip("#"))
            name = slug(line.lstrip("#"))
            if nested:
                path_ = path_[: level - 1] + [name]
                cur_id = f"{prefix}#" + ".".join(path_)
            else:
                cur_id = f"{prefix}#{name}"
            buf = [line]
        else:
            buf.append(line)
    close()
    return pts


# ------------------------------------------------------------------ Lean layer
def lean_points(lean_dir):
    pts = {}
    files = []
    for d, sub, fs in os.walk(lean_dir):
        sub[:] = sorted(x for x in sub if not x.startswith("."))  # skip .lake (Mathlib) and the like
        files += [Path(d) / x for x in fs if x.endswith(".lean")]
    for f in sorted(files):
        lines = f.read_text(encoding="utf-8").splitlines()
        ns, starts = [], []
        for i, l in enumerate(lines):
            m = re.match(r"^namespace\s+(\S+)", l)
            if m:
                ns.append(m.group(1)); continue
            m = re.match(r"^end\s+(\S+)\s*$", l)
            if m and ns and ns[-1] == m.group(1):
                ns.pop(); continue
            m = LEAN_DECL.match(l)
            if m:
                starts.append((i, m.group(1), ".".join(ns + [m.group(2)])))
        for i, kind, name in starts:
            k = i + 1
            while k < len(lines):
                s = lines[k]
                if (LEAN_DECL.match(s) or s.strip() == "end" or
                        s.startswith(("/--", "/-!", "end ", "#", "namespace ", "section",
                                      "noncomputable section", "variable", "open "))):
                    break
                k += 1
            block = "\n".join(lines[i:k])
            # Hash the proof too, but keep dependency inference scoped to the statement.
            statement = block.split(":=", 1)[0] if kind in ("theorem", "lemma") else block
            pts[f"lean:{name}"] = {"sig": sig(block), "file": f.name, "text": statement}
    return pts


def discover_topics(root):
    """Map unique topic names to the folder holding their Narrative and Formal files."""
    topics, experiments = {}, {}
    theory = root / "theory"
    for p in sorted(theory.glob("*.md")):
        if p.name.startswith((".", "_")):
            continue
        name = p.name[:-len(".formal.md")] if p.name.endswith(".formal.md") else p.stem
        topics[name] = theory
    for d in sorted((root / "experiment").glob("*")):
        if not d.is_dir() or d.name.startswith((".", "_")):
            continue
        if d.name in topics:
            err(f"experiment/{d.name}", "duplicate topic name, already used in theory/")
            continue
        if d.name in ("prompt", "report"):
            err(f"experiment/{d.name}", "topic name conflicts with prompt.md or report.md")
            continue
        experiments[d.name] = topics[d.name] = d
    for name, folder in topics.items():
        if not re.fullmatch(r"[a-z0-9_-]+", name) or name in ("central", "roadmap"):
            err(folder.relative_to(root), f"invalid or reserved topic name {name!r}")
        for suffix in (".md", ".formal.md"):
            path = folder / (name + suffix)
            if not path.is_file():
                err(path.relative_to(root), "missing topic file")
    return topics, experiments


def design_files(folder):
    return (folder / (folder.name + ".md"), folder / (folder.name + ".formal.md"), folder / "prompt.md")


def check_deliverables(folder, targets):
    """Check ID coverage only. The meaning of the instructions and results needs review."""
    for filename, problem in (("prompt.md", err), ("report.md", warn)):
        path = folder / filename
        if filename == "report.md" and not path.exists():
            continue
        where = f"experiment/{folder.name}/{filename}"
        if not path.is_file():
            problem(where, "missing file")
            continue
        text = path.read_text(encoding="utf-8")
        if not text.strip():
            problem(where, "empty file")
            continue
        for target in targets:
            topic, iid = target.split(".", 1)
            pattern = rf"(?<![\w.])(?:{re.escape(topic)}\.)?{re.escape(iid)}\b"
            if not re.search(pattern, text):
                problem(where, f"missing target ID {target}")


def save_lock(path, lock):
    path.parent.mkdir(exist_ok=True)
    lock["version"] = 2
    tmp = path.with_suffix(".lock.tmp")
    tmp.write_text(json.dumps(lock, indent=1, sort_keys=True, ensure_ascii=False) + "\n", encoding="utf-8")
    tmp.replace(path)


# ---------------------------------------------------------------------- main
def main(root, confirm_ids=None, confirm_all=False, hand_over=None, revise=None):
    errors.clear(); warnings.clear(); links_seen.clear()
    root = Path(root)
    topics, experiments = discover_topics(root)
    items, targets = {}, []
    for name, folder in topics.items():
        p = folder / f"{name}.formal.md"
        if not p.is_file():
            continue
        _, its, tg = parse_formal(p)
        if not tg:
            err(p.name, "needs a 'Target:' line with at least one ID before the first item")
        for t in tg:
            if t not in its:
                err(p.name, f"unknown local target @{t}")
        items.update(its)
        targets.extend(tg)
        if name in experiments:
            check_deliverables(folder, tg)

    # ---- formal items
    for fid, it in items.items():
        where = f"{it['file']}:{it['line']} {fid}"
        stem = fid.split(".")[0]
        f = it["fields"]
        uses = refs_in(f.get("uses", ""), stem)
        it["uses"] = uses
        text = "\n".join(it["body"]) + "\n" + "\n".join(
            v for k, v in f.items() if k not in ("uses", "lean", "lean-status"))
        for r in refs_in(text, stem):
            if r not in items:
                err(where, f"reference to unknown id @{r}")
            elif r not in uses:
                err(where, f"@{r} is used but not listed in 'uses:'")
        for r in uses:
            if r not in items:
                err(where, f"'uses:' lists unknown id @{r}")
        k = it["kind"]
        if k in ("Lit", "Std", "Obs") and not f.get("source"):
            err(where, f"{k} needs 'source:'")
        if k == "Lit" and f.get("status", "").strip() not in ("V", "S"):
            err(where, "Lit needs 'status: V' (verified against the source) or 'status: S' (not checked)")
        if k == "Obs" and f.get("status", "").strip() not in ("checked", "report"):
            err(where, "Obs needs 'status: checked' (against artefacts) or 'status: report'")
        if k == "Asm" and not f.get("regime"):
            err(where, "Asm needs 'regime:' (where it is expected to hold, stated formally)")
        if k == "Clm":
            pr = f.get("proof", "").strip()
            if not pr:
                err(where, "Clm needs 'proof:' (or 'proof: open' for a conjecture)")
            if not uses and pr.lower() != "open":
                warn(where, "Clm with empty 'uses:'")
        it["lean"] = re.findall(r"\b[A-Z][A-Za-z0-9_]*(?:\.[A-Za-z0-9_']+)+", f.get("lean", ""))
        if f.get("lean") is not None:
            st = f.get("lean-status", "").strip().lower()
            if not (st.startswith("full") or st.startswith("partial")):
                err(where, "an item with 'lean:' needs 'lean-status: full' or 'lean-status: partial (what is missing)'")
        if re.search(r"\\approx|≈|to first order", text) and k in ("Def", "Clm"):
            if not any(items.get(u, {}).get("kind") == "Asm" for u in uses) and "bound" not in text.lower():
                warn(where, "approximation without an explicit bound or an Asm in 'uses:'")

    # ---- cycles and closures
    state, closure = {}, {}

    def visit(fid, stack):
        if state.get(fid) == 1:
            err(fid, "dependency cycle: " + " -> ".join(stack + [fid]))
            return set()
        if state.get(fid) == 2:
            return closure[fid]
        state[fid] = 1
        it = items[fid]
        out = {fid} if it["kind"] in LEAVES else set()
        if it["kind"] == "Clm" and it["fields"].get("proof", "").strip().lower() == "open":
            out.add(fid)
        for u in it["uses"]:
            if u in items:
                grounds = visit(u, stack + [fid])
                if it["kind"] not in LEAVES:
                    out |= grounds
        state[fid] = 2
        closure[fid] = out
        return out

    for fid in items:
        visit(fid, [])

    # ---- narrative points
    npoints = {}
    for s, folder in topics.items():
        p = folder / f"{s}.md"
        if p.is_file():
            npoints.update(narrative_points(p, s, s, r"^## "))
    for name in ("central", "roadmap"):
        p = root / f"{name}.md"
        if p.exists():
            npoints.update(narrative_points(p, name, "?", r"^#{1,3} ", nested=True))
        else:
            err(f"{name}.md", "missing")
    heads = {(fid.split(".")[0], it["heading"]) for fid, it in items.items()}
    for ns, head, where in links_seen:
        if (ns, head) not in heads:
            err(where, f"link to '{head}' matches no formal item heading (renamed?)")
    for pid, pt in npoints.items():
        for r in pt["refs"]:
            if r.startswith("?."):
                err(pid, f"@{r[2:]} must be written with its topic, e.g. @meaning.{r[2:]}")
            elif r not in items:
                err(pid, f"cites unknown id @{r}")
    for s in topics:
        cited = {r for pid, pt in npoints.items() if pid.startswith(s + "#") for r in pt["refs"]}
        for fid, it in items.items():
            if fid.split(".")[0] == s and (fid in targets or it["kind"] == "Asm") and fid not in cited:
                err(f"{s}.md", f"{it['kind']} @{fid} has no narrative reading (cite it)")

    # every flag the checker raises has a decision: the item is linked from the roadmap's
    # Formal half (Open or Later)
    planned = {r for pid, pt in npoints.items() if pid.startswith("roadmap#formal.") for r in pt["refs"]}
    for fid, it in items.items():
        f = it["fields"]
        flag = None
        if it["kind"] == "Lit" and f.get("status", "").strip() == "S":
            flag = "literature not checked against its source"
        elif it["kind"] == "Obs" and f.get("status", "").strip() == "report":
            flag = "observation taken from a report"
        elif it["kind"] == "Clm" and f.get("proof", "").strip().lower() == "open":
            flag = "open claim"
        elif f.get("lean-status", "").strip().lower().startswith("partial"):
            flag = "only partly machine-checked"
        if flag and fid not in planned:
            err(f"{it['file']}:{it['line']} {fid}", f"{flag}, and no roadmap item (Formal half) links it")
    # every item of the roadmap's Formal half has a Narrative twin (not the reverse: work with
    # no formal content yet lives only in the Narrative half)
    for pid in npoints:
        if pid.startswith("roadmap#formal.") and pid.count(".") >= 2:
            twin = "roadmap#narrative." + pid[len("roadmap#formal."):]
            if twin not in npoints:
                err("roadmap.md", f"formal item {pid} has no narrative item of the same name")
    for name in ("central", "roadmap"):
        f = root / f"{name}.md"
        if f.exists():
            heads = [l.strip().lower() for l in f.read_text(encoding="utf-8").splitlines() if l.startswith("# ")]
            for h in ("# narrative", "# formal"):
                if h not in heads:
                    err(f"{name}.md", f"needs a '{h[2:].title()}' half ('{h}' heading)")

    # ---- log: frozen history; references to removed ids are only warnings
    log = root / "agent" / "log.md"
    if log.exists():
        txt = log.read_text(encoding="utf-8")
        cut = re.split(r"^# Archive", txt, maxsplit=1, flags=re.M)[0]
        for ent in re.split(r"^(?=## )", cut, flags=re.M):
            if not ent.startswith("## "):
                continue
            title = ent.splitlines()[0][3:]
            if not re.search(r"^Formal:", ent, re.M) or not re.search(r"^Narrative:", ent, re.M):
                err("agent/log.md", f"entry '{title[:60]}' needs 'Formal:' and 'Narrative:' parts (or move it under '# Archive')")
        for r in set(refs_in(txt, "?")):
            if not r.startswith("?.") and r not in items:
                warn("agent/log.md", f"cites @{r}, which no longer exists (history; fine if intended)")
    else:
        err("agent/log.md", "missing")

    # ---- Lean layer
    lean_dir = root / "formal"
    lpoints = lean_points(lean_dir) if lean_dir.is_dir() else {}
    for fid, it in items.items():
        for n in it["lean"]:
            if f"lean:{n}" not in lpoints:
                err(f"{it['file']}:{it['line']} {fid}", f"Lean declaration {n} not found under formal/")

    # ---- points, links, signatures
    points = {fid: it["sig"] for fid, it in items.items()}
    points.update({pid: pt["sig"] for pid, pt in npoints.items()})
    points.update({pid: pt["sig"] for pid, pt in lpoints.items()})
    links = []  # (src, dst, type)
    for fid, it in items.items():
        links += [(fid, u, "uses") for u in it["uses"] if u in items]
        links += [(fid, f"lean:{n}", "lean") for n in it["lean"] if f"lean:{n}" in lpoints]
    for pid, pt in npoints.items():
        links += [(pid, r, "cites") for r in sorted(set(pt["refs"])) if r in items]
    # Lean-internal: a declaration whose statement mentions another project declaration (matched
    # on the last name component, so dot notation such as `R.Valid` counts). Conservative: a
    # false match only asks for one extra re-check.
    by_last = {}
    for lid in lpoints:
        by_last.setdefault(lid.rsplit(".", 1)[-1], []).append(lid)
    for lid, pt in lpoints.items():
        toks = set(re.findall(r"[A-Za-z_][A-Za-z0-9_']*", pt["text"]))
        for t in toks:
            for other in by_last.get(t, []):
                if other != lid:
                    links.append((lid, other, "lean-uses"))

    lock_path = root / "agent" / "links.lock"
    lock = json.loads(lock_path.read_text(encoding="utf-8")) if lock_path.exists() else {}
    recorded = lock.get("links", {})
    stale = []
    for src, dst, typ in links:
        key = f"{src}|{dst}"
        rec = recorded.get(key)
        if rec is None:
            stale.append((src, dst, typ, "new"))
        else:
            ch = [side for side, p in (("src", src), ("dst", dst)) if rec.get(side) != points[p]]
            if ch:
                stale.append((src, dst, typ, "+".join(ch)))

    # Keep the actual handover, including titles, formatting and instructions. The
    # ordinary signatures above still track dependencies after a report arrives.
    handovers = lock.setdefault("handovers", {})
    if lock.get("frozen"):
        warn("agent/links.lock", "retained legacy item hashes are not full design handovers")
    if revise is not None or hand_over is not None:
        name = revise if revise is not None else hand_over
        if name not in experiments:
            print(f"no experiment named {name}")
            return 1
        if (experiments[name] / "report.md").exists():
            print(f"{name} already has a report. Use a new design for a new run.")
            return 1
        if revise:
            if name not in handovers:
                print(f"{name} has no handover to revise")
                return 1
            del handovers[name]
            save_lock(lock_path, lock)
            print(f"{name} reopened. Log the revision and hand it over again after review.")
            return main(root)
    for name, snapshot in handovers.items():
        if name not in experiments:
            err(f"experiment/{name}", "handed-over design missing")
            continue
        for path in design_files(experiments[name]):
            if not path.is_file() or path.read_bytes().decode("utf-8") != snapshot.get(path.name):
                err(path.relative_to(root), "changed after handover. Restore the original or revise before a report exists.")
    if hand_over:
        if errors or stale:
            err(hand_over, "handover requires a clean check and coherent links")
        else:
            handovers[hand_over] = {p.name: p.read_bytes().decode("utf-8")
                                    for p in design_files(experiments[hand_over])}
            save_lock(lock_path, lock)
            print(f"handed over {hand_over}: preserved the Narrative, Formal and prompt files")

    # ---- confirmation
    if (confirm_ids or confirm_all) and not errors:
        ids = set(points) if confirm_all else set(confirm_ids)
        unknown = [i for i in ids if i not in points]
        if unknown:
            print("unknown point ids: " + ", ".join(sorted(unknown)))
            return 1
        newrec = {}
        for s, d, _ in links:
            key = f"{s}|{d}"
            if s in ids or d in ids:
                newrec[key] = {"src": points[s], "dst": points[d]}
            elif key in recorded:
                newrec[key] = recorded[key]
        lock["links"] = newrec
        save_lock(lock_path, lock)
        print(f"confirmed links touching {len(ids)} point(s); lock has {len(newrec)} link(s)")
        return main(root)
    if (confirm_ids or confirm_all) and errors:
        print("not confirming: fix the errors first")

    # ---- report
    print(f"thunderskin check {THUNDERSKIN_CHECK_VERSION}: {len(items)} formal items, "
          f"{len(npoints)} narrative points, {len(lpoints)} Lean declarations, {len(links)} links")
    for t in targets:
        if t in items:
            leaves = sorted(closure[t])
            print(f"\nTarget @{t} rests on:" + ("" if leaves else " definitions only"))
            for kind in ("Asm", "Obs", "Lit", "Std", "Clm"):
                xs = [x for x in leaves if items[x]["kind"] == kind]
                if xs:
                    print(f"  {'open claims' if kind == 'Clm' else kind}: " + ", ".join(xs))
            uns = [x for x in leaves if items[x]["kind"] == "Lit" and items[x]["fields"].get("status", "").strip() == "S"]
            rep = [x for x in leaves if items[x]["kind"] == "Obs" and items[x]["fields"].get("status", "").strip() == "report"]
            if uns:
                print("  ! unverified literature: " + ", ".join(uns))
            if rep:
                print("  ! observations not re-checked against artefacts: " + ", ".join(rep))
    partial = [fid for fid, it in items.items() if it["fields"].get("lean-status", "").strip().lower().startswith("partial")]
    if partial:
        print("\nPartially machine-checked: " + ", ".join(partial))
    if stale:
        print(f"\n{len(stale)} stale link(s). Re-check each point below, then confirm it "
              "(--confirm ID); confirming a point records every link touching it.")
        changed = sorted({p for s_, d, _, why in stale for p, side in ((s_, "src"), (d, "dst"))
                          if side in why})
        if changed:
            print("  changed since last confirmed (check each against its own links and sources): "
                  + ", ".join(changed))
        groups = {}
        for s_, d, typ, why in stale:
            groups.setdefault(s_, []).append((typ, d, why))
        def what(pid):
            if pid in items:
                k = items[pid]["kind"]
                return {"Clm": "re-derive its proof", "Def": "check it is still well-formed",
                        "Asm": "check its regime and evidence"}.get(k, "check it against its source")
            if pid.startswith("lean:"):
                return "check its statement still means what the formal items linked to it claim"
            return "re-read it"
        for s_ in sorted(groups):
            g = groups[s_]
            mark = "itself changed; " if any("src" in w for _, _, w in g) else ""
            print(f"  - {s_}: {what(s_)} ({mark}links:)")
            for typ, d, why in sorted(g):
                tag = {"uses": "uses", "cites": "cites", "lean": "Lean", "lean-uses": "Lean uses"}[typ]
                note = "new link" if why == "new" else ("changed" if "dst" in why else "unchanged")
                print(f"      {tag} {d} [{note}]")
    if warnings:
        print(f"\n{len(warnings)} warning(s):")
        for w in warnings:
            print("  - " + w)
    if errors:
        print(f"\n{len(errors)} error(s):")
        for e in errors:
            print("  - " + e)
        return 1
    print("\nOK: no errors." + (" Links coherent." if not stale else f" {len(stale)} stale link(s) to re-check."))
    return 0


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Check a Thunderskin project.")
    parser.add_argument("root", nargs="?", default=".")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--revise", metavar="NAME")
    mode.add_argument("--hand-over", metavar="NAME")
    mode.add_argument("--confirm-all", action="store_true")
    mode.add_argument("--confirm", nargs="+", dest="confirm_ids", metavar="ID")
    sys.exit(main(**vars(parser.parse_args())))
