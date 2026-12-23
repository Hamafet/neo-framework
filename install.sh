#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
archive=neo-framework-0.6.0-linux-x86_64.tar.xz
[[ "$(uname -sm)" = 'Linux x86_64' && -x /usr/bin/python3.12 ]] || { echo 'Use Ubuntu 24.04 x86-64 with Python 3.12.' >&2; exit 2; }
sha256sum --check SHA256SUMS
parent="$HOME/.local/opt"
dest="$parent/neo-framework"
if [[ -e "$dest" || -L "$dest" ]]; then
  echo "Existing install at $dest. No changes. Choose a fresh folder and set neoFramework.binary." >&2
  exit 2
fi
mkdir -p "$parent"
tmp=$(mktemp -d "$parent/.neo-setup-XXXXXXXX")
tar -xJf "$archive" -C "$tmp"
"$tmp/neo-framework/neo" --version
mv -Tn "$tmp/neo-framework" "$dest"
rmdir "$tmp"
echo "Installed $dest/neo"
echo "VS Code: Extensions > Install from VSIX > neo-framework-0.6.0.vsix"
