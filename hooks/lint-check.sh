#!/usr/bin/env bash
# hooks/lint-check.sh — PostToolUse hook for Python/FastAPI projects
# Runs Ruff on any .py file that was just written or edited.
# Prints warnings but NEVER blocks (exit 0 always) — keeps Claude flowing.

set -euo pipefail

HOOK_INPUT=$(cat)
TOOL_NAME=$(echo "$HOOK_INPUT" | jq -r '.tool_name // ""')

# Only act on Edit/Write tool calls
if [[ "$TOOL_NAME" != "Edit" && "$TOOL_NAME" != "Write" ]]; then
  exit 0
fi

FILE_PATH=$(echo "$HOOK_INPUT" | jq -r '.tool_input.file_path // ""')

# Only lint Python files
if [[ "$FILE_PATH" != *.py ]]; then
  exit 0
fi

# Skip if file doesn't exist (Write that was blocked, etc.)
if [[ ! -f "$FILE_PATH" ]]; then
  exit 0
fi

# Run ruff if available
if ! command -v ruff &>/dev/null; then
  exit 0
fi

echo "--- Ruff lint: $FILE_PATH ---"
ruff check "$FILE_PATH" --output-format=concise 2>&1 || true
ruff format --check "$FILE_PATH" 2>&1 | grep -v "^1 file" | head -5 || true

exit 0
