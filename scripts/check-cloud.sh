#!/usr/bin/env bash
# Local checks for a checkout without cluster credentials or registry access.
set -euo pipefail
unset CDPATH
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

if ! command -v trivy >/dev/null; then
  echo "Trivy is required. Check the version in .github/workflows/trivy.yml." >&2
  exit 1
fi

options=(--exit-code 1 --no-progress --disable-telemetry --offline-scan
         --skip-version-check --skip-check-update)

# Report locations and rule names only. Never print matched source lines.
trivy fs "${options[@]}" --scanners secret --secret-config trivy-secret.yaml \
  --skip-dirs .git --format template \
  --template '{{range .}}{{$file := .Target}}{{range .Secrets}}{{printf "%s:%d %s\n" $file .StartLine .RuleID}}{{end}}{{end}}' .
echo 'Secret scan passed (including Markdown).'

manifest=$(find experiments -type f \( -name '*.yaml' -o -name '*.yml' \) -print -quit)
if [[ -z "$manifest" ]]; then
  echo 'No YAML files in experiments/. Continuing with other supported configuration files.'
fi
trivy fs "${options[@]}" --scanners misconfig --severity HIGH,CRITICAL experiments/
