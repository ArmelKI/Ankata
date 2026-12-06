"""Publish only the isolated Flutter demo and its local runtime."""
import argparse
from pathlib import Path
from shutil import copy2, copytree

parser = argparse.ArgumentParser()
parser.add_argument("target", type=Path)
parser.add_argument("--base", default="/Mon_Portfolio/ankata/")
parser.add_argument("--build", type=Path, default=Path(__file__).resolve().parents[1] / "build/web")
args = parser.parse_args()
if not args.base.startswith("/") or not args.base.endswith("/") or not all(
    letter.isalnum() or letter in "/-_" for letter in args.base
):
    parser.error("base must be a server-local path beginning and ending with /")

built = args.build.resolve()
target = args.target.resolve()
target.mkdir(parents=True, exist_ok=True)
for path in ("flutter_bootstrap.js", "main.dart.js", "assets/AssetManifest.bin",
             "assets/AssetManifest.bin.json", "assets/FontManifest.json", "assets/NOTICES",
             "canvaskit/canvaskit.js", "canvaskit/canvaskit.wasm",
             "canvaskit/chromium/canvaskit.js", "canvaskit/chromium/canvaskit.wasm"):
    destination = target / path
    destination.parent.mkdir(parents=True, exist_ok=True)
    copy2(built / path, destination)
for folder in ("assets/fonts", "assets/shaders", "assets/packages"):
    if (built / folder).is_dir():
        copytree(built / folder, target / folder, dirs_exist_ok=True)
copytree(built / "assets/assets/demo_fonts", target / "assets/assets/demo_fonts", dirs_exist_ok=True)

(target / "index.html").write_text(f"""<!doctype html>
<html lang="fr">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="robots" content="noindex">
  <meta name="description" content="Parcours de recherche de trajets Ankata avec des compagnies fictives.">
  <meta http-equiv="Content-Security-Policy" content="default-src 'self'; base-uri 'self'; connect-src 'self'; img-src 'self' data: blob:; font-src 'self' data:; script-src 'self' 'wasm-unsafe-eval' blob:; style-src 'self' 'unsafe-inline'; worker-src 'self' blob:; object-src 'none'; form-action 'none'">
  <base href="{args.base}">
  <link rel="icon" href="data:,">
  <title>Ankata · Démonstration</title>
</head>
<body>
  <noscript>Active JavaScript pour essayer la recherche des trajets.</noscript>
  <script src="flutter_bootstrap.js" async></script>
</body>
</html>
""", encoding="utf-8")
