# AcornsoftLisp
Files related to Acornsoft Lisp

- [AcornsoftLispNotes.html](AcornsoftLispNotes.html): notes on how the interpreter works.
- [lisp](lisp): the source of the ROM, version 6.00. It needs nothing from the other folders.
  - [lisp/lispsrc](lisp/lispsrc): the programs that need only LISP: the book's, and `FILTER`, `LETFINAL`, `MACROS`, `SHAPES`, `CUBE`, `CHANCE`, `INLINE`, `RESERVE`, `SIEVE`, `COMPILE`, `CODE`, `OPTIMIZE`, `COMPDEM`, `CUBEC`, `BENCH`, `MUNCH`, `MUNCH2`, `BOING` and `BOING5`.
- [mathram](mathram): the source of `MATHRAM`, floating-point arithmetic, functions such as sines, matrix calculations and fast turning shapes for sideways RAM. Any language that can call `OSWORD` can use it.
  - [mathram/basic](mathram/basic): two examples in BASIC, `BSOLVE` and `BSPIN`, and five in BASIC's assembler, `AROOT`, `AMEAN`, `AMATRIX`, `ASINE` and `ACUBE`.
  - [mathram/lispsrc](mathram/lispsrc): the LISP programs that need it: `MATHS`, `REALS`, `MFUNCS`, `TRIG`, `LINEFIT`, `MSHAPES` and `DODECA`.
- [gameram](gameram): the source of `GAMERAM`, gliding shapes for games, also for sideways RAM and for any language that can call `OSWORD`.
  - [gameram/basic](gameram/basic): an example in BASIC, `BBALL`.
  - [gameram/lispsrc](gameram/lispsrc): the LISP programs that need it: `GLIDE`, `MUNCHG` and `MUNCHG2`.
- [hexarom](hexarom): `HEXAROM`, maps of hexes for the Master, also for sideways RAM and for any language that can call `OSWORD`. It is a ready-made copy, without its source, and might not match the official version.
  - [hexarom/lispsrc](hexarom/lispsrc): the LISP programs that need it: `HEXFUNS`, `HEXTOUR` and `HEXWAR`.
- [doc](doc): the guides, and a disc for each part.
  - [doc/ADDENDUM.md](doc/ADDENDUM.md) is an addendum to the book, for LISP alone. It starts with [what is new in LISP 6.00](doc/ADDENDUM.md#what-is-new-in-lisp-600), and ends with [a reference for every built-in name](doc/ADDENDUM.md#appendix-d-the-oblist-of-lisp-600). In between, it adds seven sections to chapter 23 of the book (macros, FILTER, LET, SHAPES, CUBE, `RANDOM` and `INLINE`), a [chapter 24](doc/ADDENDUM.md#chapter-24-the-compiler) on the compiler, a [chapter 25](doc/ADDENDUM.md#chapter-25-how-munch-works) on how the game `MUNCH` works, and a [chapter 26](doc/ADDENDUM.md#chapter-26-how-boing-works) on how the bouncing ball of `BOING` works.
  - [doc/MATHRAM.md](doc/MATHRAM.md) is a book on `MATHRAM`: setting it up and calling it from any language, examples in BASIC and assembler, and then its use from LISP: floating point, matrices, sines and logarithms, and turning shapes.
  - [doc/GAMERAM.md](doc/GAMERAM.md) is a book on `GAMERAM`: setting it up and calling it from any language, an example in BASIC, and then its use from LISP, and how the game `MUNCHG` works.
  - [doc/HEXAROM.md](doc/HEXAROM.md) is a book on using `HEXAROM` from LISP: a function for every call, a tour of all it can do, and how the game `HEXWAR` works.
  - [doc/LISP600BOOK.dsd](doc/LISP600BOOK.dsd) is a double-sided DFS disc image that needs nothing but LISP. Side 1, which is drive 0, contains:
    - `R.LISP600`, the generated LISP 6.00 ROM image;
    - the LISP sources of the book's example programs, with comments added that explain how they work, and the rest of the book's disc (`!INDEX`). The code itself is as on the book's disc, except in `UTILS` and `ROUTE`, where a second search from the same place no longer fails. `UTILS` is a changed version; see [UTILS compared with the book](#utils-compared-with-the-book);
    - the LISP sources of the addendum's programs: `FILTER`, `LETFINL`, `MACROS`, `SHAPES`, `CUBE`, `CHANCE`, `INLINE`, `RESERVE` and `SIEVE`;
    - `MUNCH`, a maze game in the style of Pac-Man, and `MUNCH2`, a version for a second processor;
    - `BOING` and `BOING5`, the bouncing ball of the Amiga;
    - `BENCH`, the speed tests behind [Speed improvements](#speed-improvements).

    Side 2, which is drive 2, has the compiler: `COMPILE`, `CODE`, `OPTIMIZ`, `COMPDEM` and `CUBEC`. It has room for programs and machine code of your own. `(* 'DRIVE! 2)` goes to side 2 and `(* 'DRIVE! 0)` back to side 1.
  - [doc/MATHRAM.ssd](doc/MATHRAM.ssd) has `R.MATHRAM`, the program for sideways RAM, the BASIC examples `BSOLVE` and `BSPIN`, the assembler examples `AROOT`, `AMEAN`, `AMATRIX`, `ASINE` and `ACUBE`, and the LISP programs that need it: `MATHS`, functions for calculating with matrices and fractions, `REALS`, `MFUNCS`, `TRIG`, `LINEFIT`, `MSHAPES`, fast versions of `CUBE` and `SHAPES`, and `DODECA`, a tumbling dodecahedron.
  - [doc/GAMERAM.ssd](doc/GAMERAM.ssd) has `R.GAMERAM`, the program for sideways RAM, the BASIC example `BBALL`, and the LISP programs that need it: `GLIDE`, functions for using it in programs of your own, and `MUNCHG` and `MUNCHG2`, versions of the maze game in which everything glides.
  - [doc/HEXAROM.ssd](doc/HEXAROM.ssd) has `R.HEXAROM`, the program for sideways RAM, its example map `MAP` and its set of hexes `HEXES`, the same hexes in more colours, `COLOURS`, and the LISP programs that need it: `HEXFUNS`, functions for using it in programs of your own, `HEXTOUR`, which shows everything it can do, and `HEXWAR`, a small war game.

    See [Running LISP 6.00](#running-lisp-600) below. LISP itself is only on the first disc.

The book is *LISP on the BBC Microcomputer* by Arthur Norman and Gillian Cattell (Acornsoft, 1983; ISBN 0 907876 08 0). It is the manual for Acornsoft LISP. The guides refer to its chapters and appendices.

### Building everything

The folders [lisp](lisp), [mathram](mathram) and [gameram](gameram) each have their own `Makefile` and build without the others: run `make` in one, and the result is in its `build` folder. They need the [ACME](https://sourceforge.net/projects/acme-crossass/) assembler; [lisp](lisp/README.md#building-it) also needs a C compiler and an emulator. [hexarom](hexarom) has nothing to build. `make` in the main folder builds the other three and puts all the discs in [doc](doc), and `make doc/MATHRAM.ssd` builds only that disc.

## Running LISP 6.00

### Loading the ROM into sideways RAM

LISP 6.00 is a 16K language ROM, kept on the disc image as the file `R.LISP600`. It doesn't need to be put in an EPROM: it can be loaded into sideways RAM.

**On a BBC Master 128,** or an emulator set up as one:

1. Put `doc/LISP600BOOK.dsd` in drive 0.
2. Type `*SRLOAD R.LISP600 8000 4` to load the ROM into sideways RAM bank 4. Any of the banks 4 to 7 will do.
3. Press CTRL-BREAK, so that the machine finds the new ROM. `*ROMS` should now list `LISP 06`.
4. Type `*LISP` to start LISP. It shows the prompt `Evaluate :`.

Sideways RAM keeps its contents until the power is switched off, so after a later BREAK, `*LISP` is all that's needed.

**On a Model B or B+ with sideways RAM,** load the file `R.LISP600` at &8000 into a free sideways RAM bank, using the loader that came with the sideways RAM board. Then press CTRL-BREAK and type `*LISP`.

LISP 6.00 also runs on a 6502 second processor, where it has about 47K of memory for programs and data, against about 20K on a Model B.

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
- `TRACE` and `UNTRACE`, which show the arguments and value of every call to a function. They also work on Fexprs, Fsubrs and macros, showing a macro's expansion;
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
| `EDIT` | 23.8 | `(DEFUN FOO (X) (CAR X))`, then `(EDIT FOO)`; press B until the prompt returns. LISP 6.00 needs this file for `EDIT`, which was built in before |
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
| `CHANCE` | addendum 23.18 | `(TALLY 600)`, `(SENTENCE)` |
| `RESERVE` | addendum, [Reserving memory](doc/ADDENDUM.md#reserving-memory) | `(RESERVE 80 7)` keeps LISP below &5000, `(UNRESERVE 7)` gives the memory back |
| `SIEVE` | addendum, [Machine code in reserved memory](doc/ADDENDUM.md#machine-code-in-reserved-memory) | load `RESERVE` too, then `(RESERVE 112 7)`, `(PRIMES 2 60)` |
| `COMPILE` | addendum 24 | on side 2: first `(* 'DRIVE! 2)`. Before loading it, also `(POKE 1048 120)` and `(MODE 7)`, or 192 instead of 120 with a second processor. Load `COMPDEM` too, then `(COMPILE 'GCD)`, `(GCD 1071 462)` |
| `CODE` | addendum 24.6 | on side 2, with `COMPILE`: `(FORGET-COMPILER)`, `(SAVE-CODE 'MCODE)` |
| `OPTIMIZ` | addendum 24.8 | on side 2. After `(FORGET-COMPILER)`: `(OPTIMIZE)` makes the compiled functions shorter and faster |
| `CUBEC` | addendum 24.11 | on side 2. With a second processor, `(POKE 1048 192)` and `(MODE 4)`, load `COMPILE` and then `CUBEC`, and `(FAST-CUBE 60)`. On a Master it takes [a few more steps](doc/ADDENDUM.md#2411-a-bigger-example-a-faster-cube) |
| `INLINE` | addendum 23.19 | with `ROUTE`: `(FAST-ROUTE)`, then `(FIND-ROUTE 'CAMBRIDGE 'OXFORD)` takes a third less time; with `MACROS`: `(INLINE PRIMES TABLE)` |
| `MUNCH` | addendum 25 | a maze game in the style of Pac-Man, written in LISP only. Load it with nothing else loaded, then `(MODE 5)` on a Model B or with a second processor, or `(MODE 133)` on a Master, and `(MUNCH)`. The cursor keys move, ESCAPE stops |
| `MUNCH2` | addendum 25 | the same game for a second processor, with four ghosts: `(MODE 5)`, then `(MUNCH)` |
| `BOING`, `BOING5` | addendum 26 | the turning, bouncing ball of the Amiga. On a Master, `(MODE 130)`, or with a second processor `(MODE 2)`, with `BOING`; on a Model B, `(MODE 5)` with `BOING5`. Then `(BOING)`. The ball takes 10 to 35 seconds to draw, and the space bar stops it |

These need `MATHRAM` or `GAMERAM` in sideways RAM, and are on the discs `MATHRAM.ssd` and `GAMERAM.ssd`. The BASIC examples on those discs need no LISP: start them with `CHAIN`, for example `CHAIN "BSOLVE"`. Those with an A in front are in assembler. The two books explain them. The LISP programs are:

| File | Book | Try |
|---|---|---|
| `REALS` | [MATHRAM](doc/MATHRAM.md) 4 | with `MATHRAM` and `MATHS`: `(FSHOW (FMUL '3.14 '2.5))`, `(FSHOW (FSIN '30.5))` |
| `LINEFIT` | [MATHRAM](doc/MATHRAM.md) 5 | with `MATHRAM` and `MATHS`: `(MPRINT (FIT (MEASURE 10 2)))` |
| `TRIG` | [MATHRAM](doc/MATHRAM.md) 6 | with `MATHRAM`, `MATHS` and `MFUNCS`: `(DISTANCE 300 400)`, `(POWER 2 10)` |
| `DODECA` | [MATHRAM](doc/MATHRAM.md) 7 | with `MATHRAM`, `MATHS` and `MSHAPES`: `(MODE 4)` on a Model B or `(MODE 129)` on a Master, then `(FAST-DODECA 60)` |
| `GLIDE` | [GAMERAM](doc/GAMERAM.md) 3 | `(MODE 5)`, or `(MODE 133)` on a Master, then `(BOUNCE 40)`, or `(STEER)` with the cursor keys and the space bar |
| `MUNCHG`, `MUNCHG2` | [GAMERAM](doc/GAMERAM.md) 4 | `MUNCH` with everything gliding, without and with a second processor: `(MODE 5)`, or `(MODE 133)` on a Master, then `(MUNCH)` |

The book's programs are annotated: read them in [lisp/lispsrc](lisp/lispsrc), or with `*TYPE` on the disc, such as `*TYPE SORT`. The comments need LISP 6.00, and take no memory once a program is loaded.

`*TYPE !INDEX` lists the page of the book that describes each of the book's programs. [doc/ADDENDUM.md](doc/ADDENDUM.md) describes `FILTER`, `LETFINL`, `MACROS`, `SHAPES`, `CUBE`, `CHANCE`, `INLINE`, `RESERVE`, `SIEVE`, `COMPILE`, `CODE`, `OPTIMIZ`, `CUBEC`, `MUNCH` and `BOING`. [doc/MATHRAM.md](doc/MATHRAM.md) and [doc/GAMERAM.md](doc/GAMERAM.md) describe the programs on the other two discs.

To clear everything out and start again, press CTRL-BREAK, type `*LISP`, and answer `C` to the question `Warm or cold start (W/C) ?`.

### UTILS compared with the book

The `UTILS` on the disc, and in [lisp/lispsrc/UTILS](lisp/lispsrc/UTILS), is a changed version of the file in Appendix B of the book and on the book's original disc. Programs that use `UTILS` work as before.

- **`APPEND` is removed.** LISP 6.00 has `APPEND` built in, in its image, because quasiquote's `,@` needs it. The two versions do the same job, so loading `UTILS` no longer replaces it.
- **`LAMBDAP`, `FLAMBDAP` and `MACROP` are added.** The first two are from chapter 22 of the book, and the third is new. They tell what kind of function a value is:
  - `(LAMBDAP x)` is T for a LAMBDA whose arguments are evaluated, such as one made by `DEFUN` with a parameter list;
  - `(FLAMBDAP x)` is T for a LAMBDA with a single atom as its parameter (a Fexpr), whose arguments are not evaluated;
  - `(MACROP x)` is T for a macro.
- **`TRACE` works on every kind of function.** The book's `TRACE` always evaluated the arguments, so a traced Fexpr, Fsubr or macro was given the wrong arguments. Now:
  - a Subr or LAMBDA is traced as before;
  - for an Fsubr or Fexpr, the arguments are shown and passed on unevaluated;
  - for a macro, the arguments are shown unevaluated and the value shown is the expansion, which is then evaluated as usual.

  The new functions `TRACER` and `EXPANSION` do this work.
- **`TRACE` and `UNTRACE` check what they are given:**
  - Tracing a function twice used to lose its original definition for good. Now it gives `(name ALREADY-TRACED)` and changes nothing.
  - Tracing something that isn't a function gives `(name NOT-A-FUNCTION)`.
  - `UNTRACE` of a function that isn't traced used to set it to NIL. Now it gives `(name NOT-TRACED)`.

[Appendix D.2 of the addendum](doc/ADDENDUM.md#d2-names-added-by-utils) describes all of these.

## Speed improvements

The LISP 6.00 interpreter has been tuned for speed, without changing what any program does. Compared with the same interpreter before tuning, LISP code runs about 13–16% faster (about 1.15 times as fast), and garbage collection is about 10% faster.

| Change | What it does | Time saved |
|---|---|---|
| Faster ESCAPE check | The evaluator tests the ESCAPE flag itself, instead of calling a routine for every expression it evaluates. | 3–4% |
| Faster calls to named functions | A call such as `(FIB N)` finds the function straight from the name's value, without the general evaluation path. | 2–4% |
| One memory check per call | A function's parameters reserve stack space once, not once each. This helps functions with several parameters. | up to 4% |
| Faster stack frames | Saving and restoring the interpreter's state on each call copies two bytes at a time, and the fixed part of the frame without a loop. | 4–5% |
| Quicker free-space check | The common case of enough free memory is checked before calling the allocator. | up to 1.5% |
| Simple arguments inline | Arguments that are just a variable or a number are fetched without a subroutine call. | 0.5–1% |
| One pass less in garbage collection | The collector no longer clears the mark flags at its start, as they are already clear. | about 10% of each collection |

LISP also finds names faster. Whenever it reads a name, or makes one in `EXPLODE`, `IMPLODE` or `GETCHAR`, it looks through its memory for a name with the same letters. That search now takes about half the time. It makes no difference to the tests above, but it does to programs that work with letters, and to loading:

| On a Model B | Before | LISP 6.00 | Time saved |
|---|---|---|---|
| `SORT` with the six animals of the example above | 3.06 s | 1.87 s | 39% |
| `(FILTER 'CA (OBLIST) 'PREFIX)` | 22.2 s | 13.4 s | 40% |
| Loading `UTILS` with `*EXEC` | 15 s | 11 s | 25% |

With a second processor `SORT` and `FILTER` gain the same, and loading `UTILS` about 14%.

To make room for the faster stack frames, the copy of the interpreter that runs on a 6502 second processor starts 256 bytes lower, at `&D600`. This gains no speed by itself.

The times saved are each a share of the original running time, so they add up to the totals. They were measured by counting the 6502 cycles on an emulated Model B:

| Benchmark | Time saved | Speed-up |
|---|---|---|
| `(FIB 15)`: function calls and arithmetic | 13.4% | 1.15× |
| `(TAK 12 8 4)`: functions with three parameters | 16.0% | 1.19× |
| Building a 1500-element list with `CONS` | 13.8% | 1.16× |
| One garbage collection | 9.7% | 1.11× |

The same tests are on the disc, and in [lisp/lispsrc/BENCH](lisp/lispsrc/BENCH), so you can run them yourself:

```lisp
(* 'EXEC! BENCH)
(BENCH)
```

Each test prints two numbers in hundredths of a second: the time it took, and how much of that went in collecting garbage. On a Model B (emulated in jsbeeb), LISP before tuning and LISP 6.00 gave:

| Test | Before tuning | LISP 6.00 |
|---|---|---|
| `FIB` | (560 0) | (485 0) |
| `TAK` | (525 0) | (440 0) |
| `CONS` | (473 0) | (408 0) |
| `GC` | (24 23) | (19 19) |

`GC` gains more here than in the tables above and below, because `EDIT` was moved out of LISP's memory after those were made, which leaves less to scan.

`BENCH` uses `DEFMACRO` and the `~` read macro, so it needs LISP 6.00. To time a test under an older version of LISP, type its definition and then, for example, `(PROGN (RECLAIM) (RESET) (FIB 15) (LIST (TIME) (GCTIME)))`.

In real programs the gain depends on how much time goes into the interpreter and how much into the operating system. Drawing with `SHAPES`, for example, became 8–10% faster.

### Compared with LISP 5.00

LISP 5.00 (and 4.07) checked for ESCAPE by calling OSWORD 5 for every expression evaluated. Version 4.08 replaced that with a direct test of the ESCAPE flag, and 6.00 has that change as well as its own speed-ups. Measured in the same way as above on a Model B, against the original 5.00 ROM:

| Benchmark | 5.00 | Before tuning | LISP 6.00 | Time saved since 5.00 | Speed-up |
|---|---|---|---|---|---|
| `(FIB 15)` | 7.98 s | 5.63 s | 4.87 s | 39% | 1.64× |
| `(TAK 12 8 4)` | 7.08 s | 5.27 s | 4.43 s | 37% | 1.60× |
| Building a 1500-element list with `CONS` | 7.01 s | 4.77 s | 4.11 s | 41% | 1.71× |
| One garbage collection | 0.40 s | 0.43 s | 0.39 s | 2% | 1.02× |

So LISP code runs about 1.6 to 1.7 times as fast as under 5.00. Two thirds to three quarters of the gain was already there before the tuning, when LISP took 25–32% less time than 5.00. The change that affects speed between those two is the 4.08 escape check; the other 4.07 and 4.08 changes are bug fixes. The rest of the gain comes from the speed-ups listed above.

A garbage collection takes about as long as under 5.00. The 6.00 workspace holds more built-in definitions (the macro and quasiquote support, and `APPEND`), so there is more to scan, and the faster collector makes up for it.

With a 6502 second processor the difference is far larger, because under 5.00 every OSWORD 5 has to go across the Tube to the host and back. 5.00 is slower on a second processor than on a plain Model B, while 6.00 is faster:

| Benchmark | 5.00 | Before tuning | LISP 6.00 | Time saved since 5.00 | Speed-up |
|---|---|---|---|---|---|
| `(FIB 15)` | 9.79 s | 3.60 s | 3.12 s | 68% | 3.14× |
| `(TAK 12 8 4)` | 8.57 s | 3.37 s | 2.83 s | 67% | 3.03× |
| Building a 1500-element list with `CONS` | 8.70 s | 3.05 s | 2.63 s | 70% | 3.31× |
| One garbage collection | 0.27 s | 0.29 s | 0.26 s | 4% | 1.04× |

So on a second processor LISP code runs about 3 times as fast as under 5.00. The tuning alone saves 13–16%, and 11% of a garbage collection, the same as on a Model B.

A real program gains less, as part of its time goes into the operating system, for example in drawing lines. `SHAPES` (addendum 23.16) was timed with `(PROGN (RECLAIM) (RESET) drawing (TIME))`, after `(MODE 4)`. The file was loaded without its comments, which 5.00 cannot read.

| Drawing | Model B: 5.00 | Before tuning | LISP 6.00 | Speed-up | Second processor: 5.00 | Before tuning | LISP 6.00 | Speed-up |
|---|---|---|---|---|---|---|---|---|
| `(POLY-CIRCLE 640 512 400)` | 1.65 s | 1.31 s | 1.20 s | 1.38× | 1.73 s | 0.78 s | 0.71 s | 2.44× |
| `(DRAW-SHAPE ARROW 640 512 30)` | 1.08 s | 0.85 s | 0.78 s | 1.38× | 1.14 s | 0.53 s | 0.48 s | 2.38× |
| `(ROSETTE ARROW 45)` | 10.54 s | 8.73 s | 7.89 s | 1.34× | 9.17 s | 4.22 s | 3.84 s | 2.39× |
| `(SPIN ARROW 10 6)` | 15.73 s | 13.04 s | 11.78 s | 1.34× | 13.68 s | 6.30 s | 5.72 s | 2.39× |

So `SHAPES` draws about 1.35 times as fast as under 5.00 on a Model B, and about 2.4 times as fast on a second processor. The tuning alone saves 8–10% on both. On a Model B, `ROSETTE` and `SPIN` include garbage collection, about 1.6 s and 2.4 s of their time; with a second processor there is enough memory that none is needed.

