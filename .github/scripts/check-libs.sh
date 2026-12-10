#!/usr/bin/env bash
# The engine only loads the lib/ jars that source.xml names, with their versions in the file name.
# Checks that the built zip's lib/ holds exactly those jars, so a dependency update (Dependabot)
# that is not also made in source.xml fails the build instead of the installed connector.
# Run from the repository root after `mvn package`.
set -euo pipefail

zip="$(ls target/smtp-receiver-connector-*.zip | head -1)"
in_zip="$(unzip -Z1 "${zip}" | sed -n 's|^smtp-receiver/\(lib/[^/]\+\.jar\)$|\1|p' | sort)"
in_source="$(sed -n 's|.*<library [^>]*path="\(lib/[^"]*\)".*|\1|p' src/main/resources/source.xml | sort)"

if [ "${in_zip}" != "${in_source}" ]; then
  echo "lib/ in $(basename "${zip}") does not match the library paths in source.xml:" >&2
  diff <(echo "${in_source}") <(echo "${in_zip}") --label source.xml --label zip >&2 || true
  exit 1
fi
echo "lib/ matches source.xml:"
echo "${in_zip}"
