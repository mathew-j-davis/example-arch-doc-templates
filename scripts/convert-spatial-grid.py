#!/usr/bin/env python3
r"""
Convert spatial grid CSV to standard nodes CSV format.

Spatial grid format:
  y\x,0,20,40,60
  0,,,,Frontend
  5,,Users,,
  10,,,API,

Standard nodes format:
  name,label,shape,x,y,w,h,anchor
  frontend,Frontend,rectangle,60,0,15,8,northwest
  users,Users,rectangle,20,5,15,8,northwest
"""

import csv
import sys
from pathlib import Path

def convert_spatial_grid(input_file, output_file, default_width=15, default_height=8):
    """Convert spatial grid CSV to nodes CSV."""

    with open(input_file, 'r') as f:
        reader = csv.reader(f)
        rows = list(reader)

    if len(rows) < 2:
        print("Error: Grid must have at least header row and one data row")
        sys.exit(1)

    # Parse header to get x coordinates
    header = rows[0]
    x_coords = []
    for cell in header[1:]:  # Skip first cell (y\x label)
        try:
            x_coords.append(int(cell))
        except ValueError:
            print(f"Warning: Skipping non-numeric x coordinate: {cell}")
            x_coords.append(None)

    # Parse grid to find nodes
    nodes = []
    for row in rows[1:]:
        try:
            y_coord = int(row[0])
        except (ValueError, IndexError):
            print(f"Warning: Skipping row with invalid y coordinate: {row}")
            continue

        for col_idx, cell in enumerate(row[1:]):
            if cell.strip():  # Non-empty cell
                if col_idx < len(x_coords) and x_coords[col_idx] is not None:
                    # Create node name from label (lowercase, replace spaces with underscores)
                    name = cell.strip().lower().replace(' ', '_').replace('\n', '_')

                    nodes.append({
                        'name': name,
                        'label': cell.strip(),
                        'shape': 'rectangle',
                        'x': x_coords[col_idx],
                        'y': y_coord,
                        'w': default_width,
                        'h': default_height,
                        'anchor': 'northwest'
                    })

    # Write standard nodes CSV
    with open(output_file, 'w', newline='') as f:
        fieldnames = ['name', 'label', 'shape', 'x', 'y', 'w', 'h', 'anchor']
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        for node in nodes:
            writer.writerow(node)

    print(f"✅ Converted {len(nodes)} nodes from spatial grid")
    print(f"   Input:  {input_file}")
    print(f"   Output: {output_file}")

if __name__ == '__main__':
    if len(sys.argv) < 3:
        print("Usage: convert-spatial-grid.py <input-grid.csv> <output-nodes.csv>")
        print("")
        print("Example:")
        print("  python3 convert-spatial-grid.py spatial-grid.csv nodes.csv")
        sys.exit(1)

    input_file = sys.argv[1]
    output_file = sys.argv[2]

    if not Path(input_file).exists():
        print(f"Error: Input file not found: {input_file}")
        sys.exit(1)

    convert_spatial_grid(input_file, output_file)
