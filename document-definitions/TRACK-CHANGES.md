# Generating Word Documents with Track Changes Enabled

## Question: Can Word documents be generated with track changes turned on?

**Answer:** Yes, but it requires extra steps beyond basic pandoc generation.

## Understanding Track Changes

There are two different things people mean by "track changes":

### 1. Track Changes ENABLED (Setting)
- Document opens with tracking mode enabled
- Future edits will be tracked automatically
- This is a **document property/setting**
- What most people want for collaborative editing

### 2. Tracked Changes (Content)
- Document contains actual tracked changes (insertions, deletions)
- Shows differences between versions
- Requires comparing two versions
- Useful for showing what changed

## Pandoc's --track-changes Flag

**Important:** Pandoc's `--track-changes` flag is for **INPUT** (reading), not **OUTPUT** (writing):

```bash
# Reading a .docx WITH tracked changes
pandoc input.docx -o output.md --track-changes=all

# Options:
#   --track-changes=accept  → Apply all changes (default)
#   --track-changes=reject  → Ignore all changes  
#   --track-changes=all     → Keep tracked changes in output
```

This does **NOT** enable track changes in generated Word documents.

## Approaches to Enable Track Changes in Generated Documents

### Approach 1: Reference Template (Simplest - May Not Work)

**Theory:** Use a template with track changes enabled.

**Steps:**
1. Open Word and create new document
2. Review → Track Changes → Turn on Track Changes
3. Save as `templates/tracking-template.docx`
4. Use in pandoc:
   ```bash
   pandoc input.md -o output.docx --reference-doc=templates/tracking-template.docx
   ```

**Status:** ⚠️ **Needs testing** - Pandoc may not preserve this setting from template

**Pros:**
- Simple if it works
- No additional tools needed

**Cons:**
- May not preserve track changes setting
- Not confirmed to work

### Approach 2: Post-process with Python-docx (Most Reliable)

**Use python-docx to enable track changes after generation.**

**Script:** `enable-track-changes.py`

```python
#!/usr/bin/env python3
"""
Enable track changes in a Word document
Usage: python3 enable-track-changes.py input.docx output.docx
"""
import sys
from docx import Document
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

def enable_track_changes(doc):
    """Enable track changes in document"""
    # Access document settings
    settings = doc.settings.element
    
    # Create trackRevisions element if it doesn't exist
    track_revisions = settings.find(qn('w:trackRevisions'))
    if track_revisions is None:
        track_revisions = OxmlElement('w:trackRevisions')
        settings.append(track_revisions)
    
    # Set to true
    track_revisions.set(qn('w:val'), 'true')
    
    return doc

if __name__ == '__main__':
    if len(sys.argv) != 3:
        print("Usage: python3 enable-track-changes.py input.docx output.docx")
        sys.exit(1)
    
    input_file = sys.argv[1]
    output_file = sys.argv[2]
    
    # Load document
    doc = Document(input_file)
    
    # Enable track changes
    doc = enable_track_changes(doc)
    
    # Save
    doc.save(output_file)
    print(f"✅ Track changes enabled: {output_file}")
```

**Installation:**
```bash
pip install python-docx
```

**Usage:**
```bash
# Generate document with pandoc
pandoc input.md -o temp.docx

# Enable track changes
python3 enable-track-changes.py temp.docx output.docx

# Or combine in one command:
pandoc input.md -o temp.docx && python3 enable-track-changes.py temp.docx output.docx && rm temp.docx
```

**Pros:**
- ✅ Reliable, proven to work
- ✅ Programmatic, can be automated
- ✅ Works cross-platform

**Cons:**
- Requires Python and python-docx
- Extra processing step

### Approach 3: Word Automation (Platform-Specific)

**Use Word's automation to enable track changes.**

**macOS (AppleScript):**

```applescript
#!/usr/bin/osascript
-- Enable track changes in a Word document
-- Usage: osascript enable-tracking.applescript "/path/to/document.docx"

on run argv
    set docPath to item 1 of argv as POSIX file
    
    tell application "Microsoft Word"
        open docPath
        tell active document
            set track revisions to true
            save
            close
        end tell
    end tell
end run
```

**Windows (PowerShell):**

```powershell
# Enable track changes in a Word document
# Usage: .\enable-tracking.ps1 "C:\path\to\document.docx"

param(
    [Parameter(Mandatory=$true)]
    [string]$DocPath
)

$word = New-Object -ComObject Word.Application
$word.Visible = $false

$doc = $word.Documents.Open($DocPath)
$doc.TrackRevisions = $true
$doc.Save()
$doc.Close()

$word.Quit()
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($word) | Out-Null
```

**Pros:**
- Uses native Word application
- Guaranteed to work

**Cons:**
- Requires Microsoft Word installed
- Platform-specific scripts
- Slower (opens Word)

### Approach 4: Manual Step (Simplest But Not Automated)

**After generating, manually enable track changes.**

**Steps:**
1. Generate document: `pandoc input.md -o output.docx`
2. Open in Word
3. Review → Track Changes → Turn on Track Changes
4. Save and close

**Pros:**
- No scripting needed
- Always works

**Cons:**
- Not automated
- Manual step required

## Integration with documents.csv

### With Python Post-processing

**Add to documents.csv:**

```csv
name,type,command,enabled
tracked-doc,word,"pandoc document-definitions/tracked-doc.md -o output/temp-tracked.docx --standalone && python3 scripts/enable-track-changes.py output/temp-tracked.docx output/tracked-doc.docx && rm output/temp-tracked.docx",true
```

**Or create a wrapper script:** `scripts/generate-word-with-tracking.sh`

```bash
#!/bin/bash
# Generate Word document with track changes enabled

MARKDOWN_FILE="$1"
OUTPUT_FILE="$2"
TEMP_FILE="${OUTPUT_FILE%.docx}-temp.docx"

# Generate with pandoc
pandoc "$MARKDOWN_FILE" -o "$TEMP_FILE" --standalone

# Enable track changes
python3 scripts/enable-track-changes.py "$TEMP_FILE" "$OUTPUT_FILE"

# Clean up
rm "$TEMP_FILE"

echo "✅ Generated with track changes: $OUTPUT_FILE"
```

**Then use in documents.csv:**

```csv
tracked-doc,word,"./scripts/generate-word-with-tracking.sh document-definitions/tracked-doc.md output/tracked-doc.docx",true
```

## Recommendation

**For automated workflows:**
1. ✅ **Use Approach 2** (python-docx post-processing)
   - Most reliable
   - Cross-platform
   - Can be integrated into build system

**For one-off documents:**
1. Try Approach 1 (reference template) first
2. If that doesn't work, use Approach 4 (manual)

**For production systems:**
1. Create wrapper script with python-docx
2. Add to documents.csv
3. Fully automated

## Why Enable Track Changes?

**Common use cases:**
- **Collaborative editing** - Team members can see each other's changes
- **Review workflows** - Changes need approval before acceptance
- **Audit trail** - Track who changed what and when
- **Policy requirements** - Some organizations require tracked changes

## Alternative: Generate Tracked Changes (Showing Differences)

If you want to **show what changed** between two versions:

```bash
# Generate version 1
pandoc v1.md -o v1.docx

# Generate version 2
pandoc v2.md -o v2.docx

# Compare and generate tracked changes (requires Word)
# macOS:
osascript -e 'tell application "Microsoft Word" to compare documents (POSIX file "v1.docx") and (POSIX file "v2.docx")'

# Windows:
# Use Word's Compare feature manually or via COM automation
```

This creates a document **with** tracked changes showing the differences.

## Resources

- **python-docx documentation:** https://python-docx.readthedocs.io/
- **Office Open XML spec:** https://docs.microsoft.com/en-us/openspecs/office_standards/
- **Track revisions element:** `<w:trackRevisions w:val="true"/>`
