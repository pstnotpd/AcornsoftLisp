# LISP 6.00 reference: every OBLIST entry

This guide describes every identifier that `(OBLIST)` returns in LISP 6.00 after the book's `UTILS` file has been loaded with `(* 'EXEC! UTILS)`. That is 157 entries:

- 139 come with LISP 6.00 itself, from the ROM and its built-in image.
- 18 are added by `UTILS`: 13 from Appendix B of *LISP on the BBC Microcomputer*, and `LAMBDAP`, `FLAMBDAP`, `MACROP`, `TRACER` and `EXPANSION`, which 5.10's `UTILS` adds so that `TRACE` works on every kind of function.

The list was taken from a running LISP 5.10 in the jsbeeb emulator, and the examples were run there; `OSWORD`, `OSBYTE`, `RANDOM` and `BYTES`, the new names in 6.00, were tested in 6.00. Most of the descriptions follow the book's Appendix A. Entries that are new since the book are marked **(5.10)**, **(6.00)** or **(not in book)**.

For comments, read macros, quasiquote and `DEFMACRO`, see also [LISP510.md](LISP510.md).

## Contents

- [Kinds of entry](#kinds-of-entry)
- [Lists](#lists)
- [Predicates and tests](#predicates-and-tests)
- [Logic and control](#logic-and-control)
- [Variables, assignment and evaluation](#variables-assignment-and-evaluation)
- [Defining functions and macros](#defining-functions-and-macros)
- [Arithmetic](#arithmetic)
- [Bitwise operations](#bitwise-operations)
- [Identifiers and characters](#identifiers-and-characters)
- [Property lists](#property-lists)
- [Printing](#printing)
- [Keyboard input](#keyboard-input)
- [Files](#files)
- [Errors and messages](#errors-and-messages)
- [Timing](#timing)
- [Memory, images and the machine](#memory-images-and-the-machine)
- [Sound and graphics](#sound-and-graphics)
- [Editor and pretty-printer](#editor-and-pretty-printer)
- [Constants and variables](#constants-and-variables)
- [Alphabetical index](#alphabetical-index)

## Kinds of entry

The **Kind** column in each table says what the identifier's value is:

| Kind | Meaning | Test |
|---|---|---|
| Subr | Machine-code function in the ROM. Its arguments are evaluated. | `(SUBRP CAR)` gives T |
| Fsubr | Machine-code function with special argument handling. Some arguments may be left unevaluated. | `(FSUBRP COND)` gives T |
| Expr | Function written in LISP, `(LAMBDA (params) body …)`. Its arguments are evaluated. | value starts with `LAMBDA` |
| Fexpr | Function written in LISP, `(LAMBDA name body …)`, with a single atom as its parameter. That atom is bound to the whole list of **unevaluated** arguments. | value starts with `LAMBDA`, then an atom |
| Macro | `(MACRO (params) body …)` or `(MACRO name body …)`. The arguments are not evaluated: each parameter gets one, or `name` gets the whole list. The body builds an expression, which is then evaluated in place of the call. **(5.10)** | value starts with `MACRO` |
| Variable | An identifier whose value is data rather than a function. | |

The **Source** column in the [Alphabetical index](#alphabetical-index) says where an entry comes from:

| Source | Meaning |
|---|---|
| ROM | Machine code in the LISP 5.10 ROM |
| image | Defined by [`init.lsp`](../src/init.lsp) in the image that the ROM starts with |
| UTILS | Defined by the book's `UTILS` file |

**Optional parameters.** In a parameter list, `(N . 0)` gives `N` a default value of 0 when the argument is left out, and `(W)` means `W` defaults to NIL. Parameters like these are also how a function gets local variables. `SPRINT`, `REVERSE` and others use them.

**Numbers** are 16-bit integers from −32768 to 32767. Addresses above 32767 must be written as negative numbers: `&FFF4` is −12, and `&FFE0` is −32.

## Lists

| Call | Kind | What it does |
|---|---|---|
| `(CAR list)` | Subr | First element. `(CAR '(A B C))` gives A. An atom gives error 14, "CAR/CDR of atom". |
| `(CDR list)` | Subr | Everything after the first element. `(CDR '(A B C))` gives (B C). |
| `(CAAR x)` … `(CDDDR x)` | Subr | Combinations of up to three `CAR`s and `CDR`s, read from right to left: `(CADR X)` is `(CAR (CDR X))`, so the second element. All 12 exist: `CAAR CADR CDAR CDDR CAAAR CAADR CADAR CADDR CDAAR CDADR CDDAR CDDDR`. |
| `(CONS x y)` | Subr | New pair with `x` in front of `y`. `(CONS 'A '(B C))` gives (A B C); `(CONS 'A 'B)` gives (A . B). |
| `(LIST x …)` | Subr | List of its arguments, up to 28 of them. `(LIST 'A 3 '(X Y))` gives (A 3 (X Y)); `(LIST)` gives NIL. |
| `(APPEND a b)` | Expr, image **(5.10)** | Joins two lists: `(APPEND '(A B) '(C))` gives (A B C). Stops at any atom, so `(APPEND 'X '(Y))` gives (Y). Quasiquote's `,@` uses it. Removed from `UTILS` so that loading `UTILS` doesn't replace it. |
| `(REVERSE list)` | Expr, UTILS | List in reverse order: `(REVERSE '(A B C))` gives (C B A). |
| `(LAST list)` | Expr, UTILS | Last element: `(LAST '(A B C))` gives C. |
| `(MEMBER x list)` | Expr, UTILS | T if `x` is `EQUAL` to an element of the list: `(MEMBER '(B) '(A (B) C))` gives T. |
| `(DELETE x list)` | Expr, UTILS | List with the first element `EQUAL` to `x` left out: `(DELETE 'B '(A B C))` gives (A C). |
| `(SUBST new old tree)` | Expr, UTILS | Copy of `tree` with every `old` (by `EQ`) replaced by `new`: `(SUBST 'X 'B '(A B (B)))` gives (A X (X)). |
| `(FLATTEN tree)` | Expr, UTILS | All the atoms in a tree, in order: `(FLATTEN '(A (B (C)) D))` gives (A B C D). |
| `(ASSOC key alist)` | Subr | First pair in a list of `(key . value)` pairs whose key is `key`: `(ASSOC 'B '((A . 1) (B . 2)))` gives (B . 2). NIL if none. |
| `(RPLACA pair x)` | Subr | Overwrites the `CAR` of `pair` in place and returns `pair`. Every structure that shares the pair changes. |
| `(RPLACD pair x)` | Subr | Overwrites the `CDR` in place. After `(SETQ X '(A B C))`, `(RPLACD (CDR X) '(1 2))` leaves X as (A B 1 2). |
| `(MAP fn list)` | Subr | Calls `fn` on each element, for its side effects, and returns NIL. `(MAP PRINT '(A B))` prints A and B. |
| `(MAPC fn list)` | Subr | List of `fn` applied to each element: `(MAPC '(LAMBDA (X) (TIMES 2 X)) '(1 3 4))` gives (2 6 8). (Other LISPs call this `MAPCAR`.) |

`RPLACA` and `RPLACD` can create a list that contains itself. LISP then prints it forever, until it reports an error.

## Predicates and tests

These return T for true and NIL for false.

| Call | Kind | True when |
|---|---|---|
| `(ATOM x)` | Subr | `x` is not a pair: an identifier, a number or a machine-code function. `(ATOM CAR)` gives T. |
| `(LISTP x)` | Subr | `x` is a pair (a non-empty list). The opposite of `ATOM`. |
| `(NULL x)` | Subr | `x` is NIL. Used to test for the empty list. |
| `(NOT x)` | Subr | `x` is NIL. The same as `NULL`; use it for truth values. |
| `(CHARP x)` | Subr | `x` is an identifier. `(CHARP 42)` gives NIL. |
| `(NUMBERP x)` | Subr | `x` is a number. A string of digits that is too long to be a number reads as an identifier, so it gives NIL. |
| `(SUBRP x)` | Subr | `x` is a Subr. `(SUBRP CAR)` gives T; `(SUBRP 'CAR)` gives NIL, because the argument is the name, not the code. `(SUBRP DEFUN)` gives NIL, as `DEFUN` is written in LISP. |
| `(FSUBRP x)` | Subr | `x` is an Fsubr. `(FSUBRP COND)` gives T. |
| `(LAMBDAP x)` | Expr, UTILS **(5.10)** | `x` is a LAMBDA whose arguments are evaluated: its parameter part is a list or NIL. `(LAMBDAP SUBST)` gives T, once `UTILS` is loaded. |
| `(FLAMBDAP x)` | Expr, UTILS **(5.10)** | `x` is a LAMBDA with a single atom as its parameter, a Fexpr, which is given its arguments unevaluated. `(FLAMBDAP TRACE)` gives T. |
| `(MACROP x)` | Expr, UTILS **(5.10)** | `x` is a macro, a list that starts with `MACRO`. |
| `(EQ x y)` | Subr | `x` and `y` are the same identifier, equal numbers, or the same pair in memory. Two lists that look the same are usually not `EQ`. |
| `(EQUAL x y)` | Expr, UTILS | `x` and `y` print the same: `(EQUAL '(A (B)) '(A (B)))` gives T. |
| `(ZEROP n)` | Subr | `n` is 0. |
| `(ONEP n)` | Subr | `n` is 1. |
| `(MINUSP n)` | Subr | `n` is negative. Gives NIL for anything that isn't a number. |
| `(LESSP a b)` | Subr | `a` < `b`. Both must be numbers. |
| `(GREATERP a b)` | Subr | `a` > `b`. Both must be numbers. |

## Logic and control

| Call | Kind | What it does |
|---|---|---|
| `(COND (test expr …) …)` | Fsubr | Tries each clause in turn. At the first whose `test` is not NIL, it evaluates that clause's expressions and returns the last value. With no expressions after the test, it returns the test's value. If no test is true, it returns NIL. |
| `(AND x …)` | Fsubr | Evaluates its arguments from left to right. Stops with NIL at the first NIL; otherwise returns T. |
| `(OR x …)` | Fsubr | Evaluates its arguments from left to right. Stops with T at the first value that isn't NIL; otherwise returns NIL. `(OR)` gives NIL. |
| `(PROGN x …)` | Fsubr | Evaluates its arguments in order and returns the last value. |
| `(LOOP x …)` | Fsubr | Evaluates its arguments over and over, until an `UNTIL` or `WHILE` inside it ends the loop. |
| `(UNTIL test x …)` | Fsubr | Inside a `LOOP`: when `test` is not NIL, evaluates the `x`s and ends the loop with the last value (or with `test`'s value if there are no `x`s). |
| `(WHILE test x …)` | Fsubr | Inside a `LOOP`: when `test` **is** NIL, evaluates the `x`s and ends the loop with the last value. |

For example, `XTAB` counts down with `UNTIL`:

```lisp
(LOOP
   (UNTIL (MINUSP (SETQ N (SUB1 N))))
   (PRINC BLANK))
```

The loop ends at the point where the `UNTIL` or `WHILE` is: the rest of the `LOOP`'s arguments aren't evaluated that time round.

## Variables, assignment and evaluation

| Call | Kind | What it does |
|---|---|---|
| `(SETQ name x)` | Fsubr | Sets the variable `name` (not evaluated) to the value of `x`, and returns that value. Setting a number or NIL gives error 16, "Bad assignment". |
| `(SET name-expr x)` | Fsubr | Like `SETQ`, but evaluates the first argument to find the variable. After `(SET 'ONE 'THIS)` and `(SET ONE 'THAT)`, ONE is THIS and THIS is THAT. |
| `(QUOTE x)` | Fsubr | Returns `x` unevaluated. `'x` is read as `(QUOTE x)`. |
| `(EVAL x)` | Subr | Evaluates `x` once more: `(EVAL '(PLUS 2 3))` gives 5. |
| `(APPLY fn args)` | Subr | Calls `fn` with the elements of the list `args` as its arguments: `(APPLY CONS '(A B))` gives (A . B). `fn` must be a function's value (such as `CONS`, unquoted) or a `LAMBDA` list. It can't be a macro. |

### Quasiquote **(5.10)**

`~` is the BBC version of the backquote. It builds a list from a template, filling in the parts marked with `,` and `,@`:

| Call | Kind | What it does |
|---|---|---|
| `(QUASIQUOTE template)` | Fexpr, image | `~template` is read as `(QUASIQUOTE template)`. Returns the template with its `UNQUOTE` and `UNQUOTE-SPLICING` parts replaced. `~(A ,N ,@'(B C))` gives (A 1 B C) when N is 1. |
| `UNQUOTE` | Variable (marker) | `,x` is read as `(UNQUOTE x)`. Inside a quasiquote template, it puts in the value of `x`. Its own value is NIL; it is only a marker. |
| `UNQUOTE-SPLICING` | Variable (marker) | `,@x` is read as `(UNQUOTE-SPLICING x)`. Inside a template, it splices in the elements of the list `x`. Its own value is NIL. |
| `(QQ_ template)` | Expr, image | Internal to `QUASIQUOTE`: turns a template into the `CONS`, `APPEND` and `QUOTE` calls that build it. Not meant to be called directly. |

## Defining functions and macros

| Call | Kind | What it does |
|---|---|---|
| `(DEFUN name params body …)` | Fexpr, image | Defines a function by setting `name` to `(LAMBDA params body …)`, and returns `name`. Nothing is evaluated. `(DEFUN ADD2 (X) (PLUS X 2))`. If `params` is a single atom, the function is an Fexpr. (The book describes `DEFUN` as an Expr; in 5.10 it is an Fexpr, and it is used in the same way.) |
| `(DEFMACRO name params body …)` | Fexpr, image **(5.10)** | Defines a macro: sets `name` to `(MACRO params body …)` and returns `name`. Each parameter is bound to one **unevaluated** argument: after `(DEFMACRO INC (V) ~(SETQ ,V (ADD1 ,V)))`, `(INC N)` adds 1 to N. With a single atom instead of a list, the atom gets the whole argument list. |
| `LAMBDA` | Variable (marker) | A list that starts with `LAMBDA` is a function: `(LAMBDA (X) (TIMES 2 X))`. Such a list can be stored by `DEFUN` or passed to `MAPC`, `MAP` or `APPLY`. The value of `LAMBDA` is `LAMBDA`. |
| `MACRO` | Variable (marker) **(5.10)** | A list that starts with `MACRO` is a macro, which `DEFMACRO` creates. When it is called, its body's value is evaluated in place of the call. The value of `MACRO` itself is NIL. Macros can't be passed to `APPLY`, `MAP` or `MAPC`. |
| `(GENSYM)` | Subr **(not in book)** | Returns a new identifier, G0001, G0002 and so on, skipping any name that already has a value or properties. Useful for a macro that needs a variable name of its own. |

[LISP510.md](LISP510.md) explains macros, including how they are expanded and their limits.

## Arithmetic

All arguments must be numbers. A result outside −32768 to 32767 gives an overflow error.

| Call | Kind | What it does |
|---|---|---|
| `(PLUS n …)` | Subr | Sum of up to 28 numbers: `(PLUS 6 2 -3)` gives 5; `(PLUS)` gives 0. |
| `(DIFFERENCE a b)` | Subr | `a` − `b`. |
| `(TIMES n …)` | Subr | Product of up to 28 numbers: `(TIMES 28 4 -2)` gives −224. |
| `(QUOTIENT a b)` | Subr | `a` ÷ `b`, rounded towards zero: `(QUOTIENT -400 6)` gives −66. |
| `(REMAINDER a b)` | Subr | Remainder of `a` ÷ `b`, never negative: `(REMAINDER -400 6)` gives 4. |
| `(RANDOM n)` | Subr **(6.00)** | Random number from 0 to `n` − 1: `(RANDOM 6)` gives 0, 1, 2, 3, 4 or 5. `n` can be up to 32767; 0 gives an overflow error. |
| `(MINUS n)` | Subr | −`n`. |
| `(ADD1 n)` | Subr | `n` + 1. |
| `(SUB1 n)` | Subr | `n` − 1. |

## Bitwise operations

These treat numbers as 16-bit patterns.

| Call | Kind | What it does |
|---|---|---|
| `(BAND n …)` | Subr | Bitwise AND: `(BAND 31 -2)` gives 30. |
| `(BOR n …)` | Subr | Bitwise OR: `(BOR 12 6)` gives 14. |
| `(BNOT n)` | Subr | Flips every bit: `(BNOT -100)` gives 99. |

## Identifiers and characters

A **character atom** is an identifier with a one-character name, such as `A`. Typing `7` gives the number 7, not a character atom, so use `(CHARACTER 55)` when a character digit is needed. A decimal such as `3.14` is an identifier too **(6.00)**.

| Call | Kind | What it does |
|---|---|---|
| `(EXPLODE id)` | Subr | List of the characters in an identifier's name: `(EXPLODE 'BOMB)` gives (B O M B). A number gives error 17, "Character atom expected". |
| `(IMPLODE chars)` | Subr | Identifier made from a list of characters: `(IMPLODE '(C A R))` gives CAR. The result is an identifier even if all its characters are digits. |
| `(CHARS id)` | Subr | Number of characters in the name: `(CHARS 'FOUR)` gives 4. |
| `(ORDINAL id)` | Subr | ASCII code of the first character: `(ORDINAL 'A)` gives 65, `(ORDINAL CR)` gives 13. |
| `(CHARACTER n)` | Subr | Character atom with ASCII code `n`: `(CHARACTER 65)` gives A. |
| `(CONCAT a b)` | Expr, UTILS | Identifier whose name joins two names: `(CONCAT 'FOO 'BAR)` gives FOOBAR. |
| `(DIGIT ch)` | Expr, UTILS | Value of a digit character, or NIL if it isn't one: `(DIGIT (CHARACTER 55))` gives 7. |
| `(NUMOB chars)` | Expr, UTILS | Number from a list of digit characters: `(NUMOB (CDR (EXPLODE 'X456)))` gives 456. |

## Property lists

Every identifier has a property list of `(name . value)` pairs.

| Call | Kind | What it does |
|---|---|---|
| `(PUT id name value)` | Subr | Stores `value` under `name`, replacing any old one. Returns `value`. |
| `(GET id name)` | Subr | Value stored under `name`, or NIL. A missing property and one whose value is NIL look the same. |
| `(REMPROP id name)` | Subr | Removes the property. Returns T if it was there, NIL if not. |
| `(PLIST id)` | Subr | The whole property list: after `(PUT 'C 'E 'T)`, `(PLIST 'C)` gives ((E . T)). |

## Printing

| Call | Kind | What it does |
|---|---|---|
| `(PRINC x …)` | Subr | Prints its arguments exactly as they are, with no spaces between them. Returns the last argument. `(PRINC LPAR BLANK RPAR)` prints `( )`. |
| `(PRIN x …)` | Subr | Like `PRINC`, but puts `!` before special characters so that LISP can read the output back. `(PRIN LPAR BLANK RPAR)` prints `!(! !)`. In 5.10 it also escapes `,` and `~`. |
| `(PRINT x …)` | Subr | Like `PRIN`, then starts a new line. `(PRINT)` just starts a new line. |
| `(PRINTC x …)` | Subr | Like `PRINC`, then starts a new line. |

None of these put spaces between their arguments: `(PRINT 'A 'B)` prints `AB`. Use `BLANK`, as in `(PRINT 'A BLANK 'B)`.

`SPRINT`, which lays out a large list over several lines, is under [Editor and pretty-printer](#editor-and-pretty-printer).

## Keyboard input

All of these also read from a file instead of the keyboard if they are given a file handle from `OPEN`.

| Call | Kind | What it does |
|---|---|---|
| `(READ)` | Subr | Reads one expression, as at the `Evaluate :` prompt. `(READ handle)` reads from a file. |
| `(READLINE)` | Subr | Reads up to the next RETURN and makes it into one identifier, spaces and brackets included. `(READLINE handle)` reads from a file. |
| `(GETCHAR)` | Subr | Waits for one character and returns it as a character atom. `(GETCHAR handle)` reads one from a file. |
| `(INKEY n)` | Subr **(not in book)** | With `n` 0 or more: waits up to `n` hundredths of a second for a key, and returns its ASCII code, or −1 if no key was pressed. With `n` negative: tests whether the key with that negative INKEY number is held down, giving T or NIL. `(INKEY -99)` tests the space bar. |

Typing ahead matters: if `(READLINE)` is typed at the prompt, it reads what is left of that line (often nothing).

## Files

| Call | Kind | What it does |
|---|---|---|
| `(OPEN name mode)` | Subr | Opens a file and returns its handle, a small number. With `mode` NIL a new file is created for writing; otherwise an existing file is opened for reading. |
| `(CLOSE handle)` | Subr | Closes a file. `(CLOSE 0)` closes all open files. |
| `(EOF handle)` | Subr | T when reading has reached the end of the file. |
| `(WRITE handle x …)` | Subr | Like `PRINT`, to a file. |
| `(WRITE0 handle x …)` | Subr | Like `PRIN`, to a file, without a new line. |
| `(RDF name)` | Expr, UTILS | Reads a file of LISP expressions and evaluates each one, stopping at the first error or at the end of the file. Unlike `(* 'EXEC! name)`, it doesn't print each expression's value. Under jsbeeb's VDFS it doesn't stop at the end of the file; press ESCAPE (the expressions have all been evaluated by then). On a DFS disc it stops by itself. |

To write expressions to a file and read them back:

```lisp
(SETQ H (OPEN 'MYDATA NIL))
(WRITE H '(SETQ Z 42))
(WRITE H '(DEFUN SQUARE (X) (TIMES X X)))
(CLOSE H)
(SETQ H (OPEN 'MYDATA T))
(READ H)           ; (SETQ Z 42)
(READ H)           ; (DEFUN SQUARE (X) (TIMES X X))
(CLOSE H)
(RDF 'MYDATA)      ; evaluates both: Z is 42, and (SQUARE 5) gives 25
```

Writing a function's value, as in `(WRITE H SQUARE)`, saves only its `(LAMBDA …)` list, not its name. Write a `DEFUN` expression instead, as above.

## Errors and messages

| Call | Kind | What it does |
|---|---|---|
| `(ERROR x …)` | Subr | Prints its arguments as `PRINT` would, then stops with error 15 and the usual backtrace. |
| `(ERRORSET x)` | Fsubr | Evaluates `x`. If that works, returns the list `(value)`; if there is an error, returns the error number instead. The error message is still printed unless it is switched off with `MESSOFF`. `(ERRORSET (CONS 1 2))` gives ((1 . 2)); `(ERRORSET (CAR 'X))` gives 14. |
| `(ERRORCOUNT)` | Subr **(not in book)** | Number of errors since the last call to `ERRORCOUNT`, which then starts again from 0. |
| `(MESSOFF n)` | Subr | Switches off the messages whose bits are set in `n` (see below). |
| `(MESSON n)` | Subr | Switches them back on. |

Message bits for `MESSON` and `MESSOFF`:

| Bit | Message |
|---|---|
| 1 | Garbage collection: bytes collected |
| 2 | Garbage collection: number |
| 4 | Error number |
| 8 | Error: arguments at the top level |
| 16 | Error: backtrace |
| 128 | `>` prompts showing how deeply brackets are nested while reading |

For example, `(MESSOFF 16)` stops the long backtraces, and `(MESSOFF 3)` silences the garbage collector. Add bits together to change several at once.

## Timing

| Call | Kind | What it does |
|---|---|---|
| `(TIME)` | Subr | Time since `RESET`, in hundredths of a second, read from the system clock. It includes time spent collecting garbage, which `GCTIME` gives separately, so `(DIFFERENCE (TIME) (GCTIME))` is the time spent on everything else. It wraps round after about 5 minutes. |
| `(GCTIME)` | Subr | Time spent in garbage collection since `RESET`, in hundredths of a second. |
| `(RESET)` | Subr | Sets the `TIME`, `GCTIME` and `CLOCK` counters to zero. |
| `(CLOCK)` | Subr | Time since CTRL-BREAK or `RESET` as `(hours minutes seconds)`, such as (0 1 15). Use it for periods too long for `TIME`. |

To time a function `TEDIUM`:

```lisp
(PROGN (RESET) (TEDIUM) (LIST (TIME) (GCTIME)))
```

## Memory, images and the machine

| Call | Kind | What it does |
|---|---|---|
| `(OBLIST)` | Subr | List of every identifier that has a value other than `UNDEFINED`, or has properties. This guide is a description of that list. |
| `(RECLAIM)` | Subr | Collects garbage now and returns NIL. With garbage collection messages on, it shows how much memory is free. |
| `(SAVE name)` | Subr | Saves the whole workspace (every definition, variable and property) to a file. |
| `(LOAD name)` | Subr | Replaces the whole workspace with one saved by `SAVE`. Everything defined since is lost. |
| `(* command)` | Subr | Runs an operating-system `*` command, given as an identifier: `(* 'CAT)`, or `(* 'EXEC! UTILS)` to read a file as if it were typed. Escape a space with `!`. `(* 'BASIC)` leaves LISP. |
| `(PEEK addr)` | Subr | Byte at a memory address. |
| `(POKE addr n)` | Subr | Stores the byte `n` at a memory address. A wrong address can break LISP. |
| `(CALL addr a)` | Subr | Calls machine code at `addr` with `a` (optional) in the accumulator, and returns the accumulator afterwards. `(CALL -32)` calls OSRDCH and waits for a key. |
| `(USR addr a x y p)` | Subr | Calls machine code with the A, X and Y registers and the flags P set, and returns the four registers afterwards as a list. For OSBYTE calls, `OSBYTE` is easier. |
| `(OSBYTE a x y)` | Expr, image **(6.00)** | Makes OSBYTE call `a` and returns the list (A X Y flags). `x` and `y` are 0 if left out. `(CADR (OSBYTE 0 1))` is 1 on a Model B and 3 on a Master; `(CADDR (OSBYTE 135))` is the screen mode; `(OSBYTE 4 1)` is `*FX 4,1`. |
| `(OSWORD n list)` | Subr **(6.00)** | Puts the numbers in `list` in a buffer at 1536, one byte each, and calls OSWORD `n` with it. Returns `T`; the reply is in the buffer, where `BYTES` can read it. |
| `(BYTES addr n)` | Expr, image **(6.00)** | List of the `n` bytes of memory from `addr` on: `(PROGN (OSWORD 1 '(0 0 0 0 0)) (BYTES 1536 5))` gives the five bytes of the system clock. Read the reply to `OSWORD` in the same expression, as the next line you type goes into the same buffer. |
| `(ADVAL n)` | Subr | Analogue input `n` (1 to 4), joystick fire buttons (0), or the state of a buffer (negative `n`). `(ADVAL -1)` is meant to give the number of characters waiting in the keyboard buffer. |

`OSWORD` keeps the low byte of each number, so `-1` is sent as 255, and stores at most 256 bytes. The list must have a number for every byte the call reads or writes. Read the reply with `PEEK` in the same expression as the call, because LISP uses the same buffer when it reads names and for `SOUND`, `ENVELOPE` and other functions. This gives the 8 rows of the letter A's shape, from OSWORD 10:

```lisp
(PROGN (OSWORD 10 '(65 0 0 0 0 0 0 0 0))
   (MAPC '(LAMBDA (N) (PEEK (PLUS 1536 N))) '(1 2 3 4 5 6 7 8)))
```

For OSWORD numbers from 128 up, the first two bytes must be the number of bytes sent and the number returned, both counting these two bytes. With a second processor, neither should be more than 127, because the BBC Micro only has room for 128 and some second processors mishandle a block of exactly 128. DFS 0.90 treats every OSWORD number above 127 as its own.

If no ROM knows an OSWORD number, the buffer comes back unchanged. With a second processor, `PEEK` reads the second processor's memory, and OSWORD 5 reads the BBC Micro's: `(PROGN (OSWORD 5 '(0 9 -1 -1 0)) (PEEK 1540))` gives the byte at `&900`.

`*` runs a command as it would at the `>` prompt, so a command that overwrites LISP's memory stops LISP.

## Sound and graphics

| Call | Kind | What it does |
|---|---|---|
| `(MODE n)` | Subr | Changes screen mode when LISP is next ready to show the `Evaluate :` prompt, taking the new screen's memory into account. On a Master, shadow modes 128 to 135 leave much more room for LISP (fixed in 5.10). Safer than changing mode with `VDU`. |
| `(VDU n …)` | Subr | Sends bytes to the screen: `(VDU 12)` clears it, `(VDU 19 1 3 0 0 0)` changes colour 1. Changing mode this way can overwrite LISP. |
| `(POINT x y)` | Subr | Logical colour at graphics point (`x`, `y`), or −1 if it is off the screen. |
| `(SOUND channel envelope pitch duration)` | Subr | Plays a note, as BASIC's `SOUND`. Envelope −15 is loudest; pitch 53 is middle C; duration is in hundredths of a second. |
| `(ENVELOPE n …)` | Subr | Defines a sound envelope with 14 numbers, as BASIC's `ENVELOPE`: `(ENVELOPE 2 1 2 -2 2 10 20 10 1 0 0 -1 100 100)` is a siren. |

## Editor and pretty-printer

In 6.00 the editor, `EDIT` and `SED`, is no longer in the image, to make room there and leave more memory free. Load it from the disc with `(* 'EXEC! EDIT)`. It isn't counted in the list above.

| Call | Kind | What it does |
|---|---|---|
| `(EDIT name)` | Fexpr, file `EDIT` | Edits the definition of `name` (not quoted), then stores the result back. Single-key commands: A moves into the `CAR`; D moves into the `CDR`; B goes back up a level (B at the top ends the edit); R reads a new expression to replace the current one; C reads one to put in front; X removes the first element; RETURN prints the current expression. |
| `(SED x)` | Expr, file `EDIT` | The editor itself, called by `EDIT`. Returns the edited copy of `x`. |
| `(SPRINT x indent)` | Expr, image | Prints `x` laid out over several lines, indenting each level by 3. `indent` is optional (default 0). |
| `(XTAB n)` | Expr, image | Starts a new line and prints `n` spaces. Used by `SPRINT`. |
| `(CHARCOUNT x n)` | Expr, image | `n` less the characters needed to print `x`, or NIL if that would be negative. `SPRINT` uses it to decide whether `x` fits on the line. |
| `LINEWIDTH` | Variable | Line width that `SPRINT` aims for. Initially 31; set it to 79 for an 80-column mode. |

### Tracing

| Call | Kind | What it does |
|---|---|---|
| `(TRACE name)` | Fexpr, UTILS | Makes the function `name` (not quoted) print its arguments when it is called and its value when it returns. Gives `(name ALREADY-TRACED)` or `(name NOT-A-FUNCTION)` and changes nothing if it can't. |
| `(UNTRACE name)` | Fexpr, UTILS | Puts the original definition back. Gives `(name NOT-TRACED)` if `name` isn't traced. |
| `(TRACER def)` | Expr, UTILS **(5.10)** | The template of the tracing function `TRACE` uses for `def`, or NIL if `def` isn't a function. |
| `(EXPANSION macro args)` | Expr, UTILS **(5.10)** | What `macro` expands into for the unevaluated arguments `args`. `(EXPANSION INC '(N))` gives (SETQ N (ADD1 N)) for the `INC` of [LISP510.md](LISP510.md). |

```
Evaluate : (TRACE CONCAT)
Value is : CONCAT
Evaluate : (CONCAT 'A 'B)
CONCAT (A B)
CONCAT=AB
Value is : AB
```

`TRACE` keeps the old definition under the property `OLDDEF`. It works on every kind of function, using `TRACER` to choose how:

- **A Subr, or a LAMBDA:** the arguments are evaluated and shown, as above.
- **An Fsubr, or a Fexpr:** the arguments are shown as they were written, and passed on unevaluated. `(TRACE COND)` then shows each `COND`'s clauses.
- **A macro (5.10):** the arguments are shown unevaluated, and the value shown is the expansion, which is then evaluated as usual:

```
Evaluate : (TRACE INC)
Value is : INC
Evaluate : (INC N)
INC (N)
INC=(SETQ N (ADD1 N))
Value is : 42
```

Before 5.10, `TRACE` evaluated the arguments of every function, so a traced Fsubr, Fexpr or macro got the wrong arguments. Tracing a function that `TRACE` itself uses, such as `CAR` or `COND`, works but also shows those calls.

## Constants and variables

| Name | Value | Notes |
|---|---|---|
| `T` | T | True. |
| `NIL` | NIL | False, and the empty list. `()` reads as NIL. |
| `F` | NIL | Can be used for false, alongside `T`. |
| `UNDEFINED` | UNDEFINED | The value of every new identifier. Identifiers with this value and no properties are left out of `OBLIST`, and the garbage collector can remove them. Its property list is `UNDEFINED`. |
| `VERSION` | 6 | The LISP version. **(6.00)** |
| `LINEWIDTH` | 31 | See [Editor and pretty-printer](#editor-and-pretty-printer). |
| `BLANK` | `! ` (a space) | For printing: `(PRINT 'A BLANK 'B)`. |
| `CR` | the RETURN character | `(PRINC CR)` starts a new line. Equal to `(CHARACTER 13)`. |
| `LPAR` | `!(` | |
| `RPAR` | `!)` | |
| `PERIOD` | `!.` | |
| `DOLLAR` | `$` | |
| `LAMBDA`, `MACRO`, `UNQUOTE`, `UNQUOTE-SPLICING` | | Markers; see [Defining functions and macros](#defining-functions-and-macros) and [Quasiquote](#quasiquote-510). |

`OBLIST` also lists the six one-character identifiers that are the values of `BLANK`, `CR`, `LPAR`, `RPAR`, `PERIOD` and `DOLLAR`: `! `, the RETURN character, `!(`, `!)`, `!.` and `$`. Each has itself as its value.

## Alphabetical index

| Name | Kind | Source | Section |
|---|---|---|---|
| `*` | Subr | ROM | [Memory](#memory-images-and-the-machine) |
| `ADD1` | Subr | ROM | [Arithmetic](#arithmetic) |
| `ADVAL` | Subr | ROM | [Memory](#memory-images-and-the-machine) |
| `AND` | Fsubr | ROM | [Logic](#logic-and-control) |
| `APPEND` | Expr | image | [Lists](#lists) |
| `APPLY` | Subr | ROM | [Evaluation](#variables-assignment-and-evaluation) |
| `ASSOC` | Subr | ROM | [Lists](#lists) |
| `ATOM` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `BAND` | Subr | ROM | [Bitwise](#bitwise-operations) |
| `BLANK` | Variable | ROM | [Constants](#constants-and-variables) |
| `BNOT` | Subr | ROM | [Bitwise](#bitwise-operations) |
| `BOR` | Subr | ROM | [Bitwise](#bitwise-operations) |
| `BYTES` | Expr | image | [Memory](#memory-images-and-the-machine) |
| `CAAAR` `CAADR` `CAAR` `CADAR` `CADDR` `CADR` | Subr | ROM | [Lists](#lists) |
| `CALL` | Subr | ROM | [Memory](#memory-images-and-the-machine) |
| `CAR` | Subr | ROM | [Lists](#lists) |
| `CDAAR` `CDADR` `CDAR` `CDDAR` `CDDDR` `CDDR` | Subr | ROM | [Lists](#lists) |
| `CDR` | Subr | ROM | [Lists](#lists) |
| `CHARACTER` | Subr | ROM | [Identifiers](#identifiers-and-characters) |
| `CHARCOUNT` | Expr | image | [Editor](#editor-and-pretty-printer) |
| `CHARP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `CHARS` | Subr | ROM | [Identifiers](#identifiers-and-characters) |
| `CLOCK` | Subr | ROM | [Timing](#timing) |
| `CLOSE` | Subr | ROM | [Files](#files) |
| `CONCAT` | Expr | UTILS | [Identifiers](#identifiers-and-characters) |
| `COND` | Fsubr | ROM | [Logic](#logic-and-control) |
| `CONS` | Subr | ROM | [Lists](#lists) |
| `CR` | Variable | ROM | [Constants](#constants-and-variables) |
| `DEFMACRO` | Fexpr | image | [Defining](#defining-functions-and-macros) |
| `DEFUN` | Fexpr | image | [Defining](#defining-functions-and-macros) |
| `DELETE` | Expr | UTILS | [Lists](#lists) |
| `DIFFERENCE` | Subr | ROM | [Arithmetic](#arithmetic) |
| `DIGIT` | Expr | UTILS | [Identifiers](#identifiers-and-characters) |
| `DOLLAR` | Variable | ROM | [Constants](#constants-and-variables) |
| `ENVELOPE` | Subr | ROM | [Sound and graphics](#sound-and-graphics) |
| `EOF` | Subr | ROM | [Files](#files) |
| `EQ` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `EQUAL` | Expr | UTILS | [Predicates](#predicates-and-tests) |
| `ERROR` | Subr | ROM | [Errors](#errors-and-messages) |
| `ERRORCOUNT` | Subr | ROM | [Errors](#errors-and-messages) |
| `ERRORSET` | Fsubr | ROM | [Errors](#errors-and-messages) |
| `EVAL` | Subr | ROM | [Evaluation](#variables-assignment-and-evaluation) |
| `EXPANSION` | Expr | UTILS | [Tracing](#tracing) |
| `EXPLODE` | Subr | ROM | [Identifiers](#identifiers-and-characters) |
| `F` | Variable | ROM | [Constants](#constants-and-variables) |
| `FLAMBDAP` | Expr | UTILS | [Predicates](#predicates-and-tests) |
| `FLATTEN` | Expr | UTILS | [Lists](#lists) |
| `FSUBRP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `GCTIME` | Subr | ROM | [Timing](#timing) |
| `GENSYM` | Subr | ROM | [Defining](#defining-functions-and-macros) |
| `GET` | Subr | ROM | [Property lists](#property-lists) |
| `GETCHAR` | Subr | ROM | [Input](#keyboard-input) |
| `GREATERP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `IMPLODE` | Subr | ROM | [Identifiers](#identifiers-and-characters) |
| `INKEY` | Subr | ROM | [Input](#keyboard-input) |
| `LAMBDA` | Variable | ROM | [Defining](#defining-functions-and-macros) |
| `LAMBDAP` | Expr | UTILS | [Predicates](#predicates-and-tests) |
| `LAST` | Expr | UTILS | [Lists](#lists) |
| `LESSP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `LINEWIDTH` | Variable | image | [Editor](#editor-and-pretty-printer) |
| `LIST` | Subr | ROM | [Lists](#lists) |
| `LISTP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `LOAD` | Subr | ROM | [Memory](#memory-images-and-the-machine) |
| `LOOP` | Fsubr | ROM | [Logic](#logic-and-control) |
| `LPAR` | Variable | ROM | [Constants](#constants-and-variables) |
| `MACRO` | Variable | ROM | [Defining](#defining-functions-and-macros) |
| `MACROP` | Expr | UTILS | [Predicates](#predicates-and-tests) |
| `MAP` | Subr | ROM | [Lists](#lists) |
| `MAPC` | Subr | ROM | [Lists](#lists) |
| `MEMBER` | Expr | UTILS | [Lists](#lists) |
| `MESSOFF` | Subr | ROM | [Errors](#errors-and-messages) |
| `MESSON` | Subr | ROM | [Errors](#errors-and-messages) |
| `MINUS` | Subr | ROM | [Arithmetic](#arithmetic) |
| `MINUSP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `MODE` | Subr | ROM | [Sound and graphics](#sound-and-graphics) |
| `NIL` | Variable | ROM | [Constants](#constants-and-variables) |
| `NOT` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `NULL` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `NUMBERP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `NUMOB` | Expr | UTILS | [Identifiers](#identifiers-and-characters) |
| `OBLIST` | Subr | ROM | [Memory](#memory-images-and-the-machine) |
| `ONEP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `OPEN` | Subr | ROM | [Files](#files) |
| `OR` | Fsubr | ROM | [Logic](#logic-and-control) |
| `ORDINAL` | Subr | ROM | [Identifiers](#identifiers-and-characters) |
| `OSBYTE` | Expr | image | [Memory](#memory-images-and-the-machine) |
| `OSWORD` | Subr | ROM | [Memory](#memory-images-and-the-machine) |
| `PEEK` | Subr | ROM | [Memory](#memory-images-and-the-machine) |
| `PERIOD` | Variable | ROM | [Constants](#constants-and-variables) |
| `PLIST` | Subr | ROM | [Property lists](#property-lists) |
| `PLUS` | Subr | ROM | [Arithmetic](#arithmetic) |
| `POINT` | Subr | ROM | [Sound and graphics](#sound-and-graphics) |
| `POKE` | Subr | ROM | [Memory](#memory-images-and-the-machine) |
| `PRIN` | Subr | ROM | [Printing](#printing) |
| `PRINC` | Subr | ROM | [Printing](#printing) |
| `PRINT` | Subr | ROM | [Printing](#printing) |
| `PRINTC` | Subr | ROM | [Printing](#printing) |
| `PROGN` | Fsubr | ROM | [Logic](#logic-and-control) |
| `PUT` | Subr | ROM | [Property lists](#property-lists) |
| `QQ_` | Expr | image | [Quasiquote](#quasiquote-510) |
| `QUASIQUOTE` | Fexpr | image | [Quasiquote](#quasiquote-510) |
| `QUOTE` | Fsubr | ROM | [Evaluation](#variables-assignment-and-evaluation) |
| `QUOTIENT` | Subr | ROM | [Arithmetic](#arithmetic) |
| `RDF` | Expr | UTILS | [Files](#files) |
| `RANDOM` | Subr | ROM | [Arithmetic](#arithmetic) |
| `READ` | Subr | ROM | [Input](#keyboard-input) |
| `READLINE` | Subr | ROM | [Input](#keyboard-input) |
| `RECLAIM` | Subr | ROM | [Memory](#memory-images-and-the-machine) |
| `REMAINDER` | Subr | ROM | [Arithmetic](#arithmetic) |
| `REMPROP` | Subr | ROM | [Property lists](#property-lists) |
| `RESET` | Subr | ROM | [Timing](#timing) |
| `REVERSE` | Expr | UTILS | [Lists](#lists) |
| `RPAR` | Variable | ROM | [Constants](#constants-and-variables) |
| `RPLACA` | Subr | ROM | [Lists](#lists) |
| `RPLACD` | Subr | ROM | [Lists](#lists) |
| `SAVE` | Subr | ROM | [Memory](#memory-images-and-the-machine) |
| `SET` | Fsubr | ROM | [Evaluation](#variables-assignment-and-evaluation) |
| `SETQ` | Fsubr | ROM | [Evaluation](#variables-assignment-and-evaluation) |
| `SOUND` | Subr | ROM | [Sound and graphics](#sound-and-graphics) |
| `SPRINT` | Expr | image | [Editor](#editor-and-pretty-printer) |
| `SUB1` | Subr | ROM | [Arithmetic](#arithmetic) |
| `SUBRP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `SUBST` | Expr | UTILS | [Lists](#lists) |
| `T` | Variable | ROM | [Constants](#constants-and-variables) |
| `TIME` | Subr | ROM | [Timing](#timing) |
| `TIMES` | Subr | ROM | [Arithmetic](#arithmetic) |
| `TRACE` | Fexpr | UTILS | [Tracing](#tracing) |
| `TRACER` | Expr | UTILS | [Tracing](#tracing) |
| `UNDEFINED` | Variable | ROM | [Constants](#constants-and-variables) |
| `UNQUOTE` | Variable | ROM | [Quasiquote](#quasiquote-510) |
| `UNQUOTE-SPLICING` | Variable | ROM | [Quasiquote](#quasiquote-510) |
| `UNTIL` | Fsubr | ROM | [Logic](#logic-and-control) |
| `UNTRACE` | Fexpr | UTILS | [Tracing](#tracing) |
| `USR` | Subr | ROM | [Memory](#memory-images-and-the-machine) |
| `VDU` | Subr | ROM | [Sound and graphics](#sound-and-graphics) |
| `VERSION` | Variable | image | [Constants](#constants-and-variables) |
| `WHILE` | Fsubr | ROM | [Logic](#logic-and-control) |
| `WRITE` | Subr | ROM | [Files](#files) |
| `WRITE0` | Subr | ROM | [Files](#files) |
| `XTAB` | Expr | image | [Editor](#editor-and-pretty-printer) |
| `ZEROP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `! ` `!(` `!)` `!.` `$` and RETURN | Variable | ROM | [Constants](#constants-and-variables) |
