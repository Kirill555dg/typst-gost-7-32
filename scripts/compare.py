"""Compare a complete candidate batch with the approved PDFs. No automatic updates."""
from pathlib import Path
import argparse
import json
import subprocess as sp
from examples import JOBS, ROOT


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("out", type=Path)
    args = parser.parse_args()
    args.out.mkdir(exist_ok=False, parents=True)
    names = {name + ".pdf" for name in JOBS}
    golden = ROOT / "docs" / "_files"
    for folder in (args.candidate, golden):
        if {path.name for path in folder.glob("*.pdf")} != names:
            parser.error(f"Unexpected set of PDFs in {folder}")
    changed = {}
    for filename in sorted(names):
        out = args.out / Path(filename).stem
        result = sp.run(["typst-office", "diff", str(golden / filename),
                         str(args.candidate / filename), str(out)], stdout=sp.DEVNULL)
        if result.returncode not in (0, 1):
            parser.error(f"Could not compare {filename}")
        if result.returncode:
            changed[filename] = json.loads((out / "report.json").read_text())["summary"]
            print(filename, out / "index.html")
    print(f"Compared {len(names)}, changed {len(changed)}")
    (args.out / "changes.json").write_text(json.dumps(changed, indent=2))
    return int(bool(changed))


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except OSError as error:
        print(f"Cannot run comparison: {error}")
        raise SystemExit(2) from error
