# AcornsoftLisp
Files related to Acornsoft Lisp

- [AcornsoftLispNotes.html](AcornsoftLispNotes.html): notes on how the interpreter works.
- [src](src): the source of the ROM, version 5.10.
- [doc](doc): guides to LISP 5.10.
  - [doc/LISP510.md](doc/LISP510.md) describes the language additions in version 5.10: comments, read macros for quasiquote, and macros.
  - [doc/OBLIST.md](doc/OBLIST.md) is a reference for every built-in name.
  - [doc/ADDENDUM.md](doc/ADDENDUM.md) adds five sample applications (macros, FILTER, LET, SHAPES and CUBE) to chapter 23 of the book.
  - [doc/LISP510BOOK.ssd](doc/LISP510BOOK.ssd) is a DFS disc image containing:
    - the LISP sources of the book's example programs, with the rest of the book's disc (`!INDEX`, and the original ROM images `R.LISP2` and `R.LISP5`). `UTILS` is a changed version; see [UTILS compared with the book](#utils-compared-with-the-book);
    - the LISP sources of the addendum's programs: `FILTER`, `LETFINL`, `MACROS`, `SHAPES` and `CUBE`;
    - `BENCH`, the speed tests behind [Speed improvements in 5.10](#speed-improvements-in-510);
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

This `UTILS` differs from the one in the book; see [UTILS compared with the book](#utils-compared-with-the-book) below. Other programs can be loaded on top of `UTILS`, and of each other.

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
| `CUBE` | addendum 23.17 | `(MODE 4)` on a Model B or `(MODE 129)` on a Master, then `(SPIN-CUBE 60)` turns a wire cube once round; `(SPIN-CUBE 30 2)` turns it twice as fast |

`*TYPE !INDEX` lists the page of the book that describes each of the book's programs. [doc/ADDENDUM.md](doc/ADDENDUM.md) describes `FILTER`, `LETFINL`, `MACROS`, `SHAPES` and `CUBE`.

To clear everything out and start again, press CTRL-BREAK, type `*LISP`, and answer `C` to the question `Warm or cold start (W/C) ?`.

### UTILS compared with the book

The `UTILS` on the disc, and in [src/lispsrc/UTILS](src/lispsrc/UTILS), is a changed version of the file in Appendix B of the book and on the book's original disc. Programs that use `UTILS` work as before.

- **`APPEND` is removed.** LISP 5.10 has `APPEND` built in, in its image, because quasiquote's `,@` needs it. The two versions do the same job, so loading `UTILS` no longer replaces it.
- **`LAMBDAP`, `FLAMBDAP` and `MACROP` are new.** They tell what kind of function a value is:
  - `(LAMBDAP x)` is T for a LAMBDA whose arguments are evaluated, such as one made by `DEFUN` with a parameter list;
  - `(FLAMBDAP x)` is T for a LAMBDA with a single atom as its parameter (a Fexpr), whose arguments are not evaluated;
  - `(MACROP x)` is T for a 5.10 macro.

  `LAMBDAP` and `FLAMBDAP` come from an experimental `UTILS2`.
- **`TRACE` works on every kind of function.** The book's `TRACE` always evaluated the arguments, so a traced Fexpr, Fsubr or macro was given the wrong arguments. Now:
  - a Subr or LAMBDA is traced as before;
  - for an Fsubr or Fexpr, the arguments are shown and passed on unevaluated;
  - for a macro, the arguments are shown unevaluated and the value shown is the expansion, which is then evaluated as usual.

  The new functions `TRACER` and `EXPANSION` do this work.
- **`TRACE` and `UNTRACE` check what they are given:**
  - Tracing a function twice used to lose its original definition for good. Now it gives `(name ALREADY-TRACED)` and changes nothing.
  - Tracing something that isn't a function gives `(name NOT-A-FUNCTION)`.
  - `UNTRACE` of a function that isn't traced used to set it to NIL. Now it gives `(name NOT-TRACED)`.

[doc/OBLIST.md](doc/OBLIST.md) describes all of these.

## Speed improvements in 5.10

The LISP 5.10 interpreter has been tuned for speed, without changing what any program does. Compared with the first 5.10 build, LISP code runs about 13–16% faster (about 1.15 times as fast), and garbage collection is about 10% faster.

| Change | What it does | Time saved |
|---|---|---|
| Faster ESCAPE check | The evaluator tests the ESCAPE flag itself, instead of calling a routine for every expression it evaluates. | 3–4% |
| Faster calls to named functions | A call such as `(FIB N)` finds the function straight from the name's value, without the general evaluation path. | 2–4% |
| One memory check per call | A function's parameters reserve stack space once, not once each. This helps functions with several parameters. | up to 4% |
| Faster stack frames | Saving and restoring the interpreter's state on each call copies two bytes at a time, and the fixed part of the frame without a loop. | 4–5% |
| Quicker free-space check | The common case of enough free memory is checked before calling the allocator. | up to 1.5% |
| Simple arguments inline | Arguments that are just a variable or a number are fetched without a subroutine call. | 0.5–1% |
| One pass less in garbage collection | The collector no longer clears the mark flags at its start, as they are already clear. | about 10% of each collection |

To make room for the faster stack frames, the copy of the interpreter that runs on a 6502 second processor starts 256 bytes lower, at `&D600`. This gains no speed by itself.

The times saved are each a share of the original running time, so they add up to the totals. They were measured by counting the 6502 cycles on an emulated Model B:

| Benchmark | Time saved | Speed-up |
|---|---|---|
| `(FIB 15)`: function calls and arithmetic | 13.4% | 1.15× |
| `(TAK 12 8 4)`: functions with three parameters | 16.0% | 1.19× |
| Building a 1500-element list with `CONS` | 13.8% | 1.16× |
| One garbage collection | 9.7% | 1.11× |

The same tests are on the disc, and in [src/lispsrc/BENCH](src/lispsrc/BENCH), so you can run them yourself:

```lisp
(* 'EXEC! BENCH)
(BENCH)
```

Each test prints two numbers in hundredths of a second: the time it took, and how much of that went in collecting garbage. On a Model B (emulated in jsbeeb), the first 5.10 build and this version gave:

| Test | First 5.10 build | This version |
|---|---|---|
| `FIB` | (560 0) | (485 0) |
| `TAK` | (525 0) | (441 0) |
| `CONS` | (473 0) | (408 0) |
| `GC` | (24 23) | (21 21) |

`BENCH` uses `DEFMACRO` and the `~` read macro, so it needs LISP 5.10. To time a test under an older version of LISP, type its definition and then, for example, `(PROGN (RECLAIM) (RESET) (FIB 15) (LIST (TIME) (GCTIME)))`.

In real programs the gain depends on how much time goes into the interpreter and how much into the operating system. Drawing with `SHAPES`, for example, became 8–10% faster.

