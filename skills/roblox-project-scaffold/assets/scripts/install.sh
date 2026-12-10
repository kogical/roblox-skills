#!/usr/bin/env bash
# Installs the pinned toolchain and packages, then exports package types.
# Run once after cloning, and again after changing rokit.toml or wally.toml.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "==> Installing tools (rokit.toml)"
if [[ -n "${CI:-}" ]]; then
	rokit install --no-trust-check
else
	rokit install
fi

echo "==> Installing packages (wally.toml)"
wally install

echo "==> Generating sourcemap and package types"
rojo sourcemap default.project.json --output sourcemap.json
wally-package-types --sourcemap sourcemap.json Packages/
if [[ -d ServerPackages ]]; then
	wally-package-types --sourcemap sourcemap.json ServerPackages/
fi

echo "Done."
