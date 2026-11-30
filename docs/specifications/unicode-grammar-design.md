# HDLTable Unicode grammar

Version 0.2 — HDLTable delimiter rebrand, 30 November 2026.

Source markers are `@hdltable-begin` / `@hdltable-end`; the Markdown fence info
string is `hdltable`. Drawing, note and source-preservation rules are unchanged.

The four blocks in
[example.sv](../../examples/example.sv) demonstrate single, double, rounded, and mixed
borders. This specification defines supported syntax; the parser implements
this contract.

## 1. Character and line conventions

One supported character occupies one logical display column. Count ASCII spaces,
box-drawing glyphs, and every subscript digit/parenthesis as one column each.
Thus `₍₁₎` occupies 3 columns and `₍₁₂₎` occupies 4.

Printable ASCII U+0020..U+007E is valid cell prose. In cells, all other characters
must be supported border glyphs in structural positions or valid annotation tokens.
Border glyphs cannot be literal cell text. Stray subscripts/annotation-looking
Unicode are errors; there is no escape syntax for them in this version.

Tabs, controls, arbitrary Unicode prose, emoji, combining/wide characters, and
invisible formatting characters are unsupported. Newlines are physical structure,
not characters inside a model text run. Notes use printable ASCII prose and the
same complete reference tokens as cells (TODO M11, approved 14 November 2026).

Use a monospace font. These logical-width rules are a format restriction, not a
claim that every installed font renders all Unicode at equal pixel width.

Preserve the document's LF or CRLF line endings. Mixed line endings inside one
block are unsupported and must be diagnosed, not silently normalized. No trailing
spaces are generated after the final border or note text; spaces inside cells
are meaningful and preserved.

## 2. Block envelope and comment prefixes

```systemverilog
// @hdltable-begin
//  ┌──────────┬───────┐
//  │ HEADING  │ HEAD2 │
//  ├──────────┼───────┤
//  │ Value₍₁₎ │       │
//  └──────────┴───────┘
// NOTES:
//   1. An annotation can continue
//      on another commented line.
// @hdltable-end
```

Let `I` be a common indentation consisting of zero or more ASCII spaces.

| Line | Exact prefix/content after I |
| --- | --- |
| Begin marker | `// @hdltable-begin` |
| End marker | `// @hdltable-end` |
| Table drawing | `//  ` followed immediately by the left outer border |
| Notes heading | `// NOTES:` |
| Note start | `//   ` + decimal number + `. ` + description |
| Empty note | `//   ` + decimal number + `.` (no trailing space) |
| Note continuation | `//   ` + spaces matching number-and-dot prefix width + description |

Optional trailing ASCII spaces on marker lines are accepted and preserved verbatim.
Other prefixes are exact in this initial grammar; inconsistent indentation is an
error. Marker lines without `@` are unsupported. No titles, rulers, metadata,
nested blocks, or arbitrary extra comments are allowed inside a nonempty block.

A nonempty block consists of one drawing immediately followed by its optional
notes heading/list. Do not insert blank lines between these parts. A heading with
no notes is invalid; omit the heading for a table with no notes.

An empty creation block may contain no body lines or only empty comment lines
(`I + //` followed by ASCII spaces). It is a creation state, not a parsed Table.
Require explicit creation before Apply; never reinterpret a malformed drawing as empty.

The prose labels before the example blocks are ordinary source outside the markers,
not table syntax. They must remain untouched when a block is applied.

### File-type containers

The November 2026 file-type extension preserves the drawing grammar below and
extends only the visible source envelope. The table above describes `//` blocks.
For VHDL substitute `--` for `//`; for Python and Tcl substitute `#`. Tcl
markers must be comments at the top level, outside braces, brackets, quoted
strings, and command continuations. All body lines use the same comment token.

Starred C-family blocks use `* @hdltable-begin`, `*  ` before drawing rows,
`* NOTES:`, `*   ` before numbered notes, and `* @hdltable-end`, with common
space indentation before each star. They must be inside a `/* … */` comment;
the opening and closing wrapper lines remain outside the editable table range.
Cell and note text cannot contain `*/` because that would close the container.

Plain text uses `I + @hdltable-begin` and `I + @hdltable-end`. Drawing rows start
immediately after I, the heading is `I + NOTES:`, and note starts use
`I + " " + decimal(n) + ". "` (omit the final space for an empty note).
Continuations replace the number, dot, and separator with matching spaces.

Markdown uses a dedicated fence whose info string is exactly `hdltable`.
The opening and closing fences replace the begin/end markers; its body uses the
same bare drawing/note syntax as plain text. Backtick and tilde fences of at least
three characters are accepted; closing fences use the same character and at least
the opening length. Fence indentation is zero to three spaces. Other code fences
and marker-like prose are ignored. List/blockquote fence containers are not supported.

Common indentation and LF/CRLF are preserved in every container. Complete source
width includes the actual visible prefix. The later width formulas use the
`//` envelope: substitute the actual drawing/note prefix length for other
containers. No metadata is added, and only the selected block body is replaced.

## 3. Track geometry

A drawing has at least one logical row and one logical column. Define:

- `w[j] >= 3`: column interior width, including structural side padding.
- `h[i] >= 1`: row content height, excluding its normal separator lines.
- Vertical boundary coordinates `x[0] = 0`,
  `x[j+1] = x[j] + w[j] + 1`.
- Horizontal boundary coordinates `y[0] = 0`,
  `y[i+1] = y[i] + h[i] + 1`.

Drawing width is `sum(w) + columnCount + 1`.
Drawing height is `sum(h) + rowCount + 1`.
Complete table source width is `length(I) + 4 + drawingWidth`.
Every drawing line has exactly that same width, with no ragged right edge.

A cell anchored at (r,c), spanning R rows and C columns, has:

- interior width `sum(w[c..c+C)) + C - 1`;
- text capacity `interiorWidth - 2`, after one structural space on either side;
- interior height `sum(h[r..r+R)) + R - 1`.

Suppressed dividers contribute usable character/line space inside a merged cell.
For example, spanning two one-line rows creates three physical interior lines:
the former separator position becomes a text line within the merged cell.
A source line may therefore contain a separator in one cell and prose in its neighbor.

Each cell interior line begins/ends with a structural space. Preserve all spaces
between those padding characters as cell layout. Store physical lines to full
capacity (right-pad with spaces) and full height (bottom-pad with blank lines).
Do not strip alignment spaces or combine loaded physical lines.

## 4. Cells, merges, and reconstructible tracks

Cells tile the table rectangle without gaps/overlap. Each cell is one rectangle.
Missing internal border segments encode merges; headers have no special syntax.

Every internal x or y track boundary must leave at least one visible structural
segment somewhere in the drawing. Derive tracks from the union of visible boundary
coordinates, not just the top border, first row, or first column.

If an editing operation removes the last visible segment of a track boundary,
collapse that boundary from the logical model. For a removed column divider,
combine adjacent widths as `leftWidth + 1 + rightWidth`; for a row divider,
combine heights as `upperHeight + 1 + lowerHeight`. Remap anchors/spans accordingly.
The physical drawing size and visible cell layout remain unchanged.

A fully merged table can thus be one large cell. Invisible historical subdivisions
are not persisted, even if the GUI used to contain more rows/columns. Normalized
models are the basis of round-trip equivalence.

Do not infer cells from whitespace alone. Trace structural border connectivity,
identify enclosed faces, and require every face to be a rectangle aligned with
the reconstructed tracks. T-junctions and mixed text/separator lines are valid.
L-shaped regions, open faces, detached strokes, and crossing text are invalid.

## 5. Border styles and junctions

Each complete logical horizontal/vertical boundary has one style: single or double.
Merged cells suppress portions of boundaries without adding strokes across their
interiors. All remaining visible segments on that boundary use its one style.

Straight strokes:

| Axis | Single | Double |
| --- | --- | --- |
| Horizontal | ─ | ═ |
| Vertical | │ | ║ |

The following table maps connectivity and horizontal/vertical style. Directions
are relative to the glyph: N up, E right, S down, W left.

| Connections | H single, V single | H double, V single | H single, V double | H double, V double |
| --- | --- | --- | --- | --- |
| E,S (top-left) | ┌ | ╒ | ╓ | ╔ |
| W,S (top-right) | ┐ | ╕ | ╖ | ╗ |
| E,N (bottom-left) | └ | ╘ | ╙ | ╚ |
| W,N (bottom-right) | ┘ | ╛ | ╜ | ╝ |
| E,W,S | ┬ | ╤ | ╥ | ╦ |
| E,W,N | ┴ | ╧ | ╨ | ╩ |
| N,S,E | ├ | ╞ | ╟ | ╠ |
| N,S,W | ┤ | ╡ | ╢ | ╣ |
| N,S,E,W | ┼ | ╪ | ╫ | ╬ |

A position with only E,W uses a horizontal stroke; only N,S uses a vertical stroke.
A position entirely inside a cell is content/space, not a structural glyph.
One-ended stubs and axis style changes along one boundary are unsupported.

Round outer corners substitute `╭ ╮ ╰ ╯` for `┌ ┐ └ ┘` only at the four outer
corners. All four must be rounded together, and all four outer boundaries must be
single. Internal double lines are allowed. No rounded double-line corners exist.
Mixed square corner glyphs are allowed where horizontal/vertical outer styles differ.

Glyphs must match their actual neighboring strokes and boundary styles. Similar
appearance is insufficient: a wrong cross/tee is malformed input. Heavy/dashed
borders, diagonals, and arbitrary box-drawing variants are unsupported.

## 6. Cell text and reference tokens

A physical cell line is a sequence of printable ASCII runs and reference tokens,
surrounded by mandatory padding. Token grammar:

```text
reference     = "₍" nonzero-digit { subscript-digit } "₎"
nonzero-digit = "₁" | "₂" | "₃" | "₄" | "₅" | "₆" | "₇" | "₈" | "₉"
subscript-digit = "₀" | nonzero-digit
```

References identify the corresponding decimal note number. Zero, leading zeros,
missing parentheses, non-subscript digits inside the token, and references to
missing notes are errors. A valid token is semantic syntax, never literal prose.
Multiple references, including repeated use of the same note, are allowed in cells
and note descriptions. Forward references, self-references and circular chains are
valid; a marker displays a note number and never expands the target description.

A reference token cannot cross a physical line or be split by wrapping. Count
each of its glyphs when allocating width. Printable ASCII such as `(12)` is
ordinary text, not an annotation token. There is no formula syntax.

Loading preserves all cell lines and spaces exactly. Infer session alignment from
the spaces inside structural padding, independently for each cell. For every
nonblank physical line, let L and R be its leading and trailing ASCII space counts.
Lines filling the text capacity provide no evidence. Left matches L = 0; right
matches R = 0; center matches R = L or R = L + 1 (odd extra padding on the right).
Keep only candidates matching every informative line. Use the sole remaining
candidate, or left when there are zero or multiple candidates. Count all reference
glyphs as text columns. Populated cells use only their own padding evidence.
For session preferences on load, empty first-row cells use the most frequent
populated first-row alignment, with ties resolved right, center, left. An entirely
empty first row defaults to left. Empty cells below inherit from the cell above
at their anchor column; a merged cell counts once in the histogram. Fresh tables
start left-aligned. These preferences never change loaded lines or source syntax.

For an explicit edit/reflow, word wrapping is greedy at spaces. Cell edits, column
resize previews/commits and Auto Fit use the inferred or explicitly selected
alignment, defaulting to left. Split an
overlong ASCII word if needed but keep each reference atomic. Hard newlines
delimit paragraphs; without metadata, parsed physical lines initially become hard
breaks. These editing preferences are specified in the extension plan and do not
change the parser's preservation obligation.

## 7. Notes, continuation, and width inference

Notes are optional if there are no references. With references, every referenced
number must resolve. Unreferenced notes are representable in the core format;
opening/reloading them offers a recovery proposal to remove them before editing.

Use the exact heading `I + // NOTES:`. Notes follow in contiguous decimal order
1..N, without leading zeros. A description is printable ASCII prose or an empty
string. An empty note has exactly one description line containing `""` in the model.
Complete reference tokens may appear in note prose; box-drawing glyphs and stray
subscripts remain invalid. Validate references after all definitions are collected.
Reordering/deleting notes remaps tokens in both cells and descriptions by note
identity. A note is referenced while any cell or any note (including itself)
contains its marker; reference cycles are retained without a reachability rule.

For note number n with d decimal digits:

- first prefix: `I + "//   " + decimal(n) + ". "`;
- empty note: `I + "//   " + decimal(n) + "."` with no trailing space;
- continuation prefix: `I + "//   " + spaces(d + 2)`;
- prefix length: `length(I) + 7 + d`.

For example, note 1 has an 8-character prefix without indentation:

```systemverilog
//   1. Description starts here
//      and continues here.
```

Note 12 has a 9-character prefix:

```systemverilog
//   12. Description starts here
//       and continues here.
```

Store description lines without their prefixes and preserve their existing layout
until editing/reflow. There is no blank-paragraph note syntax in this version.
An empty note ends immediately after its number and dot; it has no continuation.
Recovery can remove surplus trailing whitespace, restore a missing separator
before nonempty text, and supply empty definitions for missing referenced notes.
It proposes removing note definitions that have no cell or note reference, renumbering
survivors and their references. Removed lines are highlighted in the preview;
none of these repairs writes source before explicit acceptance.
For a reflowed note, join its prose with single spaces, greedily wrap at the chosen
capacity, and split an overlong word if necessary. Never split a reference token;
reject an explicit reflow if its capacity cannot fit a token. Output no trailing spaces.

The independent note guide measures the complete source line, including I and
the full prefix. Allowed guide values are positive multiples of 20 large enough
for a prefix and at least one text character. New lists default to 120.

The first three examples are greedily wrapped at 120, 100, and 80 source columns.
A line need not reach its limit exactly: do not add trailing spaces as width metadata.

### Inference on load

The original guide cannot always be recovered. Preserve note lines regardless of
the inferred value. Use this deterministic session-preference rule:

1. Compute L, the longest complete note source line, including its prefix.
2. If every note is single-line, use `20 * ceil(max(120, L) / 20)`.
3. If any note is multiline, enumerate multiples of 20 >= L, from the smallest
   upward, no greater than the longest unwrapped complete note length rounded up
   to a multiple of 20. Rewrap each multiline note's joined prose at each candidate
   using its own prefix. Choose the smallest candidate reproducing all stored
   multiline note breaks exactly.
4. If no candidate matches (for example, manually formatted prose), use
   `20 * ceil(L / 20)`. This fallback is an allowance, not proof of the old guide.

Single-line notes constrain L but do not prove a wrap point. Multiline notes may
still admit several candidates. No inference rewrites source or changes the stored
description lines. Original manual note breaks versus soft breaks are not persisted
as separate intent.

## 8. Canonical rendering and source preservation

Normalize a valid model before serialization:

1. Order cells by anchor, notes by list order, and assign numbers 1..N.
2. Resolve reference display lengths; fail or perform an authorized edit-layout
   transaction if content cannot fit. Rendering itself never drops text.
3. Collapse globally invisible tracks, preserving physical geometry.
4. Pad cell content to its full capacity and height; preserve intentional lines/spaces.
5. Render strokes and junctions from geometry and per-boundary styles.
6. Add the exact supported comment prefixes/common indentation.
7. Add notes only when present, preserving stored description lines.
8. Use the captured EOL and marker lines; do not touch surrounding source.

Canonical source has no optional decoration or hidden metadata. Two models whose
persisted geometry, visible layout, styles, and notes are equivalent must produce
identical body text under the same envelope.

Required properties:

- `render(parse(canonicalText)) === canonicalText`;
- persisted-model equivalence after `parse(render(normalizedModel))`;
- rendering/normalization idempotence;
- opening and no-op Apply do not reflow or rewrite source.

Text-only equivalence is not enough if note references, spans, or boundary styles
were lost. Conversely, session preferences and historical invisible tracks are not
part of persisted-model equality.

## 9. Parse phases and diagnostics

The parser is a standalone TypeScript component with no VS Code dependency.

1. Validate marker pairing, envelope/prefixes, and EOL.
2. Separate the rectangular drawing from the optional notes section.
3. Validate supported glyphs, equal line widths, and the closed outer boundary.
4. Reconstruct visible track coordinates/connectivity and axis styles.
5. Trace rectangular cells; compute spans, dimensions, and exact physical content.
6. Tokenize references, parse note numbers/continuations, and resolve all references.
7. Normalize/check invariants and return the persisted model plus envelope.

Diagnostics must include a stable code, source line/column, and actionable expected/
actual details. Distinguish at least:

- missing, nested, or mismatched markers;
- unsupported character, comment prefix, indentation, or EOL;
- ragged drawing, missing padding, or wrong junction/style;
- open/nonrectangular/overlapping cell structure;
- invalid reference syntax or unresolved note number;
- noncontiguous/duplicate notes, invalid description, bad continuation;
- invalid model dimensions or content exceeding physical capacity.

Report malformed input without silently inventing borders, notes, or subdivisions.
The source stays untouched; Apply is unavailable until the input is valid.
