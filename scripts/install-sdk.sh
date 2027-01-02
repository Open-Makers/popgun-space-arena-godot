#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
PIN_FILE="${ROOT_DIR}/.popgun-sdk-version"

if [[ ! -f "$PIN_FILE" ]]; then
  printf 'error: missing %s\n' "$PIN_FILE" >&2
  exit 1
fi

SDK_REPO=""
SDK_VERSION=""
SDK_ZIP=""
SDK_SHA256=""

while IFS= read -r raw_line || [[ -n "$raw_line" ]]; do
  line="${raw_line%$'\r'}"
  [[ -z "$line" || "$line" == \#* ]] && continue
  if [[ "$line" =~ ^([A-Z0-9_]+)=(.+)$ ]]; then
    key="${BASH_REMATCH[1]}"
    val="${BASH_REMATCH[2]}"
    if [[ "$val" =~ ^\"([^\"]*)\"$ || "$val" =~ ^\'([^\']*)\'$ ]]; then
      val="${BASH_REMATCH[1]}"
    fi
    case "$key" in
      SDK_REPO) SDK_REPO="$val" ;;
      SDK_VERSION) SDK_VERSION="$val" ;;
      SDK_ZIP) SDK_ZIP="$val" ;;
      SDK_SHA256) SDK_SHA256="$(printf '%s' "$val" | tr '[:upper:]' '[:lower:]')" ;;
      *)
        printf 'error: unexpected key %s in %s\n' "$key" "$PIN_FILE" >&2
        exit 1
        ;;
    esac
  else
    printf 'error: malformed line in %s: %s\n' "$PIN_FILE" "$line" >&2
    exit 1
  fi
done < "$PIN_FILE"

[[ "$SDK_REPO" == "Open-Makers/popgun-godot-sdk" ]] || {
  printf 'error: disallowed SDK_REPO: %s\n' "$SDK_REPO" >&2
  exit 1
}
[[ "$SDK_VERSION" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || {
  printf 'error: invalid SDK_VERSION: %s\n' "$SDK_VERSION" >&2
  exit 1
}
[[ "$SDK_ZIP" =~ ^[A-Za-z0-9._-]+\.zip$ ]] || {
  printf 'error: invalid SDK_ZIP: %s\n' "$SDK_ZIP" >&2
  exit 1
}
[[ "$SDK_SHA256" =~ ^[0-9a-f]{64}$ ]] || {
  printf 'error: invalid SDK_SHA256: %s\n' "$SDK_SHA256" >&2
  exit 1
}

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

url="https://github.com/${SDK_REPO}/releases/download/${SDK_VERSION}/${SDK_ZIP}"
archive="${tmp_dir}/${SDK_ZIP}"

printf 'Downloading %s (%s from %s)...\n' "$SDK_ZIP" "$SDK_VERSION" "$SDK_REPO"
curl -fsSL --retry 3 --retry-delay 2 "$url" -o "$archive"

if command -v sha256sum >/dev/null 2>&1; then
  actual_sha="$(sha256sum "$archive" | awk '{print tolower($1)}')"
else
  actual_sha="$(shasum -a 256 "$archive" | awk '{print tolower($1)}')"
fi

if [[ "$actual_sha" != "$SDK_SHA256" ]]; then
  printf 'error: SHA256 mismatch for %s\n  expected: %s\n  actual:   %s\n' \
    "$SDK_ZIP" "$SDK_SHA256" "$actual_sha" >&2
  exit 1
fi

py_bin="python3"
if ! command -v "$py_bin" >/dev/null 2>&1; then
  py_bin="python"
fi
extract_dir="${tmp_dir}/extract"
mkdir -p "$extract_dir"
"$py_bin" - "$archive" "$extract_dir" <<'PY'
import posixpath
import stat
import sys
import zipfile

with zipfile.ZipFile(sys.argv[1]) as zf:
    for info in zf.infolist():
        name = info.filename.replace("\\", "/")
        if name.startswith("/") or ".." in posixpath.normpath(name).split("/"):
            raise SystemExit(f"error: unsafe zip entry path: {info.filename}")
        if stat.S_ISLNK(info.external_attr >> 16):
            raise SystemExit(f"error: symlink not allowed in SDK zip: {info.filename}")
    zf.extractall(sys.argv[2])
PY

[[ -d "${extract_dir}/addons/popgun" ]] || {
  printf 'error: addons/popgun missing in %s\n' "$SDK_ZIP" >&2
  exit 1
}

rm -rf "${ROOT_DIR}/addons/popgun"
mkdir -p "${ROOT_DIR}/addons"
mv "${extract_dir}/addons/popgun" "${ROOT_DIR}/addons/popgun"
# Pre-split SDK zips (<= v0.28.1) still bundle demo/ and games/, which shadow split game global class_names.
rm -rf "${ROOT_DIR}/addons/popgun/demo" "${ROOT_DIR}/addons/popgun/games"
printf 'Installed PopGun Godot SDK %s into addons/popgun/\n' "$SDK_VERSION"
