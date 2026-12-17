#!/usr/bin/env bash
set -euo pipefail
echo "Note: .dxt is deprecated. Use scripts/build_mcpb.sh to build a .mcpb extension instead."
exec "$(dirname "$0")/build_mcpb.sh"
