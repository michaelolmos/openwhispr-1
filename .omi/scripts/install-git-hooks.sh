#!/usr/bin/env bash
# install-git-hooks.sh — symlink .omi/scripts/hooks/* into .git/hooks/
#
# Idempotent. Preserves existing non-OMI hooks by appending instead of overwriting.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOOK_SRC="$SCRIPT_DIR/hooks"
PROJECT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
HOOK_DST="$PROJECT_DIR/.git/hooks"

if [[ ! -d "$PROJECT_DIR/.git" ]]; then
  echo "install-git-hooks.sh: $PROJECT_DIR is not a git repo (no .git/ directory)" >&2
  echo "  → Initialize git first: git init" >&2
  exit 1
fi

mkdir -p "$HOOK_DST"

install_hook() {
  local hook="$1"
  local src="$HOOK_SRC/$hook"
  local dst="$HOOK_DST/$hook"

  if [[ ! -f "$src" ]]; then
    echo "install-git-hooks.sh: hook source missing: $src" >&2
    return 1
  fi

  if [[ ! -x "$src" ]]; then
    chmod +x "$src"
  fi

  if [[ -f "$dst" ]] && grep -q "omi-log" "$dst" 2>/dev/null; then
    echo "  $hook: already installed (skipping)"
    return 0
  fi

  if [[ -f "$dst" ]]; then
    # Preserve existing hook by chaining
    cp "$dst" "${dst}.before-omi"
    cat > "$dst" <<EOF
#!/usr/bin/env bash
# Wrapped by .omi git-hooks installer.
# Original hook content is at ${dst}.before-omi
set -e
[[ -x "${dst}.before-omi" ]] && "${dst}.before-omi" "\$@"
exec "$src" "\$@"
EOF
    chmod +x "$dst"
    echo "  $hook: installed (chained with existing hook → ${dst}.before-omi)"
  else
    # Fresh install — write a thin wrapper that calls the source
    cat > "$dst" <<EOF
#!/usr/bin/env bash
exec "$src" "\$@"
EOF
    chmod +x "$dst"
    echo "  $hook: installed"
  fi
}

echo "=== Installing OMI git hooks ==="
echo "project: $PROJECT_DIR"
echo ""

install_hook pre-commit
install_hook post-checkout

echo ""
echo "✓ Hooks installed. Every commit and branch switch will now write an entry to .omi/log.md."
echo "  Run ./.omi/scripts/omi-status to verify."
