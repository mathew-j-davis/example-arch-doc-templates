#!/bin/bash
# Build all diagrams defined in builds.csv using boxwatcher
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
BOXWATCHER_DIR="$(cd "$PROJECT_ROOT/../boxwatcher" && pwd)"

cd "$PROJECT_ROOT"

echo "🔨 Building all diagrams..."
echo "Using boxwatcher from: $BOXWATCHER_DIR"
echo ""

# Call boxwatcher's build-all.js
node "$BOXWATCHER_DIR/build-all.js"
