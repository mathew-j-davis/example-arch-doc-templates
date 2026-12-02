# How to Run Sample Diagrams

## Quick Start

**Build all diagrams at once:**
```bash
./scripts/build-diagrams.sh
```

**Watch mode (auto-rebuild on changes):**
```bash
./scripts/watch.sh
```

## Understanding Coordinates

**All diagram files use GRID coordinates, not pixels!**

Both CSV nodes files and map files use a semantic grid coordinate system:
- Example: `x=25, y=5, w=15, h=6` are grid units
- The style JSON defines grid-to-pixel scaling (default: 20x)
- Grid coordinates × 20 = pixels in SVG output
- Example: `x=25` (grid) × 20 = `x=500` (pixels)

**CSV Nodes files:**
- Contains x,y,w,h all in one file (positions + dimensions)
- Explicit control over layout, sizing, and styling
- Use page.scale in style JSON to convert grid coordinates to pixels
- Grid coordinates make diagrams easy to lay out and reason about!

## Build System

This project uses **BoxWatcher** - a shared build system that reads `diagram-definitions/builds.csv` to know what to build.

**All diagrams are defined in:** `diagram-definitions/builds.csv`

```csv
name,command,enabled
simple-system,"node ../boxesandarrows/src/index.js -n diagram-definitions/simple-system-nodes.csv ...",true
three-tier,"node ../boxesandarrows/src/index.js ...",true
microservices,"node ../boxesandarrows/src/index.js ...",true
grouped-with-boxes,"node ../boxesandarrows/src/index.js ...",true
```

Set `enabled` to `false` to skip a diagram during builds.

**See:** `DIAGRAM-TOOLS.md` for complete documentation of the build system.

## Individual Diagrams

### 1. YAML Diagram (Table-based, Auto-layout)

```bash
./scripts/generate-diagram.sh
```

**Output:** `output/architecture.svg`

### 2. CSV Diagrams (Explicit positioning and full control)

All CSV diagrams are defined in `diagram-definitions/builds.csv`:

```csv
name,command,enabled
simple-system,"node ../boxesandarrows/src/index.js -n diagram-definitions/simple-system-nodes.csv -e diagram-definitions/simple-system-edges.csv -s diagram-definitions/diagram-style.json -r svg -o output/simple-system",true
three-tier,"node ../boxesandarrows/src/index.js -n diagram-definitions/three-tier-nodes.csv -e diagram-definitions/three-tier-edges.csv -s diagram-definitions/diagram-style.json -r svg -o output/three-tier",true
microservices,"node ../boxesandarrows/src/index.js -n diagram-definitions/microservices-nodes.csv -e diagram-definitions/microservices-edges.csv -s diagram-definitions/diagram-style.json -r svg -o output/microservices",true
grouped-with-boxes,"node ../boxesandarrows/src/index.js -n diagram-definitions/grouped-with-boxes-nodes.csv -e diagram-definitions/grouped-architecture-edges.csv -s diagram-definitions/diagram-style.json -r svg -o output/grouped-with-boxes",true
```

Build all at once:
```bash
./scripts/build-diagrams.sh
```

**Outputs:**
- `output/simple-system.svg` - 5 nodes, linear flow
- `output/three-tier.svg` - 8 nodes, 3 tiers
- `output/microservices.svg` - 10 nodes, color-coded
- `output/grouped-with-boxes.svg` - 3 groups + 8 nodes

**Grouped Architecture with Boxes:**
```bash
./scripts/generate-csv-diagram.sh \
  diagram-definitions/grouped-with-boxes-nodes.csv \
  diagram-definitions/grouped-architecture-edges.csv \
  diagram-definitions/diagram-style.json \
  grouped-with-boxes
```
**Output:** `output/grouped-with-boxes.svg`

This example demonstrates **grouped architecture diagrams**:
- Group boxes defined with `css_class: group` in the nodes CSV
- Three-tier architecture: Presentation, Application, and Data layers
- Groups: 70×12 grid units = 1400×240 pixels (light gray, dashed border)
- Nodes: 15×6 grid units = 300×120 pixels (colored by tier)
- Explicit positioning allows precise control over layout

## Generate Everything

```bash
# YAML diagram
./scripts/generate-diagram.sh

# All CSV diagrams
for diagram in simple-system three-tier microservices; do
  ./scripts/generate-csv-diagram.sh \
    diagram-definitions/${diagram}-nodes.csv \
    diagram-definitions/${diagram}-edges.csv \
    diagram-definitions/diagram-style.json \
    ${diagram}
done

# Grouped architecture
./scripts/generate-csv-diagram.sh \
  diagram-definitions/grouped-with-boxes-nodes.csv \
  diagram-definitions/grouped-architecture-edges.csv \
  diagram-definitions/diagram-style.json \
  grouped-with-boxes

# Map files
node ../boxesandarrows/src/index.js \
  -m diagram-definitions/simple-map.csv \
  -s diagram-definitions/diagram-style.json \
  -r svg \
  -o output/simple-map

echo "✅ All diagrams generated in output/"
ls -lh output/*.svg
```

## View Diagrams

**Open in browser:**
```bash
open output/architecture.svg
open output/simple-system.svg
open output/three-tier.svg
open output/microservices.svg
open output/grouped-with-boxes.svg
```

**Or open output folder:**
```bash
open output/
```

## Export to Word Document

```bash
./scripts/export-document.sh
open output/example-document.docx
```

## Generate PowerPoint

```bash
./scripts/generate-presentation.sh
open output/example-concept-pack.pptx
```
