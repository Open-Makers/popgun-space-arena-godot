#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

cd "${ROOT_DIR}"

forbidden="$(find . -maxdepth 6 \
  -not -path './.git/*' \
  -not -path './.godot/*' \
  -not -path './addons/popgun/*' \
  -not -path './dist/*' \
  | sed 's|^\./||' \
  | grep -E '(^|/)(server\.toml|\.env(\.|$)|build-cache\.json$)|\.(dll|so|dylib|pck|exe|apk|aab|ipa|lib|pdb|exp|a|o|obj)$' || true)"
if [[ -n "${forbidden}" ]]; then
  printf 'error: forbidden files present:\n%s\n' "${forbidden}" >&2
  exit 1
fi

server_refs="$(grep -rIEn \
  --exclude-dir=.git --exclude-dir=.godot --exclude-dir=addons --exclude-dir=dist \
  --exclude='check-hygiene.sh' \
  '(cargo run --bin popgun-|popgun-(fps|space|moba|survival)( |$))' . || true)"
if [[ -n "${server_refs}" ]]; then
  printf 'error: closed server binary references found:\n%s\n' "${server_refs}" >&2
  exit 1
fi

old_paths="$(grep -rIEn \
  --exclude-dir=.git --exclude-dir=.godot --exclude-dir=addons --exclude-dir=dist \
  --exclude='check-hygiene.sh' \
  'res://addons/popgun/(demo|games)' . || true)"
if [[ -n "${old_paths}" ]]; then
  printf 'error: unrewritten res://addons/popgun/{demo,games} paths found:\n%s\n' "${old_paths}" >&2
  exit 1
fi

if [[ -d .github/workflows ]]; then
  bad_wf="$(grep -rIEn '(self-hosted|popgunbuilder|pull_request_target|workflow_run|issue_comment)' .github/workflows || true)"
  if [[ -n "${bad_wf}" ]]; then
    printf 'error: forbidden workflow construct found:\n%s\n' "${bad_wf}" >&2
    exit 1
  fi
fi

printf 'Hygiene check passed.\n'
