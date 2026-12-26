#!/usr/bin/env bash
# Downloads darkhunt-inspect for Linux or macOS, and checks that it is the released file.
set -euo pipefail

REPO="darkhunt-security/darkhunt-inspect-installer"
VERSION="${DARKHUNT_INSPECT_VERSION:-latest}"
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"
# Every release since 0.16.0 is signed. This is the public half of the key.
KEY="-----BEGIN PUBLIC KEY-----
MIICIjANBgkqhkiG9w0BAQEFAAOCAg8AMIICCgKCAgEAwmH+z2kvptk4m9eseVrK
+ptZJFvYEc8Lv1GE5BRuf3cmMOMIQ9SAVsIweqqNrLsbYoVRkpJWR2JhroZqfHFw
rCC6rFLIbTmQE07YwBhO3HYeeD2n6WF3EqIY5K4lJHLPC3if7wr/nyqmwO/PQWgq
m6EZr1CYU3bMzmcadVbYEvHzYiHuUJqZKNnlmB2bI7zq5FksZBZ3heu7VOp9F9W7
65E8KM2h2xGyOz4py7LU6th3l1VyUq/aC7W06TC5vpHo76mp0wh+5q0dVZRJsLMO
38grI4dw4IGqDLNZ5j+XetesALPh+3gSChskWRySAh7v37w8BBx3OuioNtup0E8X
oivZ4xYxCn0U/tIpM/dhmhBY7L2eo8gGjSe8x2j5dOpwIxjwJWsEBYxMZiodw++c
2eWaNK2RwFBjQWDTza62pJp8gtH7EV+1mZU1vFN9762bWrbgRnEQigg7QyGjXumk
otH4rqQb6nzDGCMd8o0Wg72gF+wcMzT9pJDnMmrLSpHvMcTiQliK7cUXqvIzDidQ
jMl6wX7qWUUrSecysSjepkGS+I/NWBeLIvEOVX1sJZI8svfDJNfXMuBG4sra2mfj
Nrsh/8FK4s8I69eq3uycJ9NbgcHTC05hGAeXwdY8jScIaHANjTW/+A6xxBQlZ93e
kcO89ZCeLjng0nrB/mqI0hUCAwEAAQ==
-----END PUBLIC KEY-----"

case "$(uname -s)-$(uname -m)" in
  Linux-x86_64)               ASSET=darkhunt-inspect-linux-amd64 ;;
  Linux-aarch64|Linux-arm64)  ASSET=darkhunt-inspect-linux-arm64 ;;
  Darwin-arm64)               ASSET=darkhunt-inspect-darwin-arm64 ;;
  *) echo "Not supported: $(uname -s) $(uname -m). On Windows use install.ps1." >&2; exit 1 ;;
esac

SIGNED=yes
NAMED=yes # the signed list says which release it belongs to
case "$VERSION" in v0.[0-9].*|v0.1[0-5].*) SIGNED= ;; esac # somebody asked for an old release
case "$VERSION" in v0.[0-9].*|v0.1[0-9].*|v0.2[01].*) NAMED= ;; esac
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
if [ -z "$SIGNED" ]; then
  echo "${VERSION} is older than 0.16.0 and has no signature. Only its checksum is checked."
elif [ "${DARKHUNT_INSPECT_NO_SIGNATURE:-}" = yes ]; then
  echo "The signature is not checked, because DARKHUNT_INSPECT_NO_SIGNATURE is set. Only the checksum is."
elif ! command -v openssl >/dev/null; then
  echo "openssl is not on this computer, so the signature can't be checked. Nothing was installed." >&2
  echo "Install openssl and try again. To install without this check, set DARKHUNT_INSPECT_NO_SIGNATURE=yes." >&2
  exit 1
else
  printf '%s\n' "$KEY" > "$TMP/key.pem"
  curl -fsSL -o "$TMP/SHA256SUMS.sig" "$BASE/SHA256SUMS.sig" \
    || { echo "The signature of ${VERSION} is missing. Nothing was installed." >&2; exit 1; }
  openssl dgst -sha256 -verify "$TMP/key.pem" -signature "$TMP/SHA256SUMS.sig" "$TMP/SHA256SUMS" >/dev/null 2>&1 \
    || { echo "The signature of ${VERSION} is wrong. Nothing was installed." >&2; exit 1; }
  echo "Signature verified."
fi
# An old release has a good signature too. It must not be passed off as the one that was asked for.
if [ -n "$NAMED" ] && [ "$(head -n 1 "$TMP/SHA256SUMS")" != "# version: ${VERSION}" ]; then
  echo "The list of checksums is not the one of ${VERSION}. Nothing was installed." >&2; exit 1
fi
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
