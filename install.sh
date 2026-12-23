#!/usr/bin/env bash
# Downloads darkhunt-inspect for Linux or macOS and checks it.
set -euo pipefail

REPO="darkhunt-security/darkhunt-inspect-installer"
VERSION="${DARKHUNT_INSPECT_VERSION:-latest}"
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"

case "$(uname -s)-$(uname -m)" in
  Linux-x86_64)               ASSET=darkhunt-inspect-linux-amd64 ;;
  Linux-aarch64|Linux-arm64)  ASSET=darkhunt-inspect-linux-arm64 ;;
  Darwin-arm64)               ASSET=darkhunt-inspect-darwin-arm64 ;;
  *) echo "Not supported: $(uname -s) $(uname -m). On Windows use install.ps1." >&2; exit 1 ;;
esac

if [ "$VERSION" = latest ]; then
  VERSION=$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" | sed -nE 's/.*"tag_name": *"([^"]+)".*/\1/p' | head -n 1)
  [ -n "$VERSION" ] || { echo "The latest release could not be found. Set DARKHUNT_INSPECT_VERSION." >&2; exit 1; }
fi

BASE="https://github.com/${REPO}/releases/download/${VERSION}"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
echo "Downloading ${ASSET} (${VERSION})..."
curl -fL --progress-bar -o "$TMP/$ASSET" "$BASE/$ASSET"
curl -fsSL -o "$TMP/SHA256SUMS" "$BASE/SHA256SUMS"
(cd "$TMP" && grep -E "[ *]${ASSET}\$" SHA256SUMS > one && { if command -v sha256sum >/dev/null; then sha256sum -c one; else shasum -a 256 -c one; fi; }) >/dev/null \
  || { echo "The checksum of ${ASSET} is wrong or missing. Nothing was installed." >&2; exit 1; }
echo "Checksum verified."

mkdir -p "$INSTALL_DIR"
chmod +x "$TMP/$ASSET"
mv "$TMP/$ASSET" "$INSTALL_DIR/darkhunt-inspect"
echo "Ready: $INSTALL_DIR/darkhunt-inspect"

# Only says how to get the short command. It changes no settings file.
DIR=$(cd "$INSTALL_DIR" && pwd)
case ":$PATH:" in
  *":$DIR:"*) echo; echo "Run it with:  darkhunt-inspect"; exit 0 ;;
esac
case "$DIR" in "$HOME"/*) DIR="\$HOME${DIR#"$HOME"}" ;; esac
LINE="echo 'export PATH=\"$DIR:\$PATH\"' >>"
case "$(basename "${SHELL:-sh}")" in
  zsh)  ADD="$LINE ~/.zshrc" ;;
  bash) if [ "$(uname -s)" = Darwin ]; then ADD="$LINE ~/.bash_profile"; else ADD="$LINE ~/.bashrc"; fi ;;
  fish) ADD="fish_add_path \"$DIR\"" ;;
  *)    ADD="$LINE ~/.profile" ;;
esac
printf '\nTo run it as just "darkhunt-inspect", enter this line once and open a new terminal:\n  %s\n' "$ADD"
