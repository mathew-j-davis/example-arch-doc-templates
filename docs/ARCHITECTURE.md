# System Architecture

This document explains how the diagram and presentation generation system works.

## Overview

The system has three main components:

1. **Diagram Generation** - YAML → Positioned boxes → SVG diagram → PNG export
2. **Presentation Generation** - Markdown → PowerPoint slides
3. **Build Automation** - Watch files and auto-rebuild

## Diagram Generation Pipeline

### Step 1: YAML Definition → Positioned Boxes

**Input:** `diagram-definitions/example-architecture.yaml`

```yaml
table:
  rows:
    - columns:
        - cell: {label: "Users"}
        - cell: {label: "Web UI"}
```

**Tool:** `concept_pack/table-to-diagram.py`

**Output:** `output/architecture-positioned.yaml`

```yaml
elements:
  - type: box
    position: {x: 100, y: 50}
    size: {width: 200, height: 80}
    label: "Users"
```

The layout engine:
- Calculates positions for every cell
- Handles nested tables recursively
- Applies consistent spacing
- No manual positioning required

### Step 2: Positioned Boxes → SVG Diagram

**Input:** `output/architecture-positioned.yaml`

**Tool:** `boxesandarrows`

**Output:** `output/architecture.svg`

The SVG renderer:
- Draws boxes at calculated positions
- Applies styling (colors, borders, fonts)
- Renders connections between boxes
- Adds icons if specified
- Creates publication-quality SVG

### Step 3: SVG → PNG Export

**Input:** `output/architecture.svg`

**Tool:** ImageMagick (via Node.js wrapper)

**Output:** `output/architecture.png`

Configuration in `diagram-definitions/png-config.json`:

```json
{
  "width": 2400,
  "density": 300
}
```

High-resolution PNG suitable for PowerPoint presentations.

## Presentation Generation Pipeline

### Step 1: Markdown → PowerPoint Slides

**Input:** `content/example-concept-pack.md`

```markdown
# My Title
slide-type:: title-slide
title:: Presentation Title
author:: Your Name

---

# Content
slide-type:: text-slide
title:: Slide Title
text::
Your content here
::end
```

**Tool:** `concept_pack/generate-concept-pack-v4-dynamic-fixed.py`

**Template:** `powerpoint-template/generic_template.pptx`

**Output:** `output-powerpoint/example-concept-pack.pptx`

The generator:
1. Parses markdown into sections (separated by `---`)
2. Extracts fields (title, author, text, image paths, etc.)
3. Clones appropriate slide from template based on `slide-type`
4. Populates placeholders with content
5. Inserts images and tables
6. Applies styling based on configuration

### Step 2: Add Sensitivity Label (Optional)

**Input:** Generated PowerPoint

**Tool:** `concept_pack/add_sensitivity_label.py`

**Output:** PowerPoint with Microsoft Information Protection metadata

Adds XML properties to the PowerPoint file:
- `MSIP_Label_{GUID}_Enabled = true`
- `MSIP_Label_{GUID}_Method = Privileged`
- Label-specific metadata

Configuration in `config/presentation-config.yaml`:

```yaml
data-classification: official
```

Label GUIDs are organization-specific and stored in `../concept_pack/sensitivity-labels.yaml` (not committed to git).

## Build Automation

### File Watching

**Tool:** `boxwatcher` + `nodemon` + `live-server`

**Script:** `scripts/watch.sh`

**How it works:**
1. `nodemon` watches for file changes in:
   - `diagram-definitions/*.yaml`
   - `content/*.md`
   - `config/*.yaml`

2. On change, runs build script:
   - Regenerates diagram (if YAML changed)
   - Regenerates presentation (if Markdown changed)

3. `live-server` serves `output/` at http://localhost:8080
   - Auto-refreshes browser when files change

### Build Configuration

**File:** `config/boxwatcher.config.json`

```json
{
  "watch": [
    "diagram-definitions/**/*.yaml",
    "content/**/*.md"
  ],
  "build_command": "./scripts/build-all.sh"
}
```

## Design Principles

### Clean Separation

**Tool repositories** (never modified):
- `../boxesandarrows/` - SVG rendering engine
- `../concept_pack/` - PowerPoint generator
- `../boxwatcher/` - Build automation

**Project files** (customize these):
- `diagram-definitions/` - Your diagrams
- `content/` - Your presentations
- `config/` - Your settings
- `output/` - Generated files

This separation allows:
- Multiple projects using the same tools
- Tool updates don't affect projects
- Each project has its own config and content

### Configuration Over Code

All project-specific behavior is configured, not coded:

- **Tool paths:** `config/diagram-tools.config.yaml`
- **Slide mappings:** `config/presentation-config.yaml`
- **Table styling:** `config/presentation-config.yaml`
- **Build triggers:** `config/boxwatcher.config.json`

No Python or JavaScript editing required for typical use.

### Declarative Content

Both diagrams and presentations use declarative formats:

**Diagrams (YAML):** Describe what, not where
```yaml
table:
  rows:
    - columns:
        - cell: {label: "Service A"}
        - cell: {label: "Service B"}
```

**Presentations (Markdown):** Describe content, not layout
```markdown
# My Slide
slide-type:: text-slide
title:: Overview
text:: Your content here
```

The tools handle positioning, styling, and rendering.

## Image Sizing System

### Placeholder-Based Sizing

The PowerPoint template can contain a shape with text `{{image}}` on the image-slide layout.

When the generator encounters an `image::` field:

1. **Finds placeholder:** Searches for shapes containing `{{image}}` text
2. **Reads bounds:** Gets placeholder width and height
3. **Scales image:** Fits image within bounds, maintaining aspect ratio
4. **Centers:** Positions image in center of placeholder area
5. **Removes placeholder:** Deletes the `{{image}}` shape

This allows the template designer to control default image sizing without code changes.

### Manual Override

Markdown can specify dimensions:

```markdown
image:: output/architecture.png
image-width:: 9.5
```

Manual dimensions override placeholder bounds.

## Table Styling System

### Style Configuration

Define styles in `config/presentation-config.yaml`:

```yaml
table_styles:
  my-style-name:
    ColumnName:
      style_by_value:
        ValueA:
          fill: "E4F3F1"
          text_color: "000000"
        ValueB:
          fill: "E7EFF6"
```

### Application in Markdown

```markdown
# My Table
slide-type:: table
table-style:: my-style-name

| ColumnName | Other |
|------------|-------|
| ValueA     | ...   |
| ValueB     | ...   |
```

### Rendering Process

1. Generator parses markdown table
2. Looks up `table-style` in config
3. For each cell in styled column:
   - Checks cell value against `style_by_value`
   - Applies fill color and text color if match found
4. Removes template placeholder rows (keeps only data rows)
5. Generates legend/key at bottom of slide showing styled values

The key is generated dynamically by:
- Reading the actual table in the slide
- Collecting unique values that have styles
- Creating colored boxes with labels at the bottom

## Tool Integration

### Script Hierarchy

```
scripts/build-all.sh
├── scripts/generate-diagram.sh
│   └── concept_pack/table-to-diagram.py
│   └── boxesandarrows (SVG render)
│   └── Node.js PNG export
└── scripts/generate-presentation.sh
    └── concept_pack/generate-concept-pack-v4-dynamic-fixed.py
    └── concept_pack/add_sensitivity_label.py
```

Each script:
- Loads tool paths from `config/diagram-tools.config.yaml`
- Uses absolute paths (no assumptions about current directory)
- Logs progress to stdout
- Returns non-zero exit code on error

### Path Resolution

The `lib/load-tool-paths.sh` helper loads configuration:

```bash
source lib/load-tool-paths.sh

# Now available:
# $BOXESANDARROWS_PATH
# $CONCEPT_PACK_PATH
# $BOXWATCHER_PATH
```

This allows consistent path resolution across all scripts.

## Extension Points

### Custom Slide Types

1. Add slide layout to PowerPoint template
2. Add mapping to `config/presentation-config.yaml`:
   ```yaml
   slide_types:
     my-custom-slide: 10
   ```
3. Use in markdown:
   ```markdown
   # My Slide
   slide-type:: my-custom-slide
   ```

### Custom Table Styles

Add to `config/presentation-config.yaml`:

```yaml
table_styles:
  my-new-style:
    Status:
      style_by_value:
        # ... your styles
```

### Custom Icons

Place SVG files in `icons/` and reference in diagram YAML:

```yaml
- cell:
    label: "Service"
    icon: "icons/my-icon.svg"
```

### Custom Colors

Edit `diagram-definitions/diagram-config.yaml` (optional):

```yaml
colors:
  box:
    edge: '1F6FA8'
    fill: 'E8F4F8'
```

## Performance Considerations

**Diagram generation:** Fast (~100ms)
- Pure Python calculation
- No external dependencies

**SVG rendering:** Moderate (~500ms)
- Depends on diagram complexity
- Node.js overhead

**PNG export:** Slow (1-2s)
- ImageMagick processing
- High resolution output

**PowerPoint generation:** Moderate (~1s)
- Depends on number of slides
- Image insertion is slowest part

**Watch mode:** Efficient
- Only rebuilds changed components
- Diagram changes don't trigger PowerPoint rebuild
- Markdown changes don't trigger diagram rebuild
