#!/bin/bash
# Simple wrapper - calls concept_pack with this project's paths

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Load tool paths from config
source "$PROJECT_ROOT/lib/load-tool-paths.sh"

# Call concept_pack's build-diagram.sh with our parameters
"$CONCEPT_PACK_PATH/build-diagram.sh" \
  "$PROJECT_ROOT/diagram-definitions/example-architecture.yaml" \
  "architecture" \
  "$PROJECT_ROOT"
