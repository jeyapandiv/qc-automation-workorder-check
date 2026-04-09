# QC_Automation-Markup-check

## Overview
This repository contains an AutoLISP utility for **quality control automation** in AutoCAD.  
The tool verifies work orders listed in an Excel (CSV) sheet against block attributes in AutoCAD drawings.  
It helps ensure that all work orders are properly marked in CAD and generates a clear report of matched and missing items.

## Features
- 📥 **CSV Import**: Reads work orders directly from an Excel-exported CSV file.
- 🔎 **Series Detection**: Automatically identifies available work order series (e.g., RB, AR, CS).
- ✏️ **Selective Checking**: User chooses which series to verify; only that series is cross‑checked.
- 🧩 **Block Attribute Scan**: Collects attribute values from selected blocks in AutoCAD.
- 📊 **Comparison Report**: Generates a TXT file listing:
  - Matched work orders
  - Missing work orders
  - Counts of matched and missing items
- 🛠️ **Command Line Summary**: Displays totals immediately after verification.

## Usage
1. Load the `.lsp` file into AutoCAD.
2. Run the command:
3. Select the CSV file containing work orders.
4. The script will display available series prefixes from the CSV.
5. Type the series prefix you want to check (e.g., `RB`).
6. Select blocks in the drawing to scan for attributes.
7. Choose the attribute name (`AREAPREFIX` or `MLDG#`).
8. The tool compares work orders and generates a TXT report with matched/missing lists and counts.
