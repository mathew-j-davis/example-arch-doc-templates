# Example Architecture Template

Complete starter template for creating architecture diagrams and PowerPoint presentations using the concept pack system.

## 🚀 Quick Start

**Generate your first diagram and presentation in 2 commands:**

```bash
# 1. Generate diagram
./scripts/generate-diagram.sh

# 2. Generate everything (diagram + PowerPoint + sensitivity label)
./scripts/build-all.sh
```

**Result:**
- `output/architecture.svg` - Your architecture diagram
- `output/architecture.png` - PNG for presentations
- `output-powerpoint/example-concept-pack.pptx` - Full PowerPoint with OFFICIAL sensitivity label

📖 **New user?** Start with [QUICKSTART.md](QUICKSTART.md) for a 5-minute guide.

## 📁 Project Structure

```
example_architecture_template/
├── README.md                      # 👈 You are here
├── QUICKSTART.md                  # 5-minute getting started guide
│
├── scripts/                       # 🔧 Generation scripts
│   ├── generate-diagram.sh        # Generate architecture diagram
│   ├── generate-presentation.sh   # Generate PowerPoint
│   ├── build-all.sh              # Generate everything
│   └── watch.sh                  # Watch mode with live-reload
│
├── config/                        # ⚙️ Configuration files
│   ├── diagram-tools.config.yaml  # Tool paths (boxesandarrows, concept_pack, etc.)
│   ├── presentation-config.yaml   # PowerPoint template and settings
│   └── boxwatcher.config.json    # Build automation config
│
├── content/                       # ✏️ Edit your content here
│   └── example-concept-pack.md   # Presentation content (markdown)
│
├── diagram-definitions/           # 📐 Edit your diagrams here
│   ├── example-architecture.yaml  # Architecture diagram definition
│   ├── builds.csv                # Build configuration
│   ├── png-config.json           # PNG export settings
│   └── diagram-config.yaml       # Diagram styling (optional)
│
├── docs/                          # 📚 Detailed documentation
│   ├── ARCHITECTURE.md           # Design principles & clean separation
│   ├── CONFIGURATION.md          # Configuration guide
│   └── ICON-USAGE.md             # Icon library guide
│
├── powerpoint-template/           # 📊 PowerPoint template
│   └── clean_template.pptx       # Clean template (no branding)
│
├── icons/                         # 🎨 Icon library
├── lib/                           # 🔨 Helper libraries
├── output/                        # 📤 Generated diagrams (SVG, PNG)
└── output-powerpoint/             # 📤 Generated presentations
```

## 🎯 What to Edit

### For Your First Project

1. **Edit diagram** → `diagram-definitions/example-architecture.yaml`
   - Change labels, add layers, modify components
   
2. **Edit presentation** → `content/example-concept-pack.md`
   - Change title, content, add slides

3. **Generate** → `./scripts/build-all.sh`

### Configuration

**Tool Paths:**
Edit `config/diagram-tools.config.yaml` to point to your tool installations:
```yaml
boxesandarrows_path: ../boxesandarrows
concept_pack_path: ../concept_pack
boxwatcher_path: ../boxwatcher
```

**PowerPoint Settings:**
Edit `config/presentation-config.yaml` for:
- Template selection
- Data classification level
- Slide type mappings

## 📊 Generating PowerPoint

### Complete Workflow

```bash
# Step 1: Generate presentation
python3 ../concept_pack/generate-concept-pack-v4-dynamic-fixed.py \
  content/example-concept-pack.md \
  output-powerpoint/presentation.pptx \
  config/presentation-config.yaml

# Step 2: Add Microsoft sensitivity label
python3 ../concept_pack/add_sensitivity_label.py \
  output-powerpoint/presentation.pptx \
  output-powerpoint/presentation.pptx \
  official
```

**Or use the wrapper script:**
```bash
./scripts/generate-presentation.sh
```

### Sensitivity Labels

The system supports Microsoft Information Protection sensitivity labels:
- `unofficial` - UNOFFICIAL classification
- `official` - OFFICIAL classification (default)
- `official-sensitive` - OFFICIAL: Sensitive classification

Configured in `config/presentation-config.yaml`:
```yaml
data-classification: official
```

## 🔄 Development Workflow

**Watch Mode** - See changes instantly:

```bash
# Start watch mode
./scripts/watch.sh

# Edit files in another terminal
# → Browser auto-refreshes at http://localhost:8080
```

## 📐 Architecture Diagrams

### Table-Based Layout

Diagrams use a **table-based approach** - no manual positioning needed:

```yaml
table:
  rows:
    - columns:
        - cells_stack:          # Vertical stack
            - label: "USERS"
            - label: "Customers"
        - table:                # Nested table
            rows:
              - columns:
                  - cell: {label: "Web UI"}
                  - cell: {label: "Mobile"}
```

The system automatically:
- Calculates positions
- Handles spacing
- Nests unlimited levels
- Applies consistent styling

### Customization

**Colors & Styling:**
Edit `diagram-definitions/diagram-config.yaml` (optional):
```yaml
colors:
  box:
    edge: '1F6FA8'    # Border color
    fill: 'E8F4F8'    # Fill color
```

**Icons:**
See `docs/ICON-USAGE.md` for adding icons to diagram cells.

## 🎨 PowerPoint Content

### Markdown Format

Edit `content/example-concept-pack.md`:

```markdown
# Your Title
slide-type:: title-slide
title:: Your Presentation
subtitle:: Your Subtitle
author:: Your Name
date:: 2024-12-01
data-classification:: Official

---

# Content Slide
slide-type:: text-slide
title:: Slide Title

text::
Your content here with **bold** and *italic* formatting.

- Bullet points
- Support markdown
::end

---

# Image Slide
slide-type:: image-slide
title:: Architecture
image:: output/architecture.png
image-width:: 9.5
```

**Supported slide types:**
- `title-slide` - Title/cover
- `text-slide` - Text with bullets
- `image-slide` - Full-width image
- `executive-summary` - Executive summary format
- `section-slide` - Section divider

## 📚 Documentation

- **[QUICKSTART.md](QUICKSTART.md)** - 5-minute quick start
- **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)** - Design principles and clean separation
- **[docs/CONFIGURATION.md](docs/CONFIGURATION.md)** - Configuration guide
- **[docs/ICON-USAGE.md](docs/ICON-USAGE.md)** - Icon library usage

## 🔧 Troubleshooting

**"python3: command not found"**
```bash
brew install python3  # macOS
```

**"PNG not generated"**
```bash
npm install  # Install Node dependencies for PNG generation
```

**"Tool not found"**
Check tool paths in `config/diagram-tools.config.yaml`

**"Sensitivity label not working"**
Ensure `../concept_pack/sensitivity-labels.yaml` exists with your organization's label GUIDs. See `../concept_pack/README.md` for setup.

## 🎓 Examples

This template includes:
- ✅ Working architecture diagram
- ✅ Multi-slide PowerPoint example
- ✅ Icon usage examples
- ✅ Sensitivity label integration
- ✅ Build automation

Customize the example files to create your own presentations!

## 🔗 Related Projects

This template integrates:
- [boxesandarrows](https://github.com/mathew-j-davis/boxesandarrows) - SVG diagram renderer
- [concept_pack](https://github.com/mathew-j-davis/concept_pack) - PowerPoint generator
- [boxwatcher](https://github.com/mathew-j-davis/boxwatcher) - Build automation

## 📝 License

This template is a starting point for your projects. Customize freely!
