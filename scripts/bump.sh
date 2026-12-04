#!/usr/bin/env bash
# Points Formula/hopwire.rb at the newest hopwire release on npm.
#
# Prints two lines: "version=<newest release>" and "changed=true|false".
# The tarball is downloaded and checked against the integrity value of the npm registry
# before its SHA-256 goes into the formula. Never moves the formula to an older version,
# and ignores prereleases.
set -euo pipefail

formula="$(cd "$(dirname "$0")/.." && pwd)/Formula/hopwire.rb"
registry="https://registry.npmjs.org/hopwire"

meta="$(curl -fsSL --retry 3 "$registry/latest")"
version="$(jq -r '.version' <<<"$meta")"
integrity="$(jq -r '.dist.integrity' <<<"$meta")"

if ! [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "The newest version on npm is not a plain release: $version" >&2
    exit 1
fi
if [[ "$integrity" != sha512-* ]]; then
    echo "The npm registry gave no sha512 integrity value for $version" >&2
    exit 1
fi

current="$(sed -n 's|^  url ".*/hopwire-\(.*\)\.tgz"$|\1|p' "$formula")"
if [[ -z "$current" ]]; then
    echo "No version found in $formula" >&2
    exit 1
fi

echo "version=$version"

newest="$(printf '%s\n%s\n' "$current" "$version" | sort -V | tail -n 1)"
if [[ "$version" == "$current" || "$newest" != "$version" ]]; then
    echo "changed=false"
    exit 0
fi

url="$registry/-/hopwire-$version.tgz"
tarball="$(mktemp)"
trap 'rm -f "$tarball"' EXIT
curl -fsSL --retry 3 -o "$tarball" "$url"

sha512="sha512-$(openssl dgst -sha512 -binary "$tarball" | openssl base64 -A)"
if [[ "$sha512" != "$integrity" ]]; then
    echo "The tarball of $version does not match the integrity value of the npm registry" >&2
    exit 1
fi
sha256="$(openssl dgst -sha256 -r "$tarball" | cut -d ' ' -f 1)"

sed -i.bak \
    -e "s|^  url \".*\"$|  url \"$url\"|" \
    -e "s|^  sha256 \".*\"$|  sha256 \"$sha256\"|" \
    "$formula"
rm -f "$formula.bak"

echo "changed=true"
