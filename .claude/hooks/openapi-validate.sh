#!/usr/bin/env bash
# Validates the generated OpenAPI spec against the OpenAPI 3.0 schema.
# Requires the app to be running locally, or generates the spec via Maven plugin.

set -euo pipefail

SPEC_PATH="${OPENAPI_SPEC_PATH:-./target/openapi.json}"

echo "==> Validating OpenAPI spec at $SPEC_PATH..."

if ! command -v npx &>/dev/null; then
  echo "npx not found. Install Node.js to enable OpenAPI validation."
  exit 0
fi

# Generate spec via Springdoc if app isn't running
if [ ! -f "$SPEC_PATH" ]; then
  if [ -f "./pom.xml" ]; then
    echo "==> Generating OpenAPI spec via Maven..."
    mvn springdoc-openapi:generate -q --no-transfer-progress 2>&1 || {
      echo "Could not generate spec. Is the springdoc-openapi-maven-plugin configured?"
      exit 0
    }
  fi
fi

if [ -f "$SPEC_PATH" ]; then
  npx --yes @redocly/cli lint "$SPEC_PATH" --format=summary
  echo "==> OpenAPI spec is valid."
else
  echo "==> Spec file not found at $SPEC_PATH. Skipping validation."
fi
