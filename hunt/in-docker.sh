#!/bin/sh
# Runs a hunt probe inside the Playwright image — the only place WebKit can launch on a host
# Playwright does not support (docs/operations.md §The e2e run needs three browsers).
#
#   sh hunt/in-docker.sh hunt/fit-boundary.mjs      # or any probe path
#
# The repo is mounted at /work, so node_modules and data/ come along; the server and the browser
# both run inside the container, so no port needs publishing. Build OUTSIDE first — probes should
# call start({ build: false }) so the container never writes to dist/.
# Xvfb is what makes headed/classic probes real.
exec sh "$(dirname "$0")/../scripts/in-playwright.sh" xvfb-run -a node "$@"
