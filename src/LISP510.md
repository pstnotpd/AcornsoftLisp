# LISP 5.10: what's new for programmers

LISP 5.10 is Acornsoft LISP 4.08 with the shadow screen mode fix from 5.01. It adds three things to the language:
- **comments**;
- **read macros** for quasiquote;
- **macros**.

This guide explains how to use them. `Changes` describes how they are implemented.

`*HELP LISP` shows `LISP 5.10`. `*ROMS` shows `LISP 05`, the same as 5.00 and 5.01, and `VERSION` is 5.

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

`QUASIQUOTE` is defined in LISP in the ROM image (`init.lsp`). It turns the template into code made of `CONS`, `APPEND` and `QUOTE`, then evaluates that code where the `~` was used. Because of that:
- **Unquoted expressions see the variables of the function that uses `~`,** including its parameters.
- **Avoid a variable called `X_` inside an unquote.** It's `QUASIQUOTE`'s own parameter and would hide yours. Names ending in `_` are used by the built-in LISP definitions for this reason.
- **Nested quasiquotes (`~` inside `~`) are not supported.**

`APPEND` is now built in too: `(APPEND '(1 2) '(3))` gives `(1 2 3)`. It copies its first argument.

## Macros

A macro is a function that receives its arguments **unevaluated** and returns an **expression**. That expression is then evaluated in place of the call. Together with quasiquote, this lets you add new control structures and shorthand.

### Defining macros with DEFMACRO

`DEFMACRO` works like `DEFUN` with a single parameter. That parameter gets the whole list of unevaluated arguments:

```lisp
(DEFMACRO INC L ~(SETQ ,(CAR L) (ADD1 ,(CAR L))))
(SETQ N 1)
(INC N)            ; evaluates (SETQ N (ADD1 N)), giving 2

(DEFMACRO UNLESS L ~(COND (,(CAR L) NIL) (T ,@(CDR L))))
(UNLESS NIL 'YES)  ; YES
(UNLESS T 'NO)     ; NIL
```

For `(INC N)`, `L` is bound to `(N)`. The body builds `(SETQ N (ADD1 N))`, and LISP then evaluates that.

### How a macro is called

`DEFMACRO` sets the name to a list `(MACRO L body …)`, as `DEFUN` sets one to `(LAMBDA …)`. You can also write one directly:

```lisp
(SETQ INC '(MACRO L (LIST 'SETQ (CAR L) (LIST 'ADD1 (CAR L)))))
```

When LISP evaluates a call whose function is a `MACRO` list:
1. The parameter is bound to the unevaluated argument list.
2. The body is evaluated. The value of its last expression is the **expansion**.
3. The parameter is unbound again.
4. The expansion is evaluated, and its value is the value of the call.

Step 3 comes before step 4, so the expansion **cannot see the macro's own parameter.** For example:

```lisp
(DEFUN F (L) (INC L) L)
(F 41)             ; 42: the L in (SETQ L (ADD1 L)) is F's L
```

### Things to know about macros
- **The parameter must be a single atom,** as in `(MACRO L …)`. A parameter list such as `(MACRO (A B) …)` would make LISP evaluate the arguments like a normal function. Take the arguments apart with `CAR`, `CDR` and `CADR` instead.
- **The macro is expanded again every time the call is evaluated.** A macro inside a loop is slower than writing the expansion out.
- **A macro must be defined before a call to it is evaluated,** but it can be defined after a function that uses it.
- **Macros aren't hygienic.** Like classic LISP macros, an expansion can refer to, or clash with, the caller's variables.
- **Macros can't be passed to `APPLY` or `MAPCAR` as functions.** They give the errors "APPLY argument" and "Function expected". Macros only work as the head of an expression that is evaluated.

## Memory

The new LISP definitions make the image in the ROM 737 bytes longer, which means 694 bytes less free heap after `(RECLAIM)`:

| Machine | Free bytes (5.10) |
|---|---|
| Model B, MODE 7 | 20,268 |
| Master, MODE 7 | 23,084 |
| Second processor | 47,916 |

On a Master, shadow modes 128–135 give a lot more heap than the ordinary modes (see `Changes`).

## Loading the ROM in an emulator

`make-ssd.py` puts the ROM on a DFS disc image:

```
python3 make-ssd.py LISP510.ssd "LISP 5.10" LISP510=LISP510.rom
```

On a Master, load it into sideways RAM bank 4, then press CTRL-BREAK:

```
*SRLOAD LISP510 8000 4
*LISP
```
