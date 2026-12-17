#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
DXT_DIR="$REPO_ROOT/dxt"
OUTPUT="$REPO_ROOT/garmin-mcp.mcpb"

if ! command -v mcpb >/dev/null 2>&1; then
  echo "mcpb CLI not found. Install it with:"
  echo "  npm install -g @anthropic-ai/mcpb"
  echo "or run once with npx:"
  echo "  npx @anthropic-ai/mcpb pack"
  exit 1
fi

cd "$DXT_DIR"
mcpb pack . "$OUTPUT"
echo "Built: $OUTPUT ($(du -h "$OUTPUT" | cut -f1))"
