#!/bin/sh
# Install the aiql CLI from https://github.com/AiQL-io/aiql-cli/releases
# Usage:
#   curl --proto '=https' --tlsv1.2 -LsSf https://github.com/AiQL-io/aiql-cli/releases/latest/download/install.sh | sh
set -eu

REPO="${AIQL_UPDATE_REPO:-AiQL-io/aiql-cli}"
GITHUB_API="${AIQL_UPDATE_API_URL:-https://api.github.com}"
GITHUB_DL="${AIQL_UPDATE_BASE_URL:-https://github.com}"
BIN_DIR="${AIQL_INSTALL_DIR:-${CARGO_HOME:-$HOME/.cargo}/bin}"
TAG="${AIQL_VERSION:-}"

say() { printf '%s\n' "$*"; }
err() { say "error: $*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || err "need '$1' on PATH"; }

need uname
need mktemp
need mkdir
need chmod
need tar
need curl
need grep
need cut
need tr
need find
need head

os="$(uname -s)"
arch="$(uname -m)"
case "$os" in
  Linux) os_name=linux ;;
  Darwin) os_name=macos ;;
  *) err "unsupported OS: $os (use install.ps1 on Windows)" ;;
esac
case "$arch" in
  x86_64|amd64) arch_name=x86_64 ;;
  arm64|aarch64) arch_name=aarch64 ;;
  *) err "unsupported architecture: $arch" ;;
esac

case "$os_name-$arch_name" in
  macos-aarch64) triple=aarch64-apple-darwin ;;
  macos-x86_64) triple=x86_64-apple-darwin ;;
  linux-x86_64) triple=x86_64-unknown-linux-gnu ;;
  linux-aarch64) triple=aarch64-unknown-linux-gnu ;;
  *) err "unsupported platform: $os_name/$arch_name" ;;
esac

archive_name="aiql-cli-${triple}.tar.gz"
checksum_name="${archive_name}.sha256"

if [ -z "$TAG" ]; then
  need sed
  latest_json="$(curl -fsSL -H "Accept: application/vnd.github+json" -H "User-Agent: aiql-install" \
    "${GITHUB_API}/repos/${REPO}/releases/latest")"
  TAG="$(printf '%s' "$latest_json" | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
  [ -n "$TAG" ] || err "could not resolve latest release tag from ${GITHUB_API}/repos/${REPO}/releases/latest"
fi

base="${GITHUB_DL}/${REPO}/releases/download/${TAG}"
tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

say "Downloading aiql ${TAG} (${triple})…"
curl -fsSL "${base}/${archive_name}" -o "${tmpdir}/${archive_name}"
curl -fsSL "${base}/${checksum_name}" -o "${tmpdir}/${checksum_name}"

expected="$(grep -E "([0-9a-fA-F]{64})" "${tmpdir}/${checksum_name}" | head -n 1 | tr -d '\r' | cut -d ' ' -f 1 | tr 'A-F' 'a-f')"
[ "${#expected}" -eq 64 ] || err "could not parse SHA-256 from ${checksum_name}"

if command -v sha256sum >/dev/null 2>&1; then
  actual="$(sha256sum "${tmpdir}/${archive_name}" | cut -d ' ' -f 1)"
elif command -v shasum >/dev/null 2>&1; then
  actual="$(shasum -a 256 "${tmpdir}/${archive_name}" | cut -d ' ' -f 1)"
else
  err "need sha256sum or shasum to verify the download"
fi

[ "$actual" = "$expected" ] || err "SHA-256 mismatch for ${archive_name} (expected ${expected}, got ${actual})"

tar -xzf "${tmpdir}/${archive_name}" -C "$tmpdir"

# cargo-dist packs Unix archives as aiql-cli-<triple>/aiql; also accept a flat aiql.
bin=""
if [ -f "${tmpdir}/aiql-cli-${triple}/aiql" ]; then
  bin="${tmpdir}/aiql-cli-${triple}/aiql"
elif [ -f "${tmpdir}/aiql" ]; then
  bin="${tmpdir}/aiql"
else
  bin="$(find "$tmpdir" -type f -name aiql ! -path '*/.*' | head -n 1 || true)"
fi
[ -n "$bin" ] && [ -f "$bin" ] || err "archive did not contain aiql"

mkdir -p "$BIN_DIR"
chmod 755 "$bin"
mv "$bin" "${BIN_DIR}/aiql"

say "Installed aiql to ${BIN_DIR}/aiql"
case ":$PATH:" in
  *":${BIN_DIR}:"*) ;;
  *) say "Add ${BIN_DIR} to your PATH, then run: aiql --help" ;;
esac
say "Next: aiql login"
