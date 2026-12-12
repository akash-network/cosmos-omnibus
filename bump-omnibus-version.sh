#!/bin/bash

# bump-omnibus-version.sh - Bump the omnibus image version used throughout the docs
# Usage: ./bump-omnibus-version.sh <new-version>
# Example: ./bump-omnibus-version.sh v1.2.51
#
# Reads the current version from document.sh, updates OMNIBUS_IMAGE there, and rewrites
# every `cosmos-omnibus:<old>-` image reference in tracked files (root README, _templates,
# _examples and project docs). Run ./document.sh afterwards to regenerate project docs.

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

# In-place sed that works with both GNU (Linux) and BSD (macOS) sed, which disagree on `-i`.
# Usage: sed_inplace [sed args...] <file>
sed_inplace() {
  local file="${!#}"
  sed -i.bak "$@"
  rm -f "$file.bak"
}

NEW_VERSION="${1:-}"
if [[ -z "$NEW_VERSION" ]]; then
  echo "Usage: $0 <new-version>"
  exit 1
fi
if ! [[ "$NEW_VERSION" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Version must look like v1.2.3"
  exit 1
fi

OLD_VERSION=$(sed -n 's/^OMNIBUS_IMAGE="cosmos-omnibus:\(v[0-9.]*\)"$/\1/p' document.sh)
if [[ -z "$OLD_VERSION" ]]; then
  echo "Could not read OMNIBUS_IMAGE from document.sh"
  exit 1
fi
if [[ "$OLD_VERSION" == "$NEW_VERSION" ]]; then
  echo "document.sh is already at $NEW_VERSION"
  exit 0
fi

echo "🔍 Bumping omnibus $OLD_VERSION → $NEW_VERSION"

OLD_ESCAPED="${OLD_VERSION//./\\.}"

sed_inplace "s/^OMNIBUS_IMAGE=\"cosmos-omnibus:${OLD_ESCAPED}\"/OMNIBUS_IMAGE=\"cosmos-omnibus:${NEW_VERSION}\"/" document.sh
echo "   ✓ document.sh"

COUNT=0
while IFS= read -r file; do
  sed_inplace "s/cosmos-omnibus:${OLD_ESCAPED}-/cosmos-omnibus:${NEW_VERSION}-/g" "$file"
  COUNT=$((COUNT + 1))
done < <(git grep -lF "cosmos-omnibus:${OLD_VERSION}-" -- . ':!*.sh')

echo "   ✓ $COUNT files with image references"

REMAINING=$(git grep -lF "cosmos-omnibus:${OLD_VERSION}" -- . || true)
if [[ -n "$REMAINING" ]]; then
  echo ""
  echo "⚠️  References to $OLD_VERSION remain:"
  echo "$REMAINING"
  exit 1
fi

echo ""
echo "✨ Done. Now run ./document.sh to regenerate project docs."
