#!/bin/bash
# Export markdown to Word document using pandoc

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Parameters
MARKDOWN_FILE="${1:-$PROJECT_ROOT/document-definitions/example-document.md}"
OUTPUT_FILE="${2:-$PROJECT_ROOT/output/example-document.docx}"

echo "📄 Exporting Markdown to Word"
echo "=========================================="
echo ""
echo "Input:  $MARKDOWN_FILE"
echo "Output: $OUTPUT_FILE"
echo ""

# Check if pandoc is installed
if ! command -v pandoc &> /dev/null; then
    echo "❌ pandoc not found!"
    echo ""
    echo "Please install pandoc:"
    echo "  brew install pandoc  # macOS"
    echo "  apt-get install pandoc  # Linux"
    exit 1
fi

# Check if markdown file exists
if [ ! -f "$MARKDOWN_FILE" ]; then
    echo "❌ Markdown file not found: $MARKDOWN_FILE"
    exit 1
fi

# Ensure output directory exists
mkdir -p "$(dirname "$OUTPUT_FILE")"

# Export to Word
echo "🔨 Generating Word document..."
pandoc "$MARKDOWN_FILE" -o "$OUTPUT_FILE" \
  --resource-path="$PROJECT_ROOT" \
  --standalone

if [ -f "$OUTPUT_FILE" ]; then
    echo ""
    echo "✅ Done!"
    echo ""
    echo "Generated file:"
    ls -lh "$OUTPUT_FILE"
    echo ""
    echo "Open with:"
    echo "  open \"$OUTPUT_FILE\""
else
    echo ""
    echo "❌ Word generation failed"
    exit 1
fi
