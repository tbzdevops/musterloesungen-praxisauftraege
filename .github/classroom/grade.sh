#!/usr/bin/env bash
set -euo pipefail

run_python() {
  local candidate

  for candidate in python3 python py .venv/bin/python; do
    if command -v "$candidate" >/dev/null 2>&1 && [ -x "$(command -v "$candidate")" ]; then
      "$candidate" "$@"
      return
    fi
  done

  echo "Kein passender Python-Interpreter gefunden."
  exit 127
}

run_python .github/classroom/check_workflow.py
