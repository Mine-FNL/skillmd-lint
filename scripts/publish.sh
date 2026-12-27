#!/usr/bin/env bash
# Publish skillmd-lint to PyPI from the local machine (no GitHub Actions).
#
# One-time setup: a PyPI API token with upload scope for the skillmd-lint
# project, exported as TWINE_PASSWORD (username stays "__token__"):
#   export TWINE_PASSWORD=pypi-...
#
# Usage:
#   scripts/publish.sh            # build sdist + wheel, upload to PyPI
#   scripts/publish.sh --check    # build only, no upload
set -euo pipefail
cd "$(dirname "$0")/.."
python -m pip install --quiet --upgrade build twine
rm -rf dist build
python -m build --sdist --wheel
if [[ "${1:-}" == "--check" ]]; then
  echo "built dist/ (not uploaded)"; exit 0
fi
python -m twine upload dist/*
