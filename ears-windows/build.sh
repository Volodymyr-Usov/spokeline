#!/bin/bash
# Builds Spokeline Ears for Windows (x64) into the plugin's helper/windows folder, for testing on this computer:
# the plugin uses a helper in that folder first. That folder is not saved in git. The helper people download is
# built by GitHub itself: ./ears-windows/release.sh.
# Works on macOS, Linux or Windows with the .NET SDK (10 or later). Run: ./ears-windows/build.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
DOTNET="${DOTNET:-$(command -v dotnet || echo "$HOME/.dotnet/dotnet")}"
OUT="$ROOT/plugins/spokeline/helper/windows"
rm -rf "$OUT"
"$DOTNET" publish "$HERE/SpokelineEars.csproj" -c Release -o "$OUT" -nologo -v quiet
rm -f "$OUT"/*.pdb
echo "Built $OUT ($(du -sh "$OUT" | cut -f1)):"
ls -la "$OUT"
