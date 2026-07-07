#!/usr/bin/env bash
# Runs Checkstyle to enforce code style rules.
# Triggered as a Claude Code PostToolUse hook after Java file changes.

set -euo pipefail

echo "==> Running Checkstyle..."

if [ -f "./pom.xml" ]; then
  mvn checkstyle:check -q --no-transfer-progress 2>&1
  echo "==> Checkstyle passed."
elif [ -f "./gradlew" ]; then
  ./gradlew checkstyleMain --quiet 2>&1
  echo "==> Checkstyle passed."
else
  echo "No build file found. Skipping Checkstyle."
  exit 0
fi
