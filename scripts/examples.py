"""Publish deterministic examples into a scratch directory. Acceptance is a separate action."""
import argparse
from pathlib import Path
import subprocess as sp

ROOT = Path(__file__).resolve().parents[1]
JOBS = {
    "report": "report", "mirea": "mirea", "atlas": "atlas/report",
    **{key: "profiles/" + key for key in ("course", "compact", "bachelor", "listings",
        "controls", "levels", "terms", "links", "a3", "volume", "inline", "window", "form", "groups", "cover-2026")},
    "project-2026": "profiles/cover-2026",
    "window-single": "profiles/window",
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path, help="New directory for all PDFs")
    opts = parser.parse_args()
    opts.out.mkdir(exist_ok=False, parents=True)
    for name, src in JOBS.items():
        cmd = ["typst", "compile", "--root", str(ROOT), "--creation-timestamp", "1767225600"]
        if name == "window-single":
            cmd.extend(["--input", "compact=yes"])
        if name == "project-2026":
            cmd.extend(["--input", "kind=project"])
        path = ROOT / "examples" / (src + ".typ")
        res = sp.run(cmd + [str(path), str(opts.out / (name + ".pdf"))], capture_output=True, text=True)
        if res.returncode or res.stderr.strip():
            raise SystemExit(f"{name}: {res.stderr}")
        print(name)


if __name__ == "__main__":
    main()
