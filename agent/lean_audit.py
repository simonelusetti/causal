#!/usr/bin/env python3
"""Link the formal layer to the Lean layer (Lean project in <project>/formal, library `Formal`).

  python3 lean_audit.py write <project>   regenerate formal/Audit.lean from the `lean:` fields
  python3 lean_audit.py check <project>   read formal/build.log; report, per formal item, whether
                                          every named declaration compiled and rests only on
                                          Lean's standard axioms (propext, Classical.choice,
                                          Quot.sound)
"""
import re, sys
from pathlib import Path

STD = {"propext", "Classical.choice", "Quot.sound"}
NAME = re.compile(r"\b[A-Z][A-Za-z0-9_]*(?:\.[A-Za-z0-9_']+)+")

def lean_fields(root):
    out = {}
    files = sorted((root / "theory").glob("*.formal.md"))
    files.extend(d / (d.name + ".formal.md") for d in sorted((root / "experiment").glob("*"))
                 if d.is_dir() and not d.name.startswith((".", "_")))
    seen = set()
    for p in files:
        if p.name.startswith((".", "_")):
            continue
        if not p.is_file():
            raise SystemExit(f"lean audit: missing topic file {p}")
        stem = p.name[:-len(".formal.md")]
        if stem in seen:
            raise SystemExit(f"lean audit: duplicate topic name {stem}")
        seen.add(stem)
        cur = None
        for line in p.read_text(encoding="utf-8").splitlines():
            h = re.match(r"^###\s+\w+\s+(\w+)", line)
            if h:
                cur = f"{stem}.{h.group(1)}"; continue
            if cur and line.strip().lower().startswith("lean:"):
                out[cur] = NAME.findall(line.split(":", 1)[1])
    return out

def write(root):
    names = sorted({n for ns in lean_fields(root).values() for n in ns})
    text = "import Formal\n\n" + "".join(f"#print axioms {n}\n" for n in names)
    (root / "formal" / "Audit.lean").write_text(text, encoding="utf-8")
    print(f"Audit.lean: {len(names)} declarations")
    return 0

def check(root):
    log = (root / "formal" / "build.log").read_text(encoding="utf-8")
    if "=== lake build exit=0" not in log:
        print("lean audit: the last build failed; see formal/build.log"); return 1
    ax = {m.group(1): {a.strip() for a in m.group(2).split(",") if a.strip()}
          for m in re.finditer(r"'([^']+)' depends on axioms: \[([^\]]*)\]", log)}
    ax.update({m.group(1): set() for m in re.finditer(r"'([^']+)' does not depend on any axioms", log)})
    bad = 0
    for item, names in lean_fields(root).items():
        for n in names:
            if n not in ax:
                print(f"  ! {item}: {n} not in the audit (not built, or Audit.lean is out of date)"); bad += 1
            elif not ax[n] <= STD:
                print(f"  ! {item}: {n} rests on {sorted(ax[n] - STD)}"); bad += 1
    print("lean audit:", "OK" if bad == 0 else f"{bad} problem(s)")
    return 1 if bad else 0

if __name__ == "__main__":
    cmd, root = sys.argv[1], Path(sys.argv[2] if len(sys.argv) > 2 else ".")
    sys.exit(write(root) if cmd == "write" else check(root))
