#!/usr/bin/env bash
set -euo pipefail

http_violations=$(grep -rl "package:http" lib/ 2>/dev/null | grep -v -e "core/api" -e "_repository.dart" || true)
if [[ -n "$http_violations" ]]; then
  echo "Layer violation: package:http imported outside core/api or *_repository.dart:"
  echo "$http_violations"
  exit 1
fi

material_violations=$(grep -rl "package:flutter/material" lib/ 2>/dev/null | grep -e "_model.dart" -e "_repository.dart" -e "core/api" || true)
if [[ -n "$material_violations" ]]; then
  echo "Layer violation: package:flutter/material imported in model, repository, or core/api:"
  echo "$material_violations"
  exit 1
fi

echo "Layer check passed."
