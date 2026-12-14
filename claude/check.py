#!/usr/bin/env python3
"""Thunderskin checker.

  python3 check.py <project>                      structure, dependencies, links
  python3 check.py <project> --confirm ID [ID…]   record that every link touching these
                                                  points was re-checked
  python3 check.py <project> --confirm-all        bootstrap only: record the current state
  python3 check.py <project> --hand-over NAME     freeze experiment NAME's predictions, gates and calibrations
  python3 check.py <project> --revise NAME        unfreeze NAME for revision, allowed only before its report exists

Three layers (narrative, formal, Lean) are made of points: narrative sections, formal items,
Lean declarations. Points link to points. Each point has a signature, a hash of its content
computed here. claude/links.lock records, for each link, the signatures of both ends when the
link was last confirmed; a link whose end has changed since is stale. Standard library only.
"""
THUNDERSKIN_CHECK_VERSION = "3.1"

import hashlib
import json
import os
import re
import sys
from pathlib import Path

KINDS = ("Def", "Std", "Lit", "Obs", "Asm", "Clm")
EXP_KINDS = ("Set", "Est", "Cal", "Gate", "Pred", "Dec")  # experiment files only
LEAVES = ("Std", "Lit", "Obs", "Asm", "Set")
HEAD = re.compile(r"^###\s+(Def|Std|Lit|Obs|Asm|Clm|Set|Est|Cal|Gate|Pred|Dec)\s+([A-Za-z][A-Za-z0-9_]*)\b(.*)$")
REF = re.compile(r"@([a-z0-9_\-]+\.)?([A-Za-z][A-Za-z0-9_]*)")
FIELD = re.compile(r"^(uses|source|status|regime|proof|signature|lean|lean-status|hypothesis|null|noise|pass|then|bias|known|stage):\s*(.*)$", re.I)
TARGET = re.compile(r"^Target:\s*(.*)$", re.I)
STAGES = re.compile(r"^Stages:\s*(.*)$", re.I)
stage_orders = {}  # experiment stem -> list of stage names
SIG_FIELDS = ("uses", "signature", "regime", "source", "status", "hypothesis", "null", "noise", "pass", "then", "bias", "known")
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
LINK_HEAD = re.compile(r"^(Def|Std|Lit|Obs|Asm|Clm|Set|Est|Cal|Gate|Pred|Dec)\s+([A-Za-z][A-Za-z0-9_]*)\b")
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
        st = STAGES.match(line)
        if st and cur is None:
            stage_orders[stem] = [x.strip() for x in st.group(1).split(",") if x.strip()]
            continue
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
        parts = [it["kind"], it["id"]] + [f"{k}:{it['fields'].get(k, '')}" for k in SIG_FIELDS[:5]]
        parts += [f"{k}:{it['fields'][k]}" for k in SIG_FIELDS[5:] if it["fields"].get(k)]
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
            if kind in ("theorem", "lemma"):
                block = block.split(":=", 1)[0]
            pts[f"lean:{name}"] = {"sig": sig(block), "file": f.name, "text": block}
    return pts


# ---------------------------------------------------------------------- main
def main(root, confirm_ids=None, confirm_all=False, hand_over=None, revise=None):
    errors.clear(); warnings.clear(); links_seen.clear(); stage_orders.clear()
    root = Path(root)
    theory = root / "theory"
    formal_files = sorted(theory.glob("*.formal.md")) if theory.is_dir() else []
    items, targets, stems = {}, [], set()
    for p in formal_files:
        stem, its, tg = parse_formal(p)
        stems.add(stem)
        for k, v in its.items():
            if k in items:
                err(p.name, f"id {k} also defined in {items[k]['file']}")
            items[k] = v
        if not tg:
            err(p.name, "no 'Target:' line before the first item")
        targets += tg
    exp_dir = root / "experiment"
    experiments = {}
    if exp_dir.is_dir():
        for d in sorted(x for x in exp_dir.iterdir() if x.is_dir() and not x.name.startswith((".", "_"))):
            f = d / f"{d.name}.formal.md"
            if not f.exists():
                err(f"experiment/{d.name}", f"needs {d.name}.formal.md")
                continue
            stem, its, _ = parse_formal(f)
            experiments[stem] = d
            for k, v in its.items():
                if v["kind"] not in EXP_KINDS:
                    err(f"{f.name}:{v['line']} {k}", "theory kinds (Def, Clm, ...) belong in theory/: an experiment adds no theory")
                if k in items:
                    err(f.name, f"id {k} also defined in {items[k]['file']}")
                items[k] = v
            if not (d / "prompt.md").exists():
                err(f"experiment/{d.name}", "needs prompt.md")
    # a finished experiment (report saved) is history: rules added later do not apply to it
    finished_early = {stem for stem, d in experiments.items() if (d / "report" / "report.md").exists()}

    if theory.is_dir():
        for p in theory.glob("*.md"):
            if p.name.endswith(".formal.md") or p.name.startswith("_"):
                continue
            if p.stem not in stems:
                err(p.name, "narrative file has no formal twin (<topic>.formal.md)")
        for s in stems:
            if not (theory / f"{s}.md").exists():
                err(f"{s}.formal.md", "formal file has no narrative twin (<topic>.md)")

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
        if k in EXP_KINDS and stem in finished_early:
            it["lean"] = []
            continue
        if k == "Est":
            if not uses:
                err(where, "Est must cite the theory quantity it estimates in 'uses:'")
            if not f.get("bias") or not f.get("noise"):
                err(where, "Est needs 'bias:' and 'noise:' (derived under this run's sampling, or citing a measurement)")
        if k == "Cal" and (not f.get("known") or not f.get("pass")):
            err(where, "Cal needs 'known:' (the true value and why) and 'pass:'")
        if k == "Gate":
            if not any(items.get(u, {}).get("kind") == "Asm" for u in uses):
                err(where, "Gate must list the assumption it tests (an Asm) in 'uses:'")
            if not f.get("pass"):
                err(where, "Gate needs 'pass:' (the criterion)")
        if k == "Pred":
            if f.get("status", "").strip() != "guess" and not all(f.get(x) for x in ("hypothesis", "null", "noise")):
                err(where, "Pred needs 'hypothesis:', 'null:' and 'noise:' (what the statistic returns in each case), or 'status: guess'")
        if k == "Dec" and not f.get("then"):
            err(where, "Dec needs 'then:' (what we do after this outcome)")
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
        if it["kind"] not in LEAVES:
            for u in it.get("uses", []):
                if u in items:
                    out |= visit(u, stack + [fid])
        state[fid] = 2
        closure[fid] = out
        return out

    for fid in items:
        visit(fid, [])
    for t in targets:
        if t not in items:
            err("Target", f"unknown target @{t}")

    # ---- narrative points (theory narratives, spine, roadmap)
    npoints = {}
    for s in stems:
        p = theory / f"{s}.md"
        if p.exists():
            npoints.update(narrative_points(p, s, s, r"^## "))
    for name in ("spine", "roadmap"):
        p = root / f"{name}.md"
        if p.exists():
            npoints.update(narrative_points(p, name, "?", r"^#{1,3} ", nested=True))
        else:
            err(f"{name}.md", "missing")
    for stem, d in experiments.items():
        p = d / "prompt.md"
        if p.exists():
            npoints.update(narrative_points(p, f"{stem}.prompt", stem, r"^## "))
        # the prompt runs where the project is not visible: it must carry every design item in full
        norm = lambda t: " ".join(t.split())
        ptext = norm(p.read_text(encoding="utf-8")) if p.exists() else ""
        design = (d / f"{stem}.formal.md").read_text(encoding="utf-8")
        for block in re.findall(r"(^### .*?)(?=^### |\Z)", design, re.S | re.M):
            if norm(block) not in ptext:
                err(f"experiment/{stem}/prompt.md", "does not carry design item '" + block.splitlines()[0][4:]
                    + "' in full (the prompt must be self-contained)")
        cited = {r for pid, pt in npoints.items() if pid.startswith(f"{stem}.prompt#") for r in pt["refs"]}
        for fid, it in items.items():
            if fid.split(".")[0] == stem and it["kind"] in ("Pred", "Gate", "Cal") and fid not in cited:
                err(f"experiment/{stem}/prompt.md", f"{it['kind']} @{fid} is not linked from the prompt")
        mine = {fid: it for fid, it in items.items() if fid.split(".")[0] == stem}
        calibrated = {u for it in mine.values() if it["kind"] == "Cal" for u in it.get("uses", [])}
        needed = {u for it in mine.values() if it["kind"] in ("Pred", "Gate") for u in it.get("uses", [])
                  if items.get(u, {}).get("kind") == "Est"}
        if stem not in finished_early:
            for u in sorted(needed - calibrated):
                err(f"experiment/{stem}", f"Est @{u} is used by a Gate or Pred but no Cal calibrates it")
            # stages: nothing may depend on an item from a later stage; calibrations sit in the first stage
            order = stage_orders.get(stem)
            if not order:
                err(f"experiment/{stem}", "needs a 'Stages:' line (the run's stages, in order) before the first item")
            else:
                rank = {n: i for i, n in enumerate(order)}
                for fid, it in mine.items():
                    sname = it["fields"].get("stage", "").strip()
                    if sname not in rank:
                        err(f"{it['file']}:{it['line']} {fid}", f"needs 'stage:' naming one of: {', '.join(order)}")
                        continue
                    if it["kind"] == "Cal" and rank[sname] != 0:
                        err(f"{it['file']}:{it['line']} {fid}", f"a Cal belongs to the first stage ({order[0]})")
                    for u in it.get("uses", []):
                        us = items.get(u, {}).get("fields", {}).get("stage", "").strip()
                        if u in mine and us in rank and rank[us] > rank[sname]:
                            err(f"{it['file']}:{it['line']} {fid}",
                                f"stage '{sname}' uses @{u} from the later stage '{us}'")
                # numbers that decide something must cite what they are measured against
                for fid, it in mine.items():
                    for fld in ("pass", "then"):
                        v = it["fields"].get(fld, "")
                        if re.search(r"\d", v) and not REF.search(v):
                            err(f"{it['file']}:{it['line']} {fid}",
                                f"numbers in '{fld}:' must cite the estimate, setting or item they rest on")
    heads = {it["heading"] for it in items.values()}
    for ns, head, where in links_seen:
        if head not in heads:
            err(where, f"link to '{head}' matches no formal item heading (renamed?)")
    for pid, pt in npoints.items():
        stem = pid.split("#")[0]
        for r in pt["refs"]:
            if r.startswith("?."):
                err(pid, f"@{r[2:]} must be written with its topic, e.g. @meaning.{r[2:]}")
            elif r not in items:
                err(pid, f"cites unknown id @{r}")
    for s in stems:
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
    for name in ("spine", "roadmap"):
        f = root / f"{name}.md"
        if f.exists():
            heads = [l.strip().lower() for l in f.read_text(encoding="utf-8").splitlines() if l.startswith("# ")]
            for h in ("# narrative", "# formal"):
                if h not in heads:
                    err(f"{name}.md", f"needs a '{h[2:].title()}' half ('{h}' heading)")

    # ---- log: frozen history; references to removed ids are only warnings
    log = root / "log.md"
    if log.exists():
        txt = log.read_text(encoding="utf-8")
        cut = re.split(r"^# Archive", txt, maxsplit=1, flags=re.M)[0]
        for ent in re.split(r"^(?=## )", cut, flags=re.M):
            if not ent.startswith("## "):
                continue
            title = ent.splitlines()[0][3:]
            if not re.search(r"^Formal:", ent, re.M) or not re.search(r"^Narrative:", ent, re.M):
                err("log.md", f"entry '{title[:60]}' needs 'Formal:' and 'Narrative:' parts (or move it under '# Archive')")
        for r in set(refs_in(txt, "?")):
            if not r.startswith("?.") and r not in items:
                warn("log.md", f"cites @{r}, which no longer exists (history; fine if intended)")
    else:
        err("log.md", "missing")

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

    lock_path = root / "claude" / "links.lock"
    lock = json.loads(lock_path.read_text()) if lock_path.exists() else {"links": {}}
    recorded = lock.get("links", {})
    # a finished experiment (its report saved) is history, like the log: its links are not re-checked
    finished = {stem for stem, d in experiments.items() if (d / "report" / "report.md").exists()}
    def historic(pid):
        return pid.split("#")[0].split(".")[0] in finished
    stale = []
    for src, dst, typ in links:
        if historic(src):
            continue
        key = f"{src}|{dst}"
        rec = recorded.get(key)
        if rec is None:
            stale.append((src, dst, typ, "new"))
        else:
            ch = [side for side, p in (("src", src), ("dst", dst)) if rec.get(side) != points[p]]
            if ch:
                stale.append((src, dst, typ, "+".join(ch)))

    # ---- predictions and gates frozen at hand-over
    frozen = lock.get("frozen", {})
    if revise:
        if revise not in experiments:
            print(f"no experiment named {revise}"); return 1
        if revise in finished:
            print(f"{revise} has a report: it is history; write a new design instead"); return 1
        frozen = {k: v for k, v in frozen.items() if k.split(".")[0] != revise}
        lock["frozen"] = frozen
        lock_path.write_text(json.dumps(lock, indent=1, sort_keys=True))
        print(f"{revise} unfrozen for revision (no report exists); log the revision, then hand it over again")
        return main(root)
    for fid, fsig in frozen.items():
        if fid not in items:
            err(fid, "frozen at hand-over, but no longer exists")
        elif items[fid]["sig"] != fsig:
            err(f"{items[fid]['file']}:{items[fid]['line']} {fid}",
                "changed after the experiment was handed over (post-hoc edit); restore it, or record a new design")
    if hand_over:
        if hand_over not in experiments:
            print(f"no experiment named {hand_over}"); return 1
        if errors or stale:
            print("not handing over: the check must be green with links coherent first")
        else:
            frozen = {k: v for k, v in frozen.items() if k.split(".")[0] != hand_over}
            for fid, it in items.items():
                if fid.split(".")[0] == hand_over and it["kind"] in ("Pred", "Gate", "Cal"):
                    frozen[fid] = it["sig"]
            lock["frozen"] = frozen
            lock_path.parent.mkdir(exist_ok=True)
            lock_path.write_text(json.dumps(lock, indent=1, sort_keys=True))
            print(f"handed over {hand_over}: its predictions, gates and calibrations are frozen")

    # ---- confirmation
    if (confirm_ids or confirm_all) and not errors:
        ids = set(points) if confirm_all else set(confirm_ids)
        unknown = [i for i in ids if i not in points]
        if unknown:
            print("unknown point ids: " + ", ".join(sorted(unknown)))
            return 1
        newrec = {}
        current = {f"{s}|{d}" for s, d, _ in links}
        for s, d, _ in links:
            key = f"{s}|{d}"
            if s in ids or d in ids:
                newrec[key] = {"src": points[s], "dst": points[d]}
            elif key in recorded:
                newrec[key] = recorded[key]
        lock_path.parent.mkdir(exist_ok=True)
        lock_path.write_text(json.dumps({"version": 1, "links": newrec, "frozen": lock.get("frozen", {})},
                                        indent=1, sort_keys=True))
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
                        "Asm": "check it is still well-formed and its bridge still holds",
                        "Set": "check the choice still fits what it feeds",
                        "Est": "check it still estimates the quantity it cites",
                        "Gate": "check it still tests the assumption it cites",
                        "Cal": "check the known answer still holds",
                        "Pred": "re-derive the prediction",
                        "Dec": "check the outcome and the action still fit"}.get(
                        k, "check it against its source")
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
    args = sys.argv[1:]
    root = args[0] if args and not args[0].startswith("--") else "."
    if "--revise" in args:
        sys.exit(main(root, revise=args[args.index("--revise") + 1]))
    if "--hand-over" in args:
        sys.exit(main(root, hand_over=args[args.index("--hand-over") + 1]))
    if "--confirm-all" in args:
        sys.exit(main(root, confirm_all=True))
    if "--confirm" in args:
        sys.exit(main(root, confirm_ids=args[args.index("--confirm") + 1:]))
    sys.exit(main(root))
