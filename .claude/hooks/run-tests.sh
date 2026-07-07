#!/usr/bin/env bash
# Runs the Maven test suite and reports results.
# Triggered as a Claude Code PostToolUse hook after significant code changes.

set -euo pipefail

echo "==> Running Spring Boot tests..."

if [ -f "./pom.xml" ]; then
  mvn test -q --no-transfer-progress 2>&1
  echo "==> Tests passed."
elif [ -f "./gradlew" ]; then
  ./gradlew test --quiet 2>&1
  echo "==> Tests passed."
else
  echo "No build file found (pom.xml or gradlew). Skipping tests."
  exit 0
fi
