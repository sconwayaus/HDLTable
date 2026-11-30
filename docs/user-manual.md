# HDLTable user manual

Create and edit Unicode tables in source comments, Markdown, and plain text using a spreadsheet
beside your source. Resize cells, merge them, add notes, style borders, sort data,
and fill sequences without drawing the table by hand.

![Graphical table editor beside SystemVerilog source](images/editor.png)

## Contents

- [Getting started](#getting-started)
- [Supported files](#supported-files)
- [Create or open a table](#create-or-open-a-table)
- [Edit cells](#edit-cells)
- [Arrange and format](#arrange-and-format)
- [Add notes](#add-notes)
- [Numbers, sorting, and filling](#numbers-sorting-and-filling)
- [Save and recover](#save-and-recover)
- [Settings](#settings)
- [Troubleshooting](#troubleshooting)
- [Fill operation animations](#fill-operation-animations)

## Getting started

### Install

1. Download the `.vsix` file from the latest
   [GitHub release](https://github.com/sconwayaus/HDLTable/releases/latest).
2. In VS Code, open the Command Palette and run **Extensions: Install from VSIX…**.
3. Choose the downloaded file, then open a supported file listed below.

Requires VS Code 1.85 or newer. Additional language extensions are optional.

## Supported files

| File type | Extensions | Container |
| --- | --- | --- |
| SystemVerilog / Verilog | `.sv .svh .v .vh .svi .vp` | `//` or starred block comment |
| VHDL | `.vhd .vhdl` | `--` comments |
| C | `.c .h` | `//` or starred block comment |
| C++ | `.cpp .cc .cxx .hpp .hh .hxx` | `//` or starred block comment |
| Java | `.java` | `//` or starred block comment |
| JavaScript | `.js` | `//` or starred block comment |
| TypeScript | `.ts .mts .cts` | `//` or starred block comment |
| Python | `.py` | `#` comments |
| Tcl | `.tcl` | Top-level `#` comments |
| Markdown | `.md` | Dedicated `hdltable` code fence |
| Plain text | `.txt` | Bare markers and drawing rows |

Extensions are case insensitive. Insert Table chooses the file's comment syntax.
For a starred block, place the caret on a ` *` line inside an existing `/* … */`
comment. Tcl insertion requires a top-level command location. Markdown insertion
requires a location outside other code fences.

Line-comment blocks use `@hdltable-begin` and `@hdltable-end` after the comment token
and one space; drawing rows use the token and two spaces. Plain text uses bare
markers and rows. Markdown uses the opening `hdltable` fence and closing
fence as delimiters, with bare rows between them; no additional markers are needed.
Notes, merges, references, and border styles work in every container. See the
[Unicode grammar](specifications/unicode-grammar-design.md#file-type-containers) for exact prefixes.

## Create or open a table

To create a table, right-click a source line and choose
**Documentation... → Insert Table**. An empty 3×3 table opens beside your source.
The table replaces a blank line or is inserted before a line containing code.

To edit an existing table, click **Edit Table** above its begin marker or Markdown
fence. If the link is hidden, enable VS Code's **Editor: Code Lens** setting.
You can also place the caret inside the table and run
**HDLTable: Open Table**, or press **Ctrl+Alt+W** (**Cmd+Alt+W** on macOS).

For custom starting dimensions, add these two lines, open the block, and choose
**Create Table**:

```systemverilog
// @hdltable-begin
// @hdltable-end
```

## Edit cells

| Action | How |
| --- | --- |
| Select a cell | Click it |
| Select a range | Drag, Shift-click, or Shift-arrow |
| Select rows or columns | Click the number or letter headings; Shift-click to extend |
| Select the whole table | Click the top-left corner above the row numbers |
| Replace cell text | Select a cell and start typing |
| Edit existing text | Double-click or press F2 |
| Move between cells | Arrow keys when not editing text |
| Finish editing and move | Tab/Shift-Tab or Enter/Shift-Enter |
| Start a new paragraph | Alt+Enter while editing |
| Cancel a text edit | Escape |
| Clear selected contents | Delete or Backspace when not editing text |
| Undo or redo | Toolbar buttons, Ctrl/Cmd+Z, Ctrl/Cmd+Shift+Z, or Ctrl/Cmd+Y |

Click outside a cell to finish editing. Click blank workspace to finish editing
and clear the selection. Escape cancels an edit; press it again to clear selection.
Invalid edits stay open for correction.

Text wraps as you type, and rows grow to fit. Tab from the last cell or Enter
below the last row adds a row. Cell and note text supports printable ASCII;
Unicode is reserved for the table borders and note references.

Use **Ctrl/Cmd+C** and **Ctrl/Cmd+V** to copy selected cells to and from a
spreadsheet. Pasting can add rows and columns to fit. Unmerge cells before pasting
across them. Note references cannot be pasted; insert them using **Reference**.

## Arrange and format

- **Insert / Delete:** add rows above or below, add columns before or after, or
  delete complete selected rows or columns. Select their headings first.
- **Resize:** drag a cell border. Select several rows or columns to resize them
  together. Drag their headings to reorder them.
- **Auto Fit:** fit selected columns, rows, or both to their contents.
  Resizing a column locks its width; use Auto Fit's lock/unlock controls to change it.
- **Alignment:** use the left, center, and right alignment buttons.
- **Merge / Unmerge:** combine a rectangular selection, or split a merged cell.
  Unmerge keeps the content in the upper-left cell.
- **Borders:** select complete rows, columns, or the whole table, then choose
  the border pattern and single/double lines. Select the whole table for corner
  options; rounded corners require single outer lines.

The green guides control table and note wrapping widths. Drag them, or open
**More** to enter the limits. The limits count the full source line, including
indentation, comment prefixes, and borders. **Grid** toggles the background grid.
Open **Unicode source preview** to inspect the generated text; drag its separator
to resize it.

## Add notes

While editing a cell or note, choose **Reference** to create a note or link an
existing one. References appear as numbered markers such as `₍₁₎`.

Double-click a note to edit it. Enter or clicking away finishes the edit; Escape
cancels it. Drag notes to reorder them and update their reference numbers.
Select a note and use **Delete** to remove it.

Removing a note's last reference asks for confirmation. Cancel restores the
triggering action. Accepting removes the unused note when the edit finishes.

## Numbers, sorting, and filling

**Numbers** formats selected cells as decimal, hexadecimal, binary, or
SystemVerilog literals. It changes the written format without converting the
digits between bases: `10` formatted as hexadecimal becomes `0x10`.
Cells with unsupported values are skipped.

To sort rows, select one whole column; to sort columns, select one whole row.
Open **Sort** and choose ascending or descending. **First col/row is heading**
keeps the first row or column in place and is checked by default. Numeric keys
sort by value across supported formats; ordinary text sorts by character order,
with uppercase letters before lowercase. Blank numeric keys sort last. If a numeric sort
contains invalid values, the blocking cells are highlighted. Unmerge cells that
cross the rows or columns being sorted before trying again.

Select one cell or two adjacent cells, then drag the small lower-right fill handle
along a row or column. One number counts by one; two matching numbers set the
step. Labels work too: `HEADING_0` continues as `HEADING_1`, `HEADING_2`, and so on.
Other text copies from the last selected cell. Filling stays within the existing
table. Escape cancels the preview; a completed fill undoes in one step.

## Save and recover

Valid edits update the source document automatically, changing only the selected
table. Save the source file normally. Closing the table editor also commits valid
pending edits. The extension does not save files itself; VS Code's Auto Save and
Hot Exit settings still apply. Finish or correct invalid edits before closing VS Code.

If you edit the table directly in source, returning to the table editor loads the
updated source and resets its undo history. Changes elsewhere in the file leave
the table session intact.

For common formatting damage, the editor offers a repair preview with changes
highlighted. Expand the preview, review the changes and assumptions, and choose
**Save recovered diagram** to accept. Repairs are undoable. Ambiguous damage and
broken table markers need manual correction.

For build, debugging, testing, compatibility, and design information, see
[public issue tracker](https://github.com/sconwayaus/HDLTable/issues).

## Settings

The extension contributes no custom VS Code configuration settings. Enable
**Editor: Code Lens** to show Edit Table links. **Files: Auto Save** and
**Files: Hot Exit** control VS Code saving and recovery; valid table edits update
the unsaved buffer. Table/note width guides, column locks, alignment, Grid and
preview sizing are controlled in the Webview. Session preferences and history
are not persisted; reopening infers defaults from visible source.

## Troubleshooting

| Symptom | Action |
| --- | --- |
| No Edit Table link | Enable Editor: Code Lens, or use Open Table with the caret inside the block. |
| Insert Table is unavailable or rejected | Check the supported extension and container location; avoid nested/malformed markers, Tcl continuations and unrelated Markdown fences. |
| An edit cannot finish | Correct invalid text or references. Prose must be printable ASCII. Resolve confirmation dialogs before continuing. |
| Table conflicts with source | Follow the source-conflict options; inspect the source before explicitly overwriting. Reopen if marker identity is uncertain. |
| Damaged borders or spacing | Review a recovery proposal and accept explicitly; repair ambiguous damage or broken markers manually. |
| Draft missing after restart | Only valid synchronized content can recover through VS Code Hot Exit. Invalid drafts and session history are not persisted. |
| Borders or references look misaligned | Use a monospace font with box-drawing and subscript fallback. Arbitrary Unicode cell/note text is unsupported. |

## Fill operation animations

These six looping GIFs show the actual HDLTable Webview in VS Code.
Each clip shows the starting cells, selection, the lower-right fill handle, a
downward drag, the completed fill, and one-step Undo/Redo. The yellow ring marks
the pointer. Titles and captions are added to cropped screenshots for readability.

Select one seed cell, or two adjacent seed cells to define a step, and drag the
small handle along the row or column. The examples below fill existing rows;
the second column remains unchanged throughout.

### Numeric increments

One seed, `0`, continues as `1`, `2`, `3`, `4`, `5`.

![Select 0, drag its fill handle down five rows, then undo and redo the numeric sequence.](images/fill-numbers.gif)

### Custom numeric steps

Select both `5` and `10` to continue by five: `15`, `20`, `25`, `30`.

![Select adjacent seeds 5 and 10, drag downward to fill by five, then undo and redo.](images/fill-custom-step.gif)

### Numbered labels

One seed, `HEADING_0`, continues through `HEADING_5`.

![Drag the fill handle from HEADING_0 to produce HEADING_1 through HEADING_5.](images/fill-labels.gif)

### Custom steps in labels

Select `HEADING 0` and `HEADING 3` to continue as `HEADING 6`, `HEADING 9`,
`HEADING 12`, `HEADING 15`. Both seeds use the same text prefix, including spaces.

![Select HEADING 0 and HEADING 3 and drag downward to continue the labels by three.](images/fill-label-step.gif)

### Hexadecimal values

Select `0x0A` and `0x0C` to produce `0x0E`, `0x10`, `0x12`, `0x14`, retaining
the hexadecimal prefix, uppercase digits, and padding.

![Drag from hexadecimal seeds 0x0A and 0x0C to continue by two with matching formatting.](images/fill-hex.gif)

### Exact decimals

Select `0.10` and `0.20` to produce `0.30`, `0.40`, `0.50`, `0.60`.

![Select decimal seeds 0.10 and 0.20 and drag downward to continue by 0.10 with two decimal places.](images/fill-decimals.gif)
