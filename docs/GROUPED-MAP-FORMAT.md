# Grouped Map Format

## Overview

The grouped map format allows you to define **groups and their member nodes** using a spatial grid with anchor notation. This is powerful for creating layered architecture diagrams where nodes need to be visually grouped.

## Format

A grouped map is a CSV file with:
- **X coordinates in the header** (column positions)
- **Y coordinates in the first column** (row positions)
- **Anchor cells** to define group boundaries (e.g., `group_name.nw`, `group_name.se`)
- **Node labels** for regular nodes

## Anchor Notation

Groups are defined using corner anchors:

| Anchor | Meaning | Description |
|--------|---------|-------------|
| `.nw` | Northwest | Top-left corner of group |
| `.ne` | Northeast | Top-right corner of group |
| `.sw` | Southwest | Bottom-left corner of group |
| `.se` | Southeast | Bottom-right corner of group |

The converter calculates group dimensions from the anchors' positions.

## Example

**`grouped-architecture-map.csv`:**

```csv
y\x,0,10,20,30,40,50,60,70,80
0,presentation.nw,,,,,,,,,
3,,Web UI,,Mobile App,,,,,
7,,,,,,,,,presentation.se
10,application.nw,,,,,,,,,
13,,API Gateway,,Auth Service,,Business Logic,,,
17,,,,,,,,,application.se
20,data.nw,,,,,,,,,
23,,PostgreSQL,,Redis,,MongoDB,,,
27,,,,,,,,,data.se
```

**Result:**
- **3 groups**: presentation, application, data
- **8 nodes**: Web UI, Mobile App, API Gateway, etc.
- **Groups automatically sized** from anchor positions

## Conversion

Convert the map to standard nodes CSV:

```bash
python3 scripts/convert-grouped-map.py \
  diagram-definitions/grouped-architecture-map.csv \
  diagram-definitions/grouped-architecture-nodes.csv
```

**Output** (`grouped-architecture-nodes.csv`):

```csv
name,label,shape,x,y,w,h,anchor,css_class,hide_label,label_above
group_presentation,Presentation,rectangle,0,0,80,7,northwest,group,true,Presentation
group_application,Application,rectangle,0,10,80,7,northwest,group,true,Application
group_data,Data,rectangle,0,20,80,7,northwest,group,true,Data
web_ui,Web UI,rectangle,10,3,15,8,northwest,,,Presentation
mobile_app,Mobile App,rectangle,30,3,15,8,northwest,,,Presentation
...
```

## Generated Output

**Group nodes:**
- `name` = `group_<group_name>`
- `x,y` = top-left corner (minimum x,y from anchors)
- `w,h` = calculated from anchor span
- `css_class` = `group` (for styling)
- `hide_label` = `true` (shows label_above instead)
- `label_above` = group name (shown at top of group)

**Regular nodes:**
- Positioned at grid coordinates
- `label_above` = parent group name (automatically determined)
- Standard dimensions (15×8 by default)

## Generate Diagram

```bash
./scripts/generate-csv-diagram.sh \
  diagram-definitions/grouped-architecture-nodes.csv \
  diagram-definitions/grouped-architecture-edges.csv \
  diagram-definitions/diagram-style.json \
  grouped-architecture
```

## Advantages

**vs Standard CSV:**
- Groups defined spatially (visual in spreadsheet)
- Automatic group sizing from anchors
- Clear visual layout in source file

**vs YAML:**
- Simpler for layered architectures
- Explicit positioning control
- Easy to edit in spreadsheet tools

## Styling Groups

Groups are assigned `css_class: group`. Style them in your style JSON:

**`diagram-style.json`:**

```json
{
  "group": {
    "fill": "F5F5F5",
    "edge": "CCCCCC",
    "edge_width": 2,
    "edge_style": "dashed"
  }
}
```

## Tips

### Anchor Placement

**Minimal anchors** (only corners needed):
```csv
y\x,0,20,40,60
0,group.nw,,,
5,,Node A,,
10,,,group.se
```

**Explicit boundaries** (all 4 corners for clarity):
```csv
y\x,0,20,40,60
0,group.nw,,group.ne,
5,,Node A,,
10,group.sw,,group.se
```

### Multiple Groups

Groups can be:
- **Stacked vertically** (layers)
- **Side by side** (columns)
- **Overlapping** (nested, though not recommended)

**Example - Three layers:**
```csv
y\x,0,20,40,60
0,presentation.nw,,,presentation.se
5,,Web UI,,
10,application.nw,,,application.se
15,,API,,
20,data.nw,,,data.se
25,,Database,,
```

### Node Positioning

Nodes are automatically assigned to groups based on position:
- If node coordinates are **within group bounds**, `label_above` is set to group name
- Nodes **outside all groups** have no `label_above`

### Group Sizing

Group dimensions are calculated as:
- `x` = minimum x coordinate of all anchors
- `y` = minimum y coordinate of all anchors
- `w` = max x - min x
- `h` = max y - min y

**Important:** Anchors must span the desired area!

## Common Patterns

### Three-Tier Architecture

```csv
y\x,0,20,40,60,80
0,presentation.nw,,,,,
3,,Web UI,,Mobile App,
7,,,,,presentation.se
10,application.nw,,,,,
13,,API Gateway,,Services,
17,,,,,application.se
20,data.nw,,,,,
23,,PostgreSQL,,Redis,
27,,,,,data.se
```

### Microservices with Shared Infrastructure

```csv
y\x,0,20,40,60,80,100
0,services.nw,,,,,
5,,User Svc,,Order Svc,,Payment Svc
10,,,,,services.se,
15,infrastructure.nw,,,,,
20,,Database,,Cache,,Queue
25,,,,,infrastructure.se,
```

### Side-by-Side Environments

```csv
y\x,0,20,40,60,80,100
0,dev.nw,,dev.se,prod.nw,,prod.se
5,,Dev App,,,Prod App,
10,,,,,,,
```

## Troubleshooting

**Groups have zero width/height:**
- Check that anchors are on **different rows/columns**
- `.nw` and `.se` must be spatially separated

**Nodes not assigned to groups:**
- Verify node coordinates are **within group bounds**
- Check x,y values fall between group min and max

**Groups don't render:**
- Ensure boxesandarrows supports `css_class: group`
- Check style file has group styling defined
- Verify nodes CSV has correct format

## Comparison to Other Formats

| Feature | Grouped Map | Standard CSV | YAML Table |
|---------|-------------|--------------|------------|
| Group definition | Spatial anchors | Manual group nodes | Nested tables |
| Positioning | Explicit x,y | Explicit x,y | Auto-calculated |
| Group sizing | Auto from anchors | Manual w,h | Auto from content |
| Visual layout | ✅ Clear in spreadsheet | ⚠️ Rows only | ❌ Abstract |
| Edit complexity | Low | Low | Medium |
| Best for | Layered architectures | Simple diagrams | Complex nested |

## Advanced: Custom Anchor Types

The converter supports these anchor types:
- `nw`, `northwest` - Top-left
- `ne`, `northeast` - Top-right  
- `sw`, `southwest` - Bottom-left
- `se`, `southeast` - Bottom-right

Use abbreviated or full names:
```csv
presentation.nw  = presentation.northwest  (equivalent)
```

## See Also

- [CSV-Based Diagrams](../README.md#csv-based-diagrams) - Standard CSV format
- [YAML Diagrams](../README.md#creating-your-first-project) - Table-based layout
- [ICON-USAGE.md](./ICON-USAGE.md) - Adding icons to nodes
