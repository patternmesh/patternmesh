#!/usr/bin/env bash
# The merge gates, as one command: `pnpm verify`. CI runs the same steps.
set -euo pipefail
cd "$(dirname "$0")/.."

step() {
  echo "==> $*"
  "$@"
}

step pnpm format:check
step pnpm lint
step pnpm syncpack lint
step pnpm build
step pnpm typecheck
step pnpm test
step pnpm publint
step pnpm attw
if [ -f scripts/check-doc-examples.mjs ]; then
  step node scripts/check-doc-examples.mjs
fi
