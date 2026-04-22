# AutoLISP Quality Control & Layout Navigation Utility

## Overview
This repository contains an AutoLISP utility for quality control automation in AutoCAD.
The tool verifies work orders listed in an Excel (CSV) sheet against block attributes in AutoCAD drawings.
It helps ensure that all work orders are properly marked in CAD and generates a clear report of matched and missing items.

## Features
📥 **CSV Import**: Reads work orders directly from an Excel-exported CSV file.
🔎 **Series Detection**: Automatically identifies available work order series (e.g., RB, AR, CS).
✏️ **Selective Checking**: User chooses which series to verify; only that series is cross‑checked.
🧩 **Block Attribute Scan**: Collects attribute values from selected blocks in AutoCAD.
📊 **Comparison Report**: Generates a TXT file listing:
   - Matched work orders
   - Missing work orders
   - Counts of matched and missing items
🛠️ **Command Line Summary**: Displays totals immediately after verification.

## Layout Navigation Features
🎯 **Smart Layout Matching**: Automatically maps elevation tag references to AutoCAD layouts.
📍 **Directional Awareness**: Recognizes sheet references (EAST, NORTH, WEST, SOUTH).
🔗 **Flexible Matching**: Handles complex naming with dot-notation (e.g., "EL.A101" → "A101").

---

## Usage

### Command 1: VerifyWOA - Work Order Verification

**Instructions:**
1. Load the .lsp file into AutoCAD
2. Run the command: `VerifyWOA`
3. Select the CSV file containing work orders
4. The script will display available series prefixes from the CSV
5. Type the series prefix you want to check (e.g., RB)
6. Select blocks in the drawing to scan for attributes
7. Choose the attribute name (AREAPREFIX or MLDG#)
8. The tool compares work orders and generates a TXT report with matched/missing lists and counts

**Output:** A TXT file with:
- Matched Work Orders
- Missing Work Orders
- Counts

---

### Command 2: GoToElevTagLayout - Jump to Layout from Elevation Tag

**Instructions:**
1. Select an elevation tag block in the drawing
2. Run the command: `GoToElevTagLayout`
3. The system automatically switches to the matching layout
4. Confirmation message displays in command line

**Supported Attributes:**
- SHEET_REFERENCE_EAST
- SHEET_REFERENCE_NORTH
- SHEET_REFERENCE_WEST
- SHEET_REFERENCE_SOUTH

---

## Installation

1. Save the .lsp file to a known directory
2. In AutoCAD, use one of these methods:
   - **Method 1**: Tools → Load Application → Select the .lsp file
   - **Method 2**: At command line: `(load "C:/path/to/jump_layout.lsp")`
   - **Method 3**: Add to startup suite in AutoCAD settings
3. Both commands are ready to use: `VerifyWOA` and `GoToElevTagLayout`

---

## CSV File Format

The work order CSV file must have work order IDs in the **6th column**.

**Example:**
```
Project,Phase,Type,Status,Date,WorkOrderID,Notes
Proj-A,Phase1,Type1,Open,2024-01-01,RB001,Initial
Proj-A,Phase1,Type1,Open,2024-01-02,RB002,Follow-up
Proj-B,Phase1,Type2,Open,2024-01-03,AR100,Review
Proj-B,Phase1,Type2,Hold,2024-01-04,CS050,Pending
```

---

## Block Attributes

**For VerifyWOA:**
- Blocks must contain attributes: `AREAPREFIX` or `MLDG#`
- Values can include suffixes after a dot (e.g., `RB001.2`) - automatically stripped

**For GoToElevTagLayout:**
- Elevation tag blocks must contain: `SHEET_REFERENCE_EAST/NORTH/WEST/SOUTH`
- Attribute values should match layout names or use dot-notation (e.g., `"EL.A101"`)

---

## Helper Functions

### For VerifyWOA Command

**split-string** - Splits string by delimiter into list

**remove-duplicates** - Removes duplicate values from list

**read-csv-workorders** - Reads CSV file and collects 6th column values

**get-prefixes** - Collects unique 2-letter prefixes from work orders

**filter-by-prefix** - Filters work orders by series prefix

**collect-block-attribute-values** - Scans blocks and collects attribute values

**compare-csv-and-blocks** - Compares CSV work orders against block attributes

**write-results-to-txt** - Writes comparison results to TXT file

### For GoToElevTagLayout Command

**elev:build-layout-map** - Creates lookup map of all layouts

**elev:ends-with-p** - Tests if string ends with suffix

**elev:extract-token** - Extracts text after last dot

**elev:resolve-layout** - Resolves layout using priority matching

---

## Examples

### Example 1: Verify RB Series Work Orders
```
1. Open drawing with blocks tagged with AREAPREFIX attributes
2. Type: VerifyWOA
3. Select: work_orders.csv
4. View available series: RB AR CS
5. Type: RB
6. Select all blocks (window selection)
7. Choose attribute: AREAPREFIX
8. Save report: verification_report.txt
9. Result: 45 matched, 3 missing
```

### Example 2: Navigate from Elevation Tag
```
1. Drawing has elevation tag with SHEET_REFERENCE_NORTH="EL.A101"
2. Available layouts: "A-EL.A101", "B-EL.A101", "Details"
3. Type: GoToElevTagLayout
4. Select the elevation tag block
5. System switches to: "A-EL.A101"
```

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| CSV file not found | Verify file path exists and is accessible |
| No work orders detected | Check CSV column 6 has data |
| No blocks selected | Use window selection; ensure blocks are INSERT type |
| Layout not found | Check sheet references match layout names |
| "Nothing selected" error | Click on a block; ensure it's a block reference |
| Attributes blank | Check blocks have target attribute; verify attribute names match |

---

## Requirements

- AutoCAD 2020 or later
- Access to execute AutoLISP scripts

---

## License

MIT License - Use, modify, and distribute freely for your AutoCAD projects.

**Version:** 1.0  
**Last Updated:** April 2026
