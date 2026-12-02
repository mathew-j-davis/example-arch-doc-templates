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
- `output-powerpoint/example-concept-pack.pptx` - Complete PowerPoint presentation

## Project Structure

```
example_architecture_template/
├── scripts/                       # Generation scripts
│   ├── generate-diagram.sh        # Generate architecture diagram
│   ├── generate-presentation.sh   # Generate PowerPoint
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
└── output-powerpoint/             # Generated presentations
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
