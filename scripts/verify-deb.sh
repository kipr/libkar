#!/bin/sh
set -eu
export LC_ALL=C

fail() {
    printf '%s\n' "$*" >&2
    exit 1
}

[ "$#" -ge 1 ] && [ "$#" -le 2 ] || fail "Usage: $0 PACKAGE.deb [TAG]"
package=$1
tag=${2:-}

[ "$(dpkg-deb -f "$package" Package)" = libkar ] || fail "Expected package name libkar"
[ "$(dpkg-deb -f "$package" Architecture)" = arm64 ] || fail "Expected package architecture arm64"
version=$(dpkg-deb -f "$package" Version)
[ -n "$version" ] || fail "Missing package version"
[ "${package##*/}" = "libkar_${version}_arm64.deb" ] || fail "Unexpected package filename: $package"
[ -z "$tag" ] || [ "$tag" = "v$version" ] || fail "Tag $tag does not match package version $version"

depends=$(dpkg-deb -f "$package" Depends)
printf '%s\n' "$depends" | grep -Eq '(^|, *)libqt6core6t64([[:space:],]|$)' ||
    fail "Expected a generated Qt 6 runtime dependency; got: $depends"

staging=$(mktemp -d)
trap 'rm -rf "$staging"' EXIT
dpkg-deb -x "$package" "$staging"
for binary in usr/local/lib/libkar.so usr/local/bin/kissarchive; do
    readelf -h "$staging/$binary" | grep -Eq 'Machine:[[:space:]]+AArch64$' ||
        fail "Expected an AArch64 ELF file at $binary"
done

printf 'Verified libkar %s (arm64); Depends: %s\n' "$version" "$depends"
