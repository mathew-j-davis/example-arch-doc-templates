#!/bin/bash
# Simple wrapper - generates PowerPoint from markdown

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Load tool paths from config
source "$PROJECT_ROOT/lib/load-tool-paths.sh"

# Ensure output directory exists
mkdir -p "$PROJECT_ROOT/output-powerpoint"

# Call concept_pack's build-presentation.sh with our parameters
"$CONCEPT_PACK_PATH/build-presentation.sh" \
  "$PROJECT_ROOT/content/example-concept-pack.md" \
  "$PROJECT_ROOT/output-powerpoint" \
  "$PROJECT_ROOT/config/presentation-config.yaml"
