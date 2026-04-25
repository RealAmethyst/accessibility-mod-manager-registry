#!/usr/bin/env bash
# Release a new signed registry version.
# Usage:
#   ./release.sh <version-tag>
# Example:
#   ./release.sh v0.1.0

set -euo pipefail

if [ $# -ne 1 ]; then
    echo "Usage: $0 <version-tag>"
    echo "Example: $0 v0.1.0"
    exit 1
fi

VERSION="$1"
KEY="/c/Users/Amethyst/projects/mod manager/private key/registry-private.pem"
PUBKEY="/c/Users/Amethyst/projects/mod manager/private key/registry-public.pem"

if [ ! -f plugin-registry.json ]; then
    echo "ERROR: plugin-registry.json not found in current directory"
    exit 1
fi
if [ ! -f "$KEY" ]; then
    echo "ERROR: private key not found at $KEY"
    exit 1
fi
if [ ! -f "$PUBKEY" ]; then
    echo "ERROR: public key not found at $PUBKEY"
    exit 1
fi

# Sanity-check the JSON parses
if ! python -m json.tool plugin-registry.json > /dev/null 2>&1; then
    echo "ERROR: plugin-registry.json is not valid JSON"
    exit 1
fi

# Sign (will prompt for passphrase since key is encrypted)
echo "Signing plugin-registry.json (you'll be prompted for the passphrase)..."
TMP=$(mktemp)
trap 'rm -f "$TMP"' EXIT
openssl dgst -sha256 -sigopt rsa_padding_mode:pss -sign "$KEY" -out "$TMP" plugin-registry.json
base64 -w 0 "$TMP" > plugin-registry.json.sig
echo "  → plugin-registry.json.sig ($(wc -c < plugin-registry.json.sig) bytes)"

# Verify before committing/releasing.
# Use the raw signature in $TMP directly, NOT process substitution from the .sig file —
# Git Bash's <(...) creates /proc/<pid>/fd/<n> paths that native Windows openssl can't read.
echo ""
echo "Verifying signature with the public key..."
openssl dgst -sha256 -sigopt rsa_padding_mode:pss -verify "$PUBKEY" \
    -signature "$TMP" plugin-registry.json
# If openssl prints "Verified OK" then we're good.

# Commit & tag
echo ""
echo "Committing and tagging $VERSION..."
git add plugin-registry.json plugin-registry.json.sig
git commit -m "Release $VERSION" || echo "(nothing to commit — already up to date)"
git tag -a "$VERSION" -m "$VERSION"

echo ""
echo "Now run:"
echo "  git push && git push --tags"
echo "  gh release create $VERSION plugin-registry.json plugin-registry.json.sig --title \"$VERSION\" --notes \"See CHANGELOG.\""
