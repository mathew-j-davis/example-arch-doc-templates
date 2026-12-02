# Build System Architecture

This project uses a **shared scripts** architecture with **separated build stages**:

1. **Diagrams** (SVGs) ← Independent, no dependencies
2. **Documents** (PowerPoint, Word) ← Depend on diagrams

Each stage has its own build configuration, respecting the dependency chain.

## Directory Structure

```
boxes/
├── boxwatcher/                    # Shared build tools (generic)
│   ├── build-all.js              # Reads builds.csv and executes commands
│   ├── watch-and-serve.sh        # Watch files and serve with live-reload
│   ├── generate-pngs.js          # Convert SVGs to PNGs
│   ├── generate-manifest.js      # Create diagram index
│   └── config.js                 # Config loader with defaults
│
├── boxesandarrows/                # Diagram rendering engine
│   └── src/index.js              # Core diagram generator
│
├── concept_pack/                  # PowerPoint generation tools
│   └── ...
│
└── example_architecture_template/ # This project (project-specific)
    ├── boxwatcher.config.json    # BoxWatcher configuration
    ├── config/
    │   ├── diagram-tools.config.yaml     # Tool paths for scripts
    │   └── presentation-config.yaml      # PowerPoint configuration
    ├── diagram-definitions/
    │   ├── builds.csv            # Declares all diagram builds
    │   ├── *.csv                 # Node/edge definitions
    │   ├── *.yaml                # YAML diagrams
    │   └── diagram-style.json    # Styling configuration
    ├── document-definitions/
    │   ├── documents.csv         # Declares all document builds
    │   ├── *.md                  # Document source files (markdown)
    │   └── README.md             # Documentation
    ├── scripts/
    │   ├── build-diagrams.sh     # Builds all diagrams
    │   ├── build-documents.sh    # Builds all documents
    │   ├── build-all.sh          # Builds diagrams → documents
    │   ├── watch.sh              # Watch mode with live-reload
    │   └── ...
    ├── output/                   # Generated SVGs/PNGs/Word docs
    └── output/        # Generated PowerPoint files
```

## Build Stages

### Stage 1: Diagrams (Independent)

Builds all diagrams defined in `diagram-definitions/builds.csv`:

```bash
./scripts/build-diagrams.sh
```

### Stage 2: Documents (Depends on Diagrams)

Builds all documents defined in `document-definitions/documents.csv`:

```bash
./scripts/build-documents.sh
```

**Documents depend on diagrams** - PowerPoint presentations embed diagram PNGs, Word documents reference diagram images.

### Build Everything (Respects Dependencies)

```bash
./scripts/build-all.sh
```

Executes in order:
1. Builds diagrams (dependencies)
2. Builds documents (uses diagrams)

## Configuration Files

### 1. Diagram Builds: `diagram-definitions/builds.csv`

Declares all diagram builds for this project:

```csv
name,command,enabled
simple-system,"node ../boxesandarrows/src/index.js -n diagram-definitions/simple-system-nodes.csv ...",true
three-tier,"node ../boxesandarrows/src/index.js -n diagram-definitions/three-tier-nodes.csv ...",true
```

- **name**: Unique identifier for the diagram
- **command**: Full command to execute (runs from project root)
- **enabled**: `true` to include in builds, `false` to skip

### 2. Document Builds: `document-definitions/documents.csv`

Declares all document builds for this project:

```csv
name,type,command,enabled
example-concept-pack,powerpoint,"../concept_pack/build-presentation.sh content/example-concept-pack.md ...",true
example-document,word,"pandoc content/example-document.md -o output/example-document.docx ...",true
```

- **name**: Unique identifier for the document
- **type**: Document type (powerpoint, word, pdf) - for documentation only
- **command**: Full command to execute (runs from project root)
- **enabled**: `true` to include in builds, `false` to skip

### 3. `boxwatcher.config.json` (Project-Specific)

BoxWatcher configuration for this project:

```json
{
  "boxesandarrows": {
    "path": "../boxesandarrows",
    "command": "node ../boxesandarrows/src/index.js"
  },
  "paths": {
    "definitions": "./diagram-definitions",
    "output": "./output",
    "builds": "./diagram-definitions/builds.csv"
  }
}
```

### 3. `config/diagram-tools.config.yaml` (Project-Specific)

Tool paths used by project-specific scripts:

```yaml
boxesandarrows_path: ../boxesandarrows
concept_pack_path: ../concept_pack
boxwatcher_path: ../boxwatcher
```

## Dependency Chain

```
┌─────────────┐
│  Diagrams   │  Stage 1: Independent (no dependencies)
│   (SVG)     │  - diagram-definitions/builds.csv
└──────┬──────┘  - Scripts: build-diagrams.sh
       │
       │ (depends on)
       │
       ▼
┌─────────────┐
│  Documents  │  Stage 2: Depends on diagrams
│ (PPTX/DOCX) │  - document-definitions/documents.csv
└─────────────┘  - Scripts: build-documents.sh
                  - Uses: Diagram PNGs in presentations
```

**Key Principle:** Documents can embed diagrams, so diagrams must be built first.

## Build Commands

### Build All Diagrams (Stage 1)

```bash
./scripts/build-diagrams.sh
```

Calls `boxwatcher/build-all.js` which:
1. Loads `boxwatcher.config.json`
2. Reads `diagram-definitions/builds.csv`
3. Executes each enabled command
4. Generates manifest and PNGs (if dependencies installed)

### Build All Documents (Stage 2)

```bash
./scripts/build-documents.sh
```

Reads `document-definitions/documents.csv` and:
1. Executes each enabled command
2. Builds PowerPoint presentations
3. Builds Word documents
4. Any other document formats

**Note:** Requires diagrams to be built first (for embedded images).

### Build Everything (Respects Dependencies)

```bash
./scripts/build-all.sh
```

Builds all diagrams then generates PowerPoint presentation.

### Watch Mode (Auto-Rebuild)

```bash
./scripts/watch.sh
```

Calls `boxwatcher/watch-and-serve.sh` which:
1. Starts live-server on http://localhost:8080
2. Watches `diagram-definitions/` for changes
3. Auto-runs `build-all.js` on file changes
4. Browser auto-refreshes to show updates

**Requirements:**
```bash
npm install -g nodemon live-server
```

## Why This Architecture?

### ✅ Benefits

1. **Shared Tools**: `boxwatcher/` scripts work for ANY project
2. **Project Config**: Each project defines its own builds.csv
3. **Easy Updates**: Update boxwatcher once, all projects benefit
4. **No Duplication**: Build logic lives in one place
5. **Standard Interface**: All projects use same commands
6. **Easy Migration**: Copy config files to start a new project

### 📁 What Stays in Projects

- **builds.csv**: Project-specific diagram builds
- **boxwatcher.config.json**: Project-specific paths and settings
- **diagram-tools.config.yaml**: Tool locations
- **diagram-definitions/**: All diagram source files
- **Wrapper scripts**: `scripts/*.sh` that call boxwatcher

### 🔧 What Lives in Shared Tools

- **build-all.js**: Generic CSV reader and command executor
- **watch-and-serve.sh**: Generic file watcher
- **generate-pngs.js**: Generic SVG→PNG converter
- **config.js**: Configuration loader with defaults

## Adding New Content

### Adding a Diagram

1. Create diagram definition files (CSV/YAML) in `diagram-definitions/`
2. Add entry to `diagram-definitions/builds.csv`:
   ```csv
   my-diagram,"node ../boxesandarrows/src/index.js -n diagram-definitions/my-diagram-nodes.csv ...",true
   ```
3. Run `./scripts/build-diagrams.sh`

### Adding a Document

1. Create source file (markdown) in `document-definitions/`
2. Add entry to `document-definitions/documents.csv`:
   ```csv
   my-document,word,"pandoc document-definitions/my-document.md -o output/my-document.docx ...",true
   ```
3. Run `./scripts/build-documents.sh` (or `./scripts/build-all.sh` to include diagrams)

## Starting a New Project

1. Copy from example_architecture_template:
   - `boxwatcher.config.json`
   - `config/diagram-tools.config.yaml`
   - `diagram-definitions/builds.csv` (empty or with examples)
   - `scripts/` directory
2. Update paths in configs if needed
3. Add your diagram definitions
4. Update builds.csv with your diagrams
5. Run `./scripts/build-diagrams.sh`

## Grid Coordinate System

All CSV diagram files use **grid coordinates**, not pixels:

- Example: `x=25, y=5, w=15, h=6` are grid units
- `diagram-style.json` defines grid-to-pixel scaling (default: ×20)
- Grid coordinates × 20 = pixels in SVG output
- Example: `x=25` (grid) × 20 = `x=500` (pixels)

This makes diagrams easy to lay out and reason about!
