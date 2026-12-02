#!/usr/bin/env python3
r"""
Convert grouped spatial map CSV to nodes CSV with group definitions.

Grouped map format:
  y\x,0,20,40,60,80
  0,group_app.nw,,,group_app.se,
  5,,Frontend,,,
  10,,API,,,

Anchors:
  - group_name.nw = northwest corner of group
  - group_name.se = southeast corner of group
  - Nodes between corners are grouped

Output:
  - nodes.csv: All nodes including groups
  - Groups have calculated size from anchors
  - Regular nodes positioned on grid
"""

import csv
import sys
from pathlib import Path
from collections import defaultdict

def parse_anchor(cell):
    """Parse cell like 'group_name.nw' into (group_name, anchor_type)."""
    if '.' in cell:
        parts = cell.rsplit('.', 1)
        if len(parts) == 2 and parts[1] in ['nw', 'ne', 'sw', 'se', 'northwest', 'northeast', 'southwest', 'southeast']:
            return parts[0], parts[1]
    return None, None

def convert_grouped_map(input_file, output_nodes, default_node_width=15, default_node_height=8):
    """Convert grouped spatial map to nodes CSV."""

    with open(input_file, 'r') as f:
        reader = csv.reader(f)
        rows = list(reader)

    if len(rows) < 2:
        print("Error: Map must have at least header row and one data row")
        sys.exit(1)

    # Parse header to get x coordinates
    header = rows[0]
    x_coords = []
    for cell in header[1:]:
        try:
            x_coords.append(int(cell))
        except ValueError:
            print(f"Warning: Skipping non-numeric x coordinate: {cell}")
            x_coords.append(None)

    # First pass: Find all groups and their anchors
    groups = defaultdict(dict)  # {group_name: {anchor_type: (x, y)}}

    for row in rows[1:]:
        try:
            y_coord = int(row[0])
        except (ValueError, IndexError):
            continue

        for col_idx, cell in enumerate(row[1:]):
            cell = cell.strip()
            if not cell:
                continue

            group_name, anchor_type = parse_anchor(cell)
            if group_name:
                if col_idx < len(x_coords) and x_coords[col_idx] is not None:
                    groups[group_name][anchor_type] = (x_coords[col_idx], y_coord)

    # Calculate group bounding boxes
    group_boxes = {}
    for group_name, anchors in groups.items():
        # Find all corner coordinates
        all_x = [x for x, y in anchors.values()]
        all_y = [y for x, y in anchors.values()]

        if all_x and all_y:
            min_x = min(all_x)
            max_x = max(all_x)
            min_y = min(all_y)
            max_y = max(all_y)

            group_boxes[group_name] = {
                'x': min_x,
                'y': min_y,
                'w': max_x - min_x,
                'h': max_y - min_y
            }

    # Second pass: Extract regular nodes
    nodes = []

    for row in rows[1:]:
        try:
            y_coord = int(row[0])
        except (ValueError, IndexError):
            continue

        for col_idx, cell in enumerate(row[1:]):
            cell = cell.strip()
            if not cell:
                continue

            # Skip anchor cells
            group_name, anchor_type = parse_anchor(cell)
            if group_name:
                continue

            # Regular node
            if col_idx < len(x_coords) and x_coords[col_idx] is not None:
                name = cell.lower().replace(' ', '_').replace('\n', '_')

                # Determine which group this node belongs to (if any)
                label_above = ""
                for gname, bbox in group_boxes.items():
                    if (bbox['x'] <= x_coords[col_idx] <= bbox['x'] + bbox['w'] and
                        bbox['y'] <= y_coord <= bbox['y'] + bbox['h']):
                        label_above = gname.replace('_', ' ').title()
                        break

                nodes.append({
                    'name': name,
                    'label': cell,
                    'shape': 'rectangle',
                    'x': x_coords[col_idx],
                    'y': y_coord,
                    'w': default_node_width,
                    'h': default_node_height,
                    'anchor': 'northwest',
                    'label_above': label_above
                })

    # Add group nodes
    for group_name, bbox in group_boxes.items():
        nodes.insert(0, {
            'name': f"group_{group_name}",
            'label': group_name.replace('_', ' ').title(),
            'shape': 'rectangle',
            'x': bbox['x'],
            'y': bbox['y'],
            'w': bbox['w'],
            'h': bbox['h'],
            'anchor': 'northwest',
            'css_class': 'group',
            'hide_label': 'true',
            'label_above': group_name.replace('_', ' ').title()
        })

    # Write nodes CSV
    with open(output_nodes, 'w', newline='') as f:
        fieldnames = ['name', 'label', 'shape', 'x', 'y', 'w', 'h', 'anchor',
                     'css_class', 'hide_label', 'label_above']
        writer = csv.DictWriter(f, fieldnames=fieldnames, extrasaction='ignore')
        writer.writeheader()
        for node in nodes:
            writer.writerow(node)

    print(f"✅ Converted grouped map")
    print(f"   Groups:  {len(group_boxes)}")
    print(f"   Nodes:   {len(nodes) - len(group_boxes)}")
    print(f"   Total:   {len(nodes)}")
    print(f"")
    print(f"   Input:   {input_file}")
    print(f"   Output:  {output_nodes}")
    print(f"")
    print(f"Groups found:")
    for group_name, bbox in group_boxes.items():
        print(f"   - {group_name}: x={bbox['x']}, y={bbox['y']}, w={bbox['w']}, h={bbox['h']}")

if __name__ == '__main__':
    if len(sys.argv) < 3:
        print("Usage: convert-grouped-map.py <input-map.csv> <output-nodes.csv>")
        print("")
        print("Map format:")
        print(r"  y\x,0,20,40,60")
        print("  0,presentation.nw,,,presentation.se")
        print("  5,,Web UI,,")
        print("  10,presentation.se,,,presentation.nw")
        print("")
        print("Anchors:")
        print("  - group.nw = northwest corner")
        print("  - group.se = southeast corner")
        print("  - Calculates group size from anchors")
        print("  - Nodes between corners are grouped")
        sys.exit(1)

    input_file = sys.argv[1]
    output_nodes = sys.argv[2]

    if not Path(input_file).exists():
        print(f"Error: Input file not found: {input_file}")
        sys.exit(1)

    convert_grouped_map(input_file, output_nodes)
