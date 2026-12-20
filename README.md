# AcornsoftLisp
Files related to Acornsoft Lisp

- [AcornsoftLispNotes.html](AcornsoftLispNotes.html): notes on how the interpreter works.
- [src](src): the source of the ROM, version 5.10.
- [doc](doc): guides to LISP 5.10.
  - [doc/LISP510.md](doc/LISP510.md) describes the language additions in version 5.10: comments, read macros for quasiquote, and macros.
  - [doc/OBLIST.md](doc/OBLIST.md) is a reference for every built-in name.
  - [doc/ADDENDUM.md](doc/ADDENDUM.md) adds four sample applications (macros, FILTER, LET and SHAPES) to chapter 23 of the book.
  - [doc/LISP510BOOK.ssd](doc/LISP510BOOK.ssd) is a DFS disc image containing:
    - the LISP sources of the book's example programs, with the rest of the book's disc (`!INDEX`, and the original ROM images `R.LISP2` and `R.LISP5`);
    - the LISP sources of the addendum's programs: `FILTER`, `LETFINL`, `MACROS` and `SHAPES`;
    - `LISP510`, the generated LISP 5.10 ROM image.

    See [Running LISP 5.10](#running-lisp-510) below.

The book is *LISP on the BBC Microcomputer* by Arthur Norman and Gillian Cattell (Acornsoft, 1983; ISBN 0 907876 08 0). It is the manual for Acornsoft LISP. The guides refer to its chapters and appendices.

## Running LISP 5.10

### Loading the ROM into sideways RAM

LISP 5.10 is a 16K language ROM, kept on the disc image as the file `LISP510`. It doesn't need to be put in an EPROM: it can be loaded into sideways RAM.

**On a BBC Master 128,** or an emulator set up as one:

1. Put `doc/LISP510BOOK.ssd` in drive 0.
2. Type `*SRLOAD LISP510 8000 4` to load the ROM into sideways RAM bank 4. Any of the banks 4 to 7 will do.
3. Press CTRL-BREAK, so that the machine finds the new ROM. `*ROMS` should now list `LISP 05`.
4. Type `*LISP` to start LISP. It shows the prompt `Evaluate :`.

Sideways RAM keeps its contents until the power is switched off, so after a later BREAK, `*LISP` is all that's needed.

**On a Model B or B+ with sideways RAM,** load the file `LISP510` at &8000 into a free sideways RAM bank, using the loader that came with the sideways RAM board. Then press CTRL-BREAK and type `*LISP`.

LISP 5.10 also runs on a 6502 second processor, where it has about 47K of memory for programs and data, against about 20K on a Model B.

### Running the example programs

At the `Evaluate :` prompt, load a program from the disc with `*EXEC`, for example:

```lisp
(* 'EXEC! ARITH)
```

LISP reads the file as if it were being typed, and shows `Value is :` and the name of each function as it is defined. Wait for the last one and the `Evaluate :` prompt before typing anything else.

**Load `UTILS` first.** It is very convenient to have loaded: it adds the general-purpose functions from Appendix B of the book, which come in useful when trying out the examples and writing programs of your own:

- `EQUAL`, `MEMBER`, `DELETE` and `SUBST` for comparing and changing lists;
- `REVERSE`, `LAST` and `FLATTEN`;
- `CONCAT`, `DIGIT` and `NUMOB` for working with names and digits;
- `RDF`, which reads and evaluates a file without showing each value;
- `TRACE` and `UNTRACE`, which show the arguments and value of every call to a function. In 5.10 they also work on Fexprs, Fsubrs and macros, showing a macro's expansion;
- `LAMBDAP`, `FLAMBDAP` and `MACROP`, which tell what kind of function a value is.

```lisp
(* 'EXEC! UTILS)
```

`APPEND` is no longer in `UTILS`, because it is built into LISP 5.10. Other programs can be loaded on top of `UTILS`, and of each other.

Then try:

| File | Book | Try |
|---|---|---|
| `ARITH` | 23.2 | `(EVALUATE '(+ (* 2 3) 7))` gives 13 |
| `SORT` | 23.3 | `(SORT '(JAGUAR ELEPHANT LEOPARD ALLIGATOR WOLF BEAR))` |
| `BIG` | 23.4 | `(BIG-POWER-OF-2 100)` |
| `PRETTY` | 23.5 | `(SUPERPRINT SUPERPRIN)` |
| `EDIT` | 23.8 | `EDIT` is already built into LISP 5.10, so this file isn't needed |
| `ANIMALS` | 23.6 | `(ANIMAL)`, then answer the questions; ESCAPE stops it |
| `ROUTE` | 23.7 | `(FIND-ROUTE 'CAMBRIDGE 'OXFORD)` |
| `GRAPH` | 23.9 | `(MODE 4)`, then `(GSUPER)` |
| `PARSER` | 23.10 | `(PARSER)`, then type `2+(A-B)*(4/X+7)` |
| `CODEGEN` | 23.11 | `(CG '(+ (& A 8) (- 2 B)))` |
| `ADVENT` | 23.12 | `(ADVENTURE)`, then `LANTERN`, `NORTH`, `EAST` … |
| `UTILS` | App. B | `(TRACE CONCAT)`, then `(CONCAT 'A 'B)` |
| `FILTER` | addendum 23.14 | `(FILTER 'CA (OBLIST) 'PREFIX)` |
| `LETFINL` | addendum 23.15 | `(LET ((X 1) (Y 2)) (PLUS X Y))` gives 3 |
| `MACROS` | addendum 23.13 | `(PRIMES 30)`, `(TABLE 6)` |
| `SHAPES` | addendum 23.16 | `(MODE 4)` on a Model B or `(MODE 129)` on a Master, then `(POLY-CIRCLE 640 512 400)`, `(ROSETTE ARROW 45)` or `(SPIN ARROW 10 36)`; on a Master, `(OS-CIRCLE 640 512 300)` |

`*TYPE !INDEX` lists the page of the book that describes each of the book's programs. [doc/ADDENDUM.md](doc/ADDENDUM.md) describes `FILTER`, `LETFINL`, `MACROS` and `SHAPES`.

To clear everything out and start again, press CTRL-BREAK, type `*LISP`, and answer `C` to the question `Warm or cold start (W/C) ?`.
