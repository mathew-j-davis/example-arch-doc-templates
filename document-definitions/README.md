# Document Definitions

This directory contains the **document build configuration** for PowerPoint presentations, Word documents, and other output formats.

## documents.csv

The `documents.csv` file declares all documents to build:

```csv
name,type,command,enabled
example-concept-pack,powerpoint,"../concept_pack/build-presentation.sh document-definitions/example-concept-pack.md output config/presentation-config.yaml",true
example-document,word,"pandoc document-definitions/example-document.md -o output/example-document.docx --resource-path=. --standalone",true
```

### Format

- **name**: Unique identifier for the document
- **type**: Document type (powerpoint, word, pdf, etc.) - for documentation only
- **command**: Full command to execute (runs from project root)
- **enabled**: `true` to include in builds, `false` to skip

## Directory Structure

```
document-definitions/
  documents.csv                # Declares all document builds (what to build)
  example-concept-pack.md      # PowerPoint source (markdown)
  example-document.md          # Word document source (markdown)
  README.md                    # This file

config/
  presentation-config.yaml  # PowerPoint template configuration

output/
  example-concept-pack.pptx # Generated PowerPoint

output/
  example-document.docx     # Generated Word document
```

## Build Commands

### Build All Documents

```bash
./scripts/build-documents.sh
```

Reads `documents.csv` and builds all enabled documents.

### Build Everything (Diagrams → Documents)

```bash
./scripts/build-all.sh
```

Builds in correct dependency order:
1. **Diagrams** (from `diagram-definitions/builds.csv`) ← dependencies
2. **Documents** (from `document-definitions/documents.csv`) ← uses diagrams

## Dependency Chain

**Documents depend on diagrams:**

- PowerPoint presentations embed diagram PNGs
- Word documents may reference diagram images
- **Always build diagrams before documents**

```
diagrams (SVG) → diagrams (PNG) → documents (PowerPoint/Word)
```

## Adding New Documents

1. Create source file (markdown) in `document-definitions/`
2. Add entry to `documents.csv`:
   ```csv
   my-new-doc,powerpoint,"../concept_pack/build-presentation.sh document-definitions/my-new-doc.md output config/my-config.yaml",true
   ```
3. Run `./scripts/build-documents.sh`

## Document Types

### PowerPoint Presentations

Uses `concept_pack` to generate from markdown:

```csv
presentation-name,powerpoint,"../concept_pack/build-presentation.sh document-definitions/source.md output config/config.yaml",true
```

**Requirements:**
- Source: Markdown file in `document-definitions/`
- Config: YAML file in `config/` (defines slide templates)
- Template: PowerPoint template (referenced in config)

### Word Documents

Uses `pandoc` to convert markdown:

**Basic (default styling):**
```csv
document-name,word,"pandoc document-definitions/source.md -o output/output.docx --resource-path=. --standalone",true
```

**With reference template (branded styling):**
```csv
document-name,word,"pandoc document-definitions/source.md -o output/output.docx --reference-doc=templates/word-template.docx --resource-path=.",true
```

**Requirements:**
- Source: Markdown file in `document-definitions/`
- pandoc installed: `brew install pandoc`

**Reference Templates:**
- Use `--reference-doc` to apply styling (fonts, colors, margins, logos)
- Create template: Open Word, style it, save as `.docx`
- Pandoc uses template's styles for output formatting
- See `ai-roadmap/export-template-word.docx` for example

**With Track Changes Enabled:**
```csv
tracked-doc,word,"./scripts/generate-word-with-tracking.sh document-definitions/source.md output/output.docx",true
```

Track changes MODE will be enabled in the generated document. See `TRACK-CHANGES.md` for details.

## Watch Mode

The watch system monitors both diagram and document sources:

```bash
./scripts/watch.sh
```

Watches:
- `diagram-definitions/` - Diagram sources
- `document-definitions/` - This directory (includes markdown sources)
- `config/` - Configuration files

Auto-rebuilds on changes with live-reload in browser.

## Configuration

Document builds are configured in:
- `boxwatcher.config.json` - Defines watch patterns
- `document-definitions/documents.csv` - Declares what to build
- `config/presentation-config.yaml` - PowerPoint template configuration
