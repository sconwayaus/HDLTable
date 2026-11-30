module timing_example (
    input logic clk,
    input logic reset_n
);


// Single line, right angle corners
// @hdltable-begin
//  ┌──────────────┬──────────────────────┬──────────────────────┬─────────────────────────┐
//  │   HEADING    │ LEFT JUSTIFIED       │      RIGHT JUSTIFIED │         CENTER          │
//  ├──────────────┼──────────────────────┼──────────────────────┼─────────────────────────┤
//  │              │                      │                      │    Right Justified Text │
//  ├──────────────┼──────────────────────┼──────────────────────┼─────────────────────────┤
//  │              │ Cells rows may       │                      │                         │
//  │              │ extend more than one │                      │                         │
//  │              │ line of text₍₁₎      │                      │                         │
//  ├──────────────┼──────────────────────┼──────────────────────┴─────────────────────────┤
//  │              │   This is a Merged   │ Another Merged Cell Left Alignment txt         │
//  ├──────────────┤  Cell with Centered  ├──────────────────────┬─────────────────────────┤
//  │              │         Text         │                      │                         │
//  ├──────────────┼──────────────────────┼──────────────────────┼─────────────────────────┤
//  │              │                      │ Another Note₍₂₎      │                         │
//  └──────────────┴──────────────────────┴──────────────────────┴─────────────────────────┘
// NOTES:
//   1. This is an annotation string that occupies on line
//   2. This is another annotation string that is too long and occupies more the one line. We'll let the user define the
//      length of the annotation text but set a default to 120 characters until the user sets the line width. This line
//      width should not set the width of the table. NOTE: When parsing annotations the width can be determined by an
//      annotation split over multiple lines. If the table has only single line annotations, use the default 120
//      character limit or the longest length line (whichever is longer). The line length should be integer divisible by
//      20.
// @hdltable-end

// Double line
// @hdltable-begin
//  ╔══════════════╦══════════════════════╦══════════════════════╦═════════════════════════╗
//  ║   HEADING    ║ LEFT JUSTIFIED       ║      RIGHT JUSTIFIED ║         CENTER          ║
//  ╠══════════════╬══════════════════════╬══════════════════════╬═════════════════════════╣
//  ║              ║                      ║                      ║    Right Justified Text ║
//  ╠══════════════╬══════════════════════╬══════════════════════╬═════════════════════════╣
//  ║              ║ Cells rows may       ║                      ║                         ║
//  ║              ║ extend more than one ║                      ║                         ║
//  ║              ║ line of text₍₁₎      ║                      ║                         ║
//  ╠══════════════╬══════════════════════╬══════════════════════╩═════════════════════════╣
//  ║              ║   This is a Merged   ║ Another Merged Cell Left Alignment txt         ║
//  ╠══════════════╣  Cell with Centered  ╠══════════════════════╦═════════════════════════╣
//  ║              ║         Text         ║                      ║                         ║
//  ╠══════════════╬══════════════════════╬══════════════════════╬═════════════════════════╣
//  ║              ║                      ║ Another Note₍₂₎      ║                         ║
//  ╚══════════════╩══════════════════════╩══════════════════════╩═════════════════════════╝
// NOTES:
//   1. This is an annotation string that occupies on line
//   2. This is another annotation string that is too long and occupies more the one line. We'll let
//      the user define the length of the annotation text but set a default to 120 characters until
//      the user sets the line width. This line width should not set the width of the table. NOTE:
//      When parsing annotations the width can be determined by an annotation split over multiple
//      lines. If the table has only single line annotations, use the default 120 character limit or
//      the longest length line (whichever is longer). The line length should be integer divisible
//      by 20.
// @hdltable-end

// Rounded outside corners
// @hdltable-begin
//  ╭──────────────┬──────────────────────┬──────────────────────┬─────────────────────────╮
//  │   HEADING    │ LEFT JUSTIFIED       │      RIGHT JUSTIFIED │         CENTER          │
//  ├──────────────┼──────────────────────┼──────────────────────┼─────────────────────────┤
//  │              │                      │                      │    Right Justified Text │
//  ├──────────────┼──────────────────────┼──────────────────────┼─────────────────────────┤
//  │              │ Cells rows may       │                      │                         │
//  │              │ extend more than one │                      │                         │
//  │              │ line of text₍₁₎      │                      │                         │
//  ├──────────────┼──────────────────────┼──────────────────────┴─────────────────────────┤
//  │              │   This is a Merged   │ Another Merged Cell Left Alignment txt         │
//  ├──────────────┤  Cell with Centered  ├──────────────────────┬─────────────────────────┤
//  │              │         Text         │                      │                         │
//  ├──────────────┼──────────────────────┼──────────────────────┼─────────────────────────┤
//  │              │                      │ Another Note₍₂₎      │                         │
//  ╰──────────────┴──────────────────────┴──────────────────────┴─────────────────────────╯
// NOTES:
//   1. This is an annotation string that occupies on line
//   2. This is another annotation string that is too long and occupies more the
//      one line. We'll let the user define the length of the annotation text
//      but set a default to 120 characters until the user sets the line width.
//      This line width should not set the width of the table. NOTE: When
//      parsing annotations the width can be determined by an annotation split
//      over multiple lines. If the table has only single line annotations, use
//      the default 120 character limit or the longest length line (whichever is
//      longer). The line length should be integer divisible by 20.
// @hdltable-end

// Mixed single and double line formatting, rounded corners
// @hdltable-begin
//  ╭──────────────┬──────────────────────┬──────────────────────┬─────────────────────────╮
//  │   HEADING    │ LEFT JUSTIFIED       │      RIGHT JUSTIFIED │         CENTER          │
//  ╞══════════════╪══════════════════════╪══════════════════════╪═════════════════════════╡
//  │              │                      │                      │    Right Justified Text │
//  ├──────────────┼──────────────────────┼──────────────────────┼─────────────────────────┤
//  │              │ Cells rows may       │                      │                         │
//  │              │ extend more than one │                      │                         │
//  │              │ line of text₍₁₎      │                      │                         │
//  ├──────────────┼──────────────────────┼──────────────────────┴─────────────────────────┤
//  │              │   This is a Merged   │ Another Merged Cell Left Alignment txt         │
//  ├──────────────┤  Cell with Centered  ├──────────────────────┬─────────────────────────┤
//  │              │         Text         │                      │                         │
//  ├──────────────┼──────────────────────┼──────────────────────┼─────────────────────────┤
//  │              │                      │ Another Note₍₂₎      │                         │
//  ╰──────────────┴──────────────────────┴──────────────────────┴─────────────────────────╯
// NOTES:
//   1. This is an annotation string that occupies on line
//   2. This is another annotation string that is too long and occupies more the one line. We'll
//      let the user define the length of the annotation text but set a default to 120
//      characters until the user sets the line width. This line width should not set the width
//      of the table. NOTE: When parsing annotations the width can be determined by an annotation
//      split over multiple lines. If the table has only single line annotations, use the default
//      120 character limit or the longest length line (whichever is longer). The line length
//      should be integer divisible by 20.
// @hdltable-end


endmodule
