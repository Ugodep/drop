#!/bin/zsh
# Installe Blackdrop dans Applications :  curl -fsSL https://raw.githubusercontent.com/Ugodep/blackdrop/main/installe.sh | zsh
set -e
DEST="${BLACKDROP_DEST:-/Applications}"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
[ "$(uname -m)" = arm64 ] || { echo "Blackdrop a besoin d’un Mac avec puce Apple. / Blackdrop needs a Mac with Apple silicon."; exit 1; }
[ "$(sw_vers -productVersion | cut -d. -f1)" -ge 26 ] || { echo "Blackdrop a besoin de macOS 26 ou plus récent. / Blackdrop needs macOS 26 or later."; exit 1; }
echo "Téléchargement de Blackdrop… / Downloading Blackdrop…"
curl -fL --progress-bar -o "$T/Blackdrop.zip" https://github.com/Ugodep/blackdrop/releases/latest/download/Blackdrop.zip
ditto -x -k "$T/Blackdrop.zip" "$T"
# Refuse une app qui n'a pas été signée par Blackdrop.
codesign --verify --strict -R='identifier "be.ugo.halo" and certificate leaf = H"3bfa16f9df85c8543e7bc733aa2f753c17590554"' "$T/Blackdrop.app" || { echo "Fichier non reconnu, rien n’a été installé. / Unknown file, nothing was installed."; exit 1; }
[ -n "$BLACKDROP_DEST" ] || { pkill -x Blackdrop || true; pkill -x Halo || true; }
rm -rf "$DEST/Blackdrop.app"
ditto "$T/Blackdrop.app" "$DEST/Blackdrop.app"
# L'app s'appelait Halo : on retire l'ancienne copie, les réglages restent.
if [ "$(plutil -extract CFBundleIdentifier raw "$DEST/Halo.app/Contents/Info.plist" 2>/dev/null)" = be.ugo.halo ]; then rm -rf "$DEST/Halo.app"; fi
echo "Blackdrop est installé. / Blackdrop is installed."
[ -n "$BLACKDROP_DEST" ] || open "$DEST/Blackdrop.app"
# Un code offert, s'il y en a un : zsh -s TOM-7K3F-92QX
CODE=$(printf %s "${1:-}" | tr -cd 'A-Za-z0-9-')
if [ -n "$CODE" ] && [ -z "$BLACKDROP_DEST" ]; then sleep 3; open "blackdrop://cle/$CODE"; echo "Code envoyé à Blackdrop. / Code sent to Blackdrop."; fi
