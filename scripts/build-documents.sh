#!/bin/bash
# Build all documents defined in document-definitions/documents.csv
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DOCUMENTS_CSV="$PROJECT_ROOT/document-definitions/documents.csv"

cd "$PROJECT_ROOT"

echo "📄 Building all documents..."
echo ""

if [ ! -f "$DOCUMENTS_CSV" ]; then
    echo "❌ $DOCUMENTS_CSV not found"
    exit 1
fi

# Read CSV and execute enabled commands
# Skip header line, process remaining lines
SUCCESS_COUNT=0
TOTAL_COUNT=0
FAILED=()

while IFS=',' read -r name type command enabled; do
    # Skip header
    if [ "$name" = "name" ]; then
        continue
    fi

    # Skip if not enabled
    if [ "$enabled" != "true" ]; then
        echo "⏭️  Skipping $name (disabled)"
        continue
    fi

    # Remove surrounding quotes from command if present
    command=$(echo "$command" | sed 's/^"//;s/"$//')

    TOTAL_COUNT=$((TOTAL_COUNT + 1))

    echo "============================================================"
    echo "Building: $name ($type)"
    echo "Command: $command"
    echo "============================================================"

    if eval "$command"; then
        echo "✅ $name completed"
        SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
        echo ""
    else
        echo "❌ $name failed"
        FAILED+=("$name")
        echo ""
    fi
done < "$DOCUMENTS_CSV"

echo "============================================================"
echo "DOCUMENT BUILD SUMMARY"
echo "============================================================"
echo "Total: $TOTAL_COUNT documents"
echo "✅ Successful: $SUCCESS_COUNT"

if [ ${#FAILED[@]} -gt 0 ]; then
    echo "❌ Failed: ${#FAILED[@]}"
    echo "   ${FAILED[*]}"
    exit 1
else
    echo "============================================================"
    echo ""
    echo "✅ All documents built successfully!"
fi
