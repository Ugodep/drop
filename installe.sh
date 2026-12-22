#!/bin/zsh
# Installe Halo dans Applications :  curl -fsSL https://raw.githubusercontent.com/Ugodep/halo/main/installe.sh | zsh
set -e
DEST="${HALO_DEST:-/Applications}"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
[ "$(uname -m)" = arm64 ] || { echo "Halo a besoin d’un Mac avec puce Apple. / Halo needs a Mac with Apple silicon."; exit 1; }
[ "$(sw_vers -productVersion | cut -d. -f1)" -ge 26 ] || { echo "Halo a besoin de macOS 26 ou plus récent. / Halo needs macOS 26 or later."; exit 1; }
echo "Téléchargement de Halo… / Downloading Halo…"
curl -fL --progress-bar -o "$T/Halo.zip" https://github.com/Ugodep/halo/releases/latest/download/Halo.zip
ditto -x -k "$T/Halo.zip" "$T"
# Refuse une app qui n'a pas été signée par Halo.
codesign --verify --strict -R='identifier "be.ugo.halo" and certificate leaf = H"3bfa16f9df85c8543e7bc733aa2f753c17590554"' "$T/Halo.app" || { echo "Fichier non reconnu, rien n’a été installé. / Unknown file, nothing was installed."; exit 1; }
[ -n "$HALO_DEST" ] || pkill -x Halo || true
rm -rf "$DEST/Halo.app"
ditto "$T/Halo.app" "$DEST/Halo.app"
echo "Halo est installé. / Halo is installed."
[ -n "$HALO_DEST" ] || open "$DEST/Halo.app"
