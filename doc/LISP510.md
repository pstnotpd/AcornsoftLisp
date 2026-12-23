# LISP 5.10 and 6.00: what's new for programmers

LISP 5.10 is Acornsoft LISP 4.08 with the shadow screen mode fix from 5.01. It adds three things to the language:
- **comments**;
- **read macros** for quasiquote;
- **macros**.

This guide explains how to use them. [Changes](../src/Changes) describes how they are implemented.

LISP 6.00 is 5.10 with four new functions, [`OSWORD`](#osword), [`OSBYTE`](#osbyte), [`BYTES`](#osword) and [`RANDOM`](#random). The editor, `EDIT`, is now in a [file](#edit) on the disc. 6.00 also reads [decimals](#decimals) such as `3.14` as one item.

`*HELP LISP` shows `LISP 6.00`, `*ROMS` shows `LISP 06`, and `VERSION` is 6. In 5.10 they are `LISP 5.10`, `LISP 05` (the same as 5.00 and 5.01) and 5.

## Comments

A semicolon starts a comment, which runs to the end of the line:

```lisp
; Factorial, the recursive way
(DEFUN FACT (N)
  (COND ((ZEROP N) 1)            ; 0! = 1
        (T (TIMES N (FACT (SUB1 N))))))

;; (SETQ DEBUG T)   a whole line commented out
```

- **A comment can go wherever a new item could start:** at the start of a line, after a complete expression, or between the parts of an unfinished one, as in `FACT` above.
- **A comment ends at a carriage return,** which is how BBC files end their lines. Files written on another computer need CR line endings.
- **Inside a name, `;` is an ordinary character,** so `A;B` is a single atom.
- **Each line, comment included, must fit in 127 characters** when typed or read with `*EXEC`.
- **Comments are dropped when the text is read.** They don't take up heap and don't appear when a function is printed or edited.

## Read macros: `'` `~` `,` `,@`

The reader turns four prefix characters into short lists:

| Typed | Reads as |
|---|---|
| `'X` | `(QUOTE X)` (as before) |
| `~X` | `(QUASIQUOTE X)` |
| `,X` | `(UNQUOTE X)` |
| `,@X` | `(UNQUOTE-SPLICING X)` |

- **`~` stands in for the usual backquote,** which the BBC keyboard doesn't have. In MODE 7, `~` is displayed as `÷`.
- **`,` and `~` end an atom,** so `(A,B)` reads as `(A (UNQUOTE B))`.
- **To use these characters in a name, escape them with `!`,** as for spaces and brackets: `A!,B` is the atom `A,B`. `PRINT` adds the `!` itself, so printed atoms read back correctly.
- **Results print in full,** e.g. `(QUASIQUOTE …)`, just as `'X` prints as `(QUOTE X)`.

## Quasiquote

A quasiquoted expression is a template. It's copied as it stands, except for the parts marked with a comma:
- `,X` puts in the value of `X`.
- `,@X` puts in the elements of the list `X`, which must be the value of a list element.

```lisp
(SETQ X 1)
(SETQ L '(A B))
~(X ,X)            ; (X 1)
~(P ,@L Q)         ; (P A B Q)
~(P . ,X)          ; (P . 1)
~(SUM ,(PLUS X 2)) ; (SUM 3)
```

`QUASIQUOTE` is defined in LISP in the ROM image ([`init.lsp`](../src/init.lsp)). It turns the template into code made of `CONS`, `APPEND` and `QUOTE`, then evaluates that code where the `~` was used. Because of that:
- **Unquoted expressions see the variables of the function that uses `~`,** including its parameters.
- **Avoid a variable called `X_` inside an unquote.** It's `QUASIQUOTE`'s own parameter and would hide yours. Names ending in `_` are used by the built-in LISP definitions for this reason.
- **Nested quasiquotes (`~` inside `~`) are not supported.**

`APPEND` is now built in too: `(APPEND '(1 2) '(3))` gives `(1 2 3)`. It copies its first argument.

## Macros

A macro is a function that receives its arguments **unevaluated** and returns an **expression**. That expression is then evaluated in place of the call. Together with quasiquote, this lets you add new control structures and shorthand.

### Defining macros with DEFMACRO

`DEFMACRO` works like `DEFUN`, but the arguments are **not evaluated**. With a parameter list, each parameter gets one unevaluated argument:

```lisp
(DEFMACRO INC (V) ~(SETQ ,V (ADD1 ,V)))
(SETQ N 1)
(INC N)            ; evaluates (SETQ N (ADD1 N)), giving 2

(DEFMACRO MYIF (C A B) ~(COND (,C ,A) (T ,B)))
(MYIF T 'YES (CAR 'X))   ; YES: (CAR 'X) is never evaluated
```

For `(INC N)`, `V` is bound to the atom `N`, not to its value. The body builds `(SETQ N (ADD1 N))`, and LISP then evaluates that.

Default values work as they do for `DEFUN`:

```lisp
(DEFMACRO ADDN (X (K . 1)) ~(PLUS ,X ,K))
(ADDN 5)           ; 6
(ADDN 5 10)        ; 15
```

With a single atom instead of a parameter list, that atom gets the whole list of unevaluated arguments. Use this for a macro that takes any number of arguments:

```lisp
(DEFMACRO UNLESS L ~(COND (,(CAR L) NIL) (T ,@(CDR L))))
(UNLESS NIL 'YES)  ; YES
(UNLESS T 'NO)     ; NIL
```

Here `L` is bound to `(NIL (QUOTE YES))`.

### How a macro is called

`DEFMACRO` sets the name to a list `(MACRO params body …)`, as `DEFUN` sets one to `(LAMBDA …)`. You can also write one directly:

```lisp
(SETQ INC '(MACRO (V) (LIST 'SETQ V (LIST 'ADD1 V))))
```

When LISP evaluates a call whose function is a `MACRO` list:
1. The parameters are bound to the unevaluated arguments.
2. The body is evaluated. The value of its last expression is the **expansion**.
3. The parameters are unbound again.
4. The expansion is evaluated, and its value is the value of the call.

Step 3 comes before step 4, so the expansion **cannot see the macro's own parameters.** For example:

```lisp
(DEFUN F (L) (INC L) L)
(F 41)             ; 42: the L in (SETQ L (ADD1 L)) is F's L, not INC's V
```

### Things to know about macros
- **Argument counts work as for a function.** A missing argument with no default gives error 6, "Wrong number of arguments"; extra arguments are ignored.
- **The macro is expanded again every time the call is evaluated.** A macro inside a loop is slower than writing the expansion out.
- **A macro must be defined before a call to it is evaluated,** but it can be defined after a function that uses it.
- **Macros aren't hygienic.** Like classic LISP macros, an expansion can refer to, or clash with, the caller's variables.
- **Macros can't be passed to `APPLY` or `MAPCAR` as functions.** They give the errors "APPLY argument" and "Function expected". Macros only work as the head of an expression that is evaluated.

## OSWORD

New in 6.00: `(OSWORD n list)` makes an operating system OSWORD call: it stores the numbers in the list as bytes in a buffer at 1536, calls OSWORD `n`, and leaves the reply there for `PEEK` or `BYTES`. `(BYTES addr n)`, also new, gives `n` bytes of memory as a list, so `(PROGN (OSWORD 1 '(0 0 0 0 0)) (BYTES 1536 5))` is the system clock. See [OBLIST.md](OBLIST.md#memory-images-and-the-machine) for details and examples.

## OSBYTE

New in 6.00: `(OSBYTE a x y)` makes an operating system OSBYTE call and returns the registers afterwards, as the list (A X Y flags). `x` and `y` are 0 if left out. For example, `(CADDR (OSBYTE 135))` is the current screen mode.

## Decimals

New in 6.00: a dot straight after a digit is part of the atom, so `3.14`, `-0.5` and `6.02E-23` are each read as one identifier. LISP itself can't calculate with them, but the functions in `MATHS`, `MFUNCS` and `REALS` can, with the help of `MATHRAM`: see section 23.19 of the [addendum](ADDENDUM.md). Quote them outside a quoted list: `(FMUL '3.14 2)`.

This changes how `(1.2)` is read: it was the dotted pair `(1 . 2)`, and is now a list with one item. Put spaces round the dot of a pair whose first half ends in a digit. LISP always prints pairs with the spaces, so files saved by LISP aren't affected.

## RANDOM

New in 6.00: `(RANDOM n)` gives a random number from 0 to `n` − 1, for `n` up to 32767. For a throw of a die, use `(ADD1 (RANDOM 6))`. The system clock is mixed in each time, so the numbers differ from run to run, and there is no way to repeat a series. Section 23.18 of the [addendum](ADDENDUM.md) has examples.

## EDIT

In 6.00 the structure editor isn't built in any more. `(* 'EXEC! EDIT)` loads `EDIT` and `SED` from the disc; they are the same as before, and are described in section 23.8 of the book. This leaves about 750 bytes more free for programs that don't need the editor. `SPRINT` is still built in.

## Memory

The definitions that 5.10 added took about 720 bytes of the heap. In 6.00, moving the editor to a file has given most of that back. After `(RECLAIM)` there are:

| Machine | Free bytes (6.00) |
|---|---|
| Model B, MODE 7 | 20,755 |
| Master, MODE 7 | 23,571 |
| Second processor | 48,147 |

On a Master, shadow modes 128–135 give a lot more heap than the ordinary modes (see [Changes](../src/Changes)).

## Loading the ROM in an emulator

[`make-ssd.py`](../src/make-ssd.py), in the `src` folder, puts the ROM on a DFS disc image. Run it in `src`, where the ROM is built:

```
python3 make-ssd.py LISP600.ssd "LISP 6.00" R.LISP600=LISP600
```

On a Master, load it into sideways RAM bank 4, then press CTRL-BREAK:

```
*SRLOAD R.LISP600 8000 4
*LISP
```
