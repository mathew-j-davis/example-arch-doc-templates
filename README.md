# Example Architecture Template

Starter template for creating architecture diagrams and PowerPoint presentations from YAML and Markdown.

## Quick Start

**Generate your first diagram and presentation:**

```bash
# Generate diagram + PowerPoint
./scripts/build-all.sh
```

**Result:**
- `output/architecture.svg` - Architecture diagram (SVG)
- `output/architecture.png` - PNG export for presentations
- `output/example-concept-pack.pptx` - Complete PowerPoint presentation

**Additional capabilities:**

```bash
# Generate diagram from CSV files (simpler for basic diagrams)
./scripts/generate-csv-diagram.sh

# Export markdown to Word document
./scripts/export-document.sh
```

## Project Structure

```
example_architecture_template/
├── scripts/                       # Generation scripts
│   ├── generate-diagram.sh        # Generate YAML-based diagram
│   ├── generate-csv-diagram.sh    # Generate CSV-based diagram
│   ├── generate-presentation.sh   # Generate PowerPoint
│   ├── export-document.sh         # Export Markdown to Word
│   ├── build-all.sh              # Generate everything
│   └── watch.sh                  # Watch mode (auto-rebuild)
│
├── config/                        # Configuration files
│   ├── diagram-tools.config.yaml  # Tool paths
│   ├── presentation-config.yaml   # PowerPoint settings
│   └── boxwatcher.config.json    # Build automation
│
├── diagram-definitions/           # Edit your diagrams here
│   ├── example-architecture.yaml  # Architecture definition
│   ├── builds.csv                # Build configuration
│   └── png-config.json           # PNG export settings
│
├── content/                       # Edit your presentation here
│   └── example-concept-pack.md   # Presentation content (Markdown)
│
├── powerpoint-template/           # PowerPoint template
│   └── generic_template.pptx     # Clean template (no branding)
│
├── icons/                         # Icon library
├── output/                        # Generated diagrams
└── output/             # Generated presentations
```

## Creating Your First Project

### 1. Edit the Diagram

Edit `diagram-definitions/example-architecture.yaml`:

```yaml
table:
  rows:
    - columns:
        - cell: {label: "Users"}
        - cell: {label: "Web UI"}
    - columns:
        - cell: {label: "API Gateway"}
    - columns:
        - cell: {label: "Database"}
```

**Table-based layout** - No manual positioning needed:
- Define rows and columns
- System calculates positions automatically
- Supports nested tables for complex layouts

### 2. Edit the Presentation

Edit `content/example-concept-pack.md`:

```markdown
# Architecture Overview
slide-type:: title-slide
title:: My System Architecture
subtitle:: Enterprise Platform
author:: Your Name
date:: 2024-12-02

---

# System Overview
slide-type:: text-slide
title:: Key Components
category:: Overview

text::
## Presentation Layer
- Web UI for browser access
- Mobile App for iOS/Android

## Business Logic
- API Gateway for routing
- Microservices architecture
::end

---

# Architecture Diagram
slide-type:: image-slide
title:: System Architecture
category:: Technical
image:: output/architecture.png
```

### 3. Generate

```bash
./scripts/build-all.sh
```

Opens the generated PowerPoint automatically.

## Slide Types

The presentation generator supports these slide types:

- `title-slide` - Cover/title page
- `text-slide` - Text content with bullets
- `image-slide` - Full-width image
- `table` - Data tables with styling
- `executive-summary` - Executive summary format
- `section-slide` - Section divider

## Image Sizing

Control image size in your markdown:

```markdown
# My Diagram
slide-type:: image-slide
title:: Architecture
image:: output/architecture.png
image-width:: 9.5          # Optional: manual width in inches
```

**Without `image-width`:** Image is sized to fit a `{{image}}` placeholder rectangle in the template (recommended).

**With `image-width`:** Overrides placeholder bounds (useful for specific requirements).

## Sensitivity Labels

Add Microsoft Information Protection labels to generated PowerPoint files.

Configure in `config/presentation-config.yaml`:

```yaml
data-classification: official
```

Options:
- `unofficial` - UNOFFICIAL classification
- `official` - OFFICIAL classification (default)
- `official-sensitive` - OFFICIAL: Sensitive classification

**Setup:** Requires `../concept_pack/sensitivity-labels.yaml` with your organization's label GUIDs. See `../concept_pack/sensitivity-labels.example.yaml` for format.

## Development Workflow

### Watch Mode

Auto-rebuild on file changes:

```bash
./scripts/watch.sh
```

Edit YAML or Markdown files → browser auto-refreshes at http://localhost:8080.

### Individual Commands

```bash
# Just the diagram
./scripts/generate-diagram.sh

# Just the PowerPoint
./scripts/generate-presentation.sh

# Everything
./scripts/build-all.sh
```

## Configuration

### Tool Paths

Edit `config/diagram-tools.config.yaml` to point to tool installations:

```yaml
boxesandarrows_path: ../boxesandarrows
concept_pack_path: ../concept_pack
boxwatcher_path: ../boxwatcher
```

### PowerPoint Template

The template (`powerpoint-template/generic_template.pptx`) has:
- Clean professional design
- No organization branding
- 9 slide layouts
- Fully editable

**Customization:** Open in PowerPoint → View → Slide Master → edit colors/fonts/layouts.

### Slide Mappings

Edit `config/presentation-config.yaml` to map slide types to template slides:

```yaml
slide_types:
  title-slide: 1
  executive-summary: 2
  concept-slide: 3
  table: 4
  text-slide: 7
  image-slide: 8
  section-slide: 9
```

## Table Styling

Style table cells by value. Edit `config/presentation-config.yaml`:

```yaml
table_styles:
  technology-stack:
    Status:  # Column header name
      style_by_value:
        Reuse:
          fill: "E4F3F1"
          text_color: "000000"
        New:
          fill: "E7EFF6"
          text_color: "000000"
```

Then use in markdown:

```markdown
# Technology Stack
slide-type:: table
table-style:: technology-stack

| Capability | Technology | Status |
|------------|------------|--------|
| Database   | PostgreSQL | Reuse  |
| Cache      | Redis      | New    |
```

Cells are automatically colored, and a legend is generated at the bottom of the slide.

## CSV-Based Diagrams

For simpler diagrams, you can use CSV files instead of YAML. The template includes several examples:

### Examples Included

1. **Simple System** (`simple-system-*.csv`) - Basic linear flow
2. **Three-Tier Architecture** (`three-tier-*.csv`) - Presentation/Application/Data layers
3. **Microservices** (`microservices-*.csv`) - Multiple services with message queue

### Node CSV Format

**`diagram-definitions/simple-system-nodes.csv`:**

```csv
name,label,shape,x,y,w,h,anchor,css_class,hide_label,label_above,fill_color
users,"Users",rectangle,0,10,15,8,northwest,,,Application Users,
frontend,"Frontend",rectangle,20,10,15,8,northwest,,,Presentation,
```

**Key fields:**
- `name` - Unique identifier (used in edges)
- `label` - Display text (use `\n` for line breaks)
- `x,y` - Position coordinates
- `w,h` - Width and height
- `label_above` - Category label shown above the box
- `fill_color` - Background color (hex without #)

### Edge CSV Format

**`diagram-definitions/simple-system-edges.csv`:**

```csv
from,to,start_anchor,end_anchor,bb,arrow_end,label
users,frontend,east,west,bb,arrowhead,
frontend,api,east,west,bb,arrowhead,HTTPS
```

**Key fields:**
- `from,to` - Node names to connect
- `start_anchor,end_anchor` - Connection points (north/south/east/west)
- `arrow_end` - Arrow style (arrowhead, none)
- `label` - Optional edge label

### Generate CSV Diagrams

**Default (simple-system):**
```bash
./scripts/generate-csv-diagram.sh
```

**Specific diagram:**
```bash
# Three-tier architecture
./scripts/generate-csv-diagram.sh \
  diagram-definitions/three-tier-nodes.csv \
  diagram-definitions/three-tier-edges.csv \
  diagram-definitions/diagram-style.json \
  three-tier

# Microservices
./scripts/generate-csv-diagram.sh \
  diagram-definitions/microservices-nodes.csv \
  diagram-definitions/microservices-edges.csv \
  diagram-definitions/diagram-style.json \
  microservices
```

### Spatial Grid Format

For quick sketches, use a spatial grid where positions are in headers:

**`spatial-grid-example.csv`:**
```csv
y\x,0,20,40,60,80
0,,,,Frontend,
5,,Users,,,
10,,,API Gateway,,
```

**Convert to standard CSV:**
```bash
python3 scripts/convert-spatial-grid.py \
  diagram-definitions/spatial-grid-example.csv \
  diagram-definitions/spatial-grid-nodes.csv
```

### Grouped Map Format (Recommended for Layered Architectures)

Define **groups with automatic sizing** using anchor notation:

**`grouped-architecture-map.csv`:**
```csv
y\x,0,10,20,30,40,50,60,70,80
0,presentation.nw,,,,,,,,,
3,,Web UI,,Mobile App,,,,,
7,,,,,,,,,presentation.se
10,application.nw,,,,,,,,,
13,,API Gateway,,Auth Service,,Business Logic,,,
17,,,,,,,,,application.se
```

**Anchors define group boundaries:**
- `group_name.nw` = northwest corner (top-left)
- `group_name.se` = southeast corner (bottom-right)
- Group size **automatically calculated** from anchors
- Nodes between corners are **automatically grouped**

**Convert to nodes CSV:**
```bash
python3 scripts/convert-grouped-map.py \
  diagram-definitions/grouped-architecture-map.csv \
  diagram-definitions/grouped-architecture-nodes.csv
```

**Generate diagram:**
```bash
./scripts/generate-csv-diagram.sh \
  diagram-definitions/grouped-architecture-nodes.csv \
  diagram-definitions/grouped-architecture-edges.csv \
  diagram-definitions/diagram-style.json \
  grouped-architecture
```

**See:** [docs/GROUPED-MAP-FORMAT.md](docs/GROUPED-MAP-FORMAT.md) for complete documentation.

### When to use CSV vs YAML

- **CSV**: Manual positioning, simple linear flows, spreadsheet editing
- **YAML**: Auto-layout, complex nested structures, table-based layouts

## Word Document Export

Generate Word documents from Markdown using pandoc.

### Example Document

See `content/example-document.md` for a complete example with:
- Headings and sections
- Tables
- Images
- Lists and formatting

### Export to Word

```bash
./scripts/export-document.sh
```

**Custom files:**

```bash
./scripts/export-document.sh content/my-document.md output/my-document.docx
```

### Markdown Features

```markdown
---
title: My Document
author: Your Name
date: 2024-12-02
---

# Heading 1

Body text with **bold** and *italic*.

## Heading 2

- Bullet point
- Another bullet

| Column 1 | Column 2 |
|----------|----------|
| Data 1   | Data 2   |

![Diagram Caption](../output/my-diagram.png){width=100%}
```

### Requirements

**Install pandoc:**

```bash
# macOS
brew install pandoc

# Linux
apt-get install pandoc
```

## Troubleshooting

**"python3: command not found"**
```bash
brew install python3  # macOS
```

**"PNG not generated"**
```bash
npm install  # Install Node dependencies
```

**"Tool not found"**
Check paths in `config/diagram-tools.config.yaml` point to correct directories.

**"Sensitivity label not working"**
Ensure `../concept_pack/sensitivity-labels.yaml` exists with your organization's GUIDs.

## Documentation

- **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)** - System architecture and how it works
- **[docs/CONFIGURATION.md](docs/CONFIGURATION.md)** - Detailed configuration guide
- **[docs/ICON-USAGE.md](docs/ICON-USAGE.md)** - Adding icons to diagrams

## Related Tools

- **boxesandarrows** - SVG diagram renderer (table-based layout)
- **concept_pack** - PowerPoint generator from Markdown
- **boxwatcher** - Build automation and file watching

This template provides a working example integrating all three tools.

## License

This template is a starting point for your projects. Customize freely!
