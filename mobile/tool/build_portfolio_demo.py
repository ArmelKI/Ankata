"""Build the Ankata demonstration without the app's production plugins."""
import argparse
from pathlib import Path
from shutil import copy2, copytree
import subprocess
import sys
import tempfile

cli = argparse.ArgumentParser()
cli.add_argument("target", type=Path)
cli.add_argument("--flutter", default="flutter")
cli.add_argument("--base", default="/Mon_Portfolio/ankata/")
args = cli.parse_args()
mobile = Path(__file__).resolve().parents[1]
template = mobile / "tool" / "portfolio-demo"

with tempfile.TemporaryDirectory(prefix="ankata-demo-build-") as scratch:
    work = Path(scratch)
    copy2(template / "pubspec.yaml", work / "pubspec.yaml")
    copytree(mobile / "lib", work / "lib")
    copytree(mobile / "web", work / "web")
    copytree(template / "fonts", work / "assets" / "demo_fonts")
    subprocess.run(
        [args.flutter, "build", "web", "--target", "lib/demo_main.dart",
         "--base-href", args.base, "--no-web-resources-cdn", "--no-wasm-dry-run"],
        cwd=work, check=True,
    )
    subprocess.run(
        [sys.executable, str(mobile / "tool" / "prepare_portfolio_demo.py"),
         str(args.target), "--base", args.base, "--build", str(work / "build" / "web")],
        check=True,
    )
