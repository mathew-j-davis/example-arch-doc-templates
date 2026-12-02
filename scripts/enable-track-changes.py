#!/usr/bin/env python3
"""
Enable track changes in a Word document

Usage:
    python3 enable-track-changes.py input.docx output.docx

Requirements:
    pip install python-docx

This script modifies the document settings to enable track changes mode.
When the document is opened in Word, track changes will be turned on.
"""

import sys
import os
from pathlib import Path

def enable_track_changes(input_file, output_file):
    """Enable track changes in a Word document"""
    try:
        from docx import Document
        from docx.oxml import OxmlElement
        from docx.oxml.ns import qn
    except ImportError:
        print("❌ python-docx not installed")
        print("")
        print("Install with:")
        print("  pip install python-docx")
        print("")
        print("Or:")
        print("  pip3 install python-docx")
        sys.exit(1)

    # Check input file exists
    if not os.path.exists(input_file):
        print(f"❌ Input file not found: {input_file}")
        sys.exit(1)

    print(f"📄 Loading: {input_file}")

    # Load document
    doc = Document(input_file)

    # Access document settings
    settings = doc.settings.element

    # Create trackRevisions element if it doesn't exist
    track_revisions = settings.find(qn('w:trackRevisions'))
    if track_revisions is None:
        track_revisions = OxmlElement('w:trackRevisions')
        settings.append(track_revisions)
        print("✅ Added trackRevisions setting")
    else:
        print("✅ trackRevisions setting exists")

    # Set to true
    track_revisions.set(qn('w:val'), 'true')
    print("✅ Enabled track changes mode")

    # Ensure output directory exists
    output_dir = os.path.dirname(output_file)
    if output_dir and not os.path.exists(output_dir):
        os.makedirs(output_dir)
        print(f"✅ Created directory: {output_dir}")

    # Save
    doc.save(output_file)
    print(f"✅ Saved: {output_file}")
    print("")
    print("Track changes is now ENABLED in this document.")
    print("When opened in Word, tracking mode will be active.")

    return True

def main():
    if len(sys.argv) != 3:
        print("Enable Track Changes in Word Document")
        print("")
        print("Usage:")
        print("  python3 enable-track-changes.py input.docx output.docx")
        print("")
        print("Example:")
        print("  python3 enable-track-changes.py document.docx document-tracked.docx")
        print("")
        print("This enables track changes MODE in the document.")
        print("Future edits will be tracked when opened in Word.")
        sys.exit(1)

    input_file = sys.argv[1]
    output_file = sys.argv[2]

    enable_track_changes(input_file, output_file)

if __name__ == '__main__':
    main()
