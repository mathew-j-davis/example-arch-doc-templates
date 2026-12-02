#!/bin/bash
# Generate Word document with track changes enabled
# Combines pandoc generation + python-docx post-processing

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Check arguments
if [ $# -lt 2 ]; then
    echo "Generate Word Document with Track Changes Enabled"
    echo ""
    echo "Usage:"
    echo "  $0 <markdown-file> <output-file> [reference-doc]"
    echo ""
    echo "Arguments:"
    echo "  markdown-file  - Input markdown file"
    echo "  output-file    - Output .docx file"
    echo "  reference-doc  - Optional: Reference template for styling"
    echo ""
    echo "Example:"
    echo "  $0 document-definitions/my-doc.md output/my-doc.docx"
    echo ""
    echo "With template:"
    echo "  $0 document-definitions/my-doc.md output/my-doc.docx templates/branded.docx"
    echo ""
    echo "Requirements:"
    echo "  - pandoc (for conversion)"
    echo "  - python3 + python-docx (for track changes)"
    exit 1
fi

MARKDOWN_FILE="$1"
OUTPUT_FILE="$2"
REFERENCE_DOC="${3:-}"

# Resolve paths
MARKDOWN_FILE="$(cd "$(dirname "$MARKDOWN_FILE")" && pwd)/$(basename "$MARKDOWN_FILE")"
OUTPUT_DIR="$(dirname "$OUTPUT_FILE")"
OUTPUT_FILE="$(cd "$OUTPUT_DIR" 2>/dev/null && pwd || echo "$OUTPUT_DIR")/$(basename "$OUTPUT_FILE")"

TEMP_FILE="${OUTPUT_FILE%.docx}-temp.docx"

echo "📄 Generating Word Document with Track Changes"
echo "=============================================="
echo ""
echo "Input:  $MARKDOWN_FILE"
echo "Output: $OUTPUT_FILE"
if [ -n "$REFERENCE_DOC" ]; then
    echo "Template: $REFERENCE_DOC"
fi
echo ""

# Check if pandoc is installed
if ! command -v pandoc &> /dev/null; then
    echo "❌ pandoc not found!"
    echo ""
    echo "Install with:"
    echo "  brew install pandoc  # macOS"
    echo "  apt-get install pandoc  # Linux"
    exit 1
fi

# Check if python-docx is available
if ! python3 -c "import docx" 2>/dev/null; then
    echo "❌ python-docx not installed!"
    echo ""
    echo "Install with:"
    echo "  pip3 install python-docx"
    echo ""
    echo "This is required to enable track changes."
    exit 1
fi

# Check if markdown file exists
if [ ! -f "$MARKDOWN_FILE" ]; then
    echo "❌ Markdown file not found: $MARKDOWN_FILE"
    exit 1
fi

# Ensure output directory exists
mkdir -p "$(dirname "$OUTPUT_FILE")"

# Step 1: Generate with pandoc
echo "🔨 Step 1: Generating Word document with pandoc..."

if [ -n "$REFERENCE_DOC" ] && [ -f "$REFERENCE_DOC" ]; then
    # With reference template
    pandoc "$MARKDOWN_FILE" -o "$TEMP_FILE" \
        --reference-doc="$REFERENCE_DOC" \
        --resource-path="$PROJECT_ROOT"
else
    # Without template (standalone)
    pandoc "$MARKDOWN_FILE" -o "$TEMP_FILE" \
        --resource-path="$PROJECT_ROOT" \
        --standalone
fi

echo "✅ Generated temporary document"
echo ""

# Step 2: Enable track changes
echo "🔨 Step 2: Enabling track changes..."
python3 "$SCRIPT_DIR/enable-track-changes.py" "$TEMP_FILE" "$OUTPUT_FILE"

# Clean up temp file
rm "$TEMP_FILE"
echo ""
echo "🗑️  Cleaned up temporary file"
echo ""

# Done
if [ -f "$OUTPUT_FILE" ]; then
    echo "✅ Done!"
    echo ""
    echo "Generated file:"
    ls -lh "$OUTPUT_FILE"
    echo ""
    echo "Track changes is ENABLED in this document."
    echo "When opened in Word, tracking mode will be active."
else
    echo ""
    echo "❌ Generation failed"
    exit 1
fi
