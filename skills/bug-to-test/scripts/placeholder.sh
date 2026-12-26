#!/usr/bin/env bash
# Shows that the skill can reach its bundled script.
# The number is computed so that reading this file is not mistaken for running it.
set -euo pipefail

echo "bug-to-test bundled script ran: $((6 * 7))"
