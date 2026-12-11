#!/usr/bin/env bash
# One command that must pass before any change is finished:
# Rojo sourcemap, luau-lsp type check (New Type Solver), selene lint, stylua format check.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

# Roblox type definitions matching the luau-lsp version pinned in rokit.toml.
LUAU_LSP_VERSION="$(sed -n 's/^luau-lsp = ".*@\(.*\)"/\1/p' rokit.toml)"
if [[ -z "$LUAU_LSP_VERSION" ]]; then
	echo "Couldn't read the luau-lsp version from rokit.toml (expected a line like: luau-lsp = \"JohnnyMorganz/luau-lsp@1.2.3\")."
	exit 1
fi
GLOBAL_TYPES_PATH=".luau-types/globalTypes-${LUAU_LSP_VERSION}.d.luau"

if [[ ! -f "$GLOBAL_TYPES_PATH" ]]; then
	echo "==> Downloading Roblox type definitions (luau-lsp ${LUAU_LSP_VERSION})"
	mkdir -p .luau-types
	curl -fsSL "https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/${LUAU_LSP_VERSION}/scripts/globalTypes.d.luau" -o "$GLOBAL_TYPES_PATH"
fi

if [[ ! -d Packages ]]; then
	echo "Packages/ is missing. Run ./scripts/install.sh first."
	exit 1
fi

echo "==> Generating Rojo sourcemap"
rojo sourcemap default.project.json --output sourcemap.json

echo "==> Type checking (luau-lsp, New Type Solver)"
luau-lsp analyze \
	--flag:LuauSolverV2=true \
	--sourcemap=sourcemap.json \
	--defs="$GLOBAL_TYPES_PATH" \
	--ignore="Packages/**" \
	--ignore="ServerPackages/**" \
	--ignore="src/**/Net/Generated/**" \
	src/

echo "==> Linting (selene)"
selene src/

echo "==> Checking formatting (stylua)"
stylua --check src/

echo "All checks passed."
