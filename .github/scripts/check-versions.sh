#!/usr/bin/env bash
# The connector version is in four files; they must agree. On a release build the tag must match too.
# Run from the repository root.
#
# Usage: check-versions.sh [tag, e.g. v2.0.4]
set -euo pipefail

pom="$(sed -n '0,/<artifactId>smtp-receiver-connector<\/artifactId>/d; s|.*<version>\(.*\)</version>.*|\1|p' pom.xml | head -1)"
source="$(sed -n 's|.*<pluginVersion>\(.*\)</pluginVersion>.*|\1|p' src/main/resources/source.xml)"
store="$(sed -n 's|.*"version": *"\([^"]*\)".*|\1|p' oie.json | head -1)"
web="$(sed -n 's|.*"version": *"\([^"]*\)".*|\1|p' webadmin/plugin.json | head -1)"

echo "pom.xml: ${pom}, source.xml: ${source}, oie.json: ${store}, webadmin/plugin.json: ${web}"
if [ -z "${pom}" ] || [ "${pom}" != "${source}" ] || [ "${pom}" != "${store}" ] || [ "${pom}" != "${web}" ]; then
  echo "The versions differ; set the same version in all four files." >&2
  exit 1
fi

tag="${1:-}"
if [ -n "${tag}" ] && [ "${tag}" != "v${pom}" ]; then
  echo "Tag ${tag} does not match version ${pom} (expected v${pom})." >&2
  exit 1
fi
echo "Version ${pom} OK"
