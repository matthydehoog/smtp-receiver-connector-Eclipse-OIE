#!/usr/bin/env bash
# Attaches the built zip and its SHA-256 to a published GitHub release, and adds the checksum to
# the release notes. A release that already has the zip is left alone, because a new build of the
# same code is a different file (timestamps) and its checksum would not match the attached zip.
# Run from the repository root.
#
# Usage: release.sh <tag, e.g. v2.0.4>. Needs GH_TOKEN. DRY_RUN=1 prints instead of doing.
set -euo pipefail

tag="${1:?tag, e.g. v2.0.4}"
version="${tag#v}"
zip="target/smtp-receiver-connector-${version}.zip"
sum="${zip}.sha256"
name="$(basename "${zip}")"
run() { if [ "${DRY_RUN:-}" = "1" ]; then echo "DRY RUN: $*"; else "$@"; fi; }

[ -f "${zip}" ] || { echo "${zip} not found; build first" >&2; exit 1; }
(cd "$(dirname "${zip}")" && sha256sum "${name}") > "${sum}"
checksum="$(awk '{print $1}' "${sum}")"
echo "SHA-256 of ${name}: ${checksum}"

if gh release view "${tag}" --json assets -q '.assets[].name' | grep -qx "${name}"; then
  echo "Release ${tag} already has ${name}; left as it is"
  exit 0
fi

run gh release upload "${tag}" "${zip}" "${sum}"
notes="$(gh release view "${tag}" --json body -q .body)"
run gh release edit "${tag}" --notes "${notes}

SHA-256 of \`${name}\`: \`${checksum}\`"
