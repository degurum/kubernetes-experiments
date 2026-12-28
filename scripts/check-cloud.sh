#!/usr/bin/env bash
# Use local checks by default. Only CI requests rule updates.
set -euo pipefail
unset CDPATH
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

if ! command -v trivy >/dev/null; then
  echo "Trivy is required. Check the version in .github/workflows/trivy.yml." >&2
  exit 1
fi

options=(--exit-code 1 --no-progress --disable-telemetry)
if [[ $# == 0 ]]; then
  options+=(--offline-scan --skip-version-check --skip-check-update)
elif [[ $# != 1 || $1 != --ci ]]; then
  echo 'Usage: bash scripts/check-cloud.sh [--ci]' >&2
  exit 2
fi

# Report locations and rule names only. Never print matched source lines.
trivy fs "${options[@]}" --scanners secret --secret-config trivy-secret.yaml \
  --skip-dirs .git --format template \
  --template '{{range .}}{{$file := .Target}}{{range .Secrets}}{{printf "%s:%d %s\n" $file .StartLine .RuleID}}{{end}}{{end}}' .
echo 'Secret scan passed (including Markdown).'

# Other formats (e.g. JSON and Dockerfile) also need scanning. A failed
# directory traversal must not be mistaken for an empty set of inputs.
candidate=$(find experiments ! -type d ! \( -type f -name README.md \) -print -quit)
if [[ -z "$candidate" ]]; then
  echo 'No experiment files other than READMEs. Skipping configuration scan.'
  exit 0
fi
trivy fs "${options[@]}" --scanners misconfig --severity HIGH,CRITICAL experiments/
