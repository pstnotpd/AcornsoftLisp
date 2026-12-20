# AcornsoftLisp
Files related to Acornsoft Lisp

- [AcornsoftLispNotes.html](AcornsoftLispNotes.html): notes on how the interpreter works.
- [src](src): the source of the ROM, version 5.10.
- [doc](doc): guides to LISP 5.10.
  - [doc/LISP510.md](doc/LISP510.md) describes the language additions in version 5.10: comments, read macros for quasiquote, and macros.
  - [doc/OBLIST.md](doc/OBLIST.md) is a reference for every built-in name.
  - [doc/ADDENDUM.md](doc/ADDENDUM.md) adds three sample applications (macros, FILTER and LET) to chapter 23 of the book.
  - [doc/LISP510BOOK.ssd](doc/LISP510BOOK.ssd) is a DFS disc image containing:
    - the LISP sources of the book's example programs, with the rest of the book's disc (`!INDEX`, and the original ROM images `R.LISP2` and `R.LISP5`);
    - the LISP sources of the addendum's programs: `FILTER`, `LETFINL` and `MACROS`;
    - `LISP510`, the generated LISP 5.10 ROM image.

    On a Master, `*SRLOAD LISP510 8000 4`, then CTRL-BREAK and `*LISP`, starts LISP; `(* 'EXEC! MACROS)` then loads a program.

The book is *LISP on the BBC Microcomputer* by Arthur Norman and Gillian Cattell (Acornsoft, 1983; ISBN 0 907876 08 0). It is the manual for Acornsoft LISP. The guides refer to its chapters and appendices.
