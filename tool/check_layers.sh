#!/usr/bin/env bash
set -e
# package:http is allowed only in core/api and repository files.
matches=$(grep -rl "package:http" lib/ || true)
for file in $matches; do
  case "$file" in
    lib/core/api/*|lib/features/*/*_repository.dart) ;;
    *) echo "Forbidden http import: $file"; exit 1 ;;
  esac
done
