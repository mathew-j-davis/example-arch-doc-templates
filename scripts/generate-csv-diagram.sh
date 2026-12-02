#!/bin/bash
# Generate diagram from CSV files using boxesandarrows

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Load tool paths from config
source "$PROJECT_ROOT/lib/load-tool-paths.sh"

# Parameters - all required
if [ $# -lt 4 ]; then
    echo "Usage: $0 <nodes.csv> <edges.csv> <style.json> <output-name>"
    echo ""
    echo "Example:"
    echo "  $0 diagram-definitions/simple-system-nodes.csv \\"
    echo "     diagram-definitions/simple-system-edges.csv \\"
    echo "     diagram-definitions/diagram-style.json \\"
    echo "     simple-system"
    exit 1
fi

NODES_FILE="$1"
EDGES_FILE="$2"
STYLE_FILE="$3"
OUTPUT_NAME="$4"

echo "📊 Generating: $OUTPUT_NAME"

# Ensure output directory exists
mkdir -p output

# Generate SVG
node "$BOXESANDARROWS_PATH/src/index.js" \
  -n "$NODES_FILE" \
  -e "$EDGES_FILE" \
  -s "$STYLE_FILE" \
  -r svg \
  -o "output/$OUTPUT_NAME"

if [ -f "output/$OUTPUT_NAME.svg" ]; then
    echo "✅ Done: output/$OUTPUT_NAME.svg"
else
    echo "❌ SVG generation failed"
    exit 1
fi
