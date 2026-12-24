#!/bin/sh
# Runs a command from the repo root inside the Playwright image the installed client matches
# (docs/operations.md §The e2e run needs three browsers).
#
#   sh scripts/in-playwright.sh npm -w app run e2e
#
# A rootless daemon maps container root onto the calling user and every other uid onto a subordinate
# one that cannot write the mount, so the uid that leaves nothing root-owned depends on the daemon.
# `--init` keeps xvfb-run out of PID 1: Xvfb's readiness signal is otherwise ignored and the
# wrapper waits forever before starting Node.
set -e
root=$(cd "$(dirname "$0")/.." && pwd)
case "$(docker info --format '{{.SecurityOptions}}')" in
  *name=rootless*) user=0:0 ;;
  *) user=$(id -u):$(id -g) ;;
esac
version=$(cd "$root" && node -p "require('@playwright/test/package.json').version")
exec docker run --rm --init \
  -v "$root":/work -w /work \
  --user "$user" -e HOME=/tmp \
  --ipc=host \
  "mcr.microsoft.com/playwright:v$version-noble" \
  "$@"
