#!/bin/bash
# Build everything: diagrams (dependency) → documents

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "🔨 Building Everything"
echo "================================="
echo ""

# Step 1: Generate all diagrams (dependencies for documents)
echo "Step 1: Building diagrams..."
"$SCRIPT_DIR/build-diagrams.sh"
"$SCRIPT_DIR/generate-diagram.sh"

echo ""
echo "================================="
echo ""

# Step 2: Generate all documents (PowerPoint, Word, etc.)
echo "Step 2: Building documents..."
"$SCRIPT_DIR/build-documents.sh"

echo ""
echo "================================="
echo "✅ Build complete!"
echo ""
echo "Generated:"
echo "  📊 Diagrams: output/*.svg"
echo "  📄 Documents: output/*.pptx, output/*.docx"
