# Word Document Generation

Word documents can be generated from markdown using **pandoc**.

## Two Approaches

### 1. Basic (Default Styling)

Uses pandoc's built-in default styling:

```csv
document-name,word,"pandoc document-definitions/source.md -o output/output.docx --resource-path=. --standalone",true
```

**Pros:**
- Simple, no template needed
- Quick setup
- Works out of the box

**Cons:**
- Generic styling (no branding)
- Default fonts and colors
- No logos or custom formatting

### 2. Reference Template (Branded Styling)

Uses a Word template for professional styling:

```csv
document-name,word,"pandoc document-definitions/source.md -o output/output.docx --reference-doc=templates/word-template.docx --resource-path=.",true
```

**Pros:**
- ✅ Branded output (fonts, colors, logos)
- ✅ Consistent styling across documents
- ✅ Professional formatting
- ✅ Custom headers/footers
- ✅ Page setup (margins, size)

**Cons:**
- Requires creating a template document

## Creating a Reference Template

1. **Open Word** and create a new document
2. **Style it:**
   - Set fonts (Heading 1, Heading 2, Body Text)
   - Set colors (theme colors)
   - Add header/footer with logo
   - Configure margins and page size
   - Style tables, lists, etc.
3. **Save as** `templates/word-template.docx`
4. **Use in documents.csv:**
   ```csv
   my-doc,word,"pandoc document-definitions/my-doc.md -o output/my-doc.docx --reference-doc=templates/word-template.docx --resource-path=.",true
   ```

## Example: ai-roadmap

The `ai-roadmap` project uses reference templates:

```bash
# From ai-roadmap/export-presentation.sh
pandoc imt-supporting-ai-at-csiro.md -o imt-supporting-ai-at-csiro.docx \
  --reference-doc=export-template-word.docx \
  --resource-path=.
```

**Template location:** `ai-roadmap/export-template-word.docx`

This provides:
- Branded CSIRO styling
- Consistent fonts and colors
- Professional formatting
- Ready for publication

## Pandoc Flags Explained

```bash
pandoc input.md -o output.docx \
  --reference-doc=template.docx \  # Optional: Use template for styling
  --standalone \                    # Create complete document (without template)
  --resource-path=. \               # Where to find images
  --toc \                           # Optional: Add table of contents
  --toc-depth=2                     # Optional: TOC depth level
```

**Key flags:**
- `--reference-doc`: Apply styling from template (fonts, colors, margins)
- `--standalone`: Create complete document with default styling
- `--resource-path`: Where to find referenced images
- `--toc`: Generate table of contents
- `--toc-depth`: How many heading levels in TOC

**Note:** Use either `--reference-doc` OR `--standalone`, not both.

## Recommendation

**For example/demo projects:**
- Use `--standalone` (simpler, no setup)

**For production/branded documents:**
- Create a reference template
- Use `--reference-doc` for consistent branding
- Store template in `templates/` directory

## Adding to documents.csv

**Without template:**
```csv
example-document,word,"pandoc document-definitions/example-document.md -o output/example-document.docx --resource-path=. --standalone",true
```

**With template:**
```csv
branded-document,word,"pandoc document-definitions/branded-document.md -o output/branded-document.docx --reference-doc=templates/corporate-template.docx --resource-path=.",true
```

**With table of contents:**
```csv
report,word,"pandoc document-definitions/report.md -o output/report.docx --reference-doc=templates/report-template.docx --resource-path=. --toc --toc-depth=3",true
```

## Resources

- **Pandoc documentation:** https://pandoc.org/MANUAL.html#option--reference-doc
- **Example template:** `../ai-roadmap/export-template-word.docx`
- **Creating templates:** https://pandoc.org/MANUAL.html#custom-writers
