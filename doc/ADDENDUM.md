# LISP on the BBC Microcomputer: addendum for LISP 6.00

This is an addendum to *LISP on the BBC Microcomputer* by Arthur Norman and Gillian Cattell (Acornsoft, 1983; ISBN 0 907876 08 0), the manual for Acornsoft LISP. Wherever this addendum, or a comment in one of its programs, says "the book", it means that one.

Chapter 23 of the book, *Sample LISP applications*, develops a series of example programs. This addendum continues that chapter with sections 23.13 to 23.19, about what LISP 6.00 has added since. It also adds a chapter 24, about `MATHRAM`, a program for sideways RAM that calculates for LISP, a chapter 25, which explains how the game `MUNCH` works, a chapter 26, about `GAMERAM`, a program for sideways RAM that moves shapes over the screen, and a chapter 27, which explains how the bouncing ball of `BOING` works. Before these comes a description of what is new in LISP 6.00 itself, and at the end an Appendix D, which describes every name on the `OBLIST`. The book's own chapter ends with section 23.12. Sections up to that one, and Appendices A to C, are therefore to be found in the book, and later sections here.

The LISP sources of the book's programs, on the disc `LISP600BOOK.ssd` and in the folder [`src/lispsrc`](../src/lispsrc), are the originals from the book with annotations: comments have been added to explain how they work, and the code itself is unchanged. There are two exceptions. `UTILS`, from Appendix B, has been [changed for LISP 6.00](../README.md#utils-compared-with-the-book), and `ROUTE`, from section 23.7, has a correction that lets a search be repeated from the same place. `ARITH` can also divide, which the program printed in section 23.2 cannot; it is like that on the book's own disc.

- [What is new in LISP 6.00](#what-is-new-in-lisp-600)
  - [Comments](#comments)
  - [Read macros](#read-macros)
  - [Quasiquote](#quasiquote)
  - [Macros](#macros)
  - [Decimals](#decimals)
  - [New functions](#new-functions)
  - [The editor](#the-editor)
  - [Screen modes](#screen-modes)
  - [Memory](#memory)
  - [Speed and corrections](#speed-and-corrections)
- [Chapter 23, continued: Sample LISP applications](#chapter-23-continued-sample-lisp-applications)
  - [23.13 New control structures with macros](#2313-new-control-structures-with-macros)
  - [23.14 Searching for names: FILTER](#2314-searching-for-names-filter)
  - [23.15 Local variables: LET](#2315-local-variables-let)
  - [23.16 Drawing with whole numbers: SHAPES](#2316-drawing-with-whole-numbers-shapes)
  - [23.17 A spinning cube: CUBE](#2317-a-spinning-cube-cube)
  - [23.18 Random numbers: RANDOM](#2318-random-numbers-random)
  - [23.19 Faster programs with macros: INLINE](#2319-faster-programs-with-macros-inline)
- [Chapter 24: Calculating with MATHRAM](#chapter-24-calculating-with-mathram)
  - [24.1 Setting up and using MATHRAM](#241-setting-up-and-using-mathram)
  - [24.2 Calculating with fractions: REALS](#242-calculating-with-fractions-reals)
  - [24.3 Tables of numbers: matrices](#243-tables-of-numbers-matrices)
  - [24.4 Sines, roots and logarithms: MFUNCS](#244-sines-roots-and-logarithms-mfuncs)
  - [24.5 Shapes that turn: MSHAPES and DODECA](#245-shapes-that-turn-mshapes-and-dodeca)
- [Chapter 25: How MUNCH works](#chapter-25-how-munch-works)
  - [25.1 Playing the game](#251-playing-the-game)
  - [25.2 The maze](#252-the-maze)
  - [25.3 One step of the game](#253-one-step-of-the-game)
  - [25.4 The ghosts](#254-the-ghosts)
  - [25.5 Memory and garbage](#255-memory-and-garbage)
  - [25.6 Letting things glide: GAMERAM](#256-letting-things-glide-gameram)
  - [25.7 Two processors: MUNCH2 and MUNCHG2](#257-two-processors-munch2-and-munchg2)
  - [25.8 Points to remember](#258-points-to-remember)
  - [25.9 The listings](#259-the-listings)
- [Chapter 26: Moving shapes with GAMERAM](#chapter-26-moving-shapes-with-gameram)
  - [26.1 Setting up and using GAMERAM](#261-setting-up-and-using-gameram)
  - [26.2 Shapes](#262-shapes)
  - [26.3 Things that glide](#263-things-that-glide)
  - [26.4 Two examples: BOUNCE and STEER](#264-two-examples-bounce-and-steer)
  - [26.5 Making it fast enough](#265-making-it-fast-enough)
  - [26.6 How GAMERAM works](#266-how-gameram-works)
  - [26.7 All operations](#267-all-operations)
  - [26.8 Points to remember](#268-points-to-remember)
  - [26.9 The complete listing of GLIDE](#269-the-complete-listing-of-glide)
- [Chapter 27: How BOING works](#chapter-27-how-boing-works)
  - [27.1 Running it](#271-running-it)
  - [27.2 Drawing the ball](#272-drawing-the-ball)
  - [27.3 Moving the screen](#273-moving-the-screen)
  - [27.4 Turning the ball](#274-turning-the-ball)
  - [27.5 Everything at the right moment](#275-everything-at-the-right-moment)
  - [27.6 The version for a Model B](#276-the-version-for-a-model-b)
  - [27.7 Points to remember](#277-points-to-remember)
  - [27.8 The complete listing of BOING](#278-the-complete-listing-of-boing)
- [Appendix D: The OBLIST of LISP 6.00](#appendix-d-the-oblist-of-lisp-600)
  - [Kinds of entry](#kinds-of-entry)
  - [D.1 Names built into LISP](#d1-names-built-into-lisp)
  - [D.2 Names added by UTILS](#d2-names-added-by-utils)

# What is new in LISP 6.00

The book describes the LISP of 1983. This part describes how the ROM of LISP 6.00 differs from it. Programs written for the earlier versions run as before, with three small exceptions: the characters `;`, `~` and `,` now have a special meaning, a dot straight after a digit no longer makes a dotted pair, and `EDIT` has to be loaded before it can be used.

| Change | What it is |
|---|---|
| [Comments](#comments) | `;` starts a comment |
| [Read macros](#read-macros) and [quasiquote](#quasiquote) | `~`, `,` and `,@` build a list from a template |
| [Macros](#macros) | `DEFMACRO` defines new control structures and shorthand |
| [Decimals](#decimals) | `3.14` is read as one item |
| [New functions](#new-functions) | `OSWORD`, `OSBYTE`, `BYTES`, `RANDOM` and `APPEND` |
| [The editor](#the-editor) | `EDIT` is loaded from the disc when it is needed |
| [Screen modes](#screen-modes) | shadow modes on a Master leave more memory for LISP |
| [Speed and corrections](#speed-and-corrections) | programs run faster, and some old faults are gone |

`*HELP LISP` shows `LISP 6.00`, `*ROMS` shows `LISP 06`, and `VERSION` is 6. The [README](../README.md#running-lisp-600) explains how to load and start LISP. [Appendix D](#appendix-d-the-oblist-of-lisp-600) describes every built-in name, and [Changes](../src/Changes) explains how the changes were made.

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

## Read macros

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

These are the names involved:

| Call | Kind | What it does |
|---|---|---|
| `(QUASIQUOTE template)` | Fexpr, image | `~template` is read as `(QUASIQUOTE template)`. Returns the template with its `UNQUOTE` and `UNQUOTE-SPLICING` parts replaced. `~(A ,N ,@'(B C))` gives (A 1 B C) when N is 1. |
| `UNQUOTE` | Variable (marker) | `,x` is read as `(UNQUOTE x)`. Inside a quasiquote template, it puts in the value of `x`. Its own value is NIL; it is only a marker. |
| `UNQUOTE-SPLICING` | Variable (marker) | `,@x` is read as `(UNQUOTE-SPLICING x)`. Inside a template, it splices in the elements of the list `x`. Its own value is NIL. |
| `(QQ_ template)` | Expr, image | Internal to `QUASIQUOTE`: turns a template into the `CONS`, `APPEND` and `QUOTE` calls that build it. Not meant to be called directly. |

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
- **The macro is expanded again every time the call is evaluated.** A macro inside a loop is slower than writing the expansion out, unless `INLINE` is used to expand it once: see [section 23.19](#2319-faster-programs-with-macros-inline).
- **A macro must be defined before a call to it is evaluated,** but it can be defined after a function that uses it.
- **Macros aren't hygienic.** Like classic LISP macros, an expansion can refer to, or clash with, the caller's variables.
- **Macros can't be passed to `APPLY`, `MAP` or `MAPC` as functions.** They give error 22, "APPLY argument". Macros only work as the head of an expression that is evaluated.

## Decimals

A dot straight after a digit is part of the atom, so `3.14`, `-0.5` and `6.02E-23` are each read as one identifier. LISP itself can't calculate with them, but the functions in `MATHS`, `MFUNCS` and `REALS` can, with the help of `MATHRAM`: see [section 24.2](#242-calculating-with-fractions-reals). Quote them outside a quoted list: `(FMUL '3.14 2)`.

So `(1.2)` is a list with one item, and not the dotted pair `(1 . 2)`, as it was in earlier versions. Put spaces round the dot of a pair whose first half ends in a digit. LISP always prints pairs with the spaces, so files saved by LISP aren't affected.

## New functions

| Call | What it does |
|---|---|
| `(OSWORD n list)` | Calls the operating system's OSWORD routine with the bytes in the list |
| `(OSBYTE a x y)` | Calls OSBYTE, and returns the list (A X Y flags): `(CADDR (OSBYTE 135))` is the screen mode |
| `(BYTES addr n)` | Gives `n` bytes of memory as a list, such as the reply to `OSWORD` |
| `(RANDOM n)` | Gives a random number from 0 to `n` − 1. See [section 23.18](#2318-random-numbers-random) |
| `(APPEND a b)` | Joins two lists. It used to be in `UTILS` |

The first three are described in full under [Memory, images and the machine](#memory-images-and-the-machine).

## The editor

`EDIT`, and the function `SED` that does its work, are no longer built in. This leaves about 750 bytes more for programs that don't need them. `(* 'EXEC! EDIT)` loads them from the disc, and they then work as section 23.8 of the book describes. `SPRINT` is still built in.

## Screen modes

`MODE` now accepts the shadow modes 128 to 135 of a Master, whose screen takes none of LISP's memory. `(MODE 128)` leaves 20K more than `(MODE 0)`, and looks the same.

## Memory

After `(RECLAIM)`, with nothing else loaded, LISP 6.00 has this much memory free:

| Machine | Free bytes |
|---|---|
| Model B, MODE 7 | 20,755 |
| Master, MODE 7 | 23,571 |
| Second processor | 48,147 |

On a Master, the shadow modes 128 to 135 leave a lot more than the ordinary modes: 20K more in MODE 128 than in MODE 0.

## Speed and corrections

LISP code runs about 1.6 times as fast as under LISP 5.00 on a Model B, and about 3 times as fast with a second processor. Reading names has become faster as well, so programs load quicker, and `EXPLODE`, `IMPLODE` and `GETCHAR` take less time. The [README](../README.md#speed-improvements) has the measurements, and explains where the gain comes from.

These faults of version 4.06 have been corrected:

- `ZEROP`, `ONEP` and `MINUSP` could give the wrong answer when called through `APPLY`.
- A garbage collection at an unlucky moment could spoil a number, or the value of a parameter.
- `(ASSOC key NIL)` gave an error instead of NIL.
- `DEFUN` could not define a function called `X`.
- `BAND` and `BOR` without arguments gave each other's answers.
- "Function expected" had the wrong error number. It is now 5, as in Appendix C of the book.

# Chapter 23, continued: Sample LISP applications

## 23.13 New control structures with macros

The control structures of Acornsoft LISP are `COND`, `LOOP`, `UNTIL`, `WHILE`, `AND`, `OR` and `PROGN`. They are built into the system, and a program written in LISP cannot add new ones by defining functions. The reason is that a function always has its arguments evaluated before it starts, while a control structure has to decide for itself which of its arguments are evaluated, and when. `COND` must not evaluate the actions of a clause whose condition is `NIL`, and `LOOP` must evaluate its arguments over and over again.

LISP 6.00 adds the *macro*, which removes this limitation. A macro is defined much like a function, but it is handed its arguments unevaluated. Its job is not to compute an answer but to build an expression: LISP then evaluates that expression in place of the call. A macro therefore lets the programmer describe a new piece of notation in terms of the notation LISP already understands.

This section develops a small collection of macros, kept on the disc in the file `MACROS`, and then uses them in two short programs. Along the way it introduces the three other facilities that make macros convenient: the read macros `~`, `,` and `,@`; the function `GENSYM`; and comments in program files. The complete file can be loaded with

```lisp
(* 'EXEC! MACROS)
```

### The read macros

Most macros build expressions that look much like a piece of program with a few gaps filled in. Building such a list with `CONS` and `LIST` soon becomes tedious, so LISP 6.00 provides a shorthand, known as *quasiquote*. In LISP 6.00 a quasiquoted expression is introduced by the character `~`, since the BBC Microcomputer's keyboard has no backquote character. (In mode 7 the `~` appears on the screen as `÷`.)

An expression preceded by `~` is treated like a quoted one, except that any part of it preceded by a comma is evaluated and its value put in its place. A part preceded by `,@` must evaluate to a list, and the members of that list are put in its place. Thus, if `B` has the value `2` and `C` the value `(X Y)`,

```lisp
~(A ,B ,@C)
```

has the value `(A 2 X Y)`, while `'(A B C)` would simply give `(A B C)`.

The characters `~`, `,` and `,@` are *read macros*: the reader turns them into ordinary LISP lists as it reads. This can be seen by quoting such an expression:

```lisp
'~(A ,B ,@C)
```

gives

```lisp
(QUASIQUOTE (A (UNQUOTE B) (UNQUOTE-SPLICING C)))
```

in just the same way as `'X` is read as `(QUOTE X)`. `QUASIQUOTE` is defined in LISP, as part of the system, and it does the work of filling in the gaps. Because `,` now has this special meaning, an identifier containing a comma has to be written with a `!` before the comma, as with brackets and spaces.

### WHEN and UNLESS

`COND` is very general, but a great many uses of it are of one of two simple forms: "if this is true do these things", and "unless this is true do these things". The macros `WHEN` and `UNLESS` provide these directly:

```lisp
(DEFMACRO WHEN L
   ~(COND (,(CAR L) ,@(CDR L))))

(DEFMACRO UNLESS L
   ~(COND (,(CAR L) NIL) (T ,@(CDR L))))
```

`DEFMACRO` is used in the same way as `DEFUN`. Here the parameter is the single identifier `L`, and so, as with a function defined with a single identifier as its parameter, `L` is bound to the whole list of arguments. The difference is that for a macro the arguments are not evaluated, so `L` is bound to the expressions exactly as they were written in the call. When

```lisp
(WHEN (ATOM 'X) (PRINT 'X) 'ATOM)
```

is evaluated, `L` is bound to `((ATOM (QUOTE X)) (PRINT (QUOTE X)) (QUOTE ATOM))`. The body of `WHEN` uses `CAR` and `CDR` to separate the condition from the actions, and builds the expression

```lisp
(COND ((ATOM (QUOTE X)) (PRINT (QUOTE X)) (QUOTE ATOM)))
```

LISP then evaluates this, printing `X` and returning `ATOM`. Similarly `(UNLESS (ATOM 'X) 'LIST)` builds a `COND` whose first clause is chosen, and so returns `NIL`.

### Looking at expansions

The expression a macro builds is called its *expansion*. When developing macros it is very useful to be able to see an expansion without evaluating it. A macro is stored as a list starting with the identifier `MACRO`, as a function is stored as a list starting with `LAMBDA`:

```lisp
WHEN
```

gives

```lisp
(MACRO L (QUASIQUOTE (COND ((UNQUOTE (CAR L)) (UNQUOTE-SPLICING (CDR L))))))
```

If `MACRO` is replaced by `LAMBDA`, the result is a function that builds the expansion but does not evaluate it. `EXPAND` does just this:

```lisp
(DEFUN EXPAND (X (D))
   (SETQ D (CONS 'LAMBDA (CDR (EVAL (CAR X)))))
   (COND
      ((ATOM (CADR D)) (EVAL (CONS D (CDR X))))
      (T (APPLY D (CDR X)))))
```

The argument to `EXPAND` is a quoted macro call. If the macro has a single identifier as its parameter, the new function is applied directly to the arguments of the call, which it receives unevaluated, just as the macro would. Otherwise `APPLY` is used, because `APPLY` hands its arguments over without evaluating them. So

```lisp
(EXPAND '(WHEN (ATOM X) (PRINT X) 'ATOM))
```

gives

```lisp
(COND ((ATOM X) (PRINT X) (QUOTE ATOM)))
```

`EXPAND` is the macro writer's equivalent of trying a function out at the keyboard, and it will be used for each of the macros that follow.

### PUSH: a macro with a parameter list

Lists are often used as stacks, with new items added to the front. This needs an expression of the form `(SETQ STACK (CONS item STACK))`, and the macro `PUSH` shortens it to `(PUSH item STACK)`:

```lisp
(DEFMACRO PUSH (ITEM PLACE)
   ~(SETQ ,PLACE (CONS ,ITEM ,PLACE)))
```

This time the macro has a parameter list, just like an ordinary function. Each parameter is bound to one argument, but again the argument is not evaluated. After `(SETQ STACK NIL)`,

```lisp
(PUSH 'A STACK)
(PUSH 'B STACK)
```

return `(A)` and then `(B A)`, and

```lisp
(EXPAND '(PUSH 'C STACK))
```

shows what is happening:

```lisp
(SETQ STACK (CONS (QUOTE C) STACK))
```

`PUSH` could not have been written as a function. A function would be handed the *value* of `STACK`, a list, and would have no way of finding out which variable to change. The macro is handed the identifier `STACK` itself, and can build a `SETQ` that assigns to it.

### SWAP, and the need for GENSYM

The next macro exchanges the values of two variables. A first attempt might be

```lisp
(DEFMACRO BADSWAP (A B)
   ~((LAMBDA (TEMP) (SETQ ,A ,B) (SETQ ,B TEMP)) ,A))
```

The expansion uses a `LAMBDA` expression to make a local variable `TEMP`, which holds the first value while the second is copied over it. A `LAMBDA` expression can be used as the function in a call, and its parameters are bound to the values of the arguments, so `((LAMBDA (A B) (LIST B A)) 1 2)` gives `(2 1)`. After `(SETQ X 1)` and `(SETQ Y 2)`, `(BADSWAP X Y)` does indeed leave `X` as `2` and `Y` as `1`.

But now try

```lisp
(SETQ TEMP 3)
(BADSWAP TEMP X)
(LIST TEMP X)
```

The result is `(3 2)`: nothing has been swapped. The expansion is

```lisp
((LAMBDA (TEMP) (SETQ TEMP X) (SETQ X TEMP)) TEMP)
```

and inside it `TEMP` means the macro's private variable, not the user's. The first `SETQ` changes the private copy, the second copies it straight back to `X`, and when the `LAMBDA` finishes the user's `TEMP` reappears, unchanged. This problem is known as *variable capture*, and it can happen whenever an expansion introduces a variable of its own: sooner or later some program will happen to use the same name.

The cure is to use a name that no program can be using. The function `GENSYM` provides one: each call returns a new identifier, `G0001`, then `G0002` and so on, skipping any name that already has a value or properties. The correct `SWAP` asks `GENSYM` for a name each time it is expanded:

```lisp
(DEFMACRO SWAP (A B (G))
   (SETQ G (GENSYM))
   ~((LAMBDA (,G) (SETQ ,A ,B) (SETQ ,B ,G)) ,A))
```

The parameter written `(G)` is an optional one, defaulting to `NIL`. It is never supplied by the caller and serves only as a local variable of the macro, the same trick that `REVERSE` and `SPRINT` use. Now

```lisp
(EXPAND '(SWAP X Y))
```

gives an expansion such as

```lisp
((LAMBDA (G0002) (SETQ X Y) (SETQ Y G0002)) X)
```

and `(SWAP TEMP X)` works as it should, leaving `TEMP` and `X` exchanged. The exact name will depend on how many times `GENSYM` has been called before.

### FOR: counting loops

The final macro provides a counting loop of the kind found in BASIC:

```lisp
(FOR (I 1 10) (PRINT I))
```

should print the numbers 1 to 10. The variable, the starting value and the final value are grouped in a list, so that the actions that follow can be of any number. The macro therefore takes its arguments as a single list, and leaves most of the work to a function:

```lisp
(DEFMACRO FOR L
   (FOR-EXPANSION (CAAR L) (CADAR L) (CADDR (CAR L))
      (CDR L)))

(DEFUN FOR-EXPANSION (V FROM TO BODY (G))
   (SETQ G (GENSYM))
   ~((LAMBDA (,V ,G)
        (LOOP
           (UNTIL (GREATERP ,V ,G))
           ,@BODY
           (SETQ ,V (ADD1 ,V))))
     ,FROM ,TO))
```

There is nothing special about `FOR-EXPANSION`: it is an ordinary function that happens to return a piece of program. Splitting a macro like this is often useful, since the function can be tested on its own, and it keeps the macro itself short. (`(CADDR (CAR L))` is needed here because LISP provides combinations of `CAR` and `CDR` only up to three levels deep.)

The expansion is clearest when prettyprinted:

```lisp
(SPRINT (EXPAND '(FOR (I 1 3) (PRINT I))))
```

prints

```lisp
((LAMBDA
   (I G0001)
   (LOOP
      (UNTIL
         (GREATERP I G0001))
      (PRINT I)
      (SETQ I (ADD1 I))))
   1
   3)
```

The `LAMBDA` makes the loop variable local, so a `FOR` loop does not disturb any other variable called `I`. The final value is stored in a second variable, named by `GENSYM`, so that it is evaluated only once, however many times the loop goes round. Without `GENSYM` it would be tempting to call this variable `LIMIT`, and then a loop such as

```lisp
(SETQ LIMIT 5)
(FOR (K 1 (TIMES 2 LIMIT)) (PRINC K BLANK))
```

would go wrong, since any use of `LIMIT` inside the loop would see the macro's variable instead of the user's. With `GENSYM` it prints `1 2 3 4 5 6 7 8 9 10` as intended. When the loop finishes, `UNTIL` returns the value of its condition, so a `FOR` loop has the value `T`.

### Using the new control structures

With these macros available, many programs can be written more directly. The first example finds all the prime numbers up to a given limit, testing each number against the primes found so far:

```lisp
(DEFUN DIVIDES-ANY (N L) (COND
   ((NULL L) NIL)
   ((ZEROP (REMAINDER N (CAR L))) T)
   (T (DIVIDES-ANY N (CDR L)))))

(DEFUN PRIMES (N (FOUND))
   (FOR (I 2 N)
      (UNLESS (DIVIDES-ANY I FOUND)
         (PUSH I FOUND)))
   FOUND)
```

`(PRIMES 30)` gives `(29 23 19 17 13 11 7 5 3 2)`. Since `PUSH` adds to the front of the list, the largest prime comes first.

The second example prints a multiplication table, with one `FOR` loop inside another and `WHEN` used to line the columns up:

```lisp
(DEFUN TABLE (N)
   (FOR (I 1 N)
      (FOR (J 1 N)
         (WHEN (LESSP (TIMES I J) 10) (PRINC BLANK))
         (PRINC BLANK (TIMES I J)))
      (PRINT)))
```

`(TABLE 6)` prints

```
  1  2  3  4  5  6
  2  4  6  8 10 12
  3  6  9 12 15 18
  4  8 12 16 20 24
  5 10 15 20 25 30
  6 12 18 24 30 36
```

Each of the two loops has its own variable for its final value, generated by `GENSYM`, so the inner loop cannot interfere with the outer one.

### Points to remember

Macros are a powerful tool, but they differ from functions in several ways which it is as well to keep in mind.

- A macro is expanded every time a call to it is evaluated. The `FOR` loop in `TABLE` is expanded afresh each time the outer loop goes round. For most programs this does not matter, but in a loop where speed is important it is better to expand it once, with the function `INLINE` of [section 23.19](#2319-faster-programs-with-macros-inline).
- A macro must be defined before any call to it is evaluated. It can, however, be defined after a function that uses it, since the call is only expanded when the function runs.
- A macro is not a function, and cannot be handed to `APPLY`, `MAP` or `MAPC`.
- The expansion is evaluated after the macro's own parameters have been unbound. This is why the user's variable called `L` in `(WHEN L …)` causes no confusion with the parameter `L` of `WHEN`. Variables that the expansion itself introduces, as in `SWAP` and `FOR`, are a different matter, and should be named by `GENSYM`.
- An identifier made by `GENSYM` is an ordinary identifier, and it can be typed in like any other. `GENSYM` only guarantees that the name was not in use at the moment it was generated.

### Comments in program files

The file `MACROS` on the disc contains the definitions above, together with lines such as

```lisp
; (PUSH item variable) adds item to the front of a list
```

In LISP 6.00 a semicolon starts a *comment*: the reader ignores it and everything after it up to the end of the line. Comments are not kept in memory, so they cost nothing once a file has been read in, and they make program files much easier to understand when they are looked at later. A semicolon inside an identifier, as in `A;B`, is an ordinary character, and `!;` can be used to put one at the start of an identifier.

### Suggestions for further work

- Write a macro `POP`, so that `(POP STACK)` removes the first item from the list in `STACK` and returns it. It will need a variable of its own, named with `GENSYM`, to hold the item while `STACK` is changed.
- Write a macro `DOLIST`, so that `(DOLIST (X '(A B C)) (PRINT X))` evaluates its actions once for each member of a list, with `X` bound to each member in turn.
- Extend `FOR` to accept an optional step, as in `(FOR (I 10 1 -1) (PRINT I))`, counting downwards when the step is negative.
- Rewrite some of the programs in chapter 23 of the book using `WHEN`, `UNLESS`, `PUSH` and `FOR`, and compare the results.

### The complete listing

```lisp
; MACROS - new control structures for LISP 6.00
; Needs LISP 6.00: macros, ~ , ,@ and comments

; EXPAND shows the expression a macro call builds
(DEFUN EXPAND (X (D))
   (SETQ D (CONS 'LAMBDA (CDR (EVAL (CAR X)))))
   (COND
      ((ATOM (CADR D)) (EVAL (CONS D (CDR X))))
      (T (APPLY D (CDR X)))))

; (WHEN test action ...) and (UNLESS test action ...)
(DEFMACRO WHEN L
   ~(COND (,(CAR L) ,@(CDR L))))

(DEFMACRO UNLESS L
   ~(COND (,(CAR L) NIL) (T ,@(CDR L))))

; (PUSH item variable) adds item to the front of a list
(DEFMACRO PUSH (ITEM PLACE)
   ~(SETQ ,PLACE (CONS ,ITEM ,PLACE)))

; (SWAP a b) exchanges the values of two variables
(DEFMACRO SWAP (A B (G))
   (SETQ G (GENSYM))
   ~((LAMBDA (,G) (SETQ ,A ,B) (SETQ ,B ,G)) ,A))

; (FOR (var from to) action ...) counts var from to
(DEFMACRO FOR L
   (FOR-EXPANSION (CAAR L) (CADAR L) (CADDR (CAR L))
      (CDR L)))

(DEFUN FOR-EXPANSION (V FROM TO BODY (G))
   (SETQ G (GENSYM))
   ~((LAMBDA (,V ,G)
        (LOOP
           (UNTIL (GREATERP ,V ,G))
           ,@BODY
           (SETQ ,V (ADD1 ,V))))
     ,FROM ,TO))

; Using them: prime numbers and a times table
(DEFUN DIVIDES-ANY (N L) (COND
   ((NULL L) NIL)
   ((ZEROP (REMAINDER N (CAR L))) T)
   (T (DIVIDES-ANY N (CDR L)))))

(DEFUN PRIMES (N (FOUND))
   (FOR (I 2 N)
      (UNLESS (DIVIDES-ANY I FOUND)
         (PUSH I FOUND)))
   FOUND)

(DEFUN TABLE (N)
   (FOR (I 1 N)
      (FOR (J 1 N)
         (WHEN (LESSP (TIMES I J) 10) (PRINC BLANK))
         (PRINC BLANK (TIMES I J)))
      (PRINT)))
```

## 23.14 Searching for names: FILTER

`(OBLIST)` lists every name that LISP knows about. Once some programs have been loaded this can run to well over a hundred names, and it is often more useful to ask a narrower question: which names begin with `CA`, which contain `AD`, which end in `RP`? This section develops a function `FILTER` which answers such questions:

```lisp
(FILTER 'CA '(CAR CDR CAAR CONS CADR) 'PREFIX)
```

should give `(CAR CAAR CADR)`, the members of the list whose names start with `CA`. The final argument, `PREFIX`, `INFIX` or `SUFFIX`, says whether the pattern must come at the start of a name, anywhere in it, or at its end. The definitions are in the file `FILTER` on the disc, and can be loaded with

```lisp
(* 'EXEC! FILTER)
```

### Names as lists of characters

LISP cannot look inside an identifier directly, but `EXPLODE` turns its name into a list of characters, so that `(EXPLODE 'CADR)` is `(C A D R)`. Each question about names then becomes a question about lists of characters. The simplest is whether one list starts with another:

```lisp
(DEFUN MATCH-PREFIX (L1 L2)
  (COND
    ((NULL L2) T)
    ((NULL L1) NIL)
    ((EQ (CAR L1) (CAR L2))
     (MATCH-PREFIX (CDR L1) (CDR L2)))
    (T NIL)))
```

`MATCH-PREFIX` returns `T` if `L2` is the start of `L1`. It works along both lists together. If it reaches the end of `L2` every character has matched, and the answer is `T`; if it reaches the end of `L1` first, or finds two characters that differ, the answer is `NIL`. Thus

```lisp
(MATCH-PREFIX '(C A R) '(C A))
```

gives `T`, but `(MATCH-PREFIX '(C A) '(C A R))` gives `NIL`. Note that the characters are compared with `EQ`, which is correct here because each character is an identifier, and there is only one identifier with any given name.

A pattern that may come anywhere in a name is found by trying it as a prefix at each position in turn:

```lisp
(DEFUN MATCH-INFIX (L1 L2)
  (COND
    ((NULL L2) NIL)
    ((MATCH-PREFIX L2 L1) T)
    (T (MATCH-INFIX L1 (CDR L2)))))
```

Here `L1` is the pattern and `L2` the name, so `(MATCH-INFIX '(A D) '(C A D R))` gives `T`. Care is needed, because this is the opposite way round to `MATCH-PREFIX`, which takes the name first. Mixing conventions like this is an easy way to introduce errors, and it would be better style to choose one order and keep to it. It has been left as it is here so that the listings match the file on the disc.

A pattern at the end of a name is found in a similar way. Each tail of the name, `(C A D R)`, `(A D R)`, `(D R)` and so on, is compared with the whole pattern:

```lisp
(DEFUN MATCH-SUFFIX (L1 L2)
  (COND
    ((NULL L2) NIL)
    ((EQUAL-LISTS L1 L2) T)
    (T (MATCH-SUFFIX L1 (CDR L2)))))

(DEFUN EQUAL-LISTS (A B)
  (COND
    ((AND (NULL A) (NULL B)) T)
    ((OR (NULL A) (NULL B)) NIL)
    ((EQ (CAR A) (CAR B))
     (EQUAL-LISTS (CDR A) (CDR B)))
    (T NIL)))
```

`EQUAL-LISTS` is a simple version of `EQUAL` from Appendix B of the book. It is enough for lists of characters, since it compares their members with `EQ`, and having it here means that `FILTER` does not depend on any other file being loaded. `(MATCH-SUFFIX '(D R) '(C A D R))` gives `T`, and `(EQUAL-LISTS '(A B) '(A B C))` gives `NIL`.

### Filtering a list

The function that does the real work goes through a list of names and keeps those that match. A first version, which can only handle prefixes, is

```lisp
(DEFUN FILTER-AUX (L PREFIX-CHARS)
  (COND
    ((NULL L) NIL)
    ((MATCH-PREFIX (EXPLODE (CAR L)) PREFIX-CHARS)
       (CONS (CAR L) (FILTER-AUX (CDR L) PREFIX-CHARS)))
    (T (FILTER-AUX (CDR L) PREFIX-CHARS))))
```

This has the shape of many list-processing functions: an empty list gives an empty result; a name that matches is kept and the rest of the list is filtered; and a name that does not match is simply skipped. Extending it to the other two kinds of match means adding a parameter, `CHOICE`, and one clause for each kind:

```lisp
(DEFUN FILTER-AUX (L PAT CHOICE)
  (COND
    ((NULL L) NIL)
    ((AND (EQ CHOICE 'PREFIX)
          (MATCH-PREFIX (EXPLODE (CAR L)) PAT))
     (CONS (CAR L) (FILTER-AUX (CDR L) PAT CHOICE)))
    ((AND (EQ CHOICE 'INFIX)
          (MATCH-INFIX PAT (EXPLODE (CAR L))))
     (CONS (CAR L) (FILTER-AUX (CDR L) PAT CHOICE)))
    ((AND (EQ CHOICE 'SUFFIX)
          (MATCH-SUFFIX PAT (EXPLODE (CAR L))))
     (CONS (CAR L) (FILTER-AUX (CDR L) PAT CHOICE)))
    (T (FILTER-AUX (CDR L) PAT CHOICE))))
```

The file on the disc contains both versions, one after the other, as a record of how the program was developed. When the file is read the second `DEFUN` simply gives `FILTER-AUX` a new value, replacing the first, so only the second version is ever used.

Finally, `FILTER` itself explodes the pattern, once, and hands over to `FILTER-AUX`:

```lisp
(DEFUN FILTER (PATTERN SYMBOLS TYPE)
  (FILTER-AUX SYMBOLS (EXPLODE PATTERN) TYPE))
```

Now

```lisp
(FILTER 'CA '(CAR CDR CAAR CONS CADR) 'PREFIX)
(FILTER 'AD '(CAR CDR CADR LOAD) 'INFIX)
(FILTER 'DR '(CAR CDR CADR CDDR) 'SUFFIX)
```

give `(CAR CAAR CADR)`, `(CADR LOAD)` and `(CDR CADR CDDR)`. If the last argument is none of the three expected words, no clause can match, and the result is `NIL`.

### Searching the whole system

The most useful list to search is the one returned by `OBLIST`. In LISP 6.00, with `FILTER` loaded,

```lisp
(FILTER 'CA (OBLIST) 'PREFIX)
```

gives

```lisp
(CALL CADDR CADAR CAADR CAAAR CADR CAAR CAR)
```

and `(FILTER 'RP (OBLIST) 'SUFFIX)` finds the type-testing functions `(FSUBRP CHARP GREATERP SUBRP NUMBERP)`.

These searches are not quick. On a BBC Model B each takes about half a minute, as `(RESET)` and `(TIME)` show. `GCTIME` shows that very little of this is garbage collection. Most of the time goes in exploding every name in the system into a fresh list of characters, and in working through those lists one character at a time.

### Suggestions for further work

- The three main clauses of `FILTER-AUX` are almost identical. Rewrite it so that the kind of match is decided once, and a single clause does the filtering.
- Make the searches faster by checking the first character of each name with `ORDINAL` before exploding it. This only helps for prefixes, but those are the commonest question.
- Allow a pattern to contain the character `?`, matching any single character, so that `(FILTER 'C?R (OBLIST) 'PREFIX)` finds `CAR`, `CDR` and the names that start with them.

### The complete listing

The file `FILTER` contains the definitions exactly as given above:

```lisp
(DEFUN MATCH-PREFIX (L1 L2)
  (COND
    ((NULL L2) T)
    ((NULL L1) NIL)
    ((EQ (CAR L1) (CAR L2))
     (MATCH-PREFIX (CDR L1) (CDR L2)))
    (T NIL)))

(DEFUN MATCH-INFIX (L1 L2)
  (COND
    ((NULL L2) NIL)
    ((MATCH-PREFIX L2 L1) T)
    (T (MATCH-INFIX L1 (CDR L2)))))

(DEFUN MATCH-SUFFIX (L1 L2)
  (COND
    ((NULL L2) NIL)
    ((EQUAL-LISTS L1 L2) T)
    (T (MATCH-SUFFIX L1 (CDR L2)))))

(DEFUN EQUAL-LISTS (A B)
  (COND
    ((AND (NULL A) (NULL B)) T)
    ((OR (NULL A) (NULL B)) NIL)
    ((EQ (CAR A) (CAR B))
     (EQUAL-LISTS (CDR A) (CDR B)))
    (T NIL)))


(DEFUN FILTER-AUX (L PREFIX-CHARS)
  (COND
    ((NULL L) NIL)
    ((MATCH-PREFIX (EXPLODE (CAR L)) PREFIX-CHARS)
       (CONS (CAR L) (FILTER-AUX (CDR L) PREFIX-CHARS)))
    (T (FILTER-AUX (CDR L) PREFIX-CHARS))))

(DEFUN FILTER-AUX (L PAT CHOICE)
  (COND
    ((NULL L) NIL)
    ((AND (EQ CHOICE 'PREFIX)
          (MATCH-PREFIX (EXPLODE (CAR L)) PAT))
     (CONS (CAR L) (FILTER-AUX (CDR L) PAT CHOICE)))
    ((AND (EQ CHOICE 'INFIX)
          (MATCH-INFIX PAT (EXPLODE (CAR L))))
     (CONS (CAR L) (FILTER-AUX (CDR L) PAT CHOICE)))
    ((AND (EQ CHOICE 'SUFFIX)
          (MATCH-SUFFIX PAT (EXPLODE (CAR L))))
     (CONS (CAR L) (FILTER-AUX (CDR L) PAT CHOICE)))
    (T (FILTER-AUX (CDR L) PAT CHOICE))))

(DEFUN FILTER (PATTERN SYMBOLS TYPE)
  (FILTER-AUX SYMBOLS (EXPLODE PATTERN) TYPE))
```

## 23.15 Local variables: LET

There are two ways for a LISP program to give itself local variables. One is the trick used by `REVERSE` and `SPRINT`, of adding optional parameters such as `(W)` that no caller ever supplies. The other is to call a `LAMBDA` expression directly:

```lisp
((LAMBDA (X Y) (PLUS X Y)) 1 2)
```

binds `X` to `1` and `Y` to `2` while `(PLUS X Y)` is evaluated, and gives `3`. This works, but it is awkward to read, because each variable is written a long way from its value. Most LISP systems provide `LET`, which says the same thing more clearly:

```lisp
(LET ((X 1) (Y 2)) (PLUS X Y))
```

The first argument of `LET` is a list of *bindings*, each a variable followed by an expression giving its initial value, and the remaining arguments are the expressions to be evaluated with those variables in force. This section shows how `LET` can be added to Acornsoft LISP, first as a function and then, more simply, as a macro. The function version is in the file `LETFINL` on the disc, which can be loaded with

```lisp
(* 'EXEC! LETFINL)
```

### Taking the bindings apart

Since a `LET` is just another way of writing a `LAMBDA` call, the first job is to separate the variables from the value expressions. Two short functions do this:

```lisp
(DEFUN PROC-VARS (BINDS (VARS))
   (COND
      ((LISTP BINDS)
         (PROC-VARS
            (CDR BINDS)
            (CONS (CAR (CAR BINDS)) VARS)))
      (T VARS)))

(DEFUN PROC-VALS (BINDS (VALS))
   (COND
      ((LISTP BINDS)
         (PROC-VALS
            (CDR BINDS)
            (CONS (CADR (CAR BINDS)) VALS)))
      (T VALS)))
```

Each goes down the list of bindings, collecting either the first or the second member of every binding in its optional parameter. Because each new item is added to the front of the collection, the results come out in reverse order:

```lisp
(PROC-VARS '((X 1) (Y 2)))
(PROC-VALS '((X 1) (Y 2)))
```

give `(Y X)` and `(2 1)`. This does no harm, since both lists are reversed in the same way, so the first variable still lines up with the first value.

### LET as a function

`LET` must not have its arguments evaluated: its first argument is a list of bindings, not an expression, and its body has to be evaluated only once the variables are in place. It is therefore defined with a single identifier as its parameter, which is bound to the unevaluated arguments, as `DEFUN` itself is:

```lisp
(DEFUN LET SEXPR
   (EVAL
      (CONS
         (CONS
            'LAMBDA
            (CONS
               (PROC-VARS (CAR SEXPR))
               (LIST (CONS 'PROGN (CDR SEXPR)))))
         (PROC-VALS (CAR SEXPR)))))
```

For `(LET ((X 1) (Y 2)) (PLUS X Y))`, `SEXPR` is bound to `(((X 1) (Y 2)) (PLUS X Y))`. The nested `CONS`es build

```lisp
((LAMBDA (Y X) (PROGN (PLUS X Y))) 2 1)
```

and `EVAL` then evaluates it, giving `3`. The body is wrapped in a `PROGN`, so that a `LET` can contain several expressions, of which the last gives the value. (A `LAMBDA` expression can itself contain several expressions, so the `PROGN` is not strictly needed.)

Some properties of this `LET` follow directly from the way it works:

- **The values are all evaluated before any variable is bound.** After `(SETQ X 10)`,

  ```lisp
  (LET ((X 1) (Y X)) (PRINT X Y) (LIST X Y))
  ```

  prints `110` and gives `(1 10)`: `Y` was given the outer value of `X`, not the new one.
- **The variables are restored afterwards.** `X` is still `10` once the `LET` has finished.
- **There need be no bindings at all.** `(LET () 5)` gives `5`.

### A hidden problem

There is one case where this `LET` goes wrong. Try

```lisp
(SETQ SEXPR 'MINE)
(LET ((Y SEXPR)) Y)
```

The answer should be `MINE`, but it is `(((Y SEXPR)) Y)`, the argument list of `LET` itself. The value expressions, and the body, are evaluated by the `EVAL` inside `LET`, at a time when `LET`'s own parameter `SEXPR` is bound. Any use of a variable called `SEXPR` in a `LET` therefore sees the wrong value. This is the same kind of variable capture that affected `BADSWAP` in section 23.13. With a function, the only defence is to give the parameter a name that nobody is likely to use. The definitions of `DEFUN` and `DEFMACRO` in LISP 6.00 use `X_` for this reason.

### LET as a macro

In LISP 6.00 there is a better solution. A macro builds an expression which is evaluated *after* the macro's own parameter has been unbound, so it cannot capture anything. Using quasiquote, and `MAPC` to pick out the variables and the values, the whole of `LET` fits on one line:

```lisp
(DEFMACRO LET2 L
   ~((LAMBDA ,(MAPC CAR (CAR L)) ,@(CDR L)) ,@(MAPC CADR (CAR L))))
```

It is called `LET2` here so that it can be compared with the function version, but once tested it could equally well be called `LET`. Using `EXPAND` from section 23.13,

```lisp
(EXPAND '(LET2 ((X 1) (Y 2)) (PLUS X Y)))
```

gives

```lisp
((LAMBDA (X Y) (PLUS X Y)) 1 2)
```

which is exactly the `LAMBDA` call that `LET` stands for, with the variables now in their original order. `(LET2 ((Y SEXPR)) Y)` gives `MINE` as it should, and even after `(SETQ L 'OURS)`, `(LET2 ((Y L)) Y)` gives `OURS`, though `L` is the name of the macro's own parameter. `LET2` behaves like `LET` in every other way: after `(SETQ X 10)`, `(LET2 ((X 1) (Y X)) (LIST X Y))` again gives `(1 10)`. `LET2` calls can also be nested:

```lisp
(LET2 ((A 1)) (LET2 ((B (ADD1 A))) (LIST A B)))
```

gives `(1 2)`.

The macro is shorter than the function version, needs no helper functions, and cannot capture variables. Its only cost is the one that all macros share: it is expanded again every time it is evaluated.

### The file LETFINL

The file is called `LETFINAL` in the repository's [`src/lispsrc`](../src/lispsrc) folder, and `LETFINL` on the disc, since DFS file names are limited to seven characters. It uses comments starting with `;`, including one at the end of a line, so it can be read only by LISP 6.00. Besides the definitions above it contains, commented out, an unfinished second version called `LET2`. That version collects the variables and the values in a single pass, and keeps its working list in a variable whose name comes from `GENSYM`. It is not needed now that `LET` can be written as a macro, and it shares its name with the macro version above, so it should be left commented out if both are to be used.

### Suggestions for further work

- Write a macro `LET*` in which each value can use the variables bound before it, so that `(LET* ((X 1) (Y X)) Y)` gives `1`. It can be built from nested `LET2`s, one for each binding.
- Allow a binding to be just a variable, as in `(LET2 (X (Y 2)) …)`, with `X` starting as `NIL`.
- Rewrite some of the functions in the book that use the `(W)` trick for local variables, using `LET2` instead, and compare the two styles.

## 23.16 Drawing with whole numbers: SHAPES

The `GRAPH` program of section 23.9 of the book builds pictures out of boxes and circles. Its circles are really octagons, worked out with 7/10 as an approximation to the cosine of 45 degrees. Round circles, and shapes that turn round a point, need sines and cosines, and Acornsoft LISP has only whole numbers between −32768 and 32767. This section shows that whole numbers are enough. It builds a small collection of drawing functions, kept on the disc in the file `SHAPES`, which draw circles in two ways and turn any shape through any whole number of degrees. The file can be loaded with

```lisp
(* 'EXEC! SHAPES)
```

The drawings need a graphics mode. On a Model B use `(MODE 4)`. On a Master, `(MODE 1)` stops with the error "No room for MODE", as the screen would overlap LISP's memory, so use a shadow mode such as `(MODE 129)`. With a second processor any mode can be used.

### Plotting a point

Every drawing comes down to the operating system's `PLOT` command, which BBC BASIC writes as `PLOT k,x,y`. In LISP it is sent with `VDU 25`, followed by `k` and then each coordinate as two bytes, the low byte first. `VDU` sends only the low byte of each number it is given, so what is needed is a function that gives the high byte:

```lisp
(DEFUN GPLOT (K X Y)
   (VDU 25 K X (HIGH-BYTE X) Y (HIGH-BYTE Y)))

(DEFUN HIGH-BYTE (N)
   (QUOTIENT (DIFFERENCE N (BAND N 255)) 256))
```

`GRAPH` has a function `PLOT` that does the same job, by adding 16384 to each coordinate so that it is never negative. `SHAPES` uses a different name, `GPLOT`, so that both files can be loaded together. `HIGH-BYTE` takes away the low byte first, so that the division is exact. `(HIGH-BYTE 1000)` is `3`, since 1000 is 3 × 256 + 232, and `(HIGH-BYTE -191)` is `-1`, which `VDU` sends as 255: negative coordinates, just off the screen, work as they should. `(GPLOT 4 X Y)` moves to a point and `(GPLOT 5 X Y)` draws a line to it, in the screen's coordinates, from 0 to 1279 across and 0 to 1023 up.

### Circles drawn by the operating system

The Master's operating system, and a Model B with the Graphics Extension ROM, can draw circles by themselves. After a move to the centre, `PLOT` 145 draws a circle and `PLOT` 153 a filled disc, through a point whose position is given relative to the centre:

```lisp
(DEFUN OS-CIRCLE (X Y R)
   (GPLOT 4 X Y)
   (GPLOT 145 R 0))

(DEFUN OS-DISC (X Y R)
   (GPLOT 4 X Y)
   (GPLOT 153 R 0))
```

`(OS-CIRCLE 640 512 300)` draws a circle of radius 300 in the middle of the screen. This is the quickest way to draw a circle, about three hundredths of a second, as nearly all the work is done in machine code. On a Model B without the extra ROM, though, the two codes are ignored and nothing appears.

### Sines as whole numbers

To draw a circle on any BBC Micro, or to turn a shape, LISP must work out sines and cosines itself. A sine lies between −1 and 1, so it is kept as a whole number 10000 times larger: 5000 stands for 0.5, and 7071 for 0.7071. Four decimal places are more than the screen can show.

Working the sine out from a series would need many multiplications and divisions. It is quicker, and easier, to look it up. The file holds the sines of 0, 5, 10 … 90 degrees in a list:

```lisp
(SETQ SIN-TABLE '(0 872 1736 2588 3420 4226 5000 5736 6428 7071 7660 8192 8660 9063 9397 9659 9848 9962 10000))
```

and finds the sines of the angles in between by drawing a straight line between neighbouring entries:

```lisp
(DEFUN SIN-0-90 (D (L) (I))
   (SETQ L SIN-TABLE)
   (SETQ I (QUOTIENT D 5))
   (LOOP
      (UNTIL (ZEROP I))
      (SETQ L (CDR L))
      (SETQ I (SUB1 I)))
   (COND
      ((ZEROP (REMAINDER D 5)) (CAR L))
      (T (PLUS (CAR L)
         (QUOTIENT
            (TIMES (DIFFERENCE (CADR L) (CAR L)) (REMAINDER D 5))
            5)))))
```

The loop steps along the list to the entry for the multiple of 5 just below `D`. For 47 degrees this is the entry for 45, 7071. The next entry, for 50, is 7660, and 47 is two fifths of the way between them, so the result is 7071 + 589 × 2 ÷ 5, which is 7306. The true value is 0.7314. Between entries the error is never more than about 0.001, which is less than one screen unit for any circle that fits on the screen.

Every other angle can be brought into the range 0 to 90 degrees. The sine of 150 degrees is the same as that of 30, the sine of 210 degrees is minus that of 30, and so on round the circle:

```lisp
(DEFUN SIN (D)
   (COND
      ((MINUSP D) (MINUS (SIN (MINUS D))))
      (T (SIN-0-360 (REMAINDER D 360)))))

(DEFUN SIN-0-360 (D)
   (COND
      ((LESSP D 91) (SIN-0-90 D))
      ((LESSP D 181) (SIN-0-90 (DIFFERENCE 180 D)))
      ((LESSP D 271) (MINUS (SIN-0-90 (DIFFERENCE D 180))))
      (T (MINUS (SIN-0-90 (DIFFERENCE 360 D))))))

(DEFUN COS (D) (SIN (PLUS D 90)))
```

`REMAINDER` takes care of angles of a whole turn or more, so `(SIN 400)` is the same as `(SIN 40)`, 6428. It cannot be trusted with a negative angle, though: `(REMAINDER -30 360)` gives `30`, as the sign is lost. `SIN` therefore deals with negative angles first, using the fact that the sine of −30 degrees is minus the sine of 30. Now `(SIN 30)`, `(SIN 150)` and `(COS 60)` all give 5000, and `(SIN 210)` and `(SIN -30)` both give −5000.

### Multiplying without overflow

To use a sine, a length must be multiplied by it and the result divided by 10000. The obvious way fails at once:

```lisp
(TIMES 400 7071)
```

gives error 18, "Arithmetic overflow", since the answer, 2828400, is far larger than 32767. The way round this is the one used for long multiplication by hand: split each number into hundreds and units, and multiply the pieces separately. Each piece is small enough to fit:

```lisp
(DEFUN SMUL (X S (XH) (SH))
   (SETQ XH (QUOTIENT X 100))
   (SETQ SH (QUOTIENT S 100))
   (PLUS
      (TIMES XH SH)
      (QUOTIENT (TIMES XH (DIFFERENCE S (TIMES SH 100))) 100)
      (QUOTIENT (TIMES (DIFFERENCE X (TIMES XH 100)) SH) 100)))
```

`(SMUL X S)` works out `X` × `S` ÷ 10000. For 400 and 7071, `XH` is 4 and `SH` is 70. The hundreds multiplied together give 280, and the hundreds of each multiplied by the units of the other give 4 × 71 ÷ 100 and 0, so the answer is 282, close to the true 282.84. The units multiplied together would add less than 1, so they are left out.

The units are found with `DIFFERENCE` rather than `REMAINDER`, again because of the sign. `QUOTIENT` gives `(QUOTIENT -7071 100)` as −70, and −7071 take away −7000 leaves −71, so the units keep the sign of the number. That is why `(SMUL -400 7071)` gives −282 and `(SMUL 300 -5000)` gives −150, with no special care for negative numbers.

### A circle as a polygon

A circle can now be drawn as a polygon with many sides. Its points are at `X` + `R` × cos *a* and `Y` + `R` × sin *a* for angles *a* of 0, 10, 20 … 360 degrees, which gives 36 sides. With so many sides the corners cannot be seen.

Working out 37 sines and cosines, and twice as many `SMUL`s, for every circle would be slow. There is a better way. The cosines and sines of a single quarter, 0 to 90 degrees, are worked out once, when the file is loaded:

```lisp
(DEFUN MAKE-QUARTER ((A) (L))
   (SETQ A 90)
   (LOOP
      (UNTIL (MINUSP A) L)
      (SETQ L (CONS (CONS (COS A) (SIN A)) L))
      (SETQ A (DIFFERENCE A 10))))

(SETQ QUARTER (MAKE-QUARTER))
```

`QUARTER` is a list of dotted pairs, starting `((10000 . 0) (9848 . 1736) …`. `POLY-CIRCLE` multiplies them by the radius, which takes only 20 `SMUL`s, and then draws the same quarter four times, each time turned through a further 90 degrees:

```lisp
(DEFUN POLY-CIRCLE (X Y R (Q))
   (SETQ Q (MAPC '(LAMBDA (P) (CONS (SMUL R (CAR P)) (SMUL R (CDR P))))
                 QUARTER))
   (GPLOT 4 (PLUS X R) Y)
   (ARC 1 0 0 1)
   (ARC 0 -1 1 0)
   (ARC -1 0 0 -1)
   (ARC 0 1 -1 0))

(DEFUN ARC (A B C D (L))
   (SETQ L Q)
   (LOOP
      (SETQ L (CDR L))
      (WHILE L)
      (GPLOT 5
         (PLUS X (TIMES A (CAAR L)) (TIMES B (CDAR L)))
         (PLUS Y (TIMES C (CAAR L)) (TIMES D (CDAR L))))))
```

Turning a point (*x*, *y*) through 90 degrees gives (−*y*, *x*), and through 180 degrees gives (−*x*, −*y*). Each call of `ARC` is given the four numbers `A`, `B`, `C` and `D` that turn a point by the right amount. Each is 0, 1 or −1, so `TIMES` cannot overflow. `ARC` skips the first point of the quarter, since each arc starts where the last one finished.

Note that `ARC` uses the variables `Q`, `X` and `Y`, which are the parameters and local variable of `POLY-CIRCLE`. This works because Acornsoft LISP binds variables dynamically: while `POLY-CIRCLE` is running, its values of `X`, `Y` and `Q` are the ones that any function sees. It saves passing seven arguments to `ARC`, but it means that `ARC` only makes sense when it is called from `POLY-CIRCLE`.

`(POLY-CIRCLE 640 512 400)` takes about 1.2 seconds on a Model B. It works on every BBC Micro, but where `OS-CIRCLE` is available it is forty times faster.

### Turning shapes

A shape is described as a list of points, each a dotted pair of coordinates measured from the shape's own centre. The file defines two:

```lisp
(SETQ SQUARE '((-200 . -200) (200 . -200) (200 . 200) (-200 . 200)))

(SETQ ARROW '((0 . 300) (150 . 0) (50 . 0) (50 . -300)
              (-50 . -300) (-50 . 0) (-150 . 0)))
```

Turning a point (*x*, *y*) through an angle *a* moves it to

  (*x* cos *a* − *y* sin *a*,  *x* sin *a* + *y* cos *a*)

so a shape can be drawn turned through `A` degrees and moved to the point (`CX`, `CY`) by working out the sine and cosine once, and then turning each point in turn:

```lisp
(DEFUN DRAW-SHAPE (PTS CX CY A (S) (C) (P))
   (SETQ S (SIN A))
   (SETQ C (COS A))
   (SETQ P (CAR PTS))
   (GPLOT 4 (TURN-X P) (TURN-Y P))
   (LOOP
      (SETQ PTS (CDR PTS))
      (WHILE PTS)
      (GPLOT 5 (TURN-X (CAR PTS)) (TURN-Y (CAR PTS))))
   (GPLOT 5 (TURN-X P) (TURN-Y P)))

(DEFUN TURN-X (P)
   (PLUS CX (DIFFERENCE (SMUL (CAR P) C) (SMUL (CDR P) S))))

(DEFUN TURN-Y (P)
   (PLUS CY (PLUS (SMUL (CAR P) S) (SMUL (CDR P) C))))
```

The first point, `P`, is kept so that the shape can be closed with a line back to it. `TURN-X` and `TURN-Y` again rely on dynamic binding, for `CX`, `CY`, `S` and `C`. Now

```lisp
(DRAW-SHAPE ARROW 640 512 30)
```

draws an arrow in the middle of the screen, pointing 30 degrees anticlockwise from straight up, in about 0.8 seconds.

Drawing a shape at several angles makes a pattern:

```lisp
(DEFUN ROSETTE (PTS STEP (A))
   (VDU 12)
   (SETQ A 0)
   (LOOP
      (UNTIL (NOT (LESSP A 360)))
      (DRAW-SHAPE PTS 640 512 A)
      (SETQ A (PLUS A STEP))))
```

`ROSETTE` begins with `(VDU 12)`, which clears the screen as `CLS` does in BASIC, so each rosette is drawn on its own. `(ROSETTE ARROW 45)` draws eight arrows like the points of a compass, in about 8 seconds. `(ROSETTE SQUARE 15)` draws 24 squares, but a square looks the same after a quarter turn, so these are only six different squares, each drawn four times. The same picture could be drawn four times as fast by stopping at 90 degrees.

### Making a shape spin

To make a shape move, it must be drawn, then rubbed out, and drawn again in its new position. The simplest way to rub a shape out is to draw it in *exclusive-or*. `VDU 18 3 1` is BASIC's `GCOL 3,1`: each point drawn changes the colour that is already there, so drawing the same line twice leaves the screen as it was. Anything else on the screen is left as it was once the shape has moved on, although the shape shows a gap wherever it crosses another line.

```lisp
(DEFUN SPIN (PTS STEP N (A))
   (VDU 12)
   (VDU 18 3 1)
   (SETQ A 0)
   (LOOP
      (UNTIL (ZEROP N))
      (DRAW-SHAPE PTS 640 512 A)
      (DRAW-SHAPE PTS 640 512 A)
      (SETQ A (PLUS A STEP))
      (SETQ N (SUB1 N)))
   (VDU 18 0 1))
```

`SPIN` clears the screen first, with `(VDU 12)`, so that the shape does not have to cross lines left by an earlier drawing. `(SPIN ARROW 10 36)` then turns the arrow once round, 10 degrees at a time, and then sets the plotting back to normal with `GCOL 0,1`. Each step draws the arrow twice, and takes about 2 seconds on a Model B, so the movement is far from smooth. LISP is doing a great deal of work for every point: two `SMUL`s for each coordinate, each with its divisions, all of it interpreted. The time is only partly spent in the drawing itself.

### Points to remember

- Whole numbers can stand for fractions when they are all multiplied by the same scale, here 10000. Adding and comparing them needs no change; multiplying needs care to avoid overflow.
- A table and a little arithmetic are often quicker than a calculation, and symmetry keeps the table short.
- `REMAINDER` loses the sign of a negative number, but `QUOTIENT` keeps it, so `DIFFERENCE` and `QUOTIENT` together split a number into parts with the right signs.
- Work that does not change, such as the points of a quarter circle, can be done once, when the file is loaded.
- Dynamic binding lets a helper function such as `ARC` or `TURN-X` use the variables of the function that called it. It is convenient in a small program, but such helpers cannot be used on their own.

### Suggestions for further work

- Add a function `ELLIPSE` that draws an ellipse with different radii across and up, by using two radii in `POLY-CIRCLE`.
- Write `(POLYGON N R)` to draw a regular polygon with `N` sides, such as a pentagon or a hexagon, using `SIN` and `COS` of multiples of 360 ÷ `N` degrees.
- Make `SPIN` smoother by working out the turned points once and drawing them twice, instead of turning them all again to rub the shape out.
- Make the `CIRCLE` of section 23.9 of the book draw with `POLY-CIRCLE`, and add a picture `TURN` to `GRAPH`, so that a picture can be turned through any angle, using the formula of `DRAW-SHAPE`.
- Measure how much time goes in `SMUL`, using `(RESET)` and `(TIME)`, by drawing the same shape with `SMUL` replaced by a function that simply returns 0.

### The complete listing

The file `SHAPES` contains the definitions exactly as given above, with comments:

```lisp
; SHAPES - fast circles and rotating shapes, LISP 6.00
; Sines are kept at scale 10000: 7071 means 0.7071

; (GPLOT k x y) is BASIC's PLOT k,x,y
(DEFUN GPLOT (K X Y)
   (VDU 25 K X (HIGH-BYTE X) Y (HIGH-BYTE Y)))

(DEFUN HIGH-BYTE (N)
   (QUOTIENT (DIFFERENCE N (BAND N 255)) 256))

; Circles drawn by the OS: Master, or Model B with GXR
(DEFUN OS-CIRCLE (X Y R)
   (GPLOT 4 X Y)
   (GPLOT 145 R 0))

(DEFUN OS-DISC (X Y R)
   (GPLOT 4 X Y)
   (GPLOT 153 R 0))

; Sine of 0, 5, 10 ... 90 degrees
(SETQ SIN-TABLE '(0 872 1736 2588 3420 4226 5000 5736 6428 7071 7660 8192 8660 9063 9397 9659 9848 9962 10000))

; (SIN d) for any whole number of degrees.  REMAINDER drops
; the sign, so negative angles are handled first
(DEFUN SIN (D)
   (COND
      ((MINUSP D) (MINUS (SIN (MINUS D))))
      (T (SIN-0-360 (REMAINDER D 360)))))

(DEFUN SIN-0-360 (D)
   (COND
      ((LESSP D 91) (SIN-0-90 D))
      ((LESSP D 181) (SIN-0-90 (DIFFERENCE 180 D)))
      ((LESSP D 271) (MINUS (SIN-0-90 (DIFFERENCE D 180))))
      (T (MINUS (SIN-0-90 (DIFFERENCE 360 D))))))

(DEFUN COS (D) (SIN (PLUS D 90)))

; Look up the table and interpolate between entries
(DEFUN SIN-0-90 (D (L) (I))
   (SETQ L SIN-TABLE)
   (SETQ I (QUOTIENT D 5))
   (LOOP
      (UNTIL (ZEROP I))
      (SETQ L (CDR L))
      (SETQ I (SUB1 I)))
   (COND
      ((ZEROP (REMAINDER D 5)) (CAR L))
      (T (PLUS (CAR L)
         (QUOTIENT
            (TIMES (DIFFERENCE (CADR L) (CAR L)) (REMAINDER D 5))
            5)))))

; (SMUL x s) is x times s/10000, without overflow.  It splits
; both into hundreds and units; DIFFERENCE, unlike REMAINDER,
; keeps the sign of the units
(DEFUN SMUL (X S (XH) (SH))
   (SETQ XH (QUOTIENT X 100))
   (SETQ SH (QUOTIENT S 100))
   (PLUS
      (TIMES XH SH)
      (QUOTIENT (TIMES XH (DIFFERENCE S (TIMES SH 100))) 100)
      (QUOTIENT (TIMES (DIFFERENCE X (TIMES XH 100)) SH) 100)))

; (COS . SIN) of 0, 10 ... 90 degrees, made once
(DEFUN MAKE-QUARTER ((A) (L))
   (SETQ A 90)
   (LOOP
      (UNTIL (MINUSP A) L)
      (SETQ L (CONS (CONS (COS A) (SIN A)) L))
      (SETQ A (DIFFERENCE A 10))))

(SETQ QUARTER (MAKE-QUARTER))

; A circle as a 36-sided polygon: works on any BBC Micro.
; One quarter is worked out and turned to make the others
(DEFUN POLY-CIRCLE (X Y R (Q))
   (SETQ Q (MAPC '(LAMBDA (P) (CONS (SMUL R (CAR P)) (SMUL R (CDR P))))
                 QUARTER))
   (GPLOT 4 (PLUS X R) Y)
   (ARC 1 0 0 1)
   (ARC 0 -1 1 0)
   (ARC -1 0 0 -1)
   (ARC 0 1 -1 0))

; Draw the quarter Q turned by the matrix (A B) (C D)
(DEFUN ARC (A B C D (L))
   (SETQ L Q)
   (LOOP
      (SETQ L (CDR L))
      (WHILE L)
      (GPLOT 5
         (PLUS X (TIMES A (CAAR L)) (TIMES B (CDAR L)))
         (PLUS Y (TIMES C (CAAR L)) (TIMES D (CDAR L))))))

; Draw a shape, a list of (x . y) points round (0 . 0),
; turned through A degrees and moved to (CX, CY)
(DEFUN DRAW-SHAPE (PTS CX CY A (S) (C) (P))
   (SETQ S (SIN A))
   (SETQ C (COS A))
   (SETQ P (CAR PTS))
   (GPLOT 4 (TURN-X P) (TURN-Y P))
   (LOOP
      (SETQ PTS (CDR PTS))
      (WHILE PTS)
      (GPLOT 5 (TURN-X (CAR PTS)) (TURN-Y (CAR PTS))))
   (GPLOT 5 (TURN-X P) (TURN-Y P)))

(DEFUN TURN-X (P)
   (PLUS CX (DIFFERENCE (SMUL (CAR P) C) (SMUL (CDR P) S))))

(DEFUN TURN-Y (P)
   (PLUS CY (PLUS (SMUL (CAR P) S) (SMUL (CDR P) C))))

(SETQ SQUARE '((-200 . -200) (200 . -200) (200 . 200) (-200 . 200)))

(SETQ ARROW '((0 . 300) (150 . 0) (50 . 0) (50 . -300)
              (-50 . -300) (-50 . 0) (-150 . 0)))

; A rosette: the shape drawn at every STEP degrees, on a clear
; screen
(DEFUN ROSETTE (PTS STEP (A))
   (VDU 12)
   (SETQ A 0)
   (LOOP
      (UNTIL (NOT (LESSP A 360)))
      (DRAW-SHAPE PTS 640 512 A)
      (SETQ A (PLUS A STEP))))

; Spin a shape: draw it in exclusive-or, then draw it again to
; rub it out, turning it STEP degrees each time.  It clears the
; screen first: in exclusive-or, lines left from an earlier
; picture would leave gaps where they cross
(DEFUN SPIN (PTS STEP N (A))
   (VDU 12)
   (VDU 18 3 1)
   (SETQ A 0)
   (LOOP
      (UNTIL (ZEROP N))
      (DRAW-SHAPE PTS 640 512 A)
      (DRAW-SHAPE PTS 640 512 A)
      (SETQ A (PLUS A STEP))
      (SETQ N (SUB1 N)))
   (VDU 18 0 1))
```

## 23.17 A spinning cube: CUBE

The shapes of section 23.16 are flat: they turn in the plane of the screen. This section draws a solid, a wire cube that turns round its upright axis while tipped towards the viewer, and redraws it fast enough to watch it spin. It is a small program, kept on the disc in the file `CUBE`, and it needs nothing else loaded. It also brings together most of what LISP 6.00 adds: comments, macros with parameter lists and default values, the read macros `~`, `,` and `,@`, `GENSYM`, and the built-in `APPEND`. The file can be loaded with

```lisp
(* 'EXEC! CUBE)
```

Then, on a Model B,

```lisp
(MODE 4)
(SPIN-CUBE 60)
```

turns the cube once round in 60 pictures, 6 degrees apart. On a Master use `(MODE 129)` instead, as in section 23.16. `(SPIN-CUBE 30 2)` turns it in steps of 12 degrees, twice as fast but less smoothly.

### A cube on a flat screen

The cube is centred on the point (640, 512) in the middle of the screen. Each of its eight corners lies a distance `S` either way along each of the cube's own three axes: *x* across, *y* up and *z* towards the viewer. The corners are numbered from 0 to 7, so that the three bits of the number say where the corner is: bit 0 for *x*, bit 1 for *y* and bit 2 for *z*, with 0 meaning −`S` and 1 meaning +`S`. Corner 0 is at the bottom left at the back, corner 7 at the top right at the front, and two corners are joined by an edge when their numbers differ in a single bit.

The screen has only two directions, so the cube's depth must be lost somehow. This program simply leaves it out: each point is drawn where it would be seen from a great distance, so that the far side of the cube looks the same size as the near side. Engineers' drawings are made the same way. What matters, then, is where each of the cube's axes points on the screen. When the cube has turned through an angle *a* about its upright axis, and is then tipped through an angle *t* towards the viewer, an axis of length `S` points

- along *x*: `S` × (cos *a*,  sin *a* sin *t*)
- along *y*: `S` × (0,  cos *t*)
- along *z*: `S` × (sin *a*,  −cos *a* sin *t*)

across and up the screen. The tip is fixed at 20 degrees, so its sine and cosine are worked out once:

```lisp
(SETQ TIP-S 34)
(SETQ TIP-C 94)
```

These are percentages: 34 stands for 0.34, the sine of 20 degrees.

### Sines in steps of 6 degrees

Section 23.16 kept sines at a scale of 10000 and worked them out for any angle. A spinning cube needs less: it turns by the same amount between pictures, and a picture on the screen is too small for four decimal places to show. `CUBE` therefore keeps the sines of 0, 6, 12 … 354 degrees as whole percentages:

```lisp
(SETQ SINES '(0 10 21 31 41 50 59 67 74 81 87 91 95 98 99
   100 99 98 95 91 87 81 74 67 59 50 41 31 21 10
   0 -10 -21 -31 -41 -50 -59 -67 -74 -81 -87 -91 -95 -98 -99
   -100 -99 -98 -95 -91 -87 -81 -74 -67 -59 -50 -41 -31 -21 -10))
```

Two variables, `SL` and `CL`, point into this list. `(CAR SL)` is the sine of the angle reached so far. The cosine of an angle is the sine of an angle 90 degrees further on, so `CL` is kept 15 places ahead of `SL`, and `(CAR CL)` is the cosine. Turning the cube is then a matter of moving both a step along the list, and starting again at the front when the end is reached:

```lisp
(DEFUN SKIP (L N)
   (LOOP
      (UNTIL (ZEROP N) L)
      (SETQ L (COND ((NULL (CDR L)) SINES) (T (CDR L))))
      (SETQ N (SUB1 N))))
```

`(SKIP L N)` gives the list `L` moved `N` places on. To make it read naturally it is wrapped in a macro with a default value:

```lisp
(DEFMACRO TURN (V (N . 1))
   (LIST 'SETQ V (LIST 'SKIP V N)))
```

`(TURN SL)` expands to `(SETQ SL (SKIP SL 1))`, and `(TURN SL 3)` to `(SETQ SL (SKIP SL 3))`. The expansion could have been written as the template `~(SETQ ,V (SKIP ,V ,N))`, but it is not, for a reason worth knowing. LISP expands a macro every time the call is evaluated, and the read macro `~` stands for a call of `QUASIQUOTE`, which works through the template to build the expansion. `TURN` is used twice in every picture, and with the template ten pictures took 7.6 seconds instead of 6.3. Building the expansion directly with `LIST` does the same job with less work. In a macro that is expanded only once, such as the two below, a template is clearer and costs nothing that matters.

### Two control structures

The cube is made to spin in the same way as the arrow of section 23.16: by drawing it in exclusive-or, so that drawing it a second time rubs it out. The `VDU 18` commands that switch exclusive-or on and off are put round the drawing by a macro:

```lisp
(DEFMACRO WITH-XOR L
   ~(PROGN (VDU 18 3 1) ,@L (VDU 18 0 1)))
```

`(WITH-XOR (DRAW-IT) (DRAW-IT))` expands to `(PROGN (VDU 18 3 1) (DRAW-IT) (DRAW-IT) (VDU 18 0 1))`: the parameter `L` holds the whole list of actions, and `,@` splices them in. The pictures are counted by another macro, which works like the `FOR` of section 23.13:

```lisp
(DEFMACRO REPEAT L
   (REPEAT-EXPANSION (CAR L) (CDR L)))
```

```lisp
(DEFUN REPEAT-EXPANSION (COUNT BODY (G))
   (SETQ G (GENSYM))
   ~((LAMBDA (,G)
        (LOOP
           (UNTIL (ZEROP ,G))
           ,@BODY
           (SETQ ,G (SUB1 ,G))))
     ,COUNT))
```

`(REPEAT 3 (PRINT 'HELLO))` prints `HELLO` three times. The counter is a variable made by `GENSYM`, such as `G0001`, so that it cannot be confused with a variable of the same name in the actions being repeated.

### Points on the screen

A point on the screen is a dotted pair (*x* . *y*), and two functions add and subtract them:

```lisp
(DEFUN ADD (P Q)
   (CONS (PLUS (CAR P) (CAR Q)) (PLUS (CDR P) (CDR Q))))
```

```lisp
(DEFUN SUB (P Q)
   (CONS (DIFFERENCE (CAR P) (CAR Q)) (DIFFERENCE (CDR P) (CDR Q))))
```

Plotting a point needs `VDU 25`, as `GPLOT` did in section 23.16:

```lisp
(DEFUN PLOT (K P)
   (VDU 25 K (CAR P) (QUOTIENT (CAR P) 256) (CDR P) (QUOTIENT (CDR P) 256)))
```

`GPLOT` took away the low byte before dividing by 256, so that negative coordinates worked. The corners of the cube are always on the screen, so their coordinates are never negative, and plain `QUOTIENT` gives the high byte. `VDU` sends only the low byte of each number, so the coordinate itself serves as its own low byte. `PLOT` has the same name as the function in `GRAPH` (section 23.9 of the book), so the two files should not be loaded together.

### Finding the corners

With the three axes worked out as on-screen steps, every corner can be reached from corner 0 by adding steps along them. `CORNERS` finds all eight for a cube of half-width `S`, using the sine `SA` and cosine `CA` of its turn:

```lisp
(SETQ CENTRE '(640 . 512))
```

```lisp
(DEFUN CORNERS (S (HX) (HY) (HZ) (P) (DX) (DY))
   (SETQ HX (CONS (QUOTIENT (TIMES S CA) 100)
                  (QUOTIENT (TIMES (QUOTIENT (TIMES S SA) 100) TIP-S) 100)))
   (SETQ HY (CONS 0 (QUOTIENT (TIMES S TIP-C) 100)))
   (SETQ HZ (CONS (QUOTIENT (TIMES S SA) 100)
                  (MINUS (QUOTIENT (TIMES (QUOTIENT (TIMES S CA) 100) TIP-S) 100))))
   (SETQ P (SUB (SUB (SUB CENTRE HX) HY) HZ))
   (SETQ DX (ADD HX HX))
   (SETQ DY (ADD HY HY))
   (APPEND (FACE P) (FACE (ADD P (ADD HZ HZ)))))
```

```lisp
(DEFUN FACE (P)
   (LIST P (ADD P DX) (ADD P DY) (ADD (ADD P DX) DY)))
```

`HX`, `HY` and `HZ` are the three axes of length `S` as on-screen steps, following the formulas above, with each product divided by 100 to undo the percentages. `S` is 200, so no product is larger than 200 × 100 = 20000, well inside the range of whole numbers. Corner 0, `P`, lies one step back along each axis from the centre. `DX` and `DY` are whole edges. `FACE` gives the four corners of a face, in the order of their numbers: 0, 1 (along *x*), 2 (along *y*) and 3 (along both). The back face starts at corner 0 and the front face at corner 4, a whole edge along *z*, and `APPEND` joins the two lists of four into the list of eight. `FACE` uses `DX` and `DY` from `CORNERS`, through dynamic binding, as `ARC` did in section 23.16.

### Drawing the edges

The cube has 12 edges. Drawing each with a move and a line would take 24 plots, but many edges can be drawn one after another without lifting the pen:

```lisp
(DEFUN DRAW-CUBE (P0 P1 P2 P3 P4 P5 P6 P7)
   (PLOT 4 P0) (PLOT 13 P1) (PLOT 13 P3) (PLOT 13 P2) (PLOT 13 P0)
   (PLOT 13 P4) (PLOT 13 P5) (PLOT 13 P7) (PLOT 13 P6) (PLOT 13 P4)
   (PLOT 4 P1) (PLOT 13 P5)
   (PLOT 4 P3) (PLOT 13 P7)
   (PLOT 4 P2) (PLOT 13 P6))
```

The path goes round the back face (0, 1, 3, 2), forward along the edge from 0 to 4, round the front face (4, 5, 7, 6), and then picks up the three edges left over with a move and a line each: 16 plots in all. A path round all 12 edges without lifting the pen is impossible, since three edges meet at every corner.

`PLOT 13` draws a line like `PLOT 5`, but leaves out its last point. In exclusive-or this matters: where two lines of the path meet, `PLOT 5` would plot the corner twice, and so rub it out again, leaving a gap at every corner. `DRAW-CUBE` takes the corners as eight separate arguments, so it is called with `APPLY`: `(APPLY DRAW-CUBE (CORNERS 200))`.

### Spinning the cube

```lisp
(DEFUN SPIN-CUBE (FRAMES (STEP . 1) (SL) (CL) (SA) (CA) (OLD) (NEW))
   (SETQ SL SINES)
   (SETQ CL (SKIP SINES 15))
   (VDU 12)
   (WITH-XOR
      (REPEAT FRAMES
         (SETQ SA (CAR SL))
         (SETQ CA (CAR CL))
         (SETQ NEW (CORNERS 200))
         (COND (OLD (APPLY DRAW-CUBE OLD)))
         (APPLY DRAW-CUBE NEW)
         (SETQ OLD NEW)
         (TURN SL STEP)
         (TURN CL STEP)))
   'DONE)
```

`STEP` has the default value 1, so that `(SPIN-CUBE 60)` turns the cube 6 degrees at a time. Like `SPIN`, `SPIN-CUBE` clears the screen first with `(VDU 12)`, so that the cube never has to cross lines left from an earlier drawing.

The order of the work in each picture is chosen to reduce flicker. The new corners are worked out while the old cube is still on the screen. Only then is the old cube rubbed out, by drawing it again from the corners kept in `OLD`, and the new one drawn straight away. The first time round, `OLD` is `NIL` and there is nothing to rub out. The last cube is left on the screen.

### How fast is it?

On a Model B each picture takes about 0.6 seconds, so a whole turn of 60 pictures takes about 35 seconds. About 0.1 seconds of each picture goes in `CORNERS`, and about 0.2 seconds in each of the two calls of `DRAW-CUBE`: the drawing costs more than the arithmetic. The rest goes in collecting garbage and in the loop itself.

A first version of this program was ten times slower, at about 6 seconds a picture. It drew a second, smaller cube inside the first, turned all 16 corners one by one through two angles, using the general `SIN` and `COS` of section 23.16, and plotted through `GPLOT`, which uses `HIGH-BYTE`. Every one of those choices was reasonable on its own, and every one cost time that a picture on the screen did not need. The lesson is the usual one: measure with `RESET` and `TIME`, as in section 23.16, before guessing where the time goes.

### Points to remember

- A solid can be drawn by working out where its axes point on the screen, and reaching every corner by adding steps along them.
- When a quantity only ever changes by a fixed step, a table of its values, walked one entry at a time, replaces all calculation.
- A macro is expanded every time it is used. One used inside a loop is better written with `LIST` and `CONS` than with a `~` template, which is worked out afresh each time, or else expanded once with `INLINE`, as in [section 23.19](#2319-faster-programs-with-macros-inline).
- In exclusive-or, every point must be plotted the same number of times in each drawing. Leaving out the last point of each line, with `PLOT 13`, stops the corners being rubbed out.
- `APPLY` passes a list as separate arguments, so a function such as `DRAW-CUBE` can name each of its eight points.

### Suggestions for further work

- Make the cube tumble, by turning it about a second axis as well. The steps along the axes then need two sines and two cosines; keep a second pair of pointers into `SINES`.
- Add perspective, so that the near face looks larger than the far one, by scaling each corner according to how near it is. Watch for overflow.
- Draw other solids in the same way: a pyramid, with five corners and eight edges, or an octahedron, with six corners at a distance `S` along each axis.
- Write a function that works out a path through the edges of any solid, given a list of its edges as dotted pairs of corner numbers, and use it in place of `DRAW-CUBE`.
- Use `TIME` to measure how much of each picture goes in `PLOT`, and try sending all 16 plots of a cube in fewer calls of `VDU`.

### The complete listing

The file `CUBE` contains the definitions exactly as given above, with comments:

```lisp
; CUBE - a spinning wire cube, LISP 6.00
; Needs nothing else loaded.
;
;   (MODE 4)           on a Model B  (on a Master: (MODE 129))
;   (SPIN-CUBE 60)     60 pictures, 6 degrees apart: one whole turn
;   (SPIN-CUBE 30 2)   30 pictures, 12 degrees apart
;
; It shows what 6.00 adds: comments, the ~ , ,@ read macros,
; DEFMACRO with parameter lists and defaults, GENSYM, and the
; built-in APPEND.

; Sines of 0, 6, 12 ... 354 degrees, as whole percentages
(SETQ SINES '(0 10 21 31 41 50 59 67 74 81 87 91 95 98 99
   100 99 98 95 91 87 81 74 67 59 50 41 31 21 10
   0 -10 -21 -31 -41 -50 -59 -67 -74 -81 -87 -91 -95 -98 -99
   -100 -99 -98 -95 -91 -87 -81 -74 -67 -59 -50 -41 -31 -21 -10))

; The cube is tipped 20 degrees towards us: these are the sine
; and cosine of 20 degrees, as percentages
(SETQ TIP-S 34)
(SETQ TIP-C 94)

(SETQ CENTRE '(640 . 512))

; ---- Four small macros ----

; (TURN place) moves place one step on round the table of sines,
; and (TURN place 3) three steps.  After the last sine it starts
; again from the first.  A macro is expanded every time it is
; used, and TURN is used twice a picture, so it builds its
; expansion with LIST: a ~ template would be worked out afresh
; each time.  WITH-XOR and REPEAT below are expanded only once.
(DEFMACRO TURN (V (N . 1))
   (LIST 'SETQ V (LIST 'SKIP V N)))

(DEFUN SKIP (L N)
   (LOOP
      (UNTIL (ZEROP N) L)
      (SETQ L (COND ((NULL (CDR L)) SINES) (T (CDR L))))
      (SETQ N (SUB1 N))))

; (WITH-XOR action ...) plots in exclusive-or while the actions
; run, so plotting a line twice rubs it out.  Then it puts the
; plotting back to normal.
(DEFMACRO WITH-XOR L
   ~(PROGN (VDU 18 3 1) ,@L (VDU 18 0 1)))

; (REPEAT n action ...) does the actions n times.  The counter
; is a GENSYM, so it can't clash with the user's variables.
(DEFMACRO REPEAT L
   (REPEAT-EXPANSION (CAR L) (CDR L)))

(DEFUN REPEAT-EXPANSION (COUNT BODY (G))
   (SETQ G (GENSYM))
   ~((LAMBDA (,G)
        (LOOP
           (UNTIL (ZEROP ,G))
           ,@BODY
           (SETQ ,G (SUB1 ,G))))
     ,COUNT))

; ---- Points on the screen, as (x . y) ----

(DEFUN ADD (P Q)
   (CONS (PLUS (CAR P) (CAR Q)) (PLUS (CDR P) (CDR Q))))

(DEFUN SUB (P Q)
   (CONS (DIFFERENCE (CAR P) (CAR Q)) (DIFFERENCE (CDR P) (CDR Q))))

; (PLOT k point) is BASIC's PLOT k,x,y.  VDU sends the low byte
; of each number, so x and x/256 give the two bytes of x.
(DEFUN PLOT (K P)
   (VDU 25 K (CAR P) (QUOTIENT (CAR P) 256) (CDR P) (QUOTIENT (CDR P) 256)))

; ---- The cube ----

; The 8 corners of a cube of half-width S, turned so that SA and
; CA are the sine and cosine of its turn, as percentages.
; HX, HY and HZ are where the cube's own x, y and z axes point on
; the screen, each S long.  Corner number i is at -S or +S along
; each axis as bit 0 (x), bit 1 (y) and bit 2 (z) of i is 0 or 1.
(DEFUN CORNERS (S (HX) (HY) (HZ) (P) (DX) (DY))
   (SETQ HX (CONS (QUOTIENT (TIMES S CA) 100)
                  (QUOTIENT (TIMES (QUOTIENT (TIMES S SA) 100) TIP-S) 100)))
   (SETQ HY (CONS 0 (QUOTIENT (TIMES S TIP-C) 100)))
   (SETQ HZ (CONS (QUOTIENT (TIMES S SA) 100)
                  (MINUS (QUOTIENT (TIMES (QUOTIENT (TIMES S CA) 100) TIP-S) 100))))
   (SETQ P (SUB (SUB (SUB CENTRE HX) HY) HZ))
   (SETQ DX (ADD HX HX))
   (SETQ DY (ADD HY HY))
   (APPEND (FACE P) (FACE (ADD P (ADD HZ HZ)))))

; The four corners of a face, starting at its corner P
(DEFUN FACE (P)
   (LIST P (ADD P DX) (ADD P DY) (ADD (ADD P DX) DY)))

; Draw all 12 edges in one pen path: 4 moves, and 13 draws a line
; without its last point, so that in exclusive-or the corners
; where lines meet aren't rubbed out.
(DEFUN DRAW-CUBE (P0 P1 P2 P3 P4 P5 P6 P7)
   (PLOT 4 P0) (PLOT 13 P1) (PLOT 13 P3) (PLOT 13 P2) (PLOT 13 P0)
   (PLOT 13 P4) (PLOT 13 P5) (PLOT 13 P7) (PLOT 13 P6) (PLOT 13 P4)
   (PLOT 4 P1) (PLOT 13 P5)
   (PLOT 4 P3) (PLOT 13 P7)
   (PLOT 4 P2) (PLOT 13 P6))

; Spin the cube for FRAMES pictures, turning STEP times 6 degrees
; a picture.  Each picture is worked out while the old one is
; still on the screen; then the old one is rubbed out and the
; new one drawn.  The cosine is the sine 90 degrees (15 steps) on.
; The screen is cleared first, as in SPIN.
(DEFUN SPIN-CUBE (FRAMES (STEP . 1) (SL) (CL) (SA) (CA) (OLD) (NEW))
   (SETQ SL SINES)
   (SETQ CL (SKIP SINES 15))
   (VDU 12)
   (WITH-XOR
      (REPEAT FRAMES
         (SETQ SA (CAR SL))
         (SETQ CA (CAR CL))
         (SETQ NEW (CORNERS 200))
         (COND (OLD (APPLY DRAW-CUBE OLD)))
         (APPLY DRAW-CUBE NEW)
         (SETQ OLD NEW)
         (TURN SL STEP)
         (TURN CL STEP)))
   'DONE)
```

## 23.18 Random numbers: RANDOM

The programs so far have done exactly the same thing every time they were run. LISP 6.00 has a function that changes this: `RANDOM` gives numbers that cannot be predicted, for games, simulations and pictures. It is built into LISP, so it needs no file and no extra hardware. The examples in this section are kept on the disc in the file `CHANCE`, which can be loaded with

```lisp
(* 'EXEC! CHANCE)
```

### Dice

`RANDOM` takes a number *n*, and gives one of the *n* numbers from 0 to *n* − 1, each as likely as the others. `(RANDOM 2)` is 0 or 1, like the toss of a coin. The numbers on a die start from 1 instead of 0, so 1 has to be added:

```lisp
(DEFUN DIE () (ADD1 (RANDOM 6)))
```

`(LIST (DIE) (DIE) (DIE) (DIE) (DIE))` might give `(2 1 4 5 4)`. More generally, a number from `LO` to `HI` is found by counting how many numbers there are to choose from:

```lisp
(DEFUN BETWEEN (LO HI)
   (PLUS LO (RANDOM (ADD1 (DIFFERENCE HI LO)))))
```

`(BETWEEN -10 10)` chooses from 21 numbers. The largest *n* that `RANDOM` accepts is 32767, and `(RANDOM 0)` gives an error, since there is nothing to choose from.

Is the die a fair one? `TALLY` throws it `N` times, and counts how often each number comes up:

```lisp
(DEFUN TALLY (N (L))
   (SETQ L (LIST 0 0 0 0 0 0))
   (LOOP
      (UNTIL (ZEROP N) L)
      (BUMP (NTH-TAIL L (RANDOM 6)))
      (SETQ N (SUB1 N))))
```

```lisp
(DEFUN BUMP (L) (RPLACA L (ADD1 (CAR L))))
```

```lisp
(DEFUN NTH-TAIL (L N)
   (LOOP
      (UNTIL (ZEROP N) L)
      (SETQ L (CDR L))
      (SETQ N (SUB1 N))))
```

The six counts are kept in a list. `NTH-TAIL` steps along it to a random place, and `BUMP` uses `RPLACA` to change the count that it finds there. Since `RPLACA` alters the list itself, `TALLY` must start by making a new one with `LIST`. If it started with the quoted list `'(0 0 0 0 0 0)`, the counts would be stored in the definition of `TALLY`, and the next call would carry on from them.

`(TALLY 600)` gave `(104 98 95 109 112 82)` on one occasion and `(99 94 106 99 110 92)` on another. The counts should be near 100, but it would be suspicious if they were all exactly 100: differences of 10 or so are what chance produces.

### Choosing from a list

A LISP program more often wants a random *thing* than a random number. `PICK` gives a random member of a list, using `NTH-TAIL` again, and `SIZE` to count the members:

```lisp
(DEFUN PICK (L) (CAR (NTH-TAIL L (RANDOM (SIZE L)))))
```

```lisp
(DEFUN SIZE (L (N . 0))
   (LOOP
      (WHILE L N)
      (SETQ N (ADD1 N))
      (SETQ L (CDR L))))
```

With a few words to choose from, and a quasiquoted template as in section 23.13, this is enough to make the computer talk:

```lisp
(SETQ NOUNS '(DOG ROBOT TEACHER PARROT))
(SETQ VERBS '(CHASES ADMIRES PAINTS))
```

```lisp
(DEFUN SENTENCE ()
   ~(THE ,(PICK NOUNS) ,(PICK VERBS) THE ,(PICK NOUNS)))
```

`(SENTENCE)` may give `(THE PARROT ADMIRES THE TEACHER)`, or `(THE DOG CHASES THE DOG)`.

### Where the numbers come from

A computer cannot throw dice. `RANDOM` keeps a number of 16 bits, and scrambles it each time by shifting its bits along and feeding some of them back in. On its own, such a scheme gives the same series after every start. `RANDOM` therefore also mixes in the computer's clock, which counts hundredths of a second, so the series depends on exactly when each number was asked for. The price is that a series cannot be repeated on purpose. A program that needs the same "random" numbers twice should keep them in a list.

### Points to remember

- `(RANDOM n)` gives a number from 0 to *n* − 1. Add 1 for a die.
- *n* can be from 1 to 32767.
- A series of random numbers cannot be repeated. Keep the numbers in a list if they are needed again.
- `RPLACA` changes the list it is given, so give it a list made with `LIST` or `CONS`, not a quoted one.

### Suggestions for further work

1. Throw two dice at a time, and count how often each total from 2 to 12 comes up. Why is 7 the commonest?
2. Write `SHUFFLE`, which puts the members of a list in a random order, and use it to deal hands of cards.
3. Make `SENTENCE` choose at random between several kinds of sentence, some of which contain other sentences.

### The complete listing

```lisp
; CHANCE - dice, choices and sentences with RANDOM, for LISP 6.00
; See section 23.18 of the addendum.

; A throw of a die
(DEFUN DIE () (ADD1 (RANDOM 6)))

; A random number from LO to HI
(DEFUN BETWEEN (LO HI)
   (PLUS LO (RANDOM (ADD1 (DIFFERENCE HI LO)))))

; Throw a die N times, and count how often each number comes up
(DEFUN TALLY (N (L))
   (SETQ L (LIST 0 0 0 0 0 0))
   (LOOP
      (UNTIL (ZEROP N) L)
      (BUMP (NTH-TAIL L (RANDOM 6)))
      (SETQ N (SUB1 N))))

(DEFUN BUMP (L) (RPLACA L (ADD1 (CAR L))))

; The list L without its first N members
(DEFUN NTH-TAIL (L N)
   (LOOP
      (UNTIL (ZEROP N) L)
      (SETQ L (CDR L))
      (SETQ N (SUB1 N))))

; A random member of the list L
(DEFUN PICK (L) (CAR (NTH-TAIL L (RANDOM (SIZE L)))))

(DEFUN SIZE (L (N . 0))
   (LOOP
      (WHILE L N)
      (SETQ N (ADD1 N))
      (SETQ L (CDR L))))

(SETQ NOUNS '(DOG ROBOT TEACHER PARROT))
(SETQ VERBS '(CHASES ADMIRES PAINTS))

(DEFUN SENTENCE ()
   ~(THE ,(PICK NOUNS) ,(PICK VERBS) THE ,(PICK NOUNS)))
```

## 23.19 Faster programs with macros: INLINE

Can macros make the programs of this chapter faster, or smaller? This section tries it out on them. The short answer is that macros used in the ordinary way make a program much slower, but that macros expanded only *once* can make some programs a good deal faster. `ROUTE` then takes about a third less time, and the examples of section 23.13 run 4 to 12 times as fast. Little memory is to be saved.

### Small functions with good names

`ROUTE`, from section 23.7 of the book, keeps its heap in lists, and takes them apart with functions such as

```lisp
(DEFUN LEFT-SUBHEAP (HEAP) (CADR HEAP))
```

This is good style: the rest of the program need not know how a heap is stored, and `(LEFT-SUBHEAP HEAP)` says what is meant. But LISP has to call a function, with everything that goes with it, only to do a `CADR`. In a search for a route this happens hundreds of times.

A macro could put the `CADR` straight into the program, and leave nothing to call:

```lisp
(DEFMACRO LEFT-SUBHEAP (HEAP) ~(CADR ,HEAP))
```

However, LISP expands a macro every time it meets the call, and working out a `~` template takes far longer than calling a small function. With its six smallest functions changed into macros in this way, `(FIND-ROUTE 'CAMBRIDGE 'OXFORD)` on a Model B goes from 1.6 seconds to 34.

### Expanding once

The expansion of `(LEFT-SUBHEAP HEAP)` is `(CADR HEAP)` every time, so it need only be worked out once. A function definition is a list like any other. A program can therefore go through it, and put the expansion of each macro call in place of the call:

```lisp
(DEFUN EXPAND-ALL (X) (COND
   ((ATOM X) X)
   ((OR (EQ (CAR X) 'QUOTE) (EQ (CAR X) 'QUASIQUOTE)) X)
   ((AND (CHARP (CAR X)) (MACROP (EVAL (CAR X))))
      (EXPAND-ALL (EXPANSION (EVAL (CAR X)) (CDR X))))
   (T (EXPAND-ITEMS X))))

(DEFUN EXPAND-ITEMS (X) (COND
   ((ATOM X) X)
   (T (CONS (EXPAND-ALL (CAR X)) (EXPAND-ITEMS (CDR X))))))
```

Each of these two functions calls the other. `EXPAND-ITEMS` gives every item of a list to `EXPAND-ALL`, which passes on atoms and quoted expressions as they are. If an expression starts with the name of a macro, `EXPANSION` works out what the macro makes of its arguments. The result may contain macro calls as well, so it goes through `EXPAND-ALL` again. `MACROP` and `EXPANSION` are the same as in `UTILS`.

`INLINE` does this for each function it is given, without evaluating the names:

```lisp
(DEFUN INLINE NAMES
   (MAPC
      '(LAMBDA (NAME)
         (SET NAME (EXPAND-ITEMS (EVAL NAME)))
         NAME)
      NAMES))
```

### A small example: ARITH

Load `ARITH` and `INLINE`, and define its three small functions again as macros:

```lisp
(DEFMACRO OPERATOR-PART (E) ~(CAR ,E))
(DEFMACRO ARG-1-PART (E) ~(CADR ,E))
(DEFMACRO ARG-2-PART (E) ~(CADDR ,E))
(INLINE EVALUATE)
```

`EVALUATE` is now

```lisp
(LAMBDA (EXPRESSION) (COND
   ((NUMBERP EXPRESSION) EXPRESSION)
   (T (EVALUATE-COMPOUND-EXPRESSION
      (CAR EXPRESSION)
      (CADR EXPRESSION)
      (CADDR EXPRESSION)))))
```

It gives the same answers in about 15% less time. The program as it was typed in keeps its clear names; only the copy in memory has lost them.

### A faster ROUTE

The file `INLINE` contains a function that does the same for `ROUTE`. It makes macros of `NEW-NODE`, `GET-ITEM`, `LEFT-SUBHEAP`, `RIGHT-SUBHEAP`, `REPLACE-ITEM` and `IS-SMALLER`, expands them in the nine functions that use them, and then throws them away:

```lisp
(* 'EXEC! ROUTE)
(* 'EXEC! INLINE)
(FAST-ROUTE)
(FIND-ROUTE 'CAMBRIDGE 'OXFORD)
```

`(FAST-ROUTE)` itself takes about 6 seconds on a Model B, once. After that, every search is faster:

| Search | Model B: before | After | Second processor: before | After |
|---|---|---|---|---|
| Cambridge to Oxford | 1.62 s | 1.06 s | 1.03 s | 0.67 s |
| Oxford to Cambridge | 1.82 s | 1.15 s | 1.16 s | 0.73 s |
| London to Bedford | 1.67 s | 1.07 s | 1.07 s | 0.67 s |

### Loops with FOR

`PRIMES` and `TABLE`, from section 23.13, use the macros `FOR`, `UNLESS`, `PUSH` and `WHEN` inside loops, so they gain the most. Load `MACROS` and `INLINE`, and type

```lisp
(INLINE PRIMES TABLE)
```

| Call | Model B: before | After | Second processor: before | After |
|---|---|---|---|---|
| `(PRIMES 60)` | 8.2 s | 2.0 s | 5.3 s | 1.3 s |
| `(TABLE 6)` | 4.1 s | 0.35 s | 2.6 s | 0.20 s |

There is no longer any reason to write out such a loop by hand to make it fast.

### Where it does not help

The same was tried with other programs of this chapter. These are times on a Model B, without garbage collection; the last column is the memory that the program then takes, compared with before.

| Program | Made into macros | Before | After | Extra memory |
|---|---|---|---|---|
| `CUBE`: 10 pictures | `PLOT` | 5.2 s | 4.5 s | 1,600 bytes |
| `PRETTY`: printing a function | `QUOTEP`, `WILL-FIT`, `WIDTH-OF-ATOM` | 2.03 s | 1.97 s | 200 bytes |
| `SORT`: 16 words | `MAKE-NODE` and the parts of a node | 11.2 s | 10.9 s | none |
| `SHAPES`: 3 arrows | `HIGH-BYTE`, `TURN-X`, `TURN-Y` | 2.4 s | 2.4 s | 370 bytes |

`CUBE` is a choice between speed and memory. `DRAW-CUBE` calls `PLOT` 16 times, so it gets 16 copies of the expansion: the cube turns 14% faster, but takes 1,600 bytes more. In the other three the small functions account for little of the time. `SORT`, for example, spends nearly all of it in `EXPLODE` and `ORDINAL`, comparing words letter by letter. Both of its times were taken with `INLINE` loaded. The more names LISP knows, the longer `EXPLODE` takes, so just loading `INLINE` makes `SORT` slower: without it, or once it has been removed with `FORGET`, the 16 words take 9.3 seconds.

`BIG`, `GRAPH`, `PARSER` and `CODEGEN` were not tried. They have no small functions of this kind that are called often enough to matter. `ANIMALS` and `ADVENT` spend their time waiting for the player.

### Memory

Expanding a program does not make it much smaller. In `ROUTE` the memory of the six small functions comes free, but the program is only as large as before, as `CADR` and `HEAP` take as much room in a list as `LEFT-SUBHEAP` and `HEAP`, and some of the expansions are longer than the calls.

What can be saved is the macros themselves, once they have been expanded everywhere. `FORGET` sets names to NIL, so that the garbage collector can reclaim their definitions:

```lisp
(INLINE PRIMES TABLE)
(FORGET WHEN UNLESS PUSH SWAP FOR FOR-EXPANSION EXPAND)
```

`PRIMES` and `TABLE` still work, and once `INLINE` has gone as well there are about 700 bytes more free than with `MACROS` alone. `INLINE` takes about 2,000 bytes while it is loaded. When it has done its work, it can be removed too:

```lisp
(FORGET FAST-ROUTE INLINE EXPAND-ALL EXPAND-ITEMS MACROP EXPANSION)
```

Leave out `MACROP` and `EXPANSION` if `UTILS` is loaded, as `TRACE` needs them.

### Points to remember

- Do not change a small function into a macro without also using `INLINE`: the program becomes many times slower.
- It is worth doing for small functions that are called very often, and for macros used in loops. Measure with `RESET` and `TIME` before and after.
- A macro copies its arguments into the expansion. If a parameter is used twice in the template, as `P` is in a macro for `PLOT`, its argument is evaluated twice. That is slow if the argument is a calculation, and wrong if it changes something.
- `INLINE` changes only the functions it is given. If a macro is changed later, load those functions again and use `INLINE` again.
- `INLINE` takes any list that starts with the name of a macro for a call of it, unless it is quoted. So do not use the name of a macro for a parameter, or as the test of a `COND` clause.
- A macro whose expansion contains a call of itself would be expanded for ever.
- `INLINE` leaves quoted expressions alone, including a `'(LAMBDA …)` handed to `MAPC`. Macros in there are expanded at every call, as usual.

### Suggestions for further work

1. Write `FAST-CUBE`, which does for `CUBE` what `FAST-ROUTE` does for `ROUTE`, and time `(SPIN-CUBE 10)` before and after.
2. `QQ_` turns a `~` template into the code that builds it. Make `EXPAND-ALL` use it to replace `(QUASIQUOTE …)`, and measure what this does for the macros themselves.
3. Write `DEFUN-FAST`, a macro that defines a function in the same way as `DEFUN`, and expands the macros in it straight away.

### The complete listing

```lisp
; INLINE - expanding macros once, instead of at every call
; See section 23.19 of the addendum.  Needs LISP 6.00.
;
; (INLINE name ...) puts the expansion of every macro call into the
; functions named.  Try, after loading ROUTE and this file:
;   (FAST-ROUTE)
;   (FIND-ROUTE 'CAMBRIDGE 'OXFORD)

; Redefine each function.  The value is the list of names
(DEFUN INLINE NAMES
   (MAPC
      '(LAMBDA (NAME)
         (SET NAME (EXPAND-ITEMS (EVAL NAME)))
         NAME)
      NAMES))

; A copy of the expression X with its macro calls expanded.  An
; expansion can contain macro calls too, so it is looked at again.
; What is quoted is left alone
(DEFUN EXPAND-ALL (X) (COND
   ((ATOM X) X)
   ((OR (EQ (CAR X) 'QUOTE) (EQ (CAR X) 'QUASIQUOTE)) X)
   ((AND (CHARP (CAR X)) (MACROP (EVAL (CAR X))))
      (EXPAND-ALL (EXPANSION (EVAL (CAR X)) (CDR X))))
   (T (EXPAND-ITEMS X))))

; The same for each item of a list
(DEFUN EXPAND-ITEMS (X) (COND
   ((ATOM X) X)
   (T (CONS (EXPAND-ALL (CAR X)) (EXPAND-ITEMS (CDR X))))))

; These two are also in UTILS.  Is it a macro?
(DEFUN MACROP (FN) (AND
   (NOT (ATOM FN))
   (EQ (CAR FN) 'MACRO)))

; What the macro M makes of the arguments ARGS
(DEFUN EXPANSION (M ARGS)
   (SETQ M (CONS 'LAMBDA (CDR M)))
   (COND
      ((ATOM (CADR M)) (EVAL (CONS M ARGS)))
      (T (APPLY M ARGS))))

; (FORGET name ...) frees the memory of functions and macros that
; are no longer needed
(DEFUN FORGET NAMES
   (MAPC '(LAMBDA (NAME) (SET NAME NIL)) NAMES)
   'DONE)

; ---- ROUTE ----
;
; The small functions that take a heap apart become macros, and are
; expanded in all the functions that use them
(DEFUN FAST-ROUTE ()
   (DEFMACRO NEW-NODE (ITEM LEFT RIGHT)
      ~(CONS ,ITEM (CONS ,LEFT ,RIGHT)))
   (DEFMACRO GET-ITEM (HEAP) ~(CAR ,HEAP))
   (DEFMACRO LEFT-SUBHEAP (HEAP) ~(CADR ,HEAP))
   (DEFMACRO RIGHT-SUBHEAP (HEAP) ~(CDDR ,HEAP))
   (DEFMACRO REPLACE-ITEM (HEAP ITEM) ~(CONS ,ITEM (CDR ,HEAP)))
   (DEFMACRO IS-SMALLER (A B) ~(LESSP (CADR ,A) (CADR ,B)))
   (INLINE ADD-TO-HEAP REMOVE-RIGHTMOST REMOVE-TOP-ITEM
      RESTORE-HEAP TOP-ITEM-IS-SMALLEST LEFT-ITEM-IS-SMALLEST
      PERCOLATE-RIGHT PERCOLATE-LEFT FIND-ROUTE)
   (FORGET NEW-NODE GET-ITEM LEFT-SUBHEAP RIGHT-SUBHEAP
      REPLACE-ITEM IS-SMALLER))
```

# Chapter 24: Calculating with MATHRAM

`MATHRAM` is a machine-code program that calculates for LISP. It adds four things that LISP lacks or does slowly:

- arithmetic with fractions, to about nine digits (section 24.2);
- calculations with whole tables of numbers (24.3);
- sines, logarithms, square roots and similar functions (24.4);
- turning shapes and drawing them (24.5).

Section 24.1 explains how to set it up, and each of the others has example programs that use it. This chapter needs LISP 6.00 and a computer with sideways RAM. LISP itself, and all the programs of chapter 23, work without it.

## 24.1 Setting up and using MATHRAM

This section describes how to load `MATHRAM`, how to find out whether it works, and how LISP uses it.

### Why sideways RAM

The BBC Microcomputer has room for several programs at the same addresses, from &8000 to &BFFF, in what are called sideways *banks*. LISP occupies one bank, and `MATHRAM` another. As the operating system switches between them, `MATHRAM` takes none of LISP's memory.

`MATHRAM` is about 10.7K long, and keeps its numbers and tables in the rest of its own bank, where 5,416 bytes are free for them. The bank must therefore be RAM, and it must be possible to write to it. `MATHRAM` would not work in a ROM or an EPROM.

### Loading it

On a Master, LISP and `MATHRAM` are loaded from the disc into two different banks. Any of the banks 4 to 7 will do:

```
*SRLOAD R.LISP600 8000 4
*SRLOAD R.MATHRAM 8000 5
```

Then press CTRL-BREAK, to let the computer find the new programs. On a Model B, use the loader supplied with the sideways RAM board to load both files at &8000, leave the bank that holds `MATHRAM` writable, and press CTRL-BREAK. Both programs stay there until the computer is switched off.

`*HELP` shows whether all is well. Its list should contain the lines

```
LISP 6.00
MATHS 0.06
```

as `MATHS` is the name by which `MATHRAM` announces itself. If the second line is `MATHS 0.06 needs sideways RAM`, the bank cannot be written to. Many sideways RAM boards have a switch for this.

### The LISP files

`MATHRAM` is of little use without some LISP functions that call it. After `*LISP`, load the file `MATHS`:

```lisp
(* 'EXEC! MATHS)
```

This takes about 20 seconds, and is needed for everything that follows. `(MCOUNT)`, which counts the tables in the sideways RAM, is a quick test: the value should be 0 to begin with. If `MATHRAM` cannot be found, any such call gives the error `(MATHRAM IS NOT IN SIDEWAYS RAM)`.

The other files are loaded after `MATHS`, and only when they are needed:

| File | What it is for | Section | Memory |
|---|---|---|---|
| `MATHS` | tables of numbers, and calling `MATHRAM` | 24.3 | 6,362 bytes |
| `REALS` | calculating with fractions | 24.2 | 2,344 bytes |
| `MFUNCS` | sines, roots and logarithms | 24.4 | 1,565 bytes |
| `MSHAPES` | turning shapes | 24.5 | 2,733 bytes |

The last column is the part of LISP's memory that the functions take. A Model B in MODE 7 has 14,359 bytes left with `MATHS` loaded. A graphics mode takes much more, so load only what a program uses, and load it in MODE 7. `SAVE` can keep a workspace with all the files in it, to save the time of loading them again.

### How LISP calls MATHRAM

The link between LISP and `MATHRAM` is the function `OSWORD`, new in LISP 6.00. `(OSWORD n list)` stores the numbers in the list as bytes in a buffer at 1536, and calls the operating system's `OSWORD` routine with the number *n*. The system offers each number that it does not know to the programs in the sideways banks, and `MATHRAM` answers to 179. The reply is left in the buffer, where `PEEK` can read a single byte, and `(BYTES address n)`, another new function, gives a list of several. This call asks for the whole number 7 in floating point:

```lisp
(PROGN
   (OSWORD 179 '(14 14 5 255 7 0 0 0 0 0 0 0 0 0))
   (BYTES 1539 6))
```

The first two numbers say that 14 bytes are sent and 14 are to come back. The 5 is the operation, and the 255 is a place for `MATHRAM` to report how it went. Then follows the number 7, as a low and a high byte, and the rest is not used.

The value is `(0 131 96 0 0 0)`. The 0 has taken the place of the 255, and says that all went well. If it were still 255, there would be no `MATHRAM` to answer. The others are the five bytes of the number 7, as BASIC would store it. The `PROGN` is necessary: LISP uses the same buffer to read what is typed, so the reply would be gone by the time a second line had been entered.

There is seldom any need to do this by hand. `MATHS` makes such calls in the function `M-CALL`, and `REALS` has a similar function, `F-CALL`. Both also turn a bad reply into an error message. The [guide to MATHS](../src/maths/README.md) describes every operation, for those who want to add functions of their own, or to use `MATHRAM` from another language.

### Error messages

A mistake stops the program with error 15 and one of these messages:

| Message | Meaning |
|---|---|
| `(MATHRAM IS NOT IN SIDEWAYS RAM)` | it is not loaded, or its bank cannot be written to |
| `(NOT A NUMBER)` | an identifier such as `FRED` was used as a number |
| `(NUMBER TOO LARGE)` | the answer has more than 38 figures |
| `(TOO LARGE FOR AN INTEGER)` | the answer does not fit in one of LISP's whole numbers |
| `(DIVISION BY ZERO)` | |
| `(NO ROOT OR LOGARITHM)` | the square root of a negative number, or the logarithm of 0 or less |
| `(NO SUCH MATRIX)`, `(OUTSIDE THE MATRIX)` | there is no table, or no element, with that number |
| `(MATRIX SIZES ARE WRONG)` | the tables do not fit together |
| `(MATRIX IS SINGULAR)` | the equations have no single solution |
| `(NO ROOM FOR MATRIX)` | the sideways RAM is full, or there are 16 tables already: use `(MFREE)` |

### Making good use of it

`MATHRAM` is fast, but each call to it is slow, because LISP must first build the list of numbers to send. On a Model B, 20 calls for one sine each take 0.8 seconds, while one call for 20 sines takes 0.09. The general rule is to ask for a lot of work in each call.

With a second processor, LISP runs there, while `MATHRAM` stays in the computer itself. This needs no special care, as `OSWORD` carries the numbers across.

### Points to remember

- Load `MATHRAM` into sideways RAM that can be written to, in a different bank from LISP, and press CTRL-BREAK.
- It must be loaded again after the computer has been switched off.
- Load the file `MATHS` before any of the others.
- Read the reply to `OSWORD` in the same expression as the call.

## 24.2 Calculating with fractions: REALS

LISP's numbers are whole numbers from −32768 to 32767. The programs `SHAPES` and `CUBE` got round this by scaling their sines, at the cost of some care to avoid overflow. This section describes another way: `MATHRAM` calculates in *floating point*, as BASIC does. With `MATHRAM` and `MATHS` loaded as described in section 24.1, load the functions of this section with

```lisp
(* 'EXEC! REALS)
```

### Floating-point numbers

Scientists write very large and very small numbers as a few digits and a power of ten, such as 3.14 × 10⁶. The power says where the decimal point belongs, so that the point can "float" to wherever it is needed. The computer does the same with powers of two. Each number takes five bytes, one for the power and four for the digits, which is enough for about nine decimal digits and for numbers of up to 38 figures.

In LISP such a number is a list of its five bytes. `FLOAT` makes one from a whole number: `(FLOAT 7)` is `(131 96 0 0 0)`. The first byte is 128 more than the power of two, and the others are the digits, in binary. There is no need to understand these lists, any more than there is in BASIC, as `FSHOW` turns one into something that can be read.

A fraction is typed with a decimal point: `'3.14`, `'-0.5` or, with a power of ten, `'6.02E23`. There must be a digit before the point. To LISP itself such a thing is not a number, but an identifier with an unusual name. It therefore needs a quote, just like any other identifier that stands for itself, and `PLUS` can do nothing with it. Only `MATHRAM` knows how to read it. `(FLOAT '3.14)` gives its list of bytes, but this is seldom needed, as the functions below also take decimals as they are.

A point straight after a digit is always read in this way. A dotted pair of numbers must therefore be written with spaces, as in `(1 . 2)`, since `(1.2)` is a list containing the fraction 1.2. This is new in LISP 6.00.

A fraction can also be given as a dotted pair of a whole number and a power of ten: `'(314 . -2)` is 314 hundredths, or 3.14. This is convenient when a program has to make a fraction out of whole numbers, for it can do so with `CONS`.

### Doing sums

`FADD`, `FSUB`, `FMUL` and `FDIV` add, subtract, multiply and divide. Each takes two numbers and gives the answer as a list of bytes, which can be handed straight to the next calculation. For example,

| Expression | Value |
|---|---|
| `(FSHOW (FDIV 1 3))` | `0.333333333` |
| `(FSHOW (FADD '0.1 '0.2))` | `0.3` |
| `(FSHOW (FMUL '123.4567 '2.5))` | `308.64175` |
| `(FSHOW (FMUL 300 300))` | `90000` |
| `(FSHOW (FDIV 355 113))` | `3.14159292` |
| `(FSHOW (FMUL 30000 (FMUL 30000 30000)))` | `2.7E13` |

The product 300 × 300 would have given an overflow error with `TIMES`. In the last answer, `E13` means "times 10 to the power 13". 355 ÷ 113 is a well-known approximation to π, correct to six decimal places.

Note that the arguments can be of four kinds: whole numbers, decimals, pairs, and the lists of bytes that come from other calculations. `FLOAT` tells them apart, and every function uses it on its arguments:

```lisp
(DEFUN FLOAT (X (M))
   (COND
      ((M-DECIMAL X) (SETQ X (BYTES 1546 5)))
      ((OR (NUMBERP X) (NUMBERP (CDR X)))
         (SETQ M (MATRIX (LIST (LIST X))))
         (M-CALL 20 M 0 0 0 0 1)
         (SETQ X (BYTES 1546 5))
         (MFREE M)))
   X)
```

The function `M-DECIMAL` in `MATHS` recognises a decimal, as it is an atom but not a number, and sends its characters to `MATHRAM`. For anything else its value is NIL. An identifier that is no number, such as `FRED`, gives the error `(NOT A NUMBER)`. A whole number is recognised by `NUMBERP`, and a pair by having a number as its `CDR`. Anything else must be a list of bytes already, and is left alone. For these two the conversion is also done by `MATHRAM`, which is asked to put the number into a table of one element, and to give back its five bytes. Section 24.3 is about such tables.

Converting is slow: on a Model B, `(FADD 1 2)` and `(FADD '1.5 '2.25)` each take about 0.4 seconds, but a sum takes only 0.07 seconds if both numbers have been converted. A program that uses a number many times should therefore convert it once, and keep the result:

```lisp
(SETQ RATE (FLOAT '1.05))
```

`REALS` does this for two constants: `PI`, which is 3.14159265, and `EXP1`, which is 2.71828183, the number *e*.

### Sines and logarithms

`REALS` also has seven functions of one number, with a floating-point answer: `FSIN`, `FCOS`, `FTAN`, `FATN`, `FSQRT`, `FEXP` for *e* to the power *x*, and `FLN` for the natural logarithm. Angles are in degrees:

| Expression | Value |
|---|---|
| `(FSHOW (FSIN '30.5))` | `0.507538363` |
| `(FSHOW (FATN 1))` | `45` |
| `(FSHOW (FSQRT 2))` | `1.41421356` |
| `(FSHOW (FLN 10))` | `2.30258509` |

Section 24.4 has forms of the same functions that give whole numbers, or work on many numbers at once.

### Returning to whole numbers

The value of `FSHOW` is meant for printing. It is a proper number if the answer happens to be a whole number that LISP can hold, but `0.3` is only an identifier, and `PLUS` cannot add anything to it. The functions of `REALS` can, but the digits that `FSHOW` left out are lost, so it is better to go on with the original list of bytes.

To carry on in ordinary LISP, use `FIX`, which gives the nearest whole number. `(FIX (FDIV 22 7))` is 3. To keep some decimal places, multiply first: `(FIX (FMUL (FDIV 22 7) 1000))` is 3143. The answer must fit in LISP's range, so `(FIX (FMUL 300 300))` gives the error `(TOO LARGE FOR AN INTEGER)`.

`FLESS` compares two numbers. It subtracts them, and looks at the sign of the answer, which is in the second byte:

```lisp
(DEFUN FLESS (X Y)
   (GREATERP (CADR (FSUB X Y)) 127))
```

### Two examples

`MEAN` finds the average of a list of numbers, and is an ordinary LISP loop:

```lisp
(DEFUN MEAN (L (SUM . 0) (N . 0))
   (LOOP
      (WHILE L (FDIV SUM N))
      (SETQ SUM (FADD SUM (CAR L)))
      (SETQ N (ADD1 N))
      (SETQ L (CDR L))))
```

`(FSHOW (MEAN '(3 4 4 5 6)))` is `4.4`. The variable `SUM` starts as the whole number 0, and becomes a list of bytes at the first addition.

`ROOT` finds a square root by a method known since antiquity. If the guess *g* is too small, then *x* ÷ *g* is too large, and the average of the two is a better guess than either:

```lisp
(DEFUN ROOT (X (N . 6) (G . 1))
   (SETQ X (FLOAT X))
   (LOOP
      (UNTIL (ZEROP N) G)
      (SETQ G (FMUL (FADD G (FDIV X G)) '0.5))
      (SETQ N (SUB1 N))))
```

Multiplying by 0.5 halves the sum. For the square root of 2, starting from 1, the first four improvements are

```
1.5
1.41666667
1.41421569
1.41421356
```

The number of correct digits roughly doubles at every step, and the fourth answer is right to all nine. `FSQRT` is much faster, as its method is built into `MATHRAM`.

### Rounding

Nine digits are plenty for most purposes, but they are not endless, and most fractions cannot be stored exactly. One tenth is an example: in binary it has a repeating pattern, just as one third has in decimal. The errors can be made visible by adding 0.1 ten times:

```lisp
(SETQ X 0)
(SETQ N 10)
(LOOP
   (UNTIL (ZEROP N) (FSHOW X))
   (SETQ X (FADD X '0.1))
   (SETQ N (SUB1 N)))
```

The value is 1, as expected. But `(FSHOW (FSUB X 1))` is `4.65661287E-10`, and not 0: the sum is too large by about half a thousand-millionth, too little for `FSHOW` to show. It follows that a program should never test whether two calculated fractions are *equal*. It should test whether they differ by less than some small amount.

### Points to remember

- `MATHS` must be loaded before `REALS`.
- Write 3.14 as `'3.14`, and put spaces round the dot of a dotted pair.
- Do not use `PI` or `EXP1` as the names of variables of your own, or their values will be lost.
- `FSHOW` is for printing, and `FIX` for returning to whole numbers.
- Convert a constant once with `FLOAT`, and not every time round a loop.
- Do not test calculated fractions for equality.

### Suggestions for further work

1. Write `CELSIUS` and `FAHRENHEIT` to convert temperatures. `(FSHOW (FADD (FMUL (FDIV 9 5) 37) 32))` should be 98.6.
2. Make `ROOT` stop by itself when an improvement changes the guess by less than a given amount.
3. Add 1 + 1/1 + 1/2 + 1/6 + 1/24 and so on, dividing each term by the next whole number to get the one after it. How many terms does it take to find *e*, 2.71828183?

### The complete listing

```lisp
; REALS - calculating with fractions, for LISP 6.00
; See section 24.2 of the addendum.
; Needs MATHRAM in sideways RAM, and MATHS loaded.
;
; A floating-point number is a list of 5 bytes.  Every function
; here also takes an integer, a quoted decimal such as '3.14 or
; '6.02E23, or a pair such as (314 . -2) for 3.14.

; X as a list of 5 bytes
(DEFUN FLOAT (X (M))
   (COND
      ((M-DECIMAL X) (SETQ X (BYTES 1546 5)))
      ((OR (NUMBERP X) (NUMBERP (CDR X)))
         (SETQ M (MATRIX (LIST (LIST X))))
         (M-CALL 20 M 0 0 0 0 1)
         (SETQ X (BYTES 1546 5))
         (MFREE M)))
   X)

; X for printing: an integer, or an identifier such as 3.14
(DEFUN FSHOW (X (M))
   (SETQ X (FLOAT X))
   (SETQ M (MZERO 1 1))
   (M-CALL 19 M 0 0 0 0 1 X)
   (SETQ X (MREF M 1 1))
   (MFREE M)
   X)

; Do operation OP of MATHRAM on X and Y
(DEFUN F-CALL (OP X Y (S))
   (OSWORD 179
      (APPEND (LIST 14 14 OP 255) (APPEND (FLOAT X) (FLOAT Y))))
   (SETQ S (PEEK 1539))
   (COND
      ((ZEROP S) (BYTES 1540 5))
      (T (ERROR (M-MESSAGE S)))))

(DEFUN FADD (X Y) (F-CALL 1 X Y))
(DEFUN FSUB (X Y) (F-CALL 2 X Y))
(DEFUN FMUL (X Y) (F-CALL 3 X Y))
(DEFUN FDIV (X Y) (F-CALL 4 X Y))

; T if X is less than Y: if X - Y has a minus sign
(DEFUN FLESS (X Y)
   (GREATERP (CADR (FSUB X Y)) 127))

; The integer nearest to X
(DEFUN FIX (X)
   (SETQ X (F-CALL 6 X 0))
   (M-INTEGER (CAR X) (CADR X)))

; Functions, with angles in degrees
(DEFUN F-FUNC (N X)
   (M-CALL 37 0 0 0 0 0 N (FLOAT X))
   (BYTES 1546 5))

(DEFUN FSIN (X) (F-FUNC 0 X))
(DEFUN FCOS (X) (F-FUNC 1 X))
(DEFUN FTAN (X) (F-FUNC 2 X))
(DEFUN FATN (X) (F-FUNC 3 X))
(DEFUN FSQRT (X) (F-FUNC 4 X))
(DEFUN FEXP (X) (F-FUNC 5 X))
(DEFUN FLN (X) (F-FUNC 6 X))

(SETQ PI (FLOAT '3.14159265))
(SETQ EXP1 (FLOAT '2.71828183))

; ---- Examples ----

; The average of a list of numbers
(DEFUN MEAN (L (SUM . 0) (N . 0))
   (LOOP
      (WHILE L (FDIV SUM N))
      (SETQ SUM (FADD SUM (CAR L)))
      (SETQ N (ADD1 N))
      (SETQ L (CDR L))))

; The square root of X, from N improvements of a guess G
(DEFUN ROOT (X (N . 6) (G . 1))
   (SETQ X (FLOAT X))
   (LOOP
      (UNTIL (ZEROP N) G)
      (SETQ G (FMUL (FADD G (FDIV X G)) '0.5))
      (SETQ N (SUB1 N))))
```

## 24.3 Tables of numbers: matrices

`MATHRAM` can work on whole tables of numbers at once. This saves a great deal of time, because LISP has to make only one call for a calculation with hundreds of steps. This section needs `MATHRAM` and the file `MATHS`, loaded as described in section 24.1. The example at the end is kept in the file `LINEFIT`:

```lisp
(* 'EXEC! LINEFIT)
```

### Making a matrix

A *matrix* is a table of numbers in rows and columns. `MATRIX` makes one from a list of its rows:

```lisp
(SETQ A (MATRIX '((2 1) (1 3))))
```

The value is 1, and this is all LISP ever sees of the matrix: a number by which to refer to it. The table itself is in the sideways RAM. `MPRINT` prints it. The rows may also contain fractions, as in `(MATRIX '((2 1.5) (0.25 3)))`. They need no quotes of their own, as the whole list is quoted already.

### Solving equations

Matrices are the natural way to handle simultaneous equations. The equations

- 2*x* + *y* = 3
- *x* + 3*y* = 5

have the multipliers of `A` above, and the right-hand sides

```lisp
(SETQ B (MATRIX '((3) (5))))
```

and `(MPRINT (SOLVE A B))` prints the answer, *x* = 0.8 and *y* = 1.4:

```
       0.8
       1.4
```

There is room to solve 23 equations at once.

### The other calculations

| Call | What it gives |
|---|---|
| `(MADD a b)`, `(MSUB a b)` | sum and difference, element by element |
| `(MMUL a b)` | product: rows of `a` times columns of `b` |
| `(MSCALE a x)` | `a` with every element multiplied by `x` |
| `(TRANSPOSE a)` | `a` with rows and columns exchanged |
| `(INVERSE a)` | the matrix that `a` must be multiplied by to give 1s on the diagonal and 0s elsewhere |
| `(DET a)` | the determinant of `a` |

With `A` as above, `(DET A)` is 5, and `(MPRINT (INVERSE A))` prints

```
       0.6      -0.2
      -0.2       0.4
```

`(MREF A 2 1)` gives the element in row 2 and column 1. Like `FSHOW` in section 24.2, it gives a number if the element is a whole number that LISP can hold, and otherwise an identifier for printing, such as `0.8`. `(MSET A 2 1 X)` changes the element to `X`. The [guide to MATHS](../src/maths/README.md#using-it-from-lisp) describes all the functions.

### Clearing up

LISP's garbage collector finds lists that are no longer needed, but it knows nothing about matrices. To LISP, the matrix `A` is just the number 1. The programmer must therefore clear up, and since there can be only 16 matrices at a time, forgetting to do so is soon noticed. `(MFREE)` frees all the matrices, and `(MFREE A)` frees `A` together with every matrix made after it.

The macro `WITH-MATRICES` is usually more convenient. It works through a series of actions like `PROGN`, frees the matrices that were made on the way, and returns the value of the last action:

```lisp
(WITH-MATRICES (DET (MMUL A A)))
```

The product is freed as soon as its determinant is known. Note that the value of `WITH-MATRICES` should not be a matrix made inside it, as that will just have been freed. The next example shows what to do instead.

### A line through measurements

Suppose that something has been measured ten times, and that the results ought to lie on a straight line, *y* = *ax* + *b*, but that every measurement is a little wrong. What are the best values of *a* and *b*? `RANDOM` (section 23.18) can supply the measurements, by taking the line *y* = 2*x* + 5 and adding an error of up to `E` either way:

```lisp
(DEFUN MEASURE (N E (L))
   (LOOP
      (UNTIL (ZEROP N) L)
      (SETQ L (CONS
         (LIST N (PLUS (TIMES 2 N) 5 (WOBBLE E))) L))
      (SETQ N (SUB1 N))))
```

```lisp
(DEFUN WOBBLE (E) (DIFFERENCE (RANDOM (PLUS E E 1)) E))
```

For example, `(SETQ PTS (MEASURE 10 2))` gave

```lisp
((1 7) (2 9) (3 13) (4 13) (5 13) (6 16) (7 19) (8 21) (9 22) (10 27))
```

The usual choice of "best" is the line for which the squares of the errors add up to as little as possible. Put the *x* values in a matrix *A*, each followed by a 1, and the *y* values in a matrix *B*. If *A*ᵀ is *A* with its rows and columns exchanged, then *a* and *b* are the solution of the equations whose multipliers are *A*ᵀ*A* and whose right-hand sides are *A*ᵀ*B*. However many measurements there are, that leaves just two equations:

```lisp
(DEFUN FIT (POINTS (R) (A) (B) (AT))
   (SETQ R (MZERO 2 1))
   (WITH-MATRICES
      (SETQ A (MATRIX (MAPC X-ROW POINTS)))
      (SETQ B (MATRIX (MAPC CDR POINTS)))
      (SETQ AT (TRANSPOSE A))
      (SOLVE (MMUL AT A) (MMUL AT B) R))
   R)
```

```lisp
(DEFUN X-ROW (P) (LIST (CAR P) 1))
```

`MAPC` applies a function to each member of a list and makes a list of the results. For the point `(3 13)`, `X-ROW` gives the row `(3 1)`, and `CDR` gives the row `(13)`.

The result must outlive `WITH-MATRICES`, so `FIT` makes an empty matrix `R` for it first. Most of the calculations accept such a matrix as an extra last argument, and store their result in it instead of making a new one. All the others are made after `R`, inside `WITH-MATRICES`, and are freed.

For the measurements above, `(MPRINT (FIT PTS))` prints

```
2.01212121
4.93333332
```

which is close to the 2 and 5 that the measurements were made from. Without any errors, `(MPRINT (FIT (MEASURE 8 0)))` prints 2 and 5.00000001. The last digit is a rounding error of the kind described in section 24.2.

### Points to remember

- A matrix is only a number to LISP. The table is in sideways RAM.
- There can be 16 matrices at most. Free them with `MFREE`, or use `WITH-MATRICES`.
- The value of `WITH-MATRICES` should not be a matrix made inside it.
- Rows and columns are counted from 1.
- One large request to `MATHRAM` is much faster than many small ones.

### Suggestions for further work

1. Use `SOLVE` to find three numbers from their sums in pairs.
2. Multiply a matrix by its inverse. Are the answers exactly 0 and 1?
3. Extend `FIT` to find the best curve *y* = *ax*² + *bx* + *c*. Only `X-ROW` and the size of `R` need to change.

### The complete listing

```lisp
; LINEFIT - the best line through measurements, for LISP 6.00
; See section 24.3 of the addendum.
; Needs MATHRAM in sideways RAM, and MATHS loaded.

; N measurements (x y) of y = 2x + 5, each up to E wrong
(DEFUN MEASURE (N E (L))
   (LOOP
      (UNTIL (ZEROP N) L)
      (SETQ L (CONS
         (LIST N (PLUS (TIMES 2 N) 5 (WOBBLE E))) L))
      (SETQ N (SUB1 N))))

; A random number from -E to E
(DEFUN WOBBLE (E) (DIFFERENCE (RANDOM (PLUS E E 1)) E))

; The line y = ax + b that lies closest to the points: a matrix
; with a in its first row and b in its second
(DEFUN FIT (POINTS (R) (A) (B) (AT))
   (SETQ R (MZERO 2 1))
   (WITH-MATRICES
      (SETQ A (MATRIX (MAPC X-ROW POINTS)))
      (SETQ B (MATRIX (MAPC CDR POINTS)))
      (SETQ AT (TRANSPOSE A))
      (SOLVE (MMUL AT A) (MMUL AT B) R))
   R)

(DEFUN X-ROW (P) (LIST (CAR P) 1))
```

## 24.4 Sines, roots and logarithms: MFUNCS

`SHAPES` had to work out its own sines, from a formula, in whole numbers. `MATHRAM` has sines and six other functions of the kind found on a scientific calculator. They are used through the file `MFUNCS`, which is loaded after `MATHS` (see section 24.1). The examples in this section are in the file `TRIG`:

```lisp
(* 'EXEC! MFUNCS)
(* 'EXEC! TRIG)
```

### The seven functions

Each function comes in two forms, one for a single number and one for a whole matrix:

| Function | For a number | *m* if left out | For a matrix |
|---|---|---|---|
| Sine | `(ISIN x m)` | 1000 | `(MSIN a)` |
| Cosine | `(ICOS x m)` | 1000 | `(MCOS a)` |
| Tangent | `(ITAN x m)` | 1000 | `(MTAN a)` |
| Arctangent | `(IATN x m)` | 1 | `(MATN a)` |
| Square root | `(ISQRT x m)` | 1 | `(MSQRT a)` |
| *e* to the power *x* | `(IEXP x m)` | 1 | `(MEXP a)` |
| Natural logarithm | `(ILN x m)` | 1000 | `(MLN a)` |

Angles are in degrees, as in `SHAPES`, and not in radians as in BASIC.

### One number at a time

The functions for a number have names that begin with `I`, for *integer*. The sine of 30 degrees is 0.5, which is not a whole number, so these functions multiply the answer by *m* before rounding it to the nearest whole number. `(ISIN 30)` is 500, or 0.5 × 1000, and `(ISIN 30 200)` is 100. The number *x* may be a fraction: `(ISIN '30.5)` is the sine of 30.5 degrees, 508.

Often there is a natural choice for *m*. A point 400 units from the origin, at an angle of 37 degrees, is

```lisp
(LIST (ICOS 37 400) (ISIN 37 400))
```

which gives `(319 241)`: compare this with the work that `SHAPES` had to do in section 23.16. In the same way, if the top of a tree is seen at an angle of 38 degrees from 25 metres away, its height above the eye is `(ITAN 38 25)`, or 20 metres. Giving the distance in centimetres, `(ITAN 38 2500)`, gives the more precise 1953. In the other direction, a road that climbs 12 metres in every 100 has a slope of 0.12, and `(IATN '0.12 10)` gives 68, for an angle of 6.8 degrees. The file `TRIG` has this as a function:

```lisp
(DEFUN SLOPE (UP) (IATN (CONS UP -2) 10))
```

The `CONS` makes a pair with a power of ten, as in section 24.2, to divide `UP` by 100. So `(SLOPE 12)` is 68.

Since both numbers in a division can be scaled alike, their scales cancel. At 5% interest, money doubles in

```lisp
(QUOTIENT (ILN 2 10000) (ILN '1.05 10000))
```

or 14 years. The result of each function must still fit in LISP's whole numbers: `(IEXP 11)` gives the error `(TOO LARGE FOR AN INTEGER)`. A square root of a negative number, or a logarithm of 0 or less, gives `(NO ROOT OR LOGARITHM)`.

### A whole matrix at a time

The functions for a matrix have names that begin with `M`. They make a new matrix, with the function of every element to about nine digits. `(MPRINT (MSIN (MATRIX '((0) (15) (30) (45)))) 12)` prints a small table of sines, in a column 12 characters wide:

```
           0
 0.258819045
         0.5
 0.707106781
```

### Distances and powers

The matrix functions are the ones to use when the steps in between are too large or too precise for LISP. The distance between two points is a good example, for 300 × 300 alone is more than 32767. `DISTANCE` leaves the squares to `MATHRAM`: a matrix of one row, multiplied by itself turned into a column, gives the sum of its squares.

```lisp
(DEFUN DISTANCE (DX DY (A))
   (WITH-MATRICES
      (SETQ A (MATRIX (LIST (LIST DX DY))))
      (MREF (MSQRT (MMUL A (TRANSPOSE A))) 1 1)))
```

`(DISTANCE 300 400)` is 500, and `(DISTANCE 100 100)` is 141.421356. `POWER` raises a number to any power, by multiplying its logarithm:

```lisp
(DEFUN POWER (X Y)
   (WITH-MATRICES
      (MREF (MEXP (MSCALE (MLN (MATRIX (LIST (LIST X)))) Y)) 1 1)))
```

`(POWER 2 10)` is 1024, `(POWER 2 '0.5)` is 1.41421356, the square root of 2, and `(POWER '1.05 10)` shows that ten years at 5% multiply a sum of money by 1.62889462.

### Speed

The matrix form is much faster for many numbers. On a Model B, 20 calls of `ISIN` take 0.8 seconds, and `MSIN` of a matrix with 20 elements takes 0.09. The sines themselves take the same time in both. The difference is the time LISP needs to make 20 calls instead of one.

### Points to remember

- Angles are in degrees.
- The functions whose names begin with `I` give a scaled whole number, and those that begin with `M` work on whole matrices. For one number to nine digits, `REALS` has a third set, whose names begin with `F` (section 24.2).
- The scale can be any whole number, such as the length of a line.
- `ISIN`, `ICOS`, `ITAN` and `ILN` multiply by 1000 if no scale is given; the others by 1.

### Suggestions for further work

1. Draw a clock face, using `ICOS` and `ISIN` to find the positions of the hours and hands.
2. Draw a random walk: start in the middle of the screen, and draw a short line in a random direction again and again.
3. Rewrite `ROSETTE` from section 23.16 with `ISIN` and `ICOS`. Is it faster?

### The complete listing

```lisp
; TRIG - distances, slopes and powers, for LISP 6.00
; See section 24.4 of the addendum.
; Needs MATHRAM in sideways RAM, and MATHS and MFUNCS loaded.

; The distance between two points that are DX apart across and DY
; apart up
(DEFUN DISTANCE (DX DY (A))
   (WITH-MATRICES
      (SETQ A (MATRIX (LIST (LIST DX DY))))
      (MREF (MSQRT (MMUL A (TRANSPOSE A))) 1 1)))

; X to the power Y.  X must be greater than 0
(DEFUN POWER (X Y)
   (WITH-MATRICES
      (MREF (MEXP (MSCALE (MLN (MATRIX (LIST (LIST X)))) Y)) 1 1)))

; The angle in tenths of a degree of a slope that climbs UP for
; every 100 across
(DEFUN SLOPE (UP) (IATN (CONS UP -2) 10))
```

## 24.5 Shapes that turn: MSHAPES and DODECA

The arrow of section 23.16 and the cube of section 23.17 spent most of their time in LISP, working out where their corners were. `MATHRAM` can do this as well: given a matrix of points, and a matrix that says how to join them, it turns the shape, finds the points on the screen, and draws the lines. The LISP functions for this are in the file `MSHAPES`. With `MATHRAM` and `MATHS` loaded as in section 24.1, type in MODE 7

```lisp
(* 'EXEC! MSHAPES)
```

and then `(MODE 4)` on a Model B, or `(MODE 129)` on a Master.

### Old shapes, faster

The file has new versions of the earlier examples:

| Call | Like | Before | With `MATHRAM` |
|---|---|---|---|
| `(FAST-CUBE 60)` | `(SPIN-CUBE 60)` | 34.3 s | 15.9 s |
| `(FAST-SPIN ARROW 10 36)` | `(SPIN ARROW 10 36)` | 74.1 s | 5.3 s |
| `(FAST-ROSETTE ARROW 45)` | `(ROSETTE ARROW 45)` | 7.9 s | 2.2 s |
| `(FAST-CIRCLE 640 512 400)` | `(POLY-CIRCLE 640 512 400)` | 1.2 s | 0.7 s |

The times are for a Model B. What remains is mostly the time that the operating system needs to draw the lines. Do not load `SHAPES` or `CUBE` together with `MSHAPES`: there is little memory to spare on a Model B, and both `SHAPES` and `MSHAPES` have an `ARROW`, written in different ways.

### A shape of your own

A shape is a matrix with a point in each row: *x* to the right, *y* up, and *z* towards the viewer, all measured from the middle of the shape. This is a pyramid, with four corners at the bottom and one at the top:

```lisp
(SETQ P (MATRIX '((-200 -150 -200) (200 -150 -200)
   (200 -150 200) (-200 -150 200) (0 250 0))))
```

A second matrix, the *path*, says how to join the points. It is a list of point numbers, counted from 1. Each means "draw a line to this point", and a minus sign means "move there without drawing":

```lisp
(SETQ E (MATRIX '((1 2 3 4 1 5 3 -2 5 4))))
```

`MDRAW` draws the shape once. Its second argument says how the shape is turned, and is made by `ROTATION` from three angles:

```lisp
(MDRAW P (ROTATION 0 30 20) E)
```

The first angle turns the shape in the plane of the screen, the second about its upright axis, and the third tips it towards the viewer. `SPIN-SHAPE` makes it spin:

```lisp
(SPIN-SHAPE P E 60 '(0 0 20) '(0 6 0))
```

draws 60 pictures. The first list has the angles to start from, and the second what to add to them after each picture. As in section 23.16, each picture is drawn in exclusive-or, and rubbed out by drawing it again.

### Hidden lines

The pyramid is a wire model, in which the lines at the back show through. To leave them out, `MATHRAM` must know about the *faces* of the shape. Each row of the matrix of faces is the direction in which a face points. For the pyramid they are the bottom, back, right, front and left:

```lisp
(SETQ FS (MATRIX '((0 -1 0) (0 1 -2) (2 1 0) (0 1 2) (-2 1 0))))
```

The bottom points straight down. The others point outwards and a little up, since the sides of a pyramid lean inwards. The path is then written differently, with a row for each edge: the two points that it joins, and the numbers of the two faces that meet there.

```lisp
(SETQ E2 (MATRIX '((1 2 1 2) (2 3 1 3) (3 4 1 4) (4 1 1 5)
   (1 5 2 5) (5 2 2 3) (3 5 3 4) (5 4 4 5))))
```

```lisp
(MDRAW P (ROTATION 0 30 20) E2 640 512 0 FS)
```

now draws a solid pyramid in the middle of the screen, at (640, 512). When both faces of an edge point away from the viewer, the edge cannot be seen and is not drawn. This simple rule is right for any solid without hollows. It also saves time: an edge that is left out need not be drawn, and drawing is the slowest part.

### A tumbling dodecahedron

The file `DODECA` puts all this together with `RANDOM`. A *dodecahedron* is a solid with 12 five-sided faces, 20 corners and 30 edges. Return to MODE 7, free the matrices, load the file, and choose the graphics mode again:

```lisp
(MODE 7)
(MFREE)
(* 'EXEC! DODECA)
(MODE 4)
(FAST-DODECA 60)
```

The 60 pictures take about 24 seconds on a Model B. The file makes three matrices when it is loaded: `DODECA`, `DODECA-FACES` and `DODECA-EDGES`. The part of the program that makes it tumble is short:

```lisp
(DEFUN TWIST () (DIFFERENCE (RANDOM 17) 8))
```

```lisp
(DEFUN FAST-DODECA (N (A . (0 0 20)) (PIC) (K))
   (WITH-MATRICES
      (SETQ PIC (PICTURE DODECA))
      (VDU 12 18 3 1)
      (LOOP
         (UNTIL (LESSP N 1))
         (SETQ K (COND ((LESSP N 10) N) (T 10)))
         (SETQ A (MSPIN DODECA DODECA-EDGES K A
            (LIST (TWIST) (TWIST) (TWIST))
            PIC 640 512 DODECA-FACES))
         (SETQ N (DIFFERENCE N K)))
      (VDU 18 0 1))
   'DONE)
```

`TWIST` is a random number of degrees from −8 to 8. `MSPIN` draws `K` pictures, turning the shape by the same three twists between each one and the next, and returns the angles it has reached. `FAST-DODECA` calls it for 10 pictures at a time, with new twists each time, so that the solid keeps changing direction without jerking about.

`PICTURE` makes a matrix in which `MATHRAM` remembers what it has drawn, so that it can rub it out.

The number 10 is a compromise. Between two calls of `MSPIN`, LISP has to build a list of numbers to send to `MATHRAM`, and this takes much longer than the arithmetic it asks for. The general rule is to ask `MATHRAM` for a lot of work in each call.

### Points to remember

- Load the files in MODE 7. A Model B has only about 1,800 bytes left in MODE 4 with `DODECA` loaded, so do not load `MFUNCS` or the examples of the earlier sections as well.
- `(MFREE)` also frees the dodecahedron. Load `DODECA` again to get it back.
- Points and faces are counted from 1.
- The rule for hidden lines is only right for solids without hollows. A star, for example, would show lines that should be hidden.
- There is no perspective: the back of a shape is as large as its front.

### Suggestions for further work

1. Draw the octahedron, which has 6 corners, 8 faces and 12 edges, and make it tumble like the dodecahedron.
2. Give `FAST-DODECA` a larger or smaller `TWIST`. When does the movement become too jerky?
3. Write a function that works out the direction of a face from three of its corners.

### The complete listing

```lisp
; DODECA - a tumbling dodecahedron, for LISP 6.00
; Needs MATHRAM in sideways RAM, and MATHS and MSHAPES loaded.
;
; Load this in MODE 7, then:
;   (MODE 4)            on a Model B  (on a Master: (MODE 129))
;   (FAST-DODECA 100)   100 pictures, turning at random

; The matrices are made now, once, so that the lists needn't stay
; in LISP's memory.  (MFREE) frees them: then load DODECA again.

; The 20 corners: those of a cube, and 12 more
(SETQ DODECA (MATRIX '(
   (-220 -220 -220) (-220 -220 220) (-220 220 -220)
   (-220 220 220) (220 -220 -220) (220 -220 220)
   (220 220 -220) (220 220 220) (0 -136 -356)
   (-136 -356 0) (-356 0 -136) (0 -136 356) (-136 356 0)
   (356 0 -136) (0 136 -356) (136 -356 0) (-356 0 136)
   (0 136 356) (136 356 0) (356 0 136))))

; The directions that the 12 faces point in
(SETQ DODECA-FACES (MATRIX '(
   (0 -1618 -1000) (-1618 -1000 0) (-1000 0 -1618)
   (0 -1618 1000) (-1618 1000 0) (1000 0 -1618)
   (0 1618 -1000) (1618 -1000 0) (-1000 0 1618)
   (0 1618 1000) (1618 1000 0) (1000 0 1618))))

; The 30 edges: from one corner to another, between two faces.
; Most start where the last one ended, which saves moving there
(SETQ DODECA-EDGES (MATRIX '(
   (8 18 10 12) (18 4 9 10) (4 17 5 9) (17 2 2 9)
   (2 12 4 9) (12 18 9 12) (1 11 2 3) (11 3 3 5)
   (3 15 3 7) (15 7 6 7) (7 19 7 11) (19 8 10 11)
   (8 20 11 12) (20 14 8 11) (14 5 6 8) (5 9 1 6)
   (9 15 3 6) (5 16 1 8) (16 6 4 8) (6 12 4 12)
   (10 16 1 4) (2 10 2 4) (10 1 1 2) (1 9 1 3) (6 20 8 12)
   (11 17 2 5) (13 19 7 10) (4 13 5 10) (13 3 5 7)
   (7 14 6 11))))

; A random number of degrees, from -8 to 8
(DEFUN TWIST () (DIFFERENCE (RANDOM 17) 8))

; Draw N pictures.  After every 10 it gets a new twist about each
; of the three axes
(DEFUN FAST-DODECA (N (A . (0 0 20)) (PIC) (K))
   (WITH-MATRICES
      (SETQ PIC (PICTURE DODECA))
      (VDU 12 18 3 1)
      (LOOP
         (UNTIL (LESSP N 1))
         (SETQ K (COND ((LESSP N 10) N) (T 10)))
         (SETQ A (MSPIN DODECA DODECA-EDGES K A
            (LIST (TWIST) (TWIST) (TWIST))
            PIC 640 512 DODECA-FACES))
         (SETQ N (DIFFERENCE N K)))
      (VDU 18 0 1))
   'DONE)

; Clear out the garbage, so that there is room for MODE 4
(RECLAIM)
```

# Chapter 25: How MUNCH works

`MUNCH` is a game in the style of Pac-Man, written in LISP. You steer a muncher through a maze, and eat all the dots while ghosts chase you. The large dots frighten the ghosts for a while, and then you can catch them.

A game like this has to do a lot in a short time, and on a Model B it has little memory to do it in. This chapter takes the program apart to show how lists help with both. Section 25.1 is about playing it. Sections 25.2 to 25.5 explain the version that needs nothing but LISP, sections 25.6 and 25.7 the other three, and section 25.9 has the complete listing.

## 25.1 Playing the game

Load `MUNCH` in MODE 7, with nothing else loaded, which takes more than a minute:

```lisp
(* 'EXEC! MUNCH)
(MODE 5)
(MUNCH)
```

On a Master, use `(MODE 133)` instead of `(MODE 5)`. The cursor keys move the muncher, and ESCAPE stops the game. A dot is worth 10 points, a large dot 50, and a ghost 200. There are three lives, and when the maze is empty a new one starts, in which the ghosts are frightened less long. Start LISP again after playing, as the file throws away some parts of LISP to make room.

There are four versions, all on the disc `LISP600GAMES.ssd`. `MUNCH` is also on `LISP600BOOK.ssd`.

| Program | For | Needs `GAMERAM` | Ghosts | Steps a second | Pieces in a step |
|---|---|---|---|---|---|
| `MUNCH` | any machine | no | 3 | 4 on a Model B | 2 |
| `MUNCH2` | a second processor | no | 4 | 4 | 4 |
| `MUNCHG` | a Model B or a Master | yes | 3 | 3½ | 8 |
| `MUNCHG2` | a second processor | yes | 4 | 6 | 8 |

A step is from one place in the maze to the next, and the last column shows in how many pieces it is made. The more there are, the more smoothly things move. `GAMERAM` is a small program for sideways RAM, described in chapter 26.

## 25.2 The maze

### A maze made of links

The obvious way to store a maze is as a table, in which a program looks up what is at column *x* and row *y*. LISP has no tables, and finding an item in a list means walking along it. But a game hardly ever needs to know what is at some *x* and *y*. It needs to know what is *next to* the place where something is now. So each place in the maze is a list that contains the places around it:

```lisp
((tile . (x . y)) . ((up . left) . (down . right)))
```

`tile` is the picture that is there, such as a dot, and `x` and `y` say where to draw it. The other four are the neighbouring places themselves, or NIL where there is a wall. If `P` is a place, then

| Expression | Value |
|---|---|
| `(CAADR P)` | the place above it |
| `(CDADR P)` | the place on its left |
| `(CADDR P)` | the place below it |
| `(CDDDR P)` | the place on its right |

All four are built into LISP, so one call of a machine-code function takes a step through the maze, and at the same time tells whether there is a wall. There is no arithmetic, and nothing new is stored.

Lists like these go round in circles: the place to the right of `P` has `P` on its left. LISP and its garbage collector can deal with that, but `PRINT` cannot, as it would never come to the end. The functions that make the maze therefore return `DONE`, and never a place.

### The tunnel

The row in the middle is open at both ends. `BUILD-ROW` joins its last place to its first, so the place at the left end has the one at the right end as its left neighbour. That is all there is to the tunnel. Whatever goes in at one side comes out at the other, and the functions that choose where the muncher and the ghosts go need no line about it. Only `HALF`, which draws things between two places, leaves out its picture there, as there is no room for it on the screen.

### Making the maze

The maze is typed in as a picture, of which only the left half is needed:

```lisp
(SETQ MAZE '(
   #ooooooo##
   #O##o##o##
   #ooooooooo
   …
```

`BUILD` splits each row into characters with `EXPLODE`, adds its reflection, and gives it to `BUILD-ROW`. That makes a place for each character that is not a wall, and `JOIN` links it both ways to the one above it and the one on its left. Together these link every place to all its neighbours:

```lisp
(DEFUN JOIN (P A L)
   (COND (A (RPLACA (CADR P) A) (RPLACA (CDDR A) P)))
   (COND (L (RPLACD (CADR P) L) (RPLACD (CDDR L) P))))
```

The places are also put into three lists, `DOTS`, `PILLS` and `SPACES`, so that the maze can be filled again for the next round.

### Drawing the maze

A tile is a list `(colour top bottom)`. Its picture is two characters, one above the other, which were defined with `VDU 23`:

```lisp
(SETQ DOT '(2 226 227))
(SETQ PILL '(2 228 229))
(SETQ SPACE '(2 32 32))
```

`DRAW-MAZE` first fills the screen with wall, and then `FILL` puts a tile in every place of a list, and draws it. As the lists contain no walls, those are left standing. There is one copy of each tile, and all places with a dot contain that same list. To find out what is in a place, a single `EQ` is therefore enough.

## 25.3 One step of the game

### Who does what

These are the most important functions, with the ones they call:

```
MUNCH                    the whole game: mazes, lives, the end
  DRAW-MAZE              a new maze
  PLAY                   one life
    LOOK                 read a key
    MOVE-PAC             the first half of the muncher's step
      EAT                what was in the new place
    MOVE-GHOST           choose a way, and the first half of a step
    TICK                 wait
    PAC-ARRIVES, ARRIVE  the second half
    TOUCH                has a ghost met the muncher?
    DIE                  it has
```

### The loop in PLAY

`PLAY` puts everything in its place, shows `READY!` and then goes round this loop, once for every step:

1. `LOOK` reads the four cursor keys.
2. `MOVE-PAC` moves the muncher to its next place, and draws it halfway. If there was a dot, `EAT` takes it away.
3. `TOUCH` looks whether the muncher has walked into a ghost.
4. If no dots are left, the loop ends.
5. `MOVE-GHOST` moves each ghost, and draws it halfway. This is left out when the ghosts rest.
6. `TICK` waits, so that the halfway pictures can be seen.
7. `PAC-ARRIVES` and `ARRIVE` draw everything in its new place. `ARRIVE` also calls `TOUCH`, as a ghost may have walked into the muncher.
8. If the muncher was caught, `DIE` plays the sad sound, and the loop ends. It also ends if ESCAPE is pressed.
9. `TICK` waits again.

The muncher is looked at both before and after the ghosts move. Without step 3, a ghost and the muncher in neighbouring places could change places, and pass through each other.

### Directions as values

A direction is a list `(move back key . picture)`:

```lisp
(SETQ LEFT (CONS CDADR '(NIL -26 2 234 235)))
```

Its first item is the function `CDADR` itself, not its name. If `W` is a direction, `((CAR W) P)` is therefore the next place that way from `P`, whichever direction it is. The second item becomes the opposite direction, `-26` is the `INKEY` number of the key, and the rest is the picture of the muncher facing that way. The functions that move things need not contain a separate case for each direction:

```lisp
(DEFUN MOVE-PAC ((P))
   (COND (((CAR WANT) PAC) (SETQ GOING WANT)))
   (SETQ OLD NIL)
   (COND
      ((SETQ P ((CAR GOING) PAC))
         (SETQ OLD PAC)
         (HALF GOING PAC P SHUT)
         (SETQ PAC P)
         (EAT (CAAR P)))))
```

`WANT` is the direction of the last key pressed, and `GOING` the direction in which the muncher is moving. It turns as soon as there is an opening, so a key can be pressed a little before the corner.

### A step to the left

Suppose that the muncher is at the place `P`, that it goes to the left, and that there is a dot in the next place. Then this happens:

- `((CAR GOING) PAC)` is `(CDADR P)`, the place on the left. It is not NIL, so there is no wall.
- `HALF` draws the muncher between the two places, with its mouth shut.
- `PAC` becomes the new place, and `(CAAR PAC)`, its tile, is `DOT`.
- `EAT` puts `SPACE` there with `RPLACA`, adds 10 to the score and makes a sound.
- After the wait, `PAC-ARRIVES` draws `SPACE` in the old place, and the muncher in the new one, this time with its mouth open to the left.

All that has changed in the maze is a single pointer, from the tile with the dot to the empty one.

### Two pictures for every step

Moving a whole square at a time looks jerky, so everything that moves is drawn twice in each step: first by `HALF`, halfway between the old place and the new one, and then in the new place by `PAC-ARRIVES` and `ARRIVE`. A square is one character wide and two high. Up and down, halfway is therefore just one line further, and the same characters can be used. Sideways it is half a character, so there are four more characters for each picture, which hold it moved along by half the width.

A ghost need not remember where it came from. Its way is known, so the place behind it is the next one the opposite way.

### Keeping time

Between the pictures the program has to wait, or everything would move at the speed at which LISP happens to work. `TICK` does that with sound channel 3, which the game does not use:

```lisp
(DEFUN TICK ()
   (SOUND 3 0 0 (COND ((CAR SLOW) 1) (T 2))))
```

It adds a silent note of 5 or 10 hundredths of a second to the queue. When the queue is full, `SOUND` waits until there is room. If LISP is late with one step, there are still some notes in the queue, and it can catch up with the next.

## 25.4 The ghosts

A ghost is a list `(place way side-first)`: where it is, how it got there, and whether it prefers to go sideways or up and down.

### What the ghosts think

A ghost never turns back. At every place it tries the directions one by one, those that lead towards the muncher first:

```lisp
(OR (AND (CADDR G) (TRY SIDE))
   (TRY TALL)
   (TRY SIDE)
   (TRY (CADR SIDE))
   (TRY (CADR TALL)))
```

`SIDE` is left or right and `TALL` up or down, whichever is nearer to the muncher. `TRY` sets `NEXT` and returns T if that way is open, and then `OR` stops. The first ghost prefers to go sideways and the others up or down, so they do not all take the same path. If a ghost is frightened, `SIDE` and `TALL` are changed into their opposites, and the same lines make it run away.

Two more things make them less perfect. A ghost rests at one beat in five, so the muncher is a little faster, and each time one ghost may be chosen to go astray until the next rest. The beats are kept in another list that goes round in a circle, `(T T T T NIL T T T T NIL …)`, so that no counting is needed.

### When they meet

`TOUCH` compares the place of a ghost with that of the muncher. They are lists, but `EQ` only looks whether they are the same one, and that is what matters here:

```lisp
(DEFUN TOUCH (G)
   (COND
      ((NOT (EQ (CAR G) PAC)))
      (FRIGHT
         (ADD-SCORE (CDR SCORE) '(T T))
         (SOUND 17 -15 200 4)
         (RPLACA G HOME)
         (DRAW PAC SHUT))
      (T (SETQ ALIVE NIL))))
```

If the ghosts are frightened, this one goes back to `HOME`, by changing the first item of its list. If not, `ALIVE` becomes NIL, and `PLAY` does the rest.

### Lives and new mazes

`PLAY` is one life. It ends for one of three reasons, and `MUNCH` can tell which from two variables:

| | `ALIVE` | `LEFT-OVER` |
|---|---|---|
| the maze is empty | T | NIL |
| the muncher was caught | NIL | the dots that are left |
| ESCAPE was pressed | NIL, and `LIVES` is 1 | the dots that are left |

`MUNCH` draws a new maze only if `LEFT-OVER` is NIL. After a lost life, the dots that were eaten are still gone, because they are gone from the maze itself.

## 25.5 Memory and garbage

### Fitting it into memory

In MODE 5 a Model B has about 11,500 bytes for LISP, and the 128 places alone take nearly 4,000 of them. These things made the game fit:

- **The maze is made while the file is loaded, in MODE 7.** The functions that make it are then set to NIL at the end of the file, so that the garbage collector can reclaim them. The picture of the maze goes as well.
- **Numbers are shared.** Each number that LISP reads or works out takes 4 bytes. All places in a column use the same number from the list `COLUMNS` as their `x`. At the end of the file, `SHARE` does this for the numbers in the functions as well. The number 17 occurs nine times, for example, and afterwards all nine are the same one. This alone saves more than 300 bytes.
- **The characters are defined by `VDU 23` lines in the file,** and not by a function. The computer remembers the shapes, so LISP can forget the lines.
- **Parts of LISP that the game does not use are thrown away too,** such as `SPRINT` and `DEFMACRO`, and in the end even `DEFUN`. They return when LISP is started again.

That leaves about 1,200 bytes.

### Making no garbage at all

When those bytes are used up the garbage has to be collected. That takes 0.8 seconds on a Model B, and the game stands still. In the first version of this program it happened every five seconds. Now it never happens while you play, because nothing in the game makes garbage any more.

`CAR`, `SETQ`, `RPLACA`, `VDU`, `SOUND` and `INKEY` for a key use no memory. Every new number does, such as the values of `(SUB1 N)`, `(TIME)` or `(RANDOM 5)`, and so does every new list. The solution is to count without numbers, by walking along lists that are there already:

- **The dots that are left.** `LEFT-OVER` begins as `DOTS`, the list of all the dots. For each dot eaten it becomes its own CDR, and when it is NIL the maze is empty. It does not matter that the dots are not eaten in that order, as only the length counts.
- **Fright.** `LONG` is the last part of `DOTS`, 40 items long. The ghosts are frightened until `FRIGHT` has come to its end.
- **The score.** `DIGITS` is a ring with the characters 0 to 9: after 9 comes 0 again. `SCORE` is a list of four places in that ring, one for each digit. To add 1 is to go one place further, and if that place is 0, the next digit goes on as well:

  ```lisp
  (DEFUN BUMP (S)
     (COND
        (S (RPLACA S (CDAR S))
           (COND ((EQ (CAR S) DIGITS) (BUMP (CDR S)))))))
  ```

- **Chance.** `LUCK` is a ring too, with the functions `CAR`, `CADR`, `CADDR` and `NULL` in it. `((CAR LUCK) GHOSTS)` is one of the three ghosts, or NIL. The ring also goes one place further whenever a key is pressed, so the player cannot foresee which it will be.
- **Time.** A loop that waits until `(TIME)` is large enough makes a new number each time round. `TICK`, in section 25.3, waits without looking at the clock.

`MAPC` is not as innocent as it looks: it makes a list of the values of the function, even if nobody wants it. The game uses `LOOP` instead.

There are still a few numbers in what happens between lives. `PLAY` therefore calls `RECLAIM` when `READY!` is shown, where a short pause seems natural. In tests of a minute on a Model B, the garbage was collected at those moments only.

## 25.6 Letting things glide: GAMERAM

However cleverly `MUNCH` is written, LISP has to draw every picture itself, and while it draws it cannot think. `GAMERAM` is a small program for sideways RAM that does the drawing. LISP tells it where things are and which way they go, and then works out the next step while they glide there. `MUNCHG` and `MUNCHG2` use it, and chapter 26 is all about it. Sideways, things now move by one pixel at a time, and up or down by two lines.

### Setting it up

Section 26.1 explains how to load `GAMERAM` into sideways RAM. After `*LISP`, load the version of the game for your machine with nothing else loaded, and play:

```lisp
(* 'EXEC! MUNCHG2)
(MODE 5)
(MUNCH)
```

On a Master without a second processor, use `MUNCHG` and `(MODE 133)`. If the value of `(MUNCH)` is `GAMERAM AND MODE 5 NEEDED`, `GAMERAM` was not found, or the mode is another one. The games call `GAMERAM` themselves, and do not need the file `GLIDE`.

### Shapes

LISP talks to `GAMERAM` with `OSWORD` number 180. The first four numbers of every list are the length of the list, the length of the answer, the operation, and 255, which `GAMERAM` replaces by 0 if all is well. Operation 2 defines a shape, 8 pixels wide and 16 lines high. This is the muncher with its mouth shut, shape 1:

```lisp
(OSWORD 180 '(21 4 2 255 1
   0 60 126 126 126 255 255 255
   255 255 255 126 126 126 60 0))
```

These lines are in the file, and not in a function, so LISP can forget them.

### One list for a whole step

A step is sent with a single call. `STEP` holds the numbers for it: first those for the step as a whole, and then eight for each thing that moves.

```lisp
(SETQ STEP
   (APPEND '(47 4 3 255 5 8 0) (NOUGHTS 40)))
(SETQ COUNT (CDDDR (CDR STEP)))
(SETQ THINGS (CDDDR COUNT))
```

Operation 3 is *go*. There are 5 things, which move in 8 pictures. The eight numbers of a thing are

```
x  y  dx  dy  shape  middle  colour  eaten
```

`x` and `y` are where it is, in pixels, and `dx` and `dy` are added to them in each picture. `middle` is the shape for the middle half of the step, which opens and shuts the muncher's mouth. `eaten` is a shape that disappears when it is half way, and that is how a dot is eaten.

As section 25.5 explains, new lists and numbers would bring the garbage collector into the game. The same list is therefore used all the time, and `RPLACA` changes the numbers in it. As the numbers themselves come from the lists that describe the places and directions, nothing new is made at all:

```lisp
(DEFUN PUT (S P W)
   (SETQ W (COND (W (CDR (CDDDR W))) (T '(0 . 0))))
   (RPLACA S (CADAR P))
   (SETQ S (CDR S))
   (RPLACA S (CDDAR P))
   (RPLACA (CDR S) (CAR W))
   (RPLACA (CDDR S) (CDR W)))
```

`S` is the part of the list for one thing, `P` the place it leaves, and `W` its direction, which now ends with `dx` and `dy`. A ghost remembers its own part of the list, so finding it takes no time either.

### Working while things move

```lisp
(DEFUN GO ()
   (OSWORD 180 STEP))
```

*Go* does not wait until the step has been made. It returns at once, and LISP reads the keys and lets the ghosts choose their next way while everything is still gliding. If LISP is ready first, the next *go* waits for the end of the step. This keeps the game at an even speed, and there is no need for `TICK`.

It also means that LISP is always one step ahead of the screen. `MUNCHG` and `MUNCHG2` therefore compare the place that a ghost is leaving, and not only the one it goes to, with that of the muncher.

### Dots and ghosts

`GAMERAM` draws in exclusive-or, so ghosts can cross each other and the dots without damage. A dot shows in another colour as long as a ghost is over it. Chapter 26 explains how this works, and how to use `GAMERAM` in programs of your own.

## 25.7 Two processors: MUNCH2 and MUNCHG2

A second processor has about 34,000 bytes left with the game loaded, and works faster. Both versions for it have a fourth ghost. They have so much memory that they can count with ordinary numbers and still never stop to collect garbage. Play them in `(MODE 5)`, also on a Master: with a second processor, the screen takes none of LISP's memory.

### MUNCH2

`MUNCH2` needs nothing but LISP, and draws everything four times in each step instead of twice.

It needs more characters than the 32 from 224 on. `(OSBYTE 20 3)` at the start of the file gives those from 128 on shapes of their own. The memory for them is in the BBC Micro, and not in the second processor, so LISP loses nothing.

More pictures also take more time, because each of them is sent to the BBC Micro one character at a time. `MUNCH2` makes about four steps a second in quarters, where `MUNCH` makes six in halves on the same machine.

### MUNCHG2

`MUNCHG2` has both speed and smoothness. For every step it sends one list of 47 numbers to the BBC Micro, and no pictures at all. While `GAMERAM` moves the muncher and four ghosts there, the second processor works out the next step undisturbed. In `MUNCHG` one processor has to do both, so it is a little slower than `MUNCH`, although it moves in smaller pieces.

## 25.8 Points to remember

- Store what a program asks for most. Here that is the neighbours of a place, and not its position.
- A list can contain itself, by way of `RPLACA` and `RPLACD`. Never print such a list. This includes the messages after an error, which show the arguments of each function: the game switches ESCAPE off with `(OSBYTE 229 1)`, and looks for the key itself.
- Functions are values. They can be kept in a list and called from there, as in `((CAR W) P)`.
- Functions that are needed only once can be thrown away after use.
- In a program that must run smoothly, avoid making new numbers and lists, and call `RECLAIM` at a moment when a pause does no harm. A list that exists already can often be used to count.
- Let something else do what LISP is slow at, and give it a whole step's work in one call.
- If a program can go on while its last request is being carried out, two processors really do work at the same time.

### Suggestions for further work

1. Design a maze of your own. Every place needs at least two ways out, as a ghost cannot turn back, and the number 69 in `MAKE-RINGS` is the number of dots, large ones included, less 40. `M` and `G` must both be in the middle column, and the places to the left and right of `G` must be open.
2. Change the numbers in `MAKE-WAYS` to use other keys: Z, X, : and / are −98, −67, −73 and −105.
3. Let the ghosts become faster in each new maze, by changing `BEAT`.
4. On a Master or a second processor there is room for more. Add a fourth ghost, or a fruit that appears now and then.
5. Give each ghost a character of its own. One could aim for a place some steps in front of the muncher, using `GOING`.
6. Change the 8 pictures in a step of `MUNCHG2` to 16, with `dx` and `dy` half as large. Why is that not possible sideways?
7. Give the ghosts of `MUNCHG` a second shape for the middle of a step, with their feet in another position.
8. Write another game with `GAMERAM`. Chapter 26 has some suggestions.

## 25.9 The listings

`MUNCH2`, `MUNCHG` and `MUNCHG2` are too long to repeat here, as much of them is the same as in `MUNCH`. They are annotated: read them in [`src/lispsrc`](../src/lispsrc), or with `*TYPE MUNCHG2` on the disc. This is `MUNCH`:

```lisp
; MUNCH - a maze game in the style of Pac-Man, for LISP 6.00
; Written in LISP only: it needs neither UTILS nor MATHRAM.
; See chapter 25 of the addendum.
;
; Load this in MODE 7, with nothing else loaded, then:
;   (MODE 5)     on a Model B, or with a second processor
;   (MODE 133)   on a Master
;   (MUNCH)
; Use the cursor keys to move, and ESCAPE to stop.
;
; To have enough memory on a Model B, the end of this file throws
; away the parts of LISP that the game does not use: SPRINT, XTAB,
; CHARCOUNT, BYTES, DEFUN, DEFMACRO and QUASIQUOTE.
; Start LISP again to have them back.
;
; While you play, this makes no garbage at all, so that the game
; never stops to collect it.  See Counting without numbers, below.
;
; Every place in the maze is a list that contains the places next
; to it, so that a move is only a CAR or CDR, without arithmetic:
;
;   ((tile . (x . y)) . ((up . left) . (down . right)))
;
; Where there is a wall, it has NIL.  These lists go round in
; circles, so never let LISP print one!

; ---- Characters ----
;
; All but the wall are two characters, one above the other
; A wall
(VDU 23 224 0 126 66 66 66 66 126 0)
; A dot
(VDU 23 226 0 0 0 0 0 0 24 24)
(VDU 23 227 24 24 0 0 0 0 0 0)
; A pill
(VDU 23 228 0 0 0 0 24 60 60 60)
(VDU 23 229 60 60 60 24 0 0 0 0)
; The muncher: mouth shut
(VDU 23 230 0 60 126 126 126 255 255 255)
(VDU 23 231 255 255 255 126 126 126 60 0)
; up
(VDU 23 232 0 0 66 66 66 231 231 255)
(VDU 23 233 255 255 255 126 126 126 60 0)
; left
(VDU 23 234 0 60 126 62 62 31 31 15)
(VDU 23 235 15 31 31 62 62 126 60 0)
; down
(VDU 23 236 0 60 126 126 126 255 255 255)
(VDU 23 237 255 231 231 66 66 66 0 0)
; right
(VDU 23 238 0 60 126 124 124 248 248 240)
(VDU 23 239 240 248 248 124 124 126 60 0)
; A ghost
(VDU 23 240 0 60 126 126 90 90 219 219)
(VDU 23 241 255 255 255 255 255 255 182 182)
; A frightened ghost
(VDU 23 242 0 60 126 126 90 90 219 255)
(VDU 23 243 255 170 170 85 255 255 182 182)
; The same between two places: top left, top right, bottom left,
; bottom right.  The muncher:
(VDU 23 244 0 3 7 7 7 15 15 15)
(VDU 23 245 0 192 224 224 224 240 240 240)
(VDU 23 246 15 15 15 7 7 7 3 0)
(VDU 23 247 240 240 240 224 224 224 192 0)
; A ghost
(VDU 23 248 0 3 7 7 5 5 13 13)
(VDU 23 249 0 192 224 224 160 160 176 176)
(VDU 23 250 15 15 15 15 15 15 11 11)
(VDU 23 251 240 240 240 240 240 240 96 96)
; A frightened ghost
(VDU 23 252 0 3 7 7 5 5 13 15)
(VDU 23 253 0 192 224 224 160 160 176 240)
(VDU 23 254 15 10 10 5 15 15 11 11)
(VDU 23 255 240 160 160 80 240 240 96 96)

; ---- Pictures ----
;
; A picture is (colour top bottom), and for things that move also
; the four characters of the picture halfway between two places
(SETQ DOT '(2 226 227))
(SETQ PILL '(2 228 229))
(SETQ SPACE '(2 32 32))
(SETQ SHUT '(2 230 231 244 245 246 . 247))
(SETQ GHOST '(1 240 241 248 249 250 . 251))
(SETQ SCARED '(3 242 243 252 253 254 . 255))

; ---- Making the maze ----
;
; This is done now, and the functions for it are thrown away at the
; end of the file, as a Model B has no room for them in MODE 5.
;
; The left half and the middle; the right half is its reflection.
; # is a wall, o a dot, O a pill and _ an empty place.  The
; muncher starts at M, and the ghosts at G
(SETQ MAZE '(
   #ooooooo##
   #O##o##o##
   #ooooooooo
   #o##o#o###
   #oooo#oooo
   ####o####_
   ____o#___G
   ####o#_###
   #ooooooooo
   #o##o###o#
   #O##o###o#
   #ooooooooM
))

; The list A backwards, in front of B
(DEFUN TURN-ONTO (A B)
   (LOOP
      (WHILE A B)
      (SETQ B (CONS (CAR A) B))
      (SETQ A (CDR A))))

; ABOVE has the places of the row before.  The first and last rows
; are only wall, and nothing is made for them
(DEFUN BUILD (ROWS (ABOVE) (Y . 4) (L))
   (SETQ DOTS NIL)
   (SETQ PILLS NIL)
   (SETQ SPACES NIL)
   (LOOP
      (WHILE ROWS)
      (SETQ L (EXPLODE (CAR ROWS)))
      (SETQ ABOVE
         (BUILD-ROW
            (APPEND L (CDR (TURN-ONTO L NIL)))
            ABOVE
            COLUMNS))
      (SETQ Y (PLUS Y 2))
      (SETQ ROWS (CDR ROWS)))
   ; The first place first: the garbage collector follows the links
   ; from there, and that is the quickest order for it
   ; The pills follow the dots, in the same list
   (SETQ DOTS (TURN-ONTO DOTS PILLS))
   (SETQ SPACES (TURN-ONTO SPACES NIL))
   'DONE)

; All places in a column share the number in COLUMNS, which saves
; memory
(SETQ COLUMNS '(0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18))

(DEFUN BUILD-ROW (CHARS ABOVE XS (ROW) (P) (LAST))
   (LOOP
      (WHILE CHARS)
      (SETQ P (PLACE (CAR CHARS) (CAR XS)))
      (COND
         (P (JOIN P (COND (ABOVE (CAR ABOVE))) LAST)))
      (SETQ ROW (CONS P ROW))
      (SETQ LAST P)
      (SETQ XS (CDR XS))
      (COND (ABOVE (SETQ ABOVE (CDR ABOVE))))
      (SETQ CHARS (CDR CHARS)))
   (SETQ ROW (TURN-ONTO ROW NIL))
   ; If the row is open at both ends, it is a tunnel
   (COND ((AND LAST (CAR ROW)) (JOIN (CAR ROW) NIL LAST)))
   ROW)

; The place for the character C, or NIL for a wall
(DEFUN PLACE (C X (P))
   (COND
      ((EQ C '#) NIL)
      (T (SETQ P
            (CONS (CONS NIL (CONS X Y))
               (CONS (CONS NIL NIL) (CONS NIL NIL))))
         (COND
            ((EQ C 'o) (SETQ DOTS (CONS P DOTS)))
            ((EQ C 'O) (SETQ PILLS (CONS P PILLS)))
            (T (SETQ SPACES (CONS P SPACES))))
         (COND
            ((EQ C 'M) (SETQ START P))
            ((EQ C 'G) (SETQ HOME P)))
         P)))

; Join the place P to the one above it and the one on its left
(DEFUN JOIN (P A L)
   (COND (A (RPLACA (CADR P) A) (RPLACA (CDDR A) P)))
   (COND (L (RPLACD (CADR P) L) (RPLACD (CDDR L) P))))

; ---- Directions ----
;
; A way is (move back key . picture).  Move is the function that
; takes a place to the next one, and back is the opposite way
(DEFUN MAKE-WAYS ()
   (SETQ UP (CONS CAADR '(NIL -58 2 232 233)))
   (SETQ LEFT (CONS CDADR '(NIL -26 2 234 235)))
   (SETQ DOWN (CONS CADDR '(NIL -42 2 236 237)))
   (SETQ RIGHT (CONS CDDDR '(NIL -122 2 238 239)))
   (RPLACA (CDR UP) DOWN)
   (RPLACA (CDR DOWN) UP)
   (RPLACA (CDR LEFT) RIGHT)
   (RPLACA (CDR RIGHT) LEFT)
   ; Lists without end: ghosts rest once in every five beats, and
   ; once in every two when they are frightened
   (SETQ BEAT (LIST T T T T NIL))
   (RPLACD (CDR (CDDDR BEAT)) BEAT)
   (SETQ SLOW (LIST T NIL))
   (RPLACD (CDR SLOW) SLOW)
   'DONE)

(MAKE-WAYS)
(BUILD MAZE)

; ---- Counting without numbers ----
;
; Every new number is garbage a moment later, and a game stands
; still while garbage is collected.  So this game counts by walking
; along lists that it has already, with CDR.
;
; DIGITS is a ring with the characters 0 to 9.  LUCK is a ring that
; chooses which ghost goes astray, or none.  LONG is the last 40 of
; the dots, and ghosts are frightened for as many steps
(DEFUN MAKE-RINGS ((N . 69))
   (SETQ DIGITS (LIST 48 49 50 51 52 53 54 55 56 57))
   (RPLACD (CDDDR (CDDDR (CDDDR DIGITS))) DIGITS)
   (SETQ LUCK (LIST CAR NULL CADR CAR NULL CADDR CADR))
   (RPLACD (CDDDR (CDDDR LUCK)) LUCK)
   (SETQ LONG DOTS)
   (LOOP
      (UNTIL (ZEROP N))
      (SETQ LONG (CDR LONG))
      (SETQ N (SUB1 N)))
   'DONE)

(MAKE-RINGS)

; ---- Drawing ----
;
; Draw the picture S at the place P.  VDU 10 and 8 move down and
; back for the bottom half
(DEFUN DRAW (P S)
   (VDU 31 (CADAR P) (CDDAR P)
      17 (CAR S) (CADR S) 10 8 (CADDR S)))

; Draw S halfway from the place P to Q, the next one the way W.  P
; becomes the upper or left one of the two.  At the ends of the
; tunnel there is no room to draw it
(DEFUN HALF (W P Q S)
   (COND ((OR (EQ W UP) (EQ W LEFT)) (SETQ P Q)))
   (VDU 31 (CADAR P) (CDDAR P) 17 (CAR S))
   (COND
      ((OR (EQ W UP) (EQ W DOWN))
         (VDU 32 10 8 (CADR S) 10 8 (CADDR S) 10 8 32))
      ((LESSP (CADAR P) 18)
         (SETQ S (CDDDR S))
         (VDU (CAR S) (CADR S) 10 8 8 (CADDR S) (CDDDR S)))))

; Put the tile S in all the places in the list L
(DEFUN FILL (L S)
   (LOOP
      (WHILE L)
      (RPLACA (CAAR L) S)
      (DRAW (CAR L) S)
      (SETQ L (CDR L))))

; Fill the screen with wall, and then make the places
(DEFUN DRAW-MAZE ((L))
   (SETQ L LONG)
   (VDU 31 0 2 17 3)
   ; 40 times 14 characters
   (LOOP
      (WHILE L)
      (VDU 224 224 224 224 224 224 224 224 224 224 224 224 224 224)
      (SETQ L (CDR L)))
   (FILL SPACES SPACE)
   (FILL DOTS DOT)
   (FILL PILLS PILL))

(DEFUN MESSAGE (M)
   (VDU 31 7 30 17 1)
   (PRINC M))

; ---- The muncher ----
;
; It is at PAC and going the way GOING.  WANT is the way of the last
; key pressed, which it takes as soon as there is an opening
(DEFUN LOOK (W)
   (COND ((INKEY (CADDR W)) (SETQ LUCK (CDR LUCK)) (SETQ WANT W))))

(DEFUN MOVE-PAC ((P))
   (COND (((CAR WANT) PAC) (SETQ GOING WANT)))
   (SETQ OLD NIL)
   (COND
      ((SETQ P ((CAR GOING) PAC))
         (SETQ OLD PAC)
         (HALF GOING PAC P SHUT)
         (SETQ PAC P)
         (EAT (CAAR P)))))

; The second half of its step
(DEFUN PAC-ARRIVES ()
   (COND (OLD (DRAW OLD SPACE)))
   (DRAW PAC (CDDDR GOING)))

; What was in the place that it has come to
(DEFUN EAT (TILE)
   (COND
      ((EQ TILE SPACE))
      (T (RPLACA (CAR PAC) SPACE)
         (SETQ LEFT-OVER (CDR LEFT-OVER))
         (COND
            ((EQ TILE DOT)
               (ADD-SCORE SCORE '(T))
               (SOUND 17 -8 (COND ((CAR SLOW) 100) (T 120)) 1))
            (T (ADD-SCORE SCORE '(T T T T T))
               (SETQ FRIGHT FRIGHT-TIME))))))

; SCORE has four places in the ring of digits, the tens first.  Add 1
; to the digit at S.  After 9 comes 0, and 1 more for the next digit
(DEFUN BUMP (S)
   (COND
      (S (RPLACA S (CDAR S))
         (COND ((EQ (CAR S) DIGITS) (BUMP (CDR S)))))))

; Do that for each item of L, and show the score.  MAPC would make
; a new list of the results, but LOOP makes no garbage
(DEFUN ADD-SCORE (S L)
   (LOOP
      (WHILE L)
      (BUMP S)
      (SETQ L (CDR L)))
   (VDU 31 0 0)
   (SHOW))

; Print the score.  Its last digit is always 0
(DEFUN SHOW ()
   (VDU 17 2 (CAAR (CDDDR SCORE)) (CAAR (CDDR SCORE))
      (CAADR SCORE) (CAAR SCORE) 48))

; ---- The ghosts ----
;
; A ghost is a list (place way side-first): where it is, how it got
; there, and whether it prefers to go sideways or up and down.
;
; F is MOVE-GHOST or TOUCH, to be done for every ghost
(DEFUN ALL-GHOSTS (F (L))
   (SETQ L GHOSTS)
   (LOOP
      (WHILE L)
      (F (CAR L))
      (SETQ L (CDR L))))

; P is where it is, and BACK the way it came from, which it never
; takes.  SIDE and TALL are the ways that lead to the muncher, or
; away from it if the ghost is frightened.  Now and then a
; ghost goes STRAY, or else they would all come together
(DEFUN MOVE-GHOST (G (P) (BACK) (SIDE) (TALL) (NEXT))
   (SETQ P (CAR G))
   (SETQ BACK (CADR (CADR G)))
   (SETQ SIDE
      (COND ((LESSP (CADAR PAC) (CADAR P)) LEFT) (T RIGHT)))
   (SETQ TALL
      (COND ((LESSP (CDDAR PAC) (CDDAR P)) UP) (T DOWN)))
   (COND
      ((OR FRIGHT (EQ G STRAY))
         (SETQ SIDE (CADR SIDE))
         (SETQ TALL (CADR TALL))))
   (OR (AND (CADDR G) (TRY SIDE))
      (TRY TALL)
      (TRY SIDE)
      (TRY (CADR SIDE))
      (TRY (CADR TALL)))
   (RPLACA (CDR G) NEXT)
   (RPLACA G ((CAR NEXT) P))
   (HALF NEXT P (CAR G) (COND (FRIGHT SCARED) (T GHOST))))

; The second half of its step: tidy the place behind it, which is
; the next one the opposite way
(DEFUN ARRIVE (G (P))
   (SETQ P ((CAR (CADR (CADR G))) (CAR G)))
   (DRAW P (CAAR P))
   (DRAW (CAR G) (COND (FRIGHT SCARED) (T GHOST)))
   (TOUCH G))

; If there is an opening the way W, that is the NEXT way
(DEFUN TRY (W)
   (COND
      ((EQ W BACK) NIL)
      (((CAR W) P) (SETQ NEXT W) T)))

; Has the ghost G met the muncher?
(DEFUN TOUCH (G)
   (COND
      ((NOT (EQ (CAR G) PAC)))
      (FRIGHT
         (ADD-SCORE (CDR SCORE) '(T T))
         (SOUND 17 -15 200 4)
         (RPLACA G HOME)
         (DRAW PAC SHUT))
      (T (SETQ ALIVE NIL))))

; ---- The game ----
;
; One life.  ALIVE is NIL at the end if it was caught
(DEFUN PLAY ((OLD) (FRIGHT) (GHOSTS) (STRAY) (N . 12))
   (SETQ ALIVE T)
   (SETQ GOING LEFT)
   (SETQ WANT LEFT)
   (SETQ PAC START)
   (SETQ GHOSTS
      (LIST (LIST HOME LEFT T)
            (LIST (CDADR HOME) RIGHT NIL)
            (LIST (CDDDR HOME) LEFT NIL)))
   (DRAW PAC SHUT)
   (MESSAGE 'READY!!)
   ; Collect the garbage now, and not in the middle of the chase
   (RECLAIM)
   (LOOP
      (UNTIL (ZEROP N))
      (TICK)
      (SETQ N (SUB1 N)))
   (MESSAGE '! ! ! ! ! ! )
   (LOOP
      (LOOK UP) (LOOK LEFT) (LOOK DOWN) (LOOK RIGHT)
      (MOVE-PAC)
      (ALL-GHOSTS TOUCH)
      (WHILE LEFT-OVER)
      (COND
         (FRIGHT
            (SETQ FRIGHT (CDR FRIGHT))))
      (SETQ BEAT (CDR BEAT))
      (SETQ SLOW (CDR SLOW))
      (COND
         ((CAR (COND (FRIGHT SLOW) (T BEAT)))
            (ALL-GHOSTS MOVE-GHOST)
            (TICK)
            (PAC-ARRIVES)
            (ALL-GHOSTS ARRIVE))
         ; While they rest, choose which one goes astray
         (T (SETQ LUCK (CDR LUCK))
            (SETQ STRAY ((CAR LUCK) GHOSTS))
            (TICK)
            (PAC-ARRIVES)))
      (WHILE ALIVE (DIE))
      ; ESCAPE
      (UNTIL (INKEY -113) (SETQ ALIVE NIL) (SETQ LIVES 1))
      (TICK))
   (DRAW PAC SPACE)
   (ALL-GHOSTS '(LAMBDA (G) (DRAW (CAR G) (CAAAR G)))))

; Keep time, without making any garbage.  This adds a silent note of
; 5 or 10 hundredths of a second to the queue of sound channel 3.
; If the queue is full, SOUND waits until there is room
(DEFUN TICK ()
   (SOUND 3 0 0 (COND ((CAR SLOW) 1) (T 2))))

(DEFUN DIE ((N . 140))
   (LOOP
      (UNTIL (ZEROP N))
      (SOUND 17 -12 N 2)
      (DRAW PAC (COND ((SETQ OLD (NOT OLD)) SHUT) (T SPACE)))
      (TICK)
      (SETQ N (DIFFERENCE N 10))))

; First ESCAPE becomes an ordinary key, blue takes the place of
; white, and the cursor is switched off
(DEFUN MUNCH ((SCORE) (LIVES . 3) (FRIGHT-TIME)
              (LEFT-OVER) (ALIVE . T))
   (OSBYTE 229 1)
   (VDU 12 19 3 4 0 0 0 23 1 0 0 0 0 0 0 0 0 0)
   (SETQ FRIGHT-TIME LONG)
   (SETQ SCORE (LIST DIGITS DIGITS DIGITS DIGITS))
   (LOOP
      (UNTIL (ZEROP LIVES))
      ; A new maze.  Each time, ghosts are frightened less long
      (COND
         ((NOT LEFT-OVER)
            (DRAW-MAZE)
            (SETQ LEFT-OVER DOTS)
            (COND
               ((CDDDR (CDDDR (CDDDR FRIGHT-TIME)))
                  (SETQ FRIGHT-TIME (CDDR (CDDDR FRIGHT-TIME)))))))
      (VDU 31 13 0 17 2)
      (PRINC 'LIVES BLANK LIVES)
      (PLAY)
      (COND ((NOT ALIVE) (SETQ LIVES (SUB1 LIVES)))))
   (MESSAGE 'GAME! OVER)
   (VDU 31 7 31)
   (SHOW)
   (OSBYTE 21 0)
   (OSBYTE 229 0)
   (VDU 23 1 1 0 0 0 0 0 0 0 31 0 31)
   'BYE)

; ---- Saving memory ----
;
; Each number in a function takes 4 bytes, also if there are more of
; the same.  SHARE goes through a function, and lets equal numbers
; use the same 4 bytes
(SETQ SEEN NIL)

(DEFUN SHARE (L)
   (LOOP
      (UNTIL (ATOM L))
      (COND
         ((NUMBERP (CAR L)) (RPLACA L (FIND (CAR L) SEEN)))
         (T (SHARE (CAR L))))
      (SETQ L (CDR L))))

(DEFUN FIND (N S)
   (LOOP
      (WHILE S (SETQ SEEN (CONS N SEEN)) N)
      (UNTIL (EQ N (CAR S)) (CAR S))
      (SETQ S (CDR S))))

(MAPC '(LAMBDA (F) (SHARE (EVAL F)))
   '(DRAW HALF FILL DRAW-MAZE MESSAGE LOOK MOVE-PAC PAC-ARRIVES
     EAT BUMP ADD-SCORE SHOW ALL-GHOSTS MOVE-GHOST ARRIVE TRY
     TOUCH PLAY TICK DIE MUNCH))

; Throw away what is no longer needed
(MAPC '(LAMBDA (N) (SET N NIL))
   '(SHARE FIND SEEN DEFUN MAZE COLUMNS TURN-ONTO
     BUILD BUILD-ROW PLACE JOIN MAKE-WAYS
     MAKE-RINGS
     SPRINT CHARCOUNT XTAB QUASIQUOTE QQ_ DEFMACRO BYTES))
(RECLAIM)
```

# Chapter 26: Moving shapes with GAMERAM

`GAMERAM` is a machine-code program that moves shapes over the screen for LISP. A program says where each shape is and which way it goes, and `GAMERAM` moves it there smoothly, 50 times a second. Meanwhile LISP can do something else, such as working out what must happen next. That makes it useful for games, and `MUNCHG` and `MUNCHG2` in chapter 25 are built on it.

- Section 26.1 explains how to set it up and how LISP uses it.
- Sections 26.2 and 26.3 are about making shapes, and letting them glide.
- Section 26.4 has two examples, `BOUNCE` and `STEER`.
- Section 26.5 is about making programs fast enough.
- Sections 26.6 and 26.7 explain how `GAMERAM` works, and list all its operations.

This chapter needs LISP 6.00 and a computer with sideways RAM. `GAMERAM` is a separate program from `MATHRAM` in chapter 24, and neither needs the other. If you have enough sideways RAM, both can be there at the same time.

## 26.1 Setting up and using GAMERAM

### Loading it

`GAMERAM` is 2K long. Like `MATHRAM`, it occupies a sideways bank of its own, and keeps its shapes and tables in that same bank. It therefore takes none of LISP's memory, but the bank must be RAM, and it must be possible to write to it. `GAMERAM` would not work in a ROM or an EPROM.

It is on the disc `LISP600GAMES.ssd`. On a Master, load LISP and `GAMERAM` into two different banks. Any of the banks 4 to 7 will do:

```
*SRLOAD R.LISP600 8000 4
*SRLOAD R.GAMERAM 8000 5
```

Then press CTRL-BREAK, to let the computer find the new programs. On a Model B, use the loader supplied with the sideways RAM board to load both files at &8000, leave the bank that holds `GAMERAM` writable, and press CTRL-BREAK. Both programs stay there until the computer is switched off.

`*HELP` shows whether all is well. Its list should contain the line `GAMES 0.01`, as `GAMES` is the name by which `GAMERAM` announces itself. If it is `GAMES 0.01 needs sideways RAM`, the bank cannot be written to.

### The LISP file

The file `GLIDE`, on the same disc, has LISP functions that call `GAMERAM`. After `*LISP`, load it in MODE 7:

```lisp
(* 'EXEC! GLIDE)
```

This takes about 12 seconds, and the functions take 3,167 bytes. Then choose the graphics mode: `(MODE 5)` on a Model B or with a second processor, or `(MODE 133)` on a Master. `GAMERAM` works in no other modes. `(BOUNCE 10)` is a quick test: three balls should bounce about for four seconds.

| Call | What it does |
|---|---|
| `(SHAPE n rows)` | gives `GAMERAM` shape *n*, from 1 to 16 |
| `(GLIDE-ON)` | begins. Use it after choosing the mode or clearing the screen |
| `(THING x y dx dy s k)` | makes a thing that can move |
| `(GLIDE things n)` | lets a list of things glide during *n* pictures |
| `(GLIDE-WAIT)` | waits until everything has arrived |
| `(GLIDE-OFF)` | takes everything away, and stops |

### Error messages

A mistake stops the program with error 15 and one of these messages:

| Message | Meaning |
|---|---|
| `(GAMERAM IS NOT IN SIDEWAYS RAM)` | it is not loaded, or its bank cannot be written to |
| `(WRONG NUMBER OR MODE)` | there is no shape with that number, there are more than five things, or the mode is not 5 or 133 |

After any error, or after ESCAPE, type `(GLIDE-OFF)`. Until then `GAMERAM` goes on working at every picture, and it must not do that when the mode is changed.

### How LISP calls GAMERAM

As section 24.1 explains, `(OSWORD n list)` offers a list of numbers to the programs in the sideways banks. `GAMERAM` answers to 180. This call asks what it can do:

```lisp
(PROGN
   (OSWORD 180 '(7 7 0 255 0 0 0))
   (BYTES 1539 4))
```

The first two numbers say that 7 bytes are sent and 7 are to come back. The 0 is the operation, and the 255 is a place for `GAMERAM` to report how it went. The value is `(0 1 5 16)`: all went well, this is version 1, and there can be 5 things and 16 shapes. In `GLIDE`, all calls are made by one function:

```lisp
(DEFUN G-CALL (OP L (S))
   (OSWORD 180 (CONS 48 (CONS 7 (CONS OP (CONS 255 L)))))
   (SETQ S (PEEK 1539))
   (COND
      ((ZEROP S))
      ((EQ S 255) (ERROR '(GAMERAM IS NOT IN SIDEWAYS RAM)))
      (T (ERROR '(WRONG NUMBER OR MODE)))))
```

## 26.2 Shapes

A shape is 8 pixels wide and 16 lines high. As a pixel of MODE 5 is twice as wide as it is high, that is a square. `SHAPE` takes it as a picture, in which `#` is a dot and any other letter or `_` is not:

```lisp
(SETQ ARROW-UP '(
   ___##___
   ___##___
   __####__
   __####__
   _######_
   _######_
   ########
   ########
   ___##___
   ___##___
   ___##___
   ___##___
   ___##___
   ___##___
   ___##___
   ___##___))
(SHAPE 2 ARROW-UP)
```

LISP reads each row as an identifier. `ROW-BYTE` takes it apart with `EXPLODE`, and works out the number that stands for it, just like the numbers after `VDU 23`:

```lisp
(DEFUN ROW-BYTE (ROW (N . 0))
   (SETQ ROW (EXPLODE ROW))
   (LOOP
      (WHILE ROW N)
      (SETQ N (PLUS N N (COND ((EQ (CAR ROW) '#) 1) (T 0))))
      (SETQ ROW (CDR ROW))))
```

Every character doubles the number so far, and a `#` adds 1. `SHAPE` does this for all 16 rows with `MAPC`, which returns the list of the values.

Once `GAMERAM` has a shape, it keeps it until the computer is switched off, even if LISP is started again. The picture is then no longer needed, and `(SETQ ARROW-UP NIL)` gives its memory back.

## 26.3 Things that glide

### A first try

A *thing* is a shape somewhere on the screen. `THING` makes one from its place, its speed, its shape and its colour. With shape 2 from the last section, and in MODE 5:

```lisp
(VDU 12)
(GLIDE-ON)
(SETQ A (THING 20 200 1 -1 2 1))
(GLIDE (LIST A) 100)
```

The arrow glides upwards and to the right for two seconds. `(GLIDE-OFF)` takes it away.

| Item | Meaning |
|---|---|
| `x` | from 0 at the left to 152 at the right |
| `y` | from 0 at the top to 240 at the bottom |
| `dx`, `dy` | what is added to `x` and `y` in each picture. They may be negative |
| `s` | the number of the shape |
| `k` | its colour, from 1 to 3 |

The place is that of the top left corner. Note that `y` is counted from the top, and in lines, unlike the numbers of `PLOT`. The television shows 50 pictures a second, so a thing with a `dx` of 1 crosses the whole screen in three seconds.

With an `x` of more than 152 a thing is not shown. It can therefore leave the screen at the right and come back at the left. There is no such freedom for `y`, which must stay between 0 and 240.

### Text and scrolling

`(VDU 12)` clears the screen, and that is more than tidiness. When text reaches the bottom of the screen, everything moves up. `GAMERAM` does not notice this, and the things leave pieces behind. So clear the screen before `GLIDE-ON`, and do not let it scroll or clear it again before `GLIDE-OFF`. `VDU 31` can print text anywhere without scrolling, as long as it stays away from the last character of the bottom line.

### One step after another

`GLIDE` does not wait until the things have arrived. It returns as soon as `GAMERAM` has begun, so LISP can work out the next step while they are on their way. If the next `GLIDE` comes too early, it waits for the end of the last one. A program that is always in time therefore keeps an even speed without looking at the clock.

`GLIDE` also brings the things up to date. When it returns, `A` is already `(120 100 1 -1 2 0 1 0)`, the place where the arrow will be. Calling it again makes the arrow go on from there. Change `dx` and `dy` with `RPLACA` to make it turn. The first three lines here only make a clean screen, so that your typing does not scroll it:

```lisp
(GLIDE-OFF)
(VDU 12)
(GLIDE-ON)
(RPLACA (CDDR A) -1)
(GLIDE (LIST A) 100)
```

Always give the things in the same order, since `GAMERAM` knows them only by their place in the list. One that is left out at the end stays where it is. To take a thing away, give it shape 0.

### Things on top of each other

Things are drawn in exclusive-or, so they can pass over each other and over anything else on the screen without damage. Where they overlap, the colours mix: 1 and 2 make 3, and two things of the same colour make a hole.

## 26.4 Two examples: BOUNCE and STEER

### Bouncing balls

`(BOUNCE 40)` lets three balls bounce about, for 40 steps of 20 pictures:

```lisp
(DEFUN BOUNCE (N (BALLS))
   (SETQ BALLS
      (LIST (THING 0 0 1 2 1 1)
            (THING 72 120 -2 3 1 2)
            (THING 140 60 -1 -1 1 3)))
   (SHAPE 1 BALL)
   (VDU 12)
   (GLIDE-ON)
   (LOOP
      (UNTIL (ZEROP N) (GLIDE-OFF))
      (MAPC '(LAMBDA (B) (TURN B 20)) BALLS)
      (GLIDE BALLS 20)
      (SETQ N (SUB1 N))))
```

Before each step, `TURN` looks where a ball would be at the end of it. If that is outside the screen, `REBOUND` changes the sign of its speed:

```lisp
(DEFUN TURN (B N)
   (REBOUND B N 152)
   (REBOUND (CDR B) N 240))

(DEFUN REBOUND (P N MAX (V))
   (SETQ V (NEXT P N))
   (COND
      ((OR (MINUSP V) (GREATERP V MAX))
         (RPLACA (CDDR P) (MINUS (CADDR P))))))
```

The same function serves for both directions. The speed `dx` is two places after `x` in the list, and `dy` is two places after `y`. `REBOUND` can therefore be given the list from `x` on, or from `y` on, and need not know which it is.

### Steering

`(STEER)` puts a ball in the middle of the screen, which moves as long as a cursor key is held down. The space bar stops the program:

```lisp
(DEFUN STEER ((B))
   (SETQ B (THING 72 120 0 0 1 2))
   (SHAPE 1 BALL)
   (VDU 12)
   (GLIDE-ON)
   (LOOP
      (UNTIL (INKEY -99) (GLIDE-OFF))
      (RPLACA (CDDR B)
         (COND ((INKEY -26) -1) ((INKEY -122) 1) (T 0)))
      (RPLACA (CDDDR B)
         (COND ((INKEY -58) -2) ((INKEY -42) 2) (T 0)))
      (TURN B 8)
      (GLIDE (LIST B) 8)))
```

A step is only 8 pictures here, or a sixth of a second, so that the ball obeys quickly. It is always in motion or waiting for the next step, but never jumps, however irregularly LISP works.

## 26.5 Making it fast enough

Movement is only even if LISP has the next step ready in time. These are the times that a call of `GLIDE` takes, measured in pictures of 1/50 second:

| Things | Model B | Second processor |
|---|---|---|
| 1 | 3 | 2 |
| 3 | 9 | 5 |
| 5 | 14 | 8 |

A step must take at least as many pictures as this, plus the time for the program's own work. That is why `BOUNCE` uses 20. If a program is late, everything stands still for a moment, and nothing else goes wrong.

`GLIDE` was written to be easy to use, and not to be fast. Most of its time goes into making a new list of numbers for each step, which also means garbage. If that is too slow, do as `MUNCHG` does in section 25.6: keep one list for `OSWORD`, and only change the numbers in it with `RPLACA`. `MUNCHG2` moves five things in steps of 8 pictures in that way, and has time left to let four ghosts think.

These also help:

- **Longer steps** leave more time, but keys are then obeyed later.
- **A second processor** does not lose any time to the drawing, as `GAMERAM` works in the BBC Micro itself. On a Model B, moving five things takes up to a quarter of the computer's time.
- **Fewer things** make every step shorter. What does not move can be drawn once with `VDU` or `PLOT`.

## 26.6 How GAMERAM works

### Fifty times a second

Each time the television begins a new picture, the operating system can call a program: this is *event 4*. `GLIDE-ON` puts `GAMERAM` in line for it. From then on, whatever LISP is doing is interrupted 50 times a second for a few thousandths of a second. `GAMERAM` adds `dx` and `dy` to every place, draws, and lets LISP continue. LISP notices nothing, except that it works a little more slowly.

`GLIDE-OFF` puts everything back as it was. This is why it must not be forgotten.

### Drawing without flicker

As in section 23.17, drawing something a second time in exclusive-or takes it away. The simplest way to move a shape would be to take it away completely, and then to draw it in its new place. But then there are moments when it is not there at all, and it flickers. `GAMERAM` works line by line: in each line of a shape, the old one is taken away and the new one drawn at once.

Things that have not moved or changed are not drawn again.

### On a Master

In MODE 133 the screen is in shadow memory, at the same addresses as LISP's own memory. `GAMERAM` switches to it before drawing, and back again afterwards. On other computers it accepts MODE 5 only, and refuses if the screen is not where it expects it, rather than drawing into LISP's memory.

## 26.7 All operations

Every call is `(OSWORD 180 list)`, and every list begins with its length, the length of the answer (at least 4), the operation and 255. The status comes back at 1539: 0 if all is well, 1 for an unknown operation, 2 for a wrong number or mode, and still 255 if there is no `GAMERAM`.

| Operation | What it does | What follows in the list |
|---|---|---|
| 0 | tells what it can do, in 7 bytes | |
| 1 | begins: `GLIDE-ON` | |
| 2 | takes a shape: `SHAPE` | its number, and 16 rows |
| 3 | waits for the end of the last step, and begins the next: `GLIDE` | see below |
| 4 | takes everything away, and stops: `GLIDE-OFF` | |
| 5 | waits for the end of the last step: `GLIDE-WAIT` | |

For operation 3 there are first three numbers for the whole step: how many things there are, during how many pictures they move, and 0. The last may also be a larger number of pictures, over which the movement is spread. `MUNCHG` uses 8 and 12: everything moves 8 times, spread over 12 pictures. Then there are eight numbers for each thing:

| Number | Meaning |
|---|---|
| 1, 2 | `x` and `y` |
| 3, 4 | `dx` and `dy` |
| 5 | the shape, or 0 for none |
| 6 | the shape for the middle half of the step, or 0 if it does not change |
| 7 | the colour |
| 8 | 0, or a shape of colour 2 that is rubbed out half way |

`THING` makes the sixth and eighth number 0. The sixth is for things that move their legs or their mouth. The eighth is for things that eat: the shape is drawn in exclusive-or exactly where the thing is going, so it must be there already.

The [guide to GAMES](../src/games/README.md) describes the same for those who want to write machine code.

## 26.8 Points to remember

- Load `GAMERAM` into sideways RAM that can be written to, in a different bank from LISP, and press CTRL-BREAK.
- Choose the mode and clear the screen first, then use `GLIDE-ON`. The screen must not scroll while things are on it. Use `GLIDE-OFF` before changing the mode, and after an error or ESCAPE.
- `GLIDE` returns at once. Do the thinking while things move.
- Give the things in the same order every time.
- If movement is not even, use more pictures in a step, or make less garbage.

### Suggestions for further work

1. Make a ball that falls: add 1 to its `dy` before every step, and let it bounce on the bottom of the screen.
2. Give `STEER` a second shape, such as an arrow for each direction, and let the ball change into it.
3. Write a function `MEET` that tells whether two things overlap. How far apart must their `x` or `y` be?
4. With `MEET` and `RANDOM`, write a game in which you catch things that fall down, or avoid them.
5. Write a version of `GLIDE` that uses the same list for every call. How much faster is it?

## 26.9 The complete listing of GLIDE

```lisp
; GLIDE - shapes that glide over the screen, for LISP 6.00
; Needs the program GAMERAM in sideways RAM.
; See chapter 26 of the addendum.
;
; Load this in MODE 7.  Then type (MODE 5) on a Model B or with a
; second processor, or (MODE 133) on a Master, and:
;   (BOUNCE 40)   three balls bounce about, for 40 steps
;   (STEER)       steer a ball with the cursor keys.  The space bar
;                 stops it
; If you stop a program with ESCAPE, type (GLIDE-OFF).

; ---- Calling GAMERAM ----

; Do operation OP, with the numbers in L.  48 is as long as the
; longest list, and 7 as the longest answer.  The status is at 1539
(DEFUN G-CALL (OP L (S))
   (OSWORD 180 (CONS 48 (CONS 7 (CONS OP (CONS 255 L)))))
   (SETQ S (PEEK 1539))
   (COND
      ((ZEROP S))
      ((EQ S 255) (ERROR '(GAMERAM IS NOT IN SIDEWAYS RAM)))
      (T (ERROR '(WRONG NUMBER OR MODE)))))

; Begin, after choosing the mode
(DEFUN GLIDE-ON () (G-CALL 1 NIL))

; Wait until everything has arrived
(DEFUN GLIDE-WAIT () (G-CALL 5 NIL))

; Take everything away, and stop
(DEFUN GLIDE-OFF () (G-CALL 4 NIL))

; ---- Shapes ----

; Give GAMERAM shape N, from 1 to 16.  ROWS has 16 rows of 8
; characters, in which # is a dot
(DEFUN SHAPE (N ROWS)
   (G-CALL 2 (CONS N (MAPC ROW-BYTE ROWS))))

; The number for one row: 128 for the first character, 64 for the
; second, and so on
(DEFUN ROW-BYTE (ROW (N . 0))
   (SETQ ROW (EXPLODE ROW))
   (LOOP
      (WHILE ROW N)
      (SETQ N (PLUS N N (COND ((EQ (CAR ROW) '#) 1) (T 0))))
      (SETQ ROW (CDR ROW))))

(SETQ BALL '(
   ________
   __####__
   _######_
   _######_
   _######_
   ########
   ########
   ########
   ########
   ########
   ########
   _######_
   _######_
   _######_
   __####__
   ________))

; ---- Things ----

; A thing at X and Y, that goes DX and DY further in each picture.
; It has the shape S and the colour K
(DEFUN THING (X Y DX DY S K)
   (LIST X Y DX DY S 0 K 0))

; Let the THINGS glide during N pictures.  This does not wait until
; they have arrived, but it does change their X and Y already
(DEFUN GLIDE (THINGS N)
   (G-CALL 3
      (CONS (HOW-MANY THINGS)
         (CONS N (CONS 0 (ALL-NUMBERS THINGS)))))
   (LOOP
      (WHILE THINGS)
      (ADVANCE (CAR THINGS) N)
      (ADVANCE (CDAR THINGS) N)
      (SETQ THINGS (CDR THINGS))))

(DEFUN HOW-MANY (L (N . 0))
   (LOOP
      (WHILE L N)
      (SETQ N (ADD1 N))
      (SETQ L (CDR L))))

; The numbers of all the things, in one list
(DEFUN ALL-NUMBERS (L)
   (COND (L (APPEND (CAR L) (ALL-NUMBERS (CDR L))))))

; P begins with X or Y.  DX or DY is always two places further on
(DEFUN ADVANCE (P N)
   (RPLACA P (NEXT P N)))

; Where it will be after N pictures
(DEFUN NEXT (P N)
   (PLUS (CAR P) (TIMES N (CADDR P))))

; ---- Examples ----

; Let the thing B turn back if it would leave the screen in the
; next N pictures
(DEFUN TURN (B N)
   (REBOUND B N 152)
   (REBOUND (CDR B) N 240))

(DEFUN REBOUND (P N MAX (V))
   (SETQ V (NEXT P N))
   (COND
      ((OR (MINUSP V) (GREATERP V MAX))
         (RPLACA (CDDR P) (MINUS (CADDR P))))))

; Three balls bounce about, for N steps of 20 pictures
(DEFUN BOUNCE (N (BALLS))
   (SETQ BALLS
      (LIST (THING 0 0 1 2 1 1)
            (THING 72 120 -2 3 1 2)
            (THING 140 60 -1 -1 1 3)))
   (SHAPE 1 BALL)
   (VDU 12)
   (GLIDE-ON)
   (LOOP
      (UNTIL (ZEROP N) (GLIDE-OFF))
      (MAPC '(LAMBDA (B) (TURN B 20)) BALLS)
      (GLIDE BALLS 20)
      (SETQ N (SUB1 N))))

; Steer a ball with the cursor keys, until the space bar is pressed
(DEFUN STEER ((B))
   (SETQ B (THING 72 120 0 0 1 2))
   (SHAPE 1 BALL)
   (VDU 12)
   (GLIDE-ON)
   (LOOP
      (UNTIL (INKEY -99) (GLIDE-OFF))
      (RPLACA (CDDR B)
         (COND ((INKEY -26) -1) ((INKEY -122) 1) (T 0)))
      (RPLACA (CDDDR B)
         (COND ((INKEY -58) -2) ((INKEY -42) 2) (T 0)))
      (TURN B 8)
      (GLIDE (LIST B) 8)))
```

# Chapter 27: How BOING works

`BOING` is a copy of the famous bouncing ball that showed what the Commodore Amiga could do. A large ball with red and white squares turns round while it bounces across a grid of lines, with a shadow behind it. It looks like far too much work for LISP on a BBC Microcomputer, and it would be, if the ball had to be drawn again for every picture.

The secret is that it is drawn only once. The Amiga did not redraw it either. The rest is done by two tricks:

- the ball **moves** because the video chip shows the screen from another place in memory (section 27.3);
- the ball **turns** because its stripes change colour (section 27.4).

Both need only a few bytes to be sent for each step, and `VDU` can send them. The program therefore needs neither `MATHRAM` nor `GAMERAM`. This chapter explains how to run it, how it was made, and which problems had to be solved. Unless it says otherwise, it is about the version `BOING`. The simpler version for a Model B is described in section 27.6.

## 27.1 Running it

Both versions are on the disc `LISP600GAMES.ssd`. After `*LISP`, in MODE 7:

| Machine | Type |
|---|---|
| Master | `(* 'EXEC! BOING)`, `(MODE 130)`, `(BOING)` |
| second processor | `(* 'EXEC! BOING)`, `(MODE 2)`, `(BOING)` |
| Model B | `(* 'EXEC! BOING5)`, `(MODE 5)`, `(BOING)` |

First you see the picture being drawn, which takes about 35 seconds on a Master, 20 with a second processor, and 10 for the smaller version on a Model B. Then the ball begins to bounce. The space bar or ESCAPE stops it.

## 27.2 Drawing the ball

### Stripes

MODE 2 has 16 colours, and the program uses eight of them for the ball: 4, 5, 6, 7, 12, 13, 14 and 15. The ball is divided into eight belts, from the south pole to the north pole, and each belt into 32 narrow stripes. The stripes get the eight colours in turn. When four of these colours look red, and the next four white, every four stripes together make one square.

The next belt has the same colours, but begins four places further on, so that there is a white square above each red one.

### Points on a sphere

A point of the ball is where a circle of latitude meets a meridian. On a ball that stands upright and is seen from the front, a point at latitude *b* and longitude *a* is at

- *x* = 224 cos *b* sin *a*
- *y* = 224 sin *b*

where 224 is the radius. The ball leans over by 15 degrees, which means that all points are turned about its middle. That would take four more multiplications for each point. But the latitude is the same for a whole circle, so most of the work can be done beforehand. For one circle, both *x* and *y* are a number times sin *a*, plus another number. `CIRCLES` has these four numbers for each of the nine circles, with the place of the ball on the screen included:

```lisp
(SETQ CIRCLES '((0 282 0 584) (47 278 13 600) (87 265 23 647)
   (114 246 31 717) (124 224 33 800) (114 202 31 883)
   (87 183 23 953) (47 170 13 1000) (0 166 0 1016))
```

`SINES` has 224 sin *a* for the 33 meridians. `SPOT` needs only two multiplications to find a point:

```lisp
(DEFUN SPOT (K C S)
   (PLOT K
      (PLUS (QUOTIENT (TIMES S (CAR C)) 128) (CADR C))
      (PLUS (QUOTIENT (TIMES S (CADDR C)) 128) (CAR (CDDDR C)))))
```

The factors were multiplied by 128 to make whole numbers of them. No product is larger than 224 times 124, or 27,776, which is safely below LISP's limit of 32,767.

### Belts

`BELT` draws the part of the ball between the circles `C` and `D`. `PLOT` 85 fills the triangle between the new point and the last two, so each further point on a zigzag line adds a triangle, and two triangles make one stripe:

```lisp
(DEFUN BELT (C D M INKS)
   (SPOT 4 C (CAR M))
   (SPOT 4 D (CAR M))
   (LOOP
      (WHILE (SETQ M (CDR M)))
      (VDU 18 0 (CAR INKS))
      (SPOT 85 C (CAR M))
      (SPOT 85 D (CAR M))
      (SETQ INKS (CDR INKS))))
```

`INKS` is a *ring*: a list of which the end has been joined to the beginning. `(CDR INKS)` can be taken for ever, and the colours come round again. The program uses rings for everything that repeats:

```lisp
(DEFUN RING (L (E))
   (SETQ E L)
   (LOOP
      (WHILE (CDR E) (RPLACD E L) L)
      (SETQ E (CDR E))))
```

### Lines and a shadow

`DRAW-LINES` fills the screen with a grid of lines, 32 units apart. The level lines have colour 3. The upright lines have colours 1 and 2 in turn, for a reason that follows in the next section.

The shadow is a filled circle, but the lines must remain visible in it, in blue. `(VDU 18 1 8)` makes this easy. The 1 stands for OR: everything that is drawn adds 8 to the colour that was there. Black becomes colour 8, and the lines become colours 9, 10 and 11. These are then given real colours of their own, with `PAINT`:

| Colours | Used for | Real colour |
|---|---|---|
| 0 | background | black |
| 1, 2 | upright lines | magenta or black |
| 3 | level lines | magenta |
| 8 | background in the shadow | black |
| 9, 10 | upright lines in the shadow | blue or black |
| 11 | level lines in the shadow | blue |
| 4 to 7, 12 to 15 | stripes of the ball | red or white |

The ball is drawn last, over a part of the shadow.

## 27.3 Moving the screen

### An experiment

The picture on the television is made by a chip, the 6845. Two of its registers, 12 and 13, tell it where in memory the picture begins. `VDU 23,0` can change them. Type this in MODE 5:

```lisp
(VDU 23 0 13 1 0 0 0 0 0 0)
```

The whole screen moves one character to the left. With 40 instead of 1 it moves up by one line, as there are 40 characters in a line. `(MODE 5)` puts everything right.

Nothing was copied. The memory is the same as before, and the chip only starts reading at another place. What disappears at one side comes back at the other.

### Where to begin

In MODE 2 the screen begins at address &3000. The registers count in units of 8 bytes, so the normal value is &3000/8, or 1536. There are 80 of these units in a row, called *columns* here, and 32 rows, which makes 2560 in all.

The ball is drawn at the top left. To show it *X* columns to the right and *Y* rows down, the picture must begin *X* + 80*Y* units earlier. If that is before the start of the screen, it must be taken from the end:

```lisp
(DEFUN MAKE-PLACES ((H) (L) (X . 0) (A))
   (SETQ H (RING (APPEND HEIGHTS NIL)))
   (LOOP
      (SETQ A (PLUS 1536 (REMAINDER
         (DIFFERENCE 2560
            (PLUS X (TIMES 80 (CAR H))))
         2560)))
      (SETQ L (CONS
         (CONS (QUOTIENT A 256) (CONS (REMAINDER A 256)
            (CONS (TIMES 5 (REMAINDER (ADD1 X) 2))
               (OR (EQ (CAR H) 17) (ZEROP X) (EQ X 44)))))
         L))
      (UNTIL (EQ X 44) L)
      (SETQ H (CDR H))
      (SETQ X (ADD1 X))))
```

`(QUOTIENT A 256)` and `(REMAINDER A 256)` are the high and low byte, for registers 12 and 13. The `REMAINDER` in the first lines takes care of the normal place itself, for which nothing must be added.

This limits the movement to steps of one column, or 4 dots of the 320 in a line of MODE 1, and one row of 8 lines. At 25 steps a second that is small enough.

### Falling

*Y* comes from a table. A falling ball goes faster and faster, and the distance grows with the square of the time:

```lisp
(SETQ HEIGHTS '(0 0 1 1 2 4 5 7 9 11 14 17 14 11 9 7 5 4 2 1 1 0))
```

These are 17 × (*t*/11)², for *t* from 0 to 11 and back again. The differences between the numbers are the speed: small at the top, and large near the floor. As the list is made into a ring, the ball never stops bouncing.

A place also has T at its end if the ball hits a wall or the floor there. `BOUNCE` then makes a sound, with an envelope in which the pitch falls quickly.

From wall to wall takes 44 steps, and from floor to floor 22. The way there and back is therefore 88 steps, or three and a half seconds, and then everything begins again. On the way back the ball visits the same 45 places in reverse, so the program works them out only once.

### Lines that stand still

If the whole screen moves, the lines should move with the ball. On the Amiga they stand still. On the BBC Micro, the trick is that a regular pattern looks the same after it has moved by exactly the distance between two lines.

- The screen moves up or down by whole rows, and there is a level line in every row. That is all it needs.
- To the side it moves by one column. An upright line in every column would be too close together, so only every second one may be visible. After one step to the side, those are the wrong ones.

This is why the upright lines have two colours. One of them is always magenta and the other black, and they change places at every step. As the ball moves one column in every step, the visible lines stay exactly where they were.

There is one more catch. When the screen moves to the side, the columns that leave it at the right come back at the left, one row lower. With a line in every row this cannot be seen. With one in every second row, there would be a break in each line.

## 27.4 Turning the ball

### Changing colours

`VDU 19` changes the real colour of one of the 16 colours at once, wherever it is on the screen. Suppose that these are the colours of the stripes in one belt, with R for red and W for white:

| Colour | 4 | 5 | 6 | 7 | 12 | 13 | 14 | 15 |
|---|---|---|---|---|---|---|---|---|
| now | R | R | R | R | W | W | W | W |
| next step | W | R | R | R | R | W | W | W |
| the step after | W | W | R | R | R | R | W | W |

The squares have moved to the right by one stripe each time, and that is what a turning ball looks like. Although all the squares move, only two colours change in each step: the one behind the red squares becomes white, and the one in front of them becomes red. After eight steps everything is back where it began.

On the way back the same happens in the other direction. As the colours depend only on the column in which the ball is, the ball turns over when it touches the wall, just as it should.

### Colours in an identifier

For each step, six colours must change: two of the ball, two of the lines, and two of the lines in the shadow. That is six `VDU 19` commands of 6 bytes each. But `VDU` accepts no more than 28 numbers, and two calls of `VDU` would not come quickly enough after each other, as section 27.5 will show.

There is another way to send bytes to the screen. `PRINC` prints an identifier, and the characters of an identifier may be anything, including those that are commands for the screen. Try this in MODE 5:

```lisp
(SETQ CYAN (IMPLODE (MAPC CHARACTER '(19 3 6 0 0 0))))
```

Nothing seems to be printed as the value, but the letters on the screen become cyan: the value *is* the command `VDU 19,3,6,0,0,0`. From now on `(PRINC CYAN)` does the same, in one go.

`TURN` makes such an identifier for each of the eight positions of the ball. `CODES` supplies the characters for a list of colours and real colours:

```lisp
(DEFUN TURN (A B P Q)
   (IMPLODE (CONS C0 (CODES (LIST 2 Q 9 (SHADE P) 10 (SHADE Q)
      A 1 B 7)))))
```

Two details need care:

- **13 must not be used.** LISP prints a character 13 as the start of a new line, which is two characters. Colour 13 is therefore written as 29. In MODE 2 the computer looks only at the last four bits of the number, and those are the same.
- **`CHARACTER` is slow.** It must look through the names that LISP knows, which takes about a twentieth of a second on a Model B. `MAKE-CHARACTERS` therefore makes the thirty characters that are needed once, in a list.

## 27.5 Everything at the right moment

### The loop

All that is left to do for each step is in `BOUNCE`:

```lisp
(DEFUN BOUNCE ((P) (C))
   (LOOP
      (UNTIL (INKEY -99))
      (SETQ P (CAAR STEPS))
      (SETQ C (CDAR STEPS))
      (* 'FX19)
      (VDU 23 0 12 (CAR P) 0 0 0 0 0 0
         23 0 13 (CADR P) 0 0 0 0 0 0
         19 1 (CADDR P) 0 0)
      (PRINC (PROGN (* 'FX19) C))
      (COND ((CDDDR P) (SOUND 1 1 60 6)))
      (SETQ STEPS (CDR STEPS))))
```

`STEPS` is a ring of 88 items. Each has a place, with the numbers for the registers, and the identifier for the colours. There is nothing left to calculate, so nothing here makes garbage. The ball never stops for the garbage collector, however long it bounces.

`(* 'FX19)` waits until the television has finished a picture. There are 50 pictures a second, and two waits in each step, so that there are 25 steps a second.

### Between two pictures

The screen must move, and the colours must change, in the short time between two pictures. Otherwise the television shows the top of one step together with the bottom of another. From the moment that `*FX 19` returns, there are only about two and a half thousandths of a second until the next picture begins. That is hardly enough for LISP to do anything at all. Three things make it possible:

1. **The registers can be set early.** The chip looks at registers 12 and 13 only when it begins a new picture. The `VDU` command can therefore be sent during the picture before, and nothing happens until that has been completed.
2. **The wait is inside the `PRINC`.** LISP first works out what to print, and then prints it. By putting `(* 'FX19)` in the argument, everything has been prepared when the waiting ends, and the characters follow at once.
3. **The most urgent comes first.** The grid reaches to the top of the screen, so its colours must change before those of the ball. The first of these commands, for colour 1, has even been sent beforehand, except for its last byte. That is the 0 with which `TURN` begins every identifier. A `VDU 19` command does nothing until its last byte arrives.

With a second processor, this is always in time. On a Master, the top five lines of the screen are sometimes too late, for one picture. You need good eyes to see it.

### Stopping safely

A ring has a disadvantage: LISP cannot print it, as there is no end to it. And that is what it would try to do after ESCAPE, when it shows the values of all variables. `BOING` prevents this:

```lisp
(DEFUN BOING ()
   (MESSOFF 28)
   (ERRORSET (DEMO))
   ; If ESCAPE came in the middle of a VDU command, 0 completes it
   (VDU 0 23 0 12 6 0 0 0 0 0 0 23 0 13 0 0 0 0 0 0 0)
   (VDU 23 1 1 0 0 0 0 0 0 0 20 12)
   (MESSON 28)
   'DONE)
```

`MESSOFF` switches off the messages about errors, and `ERRORSET` makes sure that the program continues after an error. The rest puts the screen back in order, for ESCAPE as well as for the space bar. ESCAPE may even come when the first part of a `VDU 19` command has been sent, and the last byte has not. The extra 0 at the beginning completes that command, and otherwise does nothing.

## 27.6 The version for a Model B

A Model B without a second processor has no room for LISP and a MODE 2 screen of 20K together. `BOING5` uses MODE 5, which takes 10K, but has only four colours. This is what has changed:

- **Three colours for the ball.** One is white and two are red, so that a third of each belt is white. A belt has 12 stripes instead of 32, and the ball turns with larger jumps. It does so in every second step.
- **No grid and no shadow**, as there are no colours left for them.
- **Larger steps to the side.** There are 40 columns instead of 80, so the ball moves to the side only in every second step. It moves up and down in the same way as in `BOING`.
- **Numbers for another screen.** The normal place is 2816 and there are 1280 units.

The colour changes are only 12 bytes, and are always in time.

## 27.7 Points to remember

- To move a large object, move the screen. To animate it, change the colours. Both cost the same, however large it is.
- Work out beforehand what can be worked out beforehand. A loop that only walks through a ring is fast, and makes no garbage.
- `VDU` and `PRINC` work out all their arguments before they send anything. Put the waiting in the last argument.
- An identifier can contain a whole series of commands for the screen.
- Never let LISP print a ring. Let functions that make one return something else, or use them only inside other functions.

### Suggestions for further work

1. Change the colours of the ball. Which numbers must be changed in `TURN` and in `DEMO`?
2. Let the ball bounce more slowly, with three pictures for each step.
3. Make `HEIGHTS` for a ball on the moon. How long may the list be, so that it still fits exactly into the 88 steps?
4. Let the ball turn the other way, as if it rolled along the ceiling.
5. In MODE 2 there are seven real colours besides black. Give the ball squares of four colours instead of two.
6. Draw something other than a ball. What must it look like, to be able to turn in this way?

## 27.8 The complete listing of BOING

`BOING5` is on the disc, in the same form. It has the same functions, without those for the grid, the shadow and the list of characters.

```lisp
; BOING - the bouncing ball of the Amiga, for LISP 6.00
; Written in LISP alone, for a Master or a second processor.
; BOING5 is for a Model B.
; See chapter 27 of the addendum.
;
; Load this in MODE 7, and then type:
;   (MODE 130)   on a Master, or
;   (MODE 2)     with a second processor
;   (BOING)      and wait until the ball has been drawn
; The space bar or ESCAPE stops it.
;
; The ball is drawn only once, as on the Amiga:
; - It moves because the whole screen is moved, by registers 12
;   and 13 of the video chip.
; - It turns because the colours of its stripes are changed.
; - The lines behind it seem to stand still.  They are one
;   character apart, and that is also how far the screen moves.
;   Every second upright line is black, and they change places
;   at every step.

; ---- The ball ----

; 224 times the sine of -90 to 90 degrees, in 32 steps
(SETQ SINES '(-224 -223 -220 -214 -207 -198 -186 -173 -158 -142
   -124 -106 -86 -65 -44 -22 0 22 44 65 86 106 124 142 158 173
   186 198 207 214 220 223 224))

; Nine circles of latitude, from the south pole to the north pole.
; Each is (a b c d), and a point of it is at a*s/128+b and
; c*s/128+d, if s is a sine.  The ball leans over by 15 degrees
(SETQ CIRCLES '((0 282 0 584) (47 278 13 600) (87 265 23 647)
   (114 246 31 717) (124 224 33 800) (114 202 31 883)
   (87 183 23 953) (47 170 13 1000) (0 166 0 1016)))

; PLOT K,X,Y
(DEFUN PLOT (K X Y)
   (VDU 25 K X (QUOTIENT X 256) Y (QUOTIENT Y 256)))

; PLOT the point where the circle C meets the meridian S
(DEFUN SPOT (K C S)
   (PLOT K
      (PLUS (QUOTIENT (TIMES S (CAR C)) 128) (CADR C))
      (PLUS (QUOTIENT (TIMES S (CADDR C)) 128) (CAR (CDDDR C)))))

; Draw the ball, belt by belt.  INKS is a ring of colours, and
; EVEN is the same ring, begun elsewhere
(DEFUN DRAW-BALL (MERIDIANS INKS EVEN (C))
   (SETQ C CIRCLES)
   (LOOP
      (WHILE (CDR C))
      (BELT (CAR C) (CADR C) MERIDIANS INKS)
      (SETQ C (CDR C))
      (WHILE (CDR C))
      (BELT (CAR C) (CADR C) MERIDIANS EVEN)
      (SETQ C (CDR C))))

(DEFUN BELT (C D M INKS)
   (SPOT 4 C (CAR M))
   (SPOT 4 D (CAR M))
   (LOOP
      (WHILE (SETQ M (CDR M)))
      (VDU 18 0 (CAR INKS))
      (SPOT 85 C (CAR M))
      (SPOT 85 D (CAR M))
      (SETQ INKS (CDR INKS))))

; ---- The background ----

; Upright lines in colours 1 and 2 by turns, and level ones in 3
(DEFUN DRAW-LINES ((N . 0))
   (LOOP
      (UNTIL (EQ N 1280))
      (VDU 18 0 1)
      (PLOT 4 N 0)
      (PLOT 5 N 1023)
      (SETQ N (PLUS N 16))
      (VDU 18 0 2)
      (PLOT 4 N 0)
      (PLOT 5 N 1023)
      (SETQ N (PLUS N 16)))
   (VDU 18 0 3)
   (SETQ N 1023)
   (LOOP
      (UNTIL (MINUSP N))
      (PLOT 4 0 N)
      (PLOT 5 1279 N)
      (SETQ N (DIFFERENCE N 32))))

; The shadow adds 8 to every colour that is there already
(DEFUN DRAW-SHADOW ((U) (V))
   (SETQ U SINES)
   (SETQ V (MIDDLE SINES))
   (VDU 18 1 8)
   (SLICE 4 -224 0)
   (LOOP
      (WHILE (SETQ V (CDR V)))
      (SETQ U (CDR U))
      (SLICE 85 (CAR U) (CAR V)))
   (SETQ V SINES)
   (LOOP
      (WHILE (SETQ U (CDR U)))
      (SETQ V (CDR V))
      (SLICE 85 (CAR U) (MINUS (CAR V)))))

(DEFUN SLICE (K X Y)
   (SETQ X (PLUS X 320))
   (PLOT K X (DIFFERENCE 768 Y))
   (PLOT K X (PLUS 768 Y)))

; The list L from its 17th item
(DEFUN MIDDLE (L (N . 16))
   (LOOP
      (UNTIL (ZEROP N) L)
      (SETQ L (CDR L))
      (SETQ N (SUB1 N))))

; ---- Rings and steps ----

; Join the end of the list L to its beginning.  Never let LISP
; print the result, as it has no end
(DEFUN RING (L (E))
   (SETQ E L)
   (LOOP
      (WHILE (CDR E) (RPLACD E L) L)
      (SETQ E (CDR E))))

; How many rows the ball is below the top, in 22 steps
(SETQ HEIGHTS '(0 0 1 1 2 4 5 7 9 11 14 17 14 11 9 7 5 4 2 1 1 0))

(SETQ C0 (CHARACTER 0))
(SETQ C19 (CHARACTER 19))

; The characters with the codes 0 to 29.  CHARACTER is too slow to
; be used every time
(DEFUN MAKE-CHARACTERS ((N . 30) (L))
   (LOOP
      (UNTIL (ZEROP N) L)
      (SETQ N (SUB1 N))
      (SETQ L (CONS (CHARACTER N) L))))

(DEFUN CODE (N) (CAR (NTHCDR CHARACTERS N)))

(DEFUN NTHCDR (L N)
   (LOOP
      (UNTIL (ZEROP N) L)
      (SETQ L (CDR L))
      (SETQ N (SUB1 N))))

; The characters of a VDU 19 command for every two numbers in L: a
; colour, and the real colour that it becomes.  An identifier made
; of them changes the colours when it is printed.  There must be
; no 13 in L, as that would be printed as the start of a new line
(DEFUN CODES (L)
   (COND
      (L (APPEND
         (LIST C19 (CODE (CAR L)) (CODE (CADR L)) C0 C0 C0)
         (CODES (CDDR L))))))

; For each of the 8 positions of the ball, the VDU 19 commands to
; get there from the last one.  Colour A becomes red (1) and B
; becomes white (7).  P and Q are the colours of the upright lines:
; magenta (5) and black, with blue (4) for magenta in the shadow.
; The lines come first, as they reach to the top of the screen.
; For colour 1, only the last 0 is here, and BOUNCE sends the rest
(DEFUN TURN (A B P Q)
   (IMPLODE (CONS C0 (CODES (LIST 2 Q 9 (SHADE P) 10 (SHADE Q)
      A 1 B 7)))))

(DEFUN SHADE (P) (COND ((ZEROP P) 0) (T 4)))

; The ball turns to the right when it goes to the right.  29
; stands for colour 13
(DEFUN TO-THE-RIGHT ()
   (RING (LIST (TURN 7 15 5 0) (TURN 12 4 0 5) (TURN 29 5 5 0)
      (TURN 14 6 0 5) (TURN 15 7 5 0) (TURN 4 12 0 5)
      (TURN 5 29 5 0) (TURN 6 14 0 5))))

; Backwards, for the way back
(DEFUN TO-THE-LEFT ()
   (RING (LIST (TURN 4 12 5 0) (TURN 15 7 0 5) (TURN 14 6 5 0)
      (TURN 29 5 0 5) (TURN 12 4 5 0) (TURN 7 15 0 5)
      (TURN 6 14 5 0) (TURN 5 29 0 5))))

; All 88 steps, to the right and back.  Each is (place . colours):
; one of the PLACES, and an identifier for the colours
(DEFUN MAKE-STEPS ((BACK) (STEPS) (CHARACTERS))
   (SETQ BACK (MAKE-PLACES))
   (SETQ CHARACTERS (MAKE-CHARACTERS))
   (ADD-STEPS (CDR (REVERSE BACK)) (CDR (TO-THE-RIGHT)))
   (ADD-STEPS (CDR BACK) (NTHCDR (TO-THE-LEFT) 5))
   (RING (REVERSE STEPS)))

(DEFUN ADD-STEPS (P C)
   (LOOP
      (WHILE P)
      (SETQ STEPS (CONS (CONS (CAR P) (CAR C)) STEPS))
      (SETQ P (CDR P))
      (SETQ C (CDR C))))

; The 45 places of the ball, the last one first.  A place is
; (high low line . sound): the numbers for registers 12 and 13,
; the real colour of the lines in colour 1, and T if the ball hits
; something there
(DEFUN MAKE-PLACES ((H) (L) (X . 0) (A))
   (SETQ H (RING (APPEND HEIGHTS NIL)))
   (LOOP
      (SETQ A (PLUS 1536 (REMAINDER
         (DIFFERENCE 2560
            (PLUS X (TIMES 80 (CAR H))))
         2560)))
      (SETQ L (CONS
         (CONS (QUOTIENT A 256) (CONS (REMAINDER A 256)
            (CONS (TIMES 5 (REMAINDER (ADD1 X) 2))
               (OR (EQ (CAR H) 17) (ZEROP X) (EQ X 44)))))
         L))
      (UNTIL (EQ X 44) L)
      (SETQ H (CDR H))
      (SETQ X (ADD1 X))))

(DEFUN REVERSE (L (R))
   (LOOP
      (WHILE L R)
      (SETQ R (CONS (CAR L) R))
      (SETQ L (CDR L))))

; ---- The demonstration ----

; Show the colours in L as the real colour P
(DEFUN PAINT (L P)
   (MAPC '(LAMBDA (C) (VDU 19 C P 0 0 0)) L))

; A ring has no end, and LISP would print the rings if there were an
; error.  So the messages are off, and ERRORSET ends the program
; after ESCAPE as well
(DEFUN BOING ()
   (MESSOFF 28)
   (ERRORSET (DEMO))
   ; If ESCAPE came in the middle of a VDU command, 0 completes it
   (VDU 0 23 0 12 6 0 0 0 0 0 0 23 0 13 0 0 0 0 0 0 0)
   (VDU 23 1 1 0 0 0 0 0 0 0 20 12)
   (MESSON 28)
   'DONE)

(DEFUN DEMO ((INKS) (STEPS))
   (VDU 23 1 0 0 0 0 0 0 0 0 12)
   (ENVELOPE 1 1 -12 -4 -1 3 6 12 126 -8 -4 -8 126 60)
   (PAINT '(4 5 6 7) 1)
   (PAINT '(12 13 14 15) 7)
   (PAINT '(1 3) 5)
   (PAINT '(9 11) 4)
   (PAINT '(2 8 10) 0)
   (DRAW-LINES)
   (DRAW-SHADOW)
   (SETQ INKS (RING (LIST 4 5 6 7 12 13 14 15)))
   (DRAW-BALL SINES INKS (NTHCDR INKS 4))
   (SETQ STEPS (MAKE-STEPS))
   (RECLAIM)
   (BOUNCE))

; Each step takes two pictures.  The video chip looks at registers
; 12 and 13 only when a picture begins, so they can be set during
; the picture before.  PRINC works out what to print, which
; includes waiting for the end of that picture, and then sends all
; the colours at once.  Nothing here makes garbage
(DEFUN BOUNCE ((P) (C))
   (LOOP
      (UNTIL (INKEY -99))
      (SETQ P (CAAR STEPS))
      (SETQ C (CDAR STEPS))
      (* 'FX19)
      (VDU 23 0 12 (CAR P) 0 0 0 0 0 0
         23 0 13 (CADR P) 0 0 0 0 0 0
         19 1 (CADDR P) 0 0)
      (PRINC (PROGN (* 'FX19) C))
      (COND ((CDDDR P) (SOUND 1 1 60 6)))
      (SETQ STEPS (CDR STEPS))))
```

# Appendix D: The OBLIST of LISP 6.00

This appendix follows Appendices A to C of the book. It describes every identifier that `(OBLIST)` returns, in two parts:

- [D.1](#d1-names-built-into-lisp) has the 139 names that are built into LISP, in the ROM and the image that it starts with.
- [D.2](#d2-names-added-by-utils) has the 18 names that are added when the file `UTILS` has been loaded, which makes 157.

Most of the descriptions follow Appendix A of the book. Entries that are new since the book are marked **(6.00)**; those marked **(not in book)** were already in earlier versions.

## Kinds of entry

The **Kind** column in each table says what the identifier's value is:

| Kind | Meaning | Test |
|---|---|---|
| Subr | Machine-code function in the ROM. Its arguments are evaluated. | `(SUBRP CAR)` gives T |
| Fsubr | Machine-code function with special argument handling. Some arguments may be left unevaluated. | `(FSUBRP COND)` gives T |
| Expr | Function written in LISP, `(LAMBDA (params) body …)`. Its arguments are evaluated. | value starts with `LAMBDA` |
| Fexpr | Function written in LISP, `(LAMBDA name body …)`, with a single atom as its parameter. That atom is bound to the whole list of **unevaluated** arguments. | value starts with `LAMBDA`, then an atom |
| Macro | `(MACRO (params) body …)` or `(MACRO name body …)`. The arguments are not evaluated: each parameter gets one, or `name` gets the whole list. The body builds an expression, which is then evaluated in place of the call. **(6.00)** | value starts with `MACRO` |
| Variable | An identifier whose value is data rather than a function. | |

The **Source** column in the [index](#index-of-the-built-in-names) says where an entry comes from:

| Source | Meaning |
|---|---|
| ROM | Machine code in the LISP 6.00 ROM |
| image | Defined by [`init.lsp`](../src/init.lsp) in the image that the ROM starts with |

**Optional parameters.** In a parameter list, `(N . 0)` gives `N` a default value of 0 when the argument is left out, and `(W)` means `W` defaults to NIL. Parameters like these are also how a function gets local variables. `SPRINT`, `REVERSE` and others use them.

**Numbers** are 16-bit integers from −32768 to 32767. Addresses above 32767 must be written as negative numbers: `&FFF4` is −12, and `&FFE0` is −32.

## D.1 Names built into LISP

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
- [Pretty-printer](#pretty-printer)
- [Constants and variables](#constants-and-variables)
- [Index of the built-in names](#index-of-the-built-in-names)

### Lists

| Call | Kind | What it does |
|---|---|---|
| `(CAR list)` | Subr | First element. `(CAR '(A B C))` gives A. An atom gives error 14, "CAR/CDR of atom". |
| `(CDR list)` | Subr | Everything after the first element. `(CDR '(A B C))` gives (B C). |
| `(CAAR x)` … `(CDDDR x)` | Subr | Combinations of up to three `CAR`s and `CDR`s, read from right to left: `(CADR X)` is `(CAR (CDR X))`, so the second element. All 12 exist: `CAAR CADR CDAR CDDR CAAAR CAADR CADAR CADDR CDAAR CDADR CDDAR CDDDR`. |
| `(CONS x y)` | Subr | New pair with `x` in front of `y`. `(CONS 'A '(B C))` gives (A B C); `(CONS 'A 'B)` gives (A . B). |
| `(LIST x …)` | Subr | List of its arguments, up to 28 of them. `(LIST 'A 3 '(X Y))` gives (A 3 (X Y)); `(LIST)` gives NIL. |
| `(APPEND a b)` | Expr, image **(6.00)** | Joins two lists: `(APPEND '(A B) '(C))` gives (A B C). Stops at any atom, so `(APPEND 'X '(Y))` gives (Y). Quasiquote's `,@` uses it. Removed from `UTILS` so that loading `UTILS` doesn't replace it. |
| `(ASSOC key alist)` | Subr | First pair in a list of `(key . value)` pairs whose key is `key`: `(ASSOC 'B '((A . 1) (B . 2)))` gives (B . 2). NIL if none. |
| `(RPLACA pair x)` | Subr | Overwrites the `CAR` of `pair` in place and returns `pair`. Every structure that shares the pair changes. |
| `(RPLACD pair x)` | Subr | Overwrites the `CDR` in place. After `(SETQ X '(A B C))`, `(RPLACD (CDR X) '(1 2))` leaves X as (A B 1 2). |
| `(MAP fn list)` | Subr | Calls `fn` on each element, for its side effects, and returns NIL. `(MAP PRINT '(A B))` prints A and B. |
| `(MAPC fn list)` | Subr | List of `fn` applied to each element: `(MAPC '(LAMBDA (X) (TIMES 2 X)) '(1 3 4))` gives (2 6 8). (Other LISPs call this `MAPCAR`.) |

`RPLACA` and `RPLACD` can create a list that contains itself. LISP then prints it forever, until it reports an error.

### Predicates and tests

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
| `(EQ x y)` | Subr | `x` and `y` are the same identifier, equal numbers, or the same pair in memory. Two lists that look the same are usually not `EQ`. |
| `(ZEROP n)` | Subr | `n` is 0. |
| `(ONEP n)` | Subr | `n` is 1. |
| `(MINUSP n)` | Subr | `n` is negative. Gives NIL for anything that isn't a number. |
| `(LESSP a b)` | Subr | `a` < `b`. Both must be numbers. |
| `(GREATERP a b)` | Subr | `a` > `b`. Both must be numbers. |

### Logic and control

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

### Variables, assignment and evaluation

| Call | Kind | What it does |
|---|---|---|
| `(SETQ name x)` | Fsubr | Sets the variable `name` (not evaluated) to the value of `x`, and returns that value. Setting a number or NIL gives error 16, "Bad assignment". |
| `(SET name-expr x)` | Fsubr | Like `SETQ`, but evaluates the first argument to find the variable. After `(SET 'ONE 'THIS)` and `(SET ONE 'THAT)`, ONE is THIS and THIS is THAT. |
| `(QUOTE x)` | Fsubr | Returns `x` unevaluated. `'x` is read as `(QUOTE x)`. |
| `(EVAL x)` | Subr | Evaluates `x` once more: `(EVAL '(PLUS 2 3))` gives 5. |
| `(APPLY fn args)` | Subr | Calls `fn` with the elements of the list `args` as its arguments: `(APPLY CONS '(A B))` gives (A . B). `fn` must be a function's value (such as `CONS`, unquoted) or a `LAMBDA` list. It can't be a macro. |

### Defining functions and macros

| Call | Kind | What it does |
|---|---|---|
| `(DEFUN name params body …)` | Fexpr, image | Defines a function by setting `name` to `(LAMBDA params body …)`, and returns `name`. Nothing is evaluated. `(DEFUN ADD2 (X) (PLUS X 2))`. If `params` is a single atom, the function is an Fexpr. (The book describes `DEFUN` as an Expr; it is really an Fexpr, and is used in the same way.) |
| `(DEFMACRO name params body …)` | Fexpr, image **(6.00)** | Defines a macro: sets `name` to `(MACRO params body …)` and returns `name`. Each parameter is bound to one **unevaluated** argument: after `(DEFMACRO INC (V) ~(SETQ ,V (ADD1 ,V)))`, `(INC N)` adds 1 to N. With a single atom instead of a list, the atom gets the whole argument list. |
| `LAMBDA` | Variable (marker) | A list that starts with `LAMBDA` is a function: `(LAMBDA (X) (TIMES 2 X))`. Such a list can be stored by `DEFUN` or passed to `MAPC`, `MAP` or `APPLY`. The value of `LAMBDA` is `LAMBDA`. |
| `MACRO` | Variable (marker) **(6.00)** | A list that starts with `MACRO` is a macro, which `DEFMACRO` creates. When it is called, its body's value is evaluated in place of the call. The value of `MACRO` itself is NIL. Macros can't be passed to `APPLY`, `MAP` or `MAPC`. |
| `(GENSYM)` | Subr **(not in book)** | Returns a new identifier, G0001, G0002 and so on, skipping any name that already has a value or properties. Useful for a macro that needs a variable name of its own. |

[Macros](#macros) explains how macros are expanded, and their limits.

### Arithmetic

All arguments must be numbers. A result outside −32768 to 32767 gives an overflow error.

| Call | Kind | What it does |
|---|---|---|
| `(PLUS n …)` | Subr | Sum of up to 28 numbers: `(PLUS 6 2 -3)` gives 5; `(PLUS)` gives 0. |
| `(DIFFERENCE a b)` | Subr | `a` − `b`. |
| `(TIMES n …)` | Subr | Product of up to 28 numbers: `(TIMES 28 4 -2)` gives −224. |
| `(QUOTIENT a b)` | Subr | `a` ÷ `b`, rounded towards zero: `(QUOTIENT -400 6)` gives −66. |
| `(REMAINDER a b)` | Subr | Remainder of `a` ÷ `b`, never negative: `(REMAINDER -400 6)` gives 4. |
| `(RANDOM n)` | Subr **(6.00)** | Random number from 0 to `n` − 1: `(RANDOM 6)` gives 0, 1, 2, 3, 4 or 5. `n` can be up to 32767; 0 gives an overflow error. For a throw of a die, use `(ADD1 (RANDOM 6))`. The system clock is mixed in each time, so there is no way to repeat a series. [Section 23.18](#2318-random-numbers-random) has examples. |
| `(MINUS n)` | Subr | −`n`. |
| `(ADD1 n)` | Subr | `n` + 1. |
| `(SUB1 n)` | Subr | `n` − 1. |

### Bitwise operations

These treat numbers as 16-bit patterns.

| Call | Kind | What it does |
|---|---|---|
| `(BAND n …)` | Subr | Bitwise AND: `(BAND 31 -2)` gives 30. |
| `(BOR n …)` | Subr | Bitwise OR: `(BOR 12 6)` gives 14. |
| `(BNOT n)` | Subr | Flips every bit: `(BNOT -100)` gives 99. |

### Identifiers and characters

A **character atom** is an identifier with a one-character name, such as `A`. Typing `7` gives the number 7, not a character atom, so use `(CHARACTER 55)` when a character digit is needed. A decimal such as `3.14` is an identifier too **(6.00)**.

| Call | Kind | What it does |
|---|---|---|
| `(EXPLODE id)` | Subr | List of the characters in an identifier's name: `(EXPLODE 'BOMB)` gives (B O M B). A number gives error 17, "Character atom expected". |
| `(IMPLODE chars)` | Subr | Identifier made from a list of characters: `(IMPLODE '(C A R))` gives CAR. The result is an identifier even if all its characters are digits. |
| `(CHARS id)` | Subr | Number of characters in the name: `(CHARS 'FOUR)` gives 4. |
| `(ORDINAL id)` | Subr | ASCII code of the first character: `(ORDINAL 'A)` gives 65, `(ORDINAL CR)` gives 13. |
| `(CHARACTER n)` | Subr | Character atom with ASCII code `n`: `(CHARACTER 65)` gives A. |

### Property lists

Every identifier has a property list of `(name . value)` pairs.

| Call | Kind | What it does |
|---|---|---|
| `(PUT id name value)` | Subr | Stores `value` under `name`, replacing any old one. Returns `value`. |
| `(GET id name)` | Subr | Value stored under `name`, or NIL. A missing property and one whose value is NIL look the same. |
| `(REMPROP id name)` | Subr | Removes the property. Returns T if it was there, NIL if not. |
| `(PLIST id)` | Subr | The whole property list: after `(PUT 'C 'E 'T)`, `(PLIST 'C)` gives ((E . T)). |

### Printing

| Call | Kind | What it does |
|---|---|---|
| `(PRINC x …)` | Subr | Prints its arguments exactly as they are, with no spaces between them. Returns the last argument. `(PRINC LPAR BLANK RPAR)` prints `( )`. |
| `(PRIN x …)` | Subr | Like `PRINC`, but puts `!` before special characters so that LISP can read the output back. `(PRIN LPAR BLANK RPAR)` prints `!(! !)`. It also escapes `,` and `~`. |
| `(PRINT x …)` | Subr | Like `PRIN`, then starts a new line. `(PRINT)` just starts a new line. |
| `(PRINTC x …)` | Subr | Like `PRINC`, then starts a new line. |

None of these put spaces between their arguments: `(PRINT 'A 'B)` prints `AB`. Use `BLANK`, as in `(PRINT 'A BLANK 'B)`.

`SPRINT`, which lays out a large list over several lines, is under [Pretty-printer](#pretty-printer).

### Keyboard input

All of these also read from a file instead of the keyboard if they are given a file handle from `OPEN`.

| Call | Kind | What it does |
|---|---|---|
| `(READ)` | Subr | Reads one expression, as at the `Evaluate :` prompt. `(READ handle)` reads from a file. |
| `(READLINE)` | Subr | Reads up to the next RETURN and makes it into one identifier, spaces and brackets included. `(READLINE handle)` reads from a file. |
| `(GETCHAR)` | Subr | Waits for one character and returns it as a character atom. `(GETCHAR handle)` reads one from a file. |
| `(INKEY n)` | Subr **(not in book)** | With `n` 0 or more: waits up to `n` hundredths of a second for a key, and returns its ASCII code, or −1 if no key was pressed. With `n` negative: tests whether the key with that negative INKEY number is held down, giving T or NIL. `(INKEY -99)` tests the space bar. |

Typing ahead matters: if `(READLINE)` is typed at the prompt, it reads what is left of that line (often nothing).

### Files

| Call | Kind | What it does |
|---|---|---|
| `(OPEN name mode)` | Subr | Opens a file and returns its handle, a small number. With `mode` NIL a new file is created for writing; otherwise an existing file is opened for reading. |
| `(CLOSE handle)` | Subr | Closes a file. `(CLOSE 0)` closes all open files. |
| `(EOF handle)` | Subr | T when reading has reached the end of the file. |
| `(WRITE handle x …)` | Subr | Like `PRINT`, to a file. |
| `(WRITE0 handle x …)` | Subr | Like `PRIN`, to a file, without a new line. |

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
(RDF 'MYDATA)      ; from UTILS, evaluates both: Z is 42, and (SQUARE 5) gives 25
```

Writing a function's value, as in `(WRITE H SQUARE)`, saves only its `(LAMBDA …)` list, not its name. Write a `DEFUN` expression instead, as above.

### Errors and messages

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

### Timing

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

### Memory, images and the machine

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

### Sound and graphics

| Call | Kind | What it does |
|---|---|---|
| `(MODE n)` | Subr | Changes screen mode when LISP is next ready to show the `Evaluate :` prompt, taking the new screen's memory into account. On a Master, shadow modes 128 to 135 leave much more room for LISP. Safer than changing mode with `VDU`. |
| `(VDU n …)` | Subr | Sends bytes to the screen: `(VDU 12)` clears it, `(VDU 19 1 3 0 0 0)` changes colour 1. Changing mode this way can overwrite LISP. |
| `(POINT x y)` | Subr | Logical colour at graphics point (`x`, `y`), or −1 if it is off the screen. |
| `(SOUND channel envelope pitch duration)` | Subr | Plays a note, as BASIC's `SOUND`. Envelope −15 is loudest; pitch 53 is middle C; duration is in hundredths of a second. |
| `(ENVELOPE n …)` | Subr | Defines a sound envelope with 14 numbers, as BASIC's `ENVELOPE`: `(ENVELOPE 2 1 2 -2 2 10 20 10 1 0 0 -1 100 100)` is a siren. |

### Pretty-printer

| Call | Kind | What it does |
|---|---|---|
| `(SPRINT x indent)` | Expr, image | Prints `x` laid out over several lines, indenting each level by 3. `indent` is optional (default 0). |
| `(XTAB n)` | Expr, image | Starts a new line and prints `n` spaces. Used by `SPRINT`. |
| `(CHARCOUNT x n)` | Expr, image | `n` less the characters needed to print `x`, or NIL if that would be negative. `SPRINT` uses it to decide whether `x` fits on the line. |
| `LINEWIDTH` | Variable | Line width that `SPRINT` aims for. Initially 31; set it to 79 for an 80-column mode. |

### Constants and variables

| Name | Value | Notes |
|---|---|---|
| `T` | T | True. |
| `NIL` | NIL | False, and the empty list. `()` reads as NIL. |
| `F` | NIL | Can be used for false, alongside `T`. |
| `UNDEFINED` | UNDEFINED | The value of every new identifier. Identifiers with this value and no properties are left out of `OBLIST`, and the garbage collector can remove them. Its property list is `UNDEFINED`. |
| `VERSION` | 6 | The LISP version. |
| `LINEWIDTH` | 31 | See [Pretty-printer](#pretty-printer). |
| `BLANK` | `! ` (a space) | For printing: `(PRINT 'A BLANK 'B)`. |
| `CR` | the RETURN character | `(PRINC CR)` starts a new line. Equal to `(CHARACTER 13)`. |
| `LPAR` | `!(` | |
| `RPAR` | `!)` | |
| `PERIOD` | `!.` | |
| `DOLLAR` | `$` | |
| `LAMBDA`, `MACRO`, `UNQUOTE`, `UNQUOTE-SPLICING` | | Markers; see [Defining functions and macros](#defining-functions-and-macros) and [Quasiquote](#quasiquote). |

`OBLIST` also lists the six one-character identifiers that are the values of `BLANK`, `CR`, `LPAR`, `RPAR`, `PERIOD` and `DOLLAR`: `! `, the RETURN character, `!(`, `!)`, `!.` and `$`. Each has itself as its value.

### Index of the built-in names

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
| `CHARCOUNT` | Expr | image | [Pretty-printer](#pretty-printer) |
| `CHARP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `CHARS` | Subr | ROM | [Identifiers](#identifiers-and-characters) |
| `CLOCK` | Subr | ROM | [Timing](#timing) |
| `CLOSE` | Subr | ROM | [Files](#files) |
| `COND` | Fsubr | ROM | [Logic](#logic-and-control) |
| `CONS` | Subr | ROM | [Lists](#lists) |
| `CR` | Variable | ROM | [Constants](#constants-and-variables) |
| `DEFMACRO` | Fexpr | image | [Defining](#defining-functions-and-macros) |
| `DEFUN` | Fexpr | image | [Defining](#defining-functions-and-macros) |
| `DIFFERENCE` | Subr | ROM | [Arithmetic](#arithmetic) |
| `DOLLAR` | Variable | ROM | [Constants](#constants-and-variables) |
| `ENVELOPE` | Subr | ROM | [Sound and graphics](#sound-and-graphics) |
| `EOF` | Subr | ROM | [Files](#files) |
| `EQ` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `ERROR` | Subr | ROM | [Errors](#errors-and-messages) |
| `ERRORCOUNT` | Subr | ROM | [Errors](#errors-and-messages) |
| `ERRORSET` | Fsubr | ROM | [Errors](#errors-and-messages) |
| `EVAL` | Subr | ROM | [Evaluation](#variables-assignment-and-evaluation) |
| `EXPLODE` | Subr | ROM | [Identifiers](#identifiers-and-characters) |
| `F` | Variable | ROM | [Constants](#constants-and-variables) |
| `FSUBRP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `GCTIME` | Subr | ROM | [Timing](#timing) |
| `GENSYM` | Subr | ROM | [Defining](#defining-functions-and-macros) |
| `GET` | Subr | ROM | [Property lists](#property-lists) |
| `GETCHAR` | Subr | ROM | [Input](#keyboard-input) |
| `GREATERP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `IMPLODE` | Subr | ROM | [Identifiers](#identifiers-and-characters) |
| `INKEY` | Subr | ROM | [Input](#keyboard-input) |
| `LAMBDA` | Variable | ROM | [Defining](#defining-functions-and-macros) |
| `LESSP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `LINEWIDTH` | Variable | image | [Pretty-printer](#pretty-printer) |
| `LIST` | Subr | ROM | [Lists](#lists) |
| `LISTP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `LOAD` | Subr | ROM | [Memory](#memory-images-and-the-machine) |
| `LOOP` | Fsubr | ROM | [Logic](#logic-and-control) |
| `LPAR` | Variable | ROM | [Constants](#constants-and-variables) |
| `MACRO` | Variable | ROM | [Defining](#defining-functions-and-macros) |
| `MAP` | Subr | ROM | [Lists](#lists) |
| `MAPC` | Subr | ROM | [Lists](#lists) |
| `MESSOFF` | Subr | ROM | [Errors](#errors-and-messages) |
| `MESSON` | Subr | ROM | [Errors](#errors-and-messages) |
| `MINUS` | Subr | ROM | [Arithmetic](#arithmetic) |
| `MINUSP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `MODE` | Subr | ROM | [Sound and graphics](#sound-and-graphics) |
| `NIL` | Variable | ROM | [Constants](#constants-and-variables) |
| `NOT` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `NULL` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `NUMBERP` | Subr | ROM | [Predicates](#predicates-and-tests) |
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
| `QQ_` | Expr | image | [Quasiquote](#quasiquote) |
| `QUASIQUOTE` | Fexpr | image | [Quasiquote](#quasiquote) |
| `QUOTE` | Fsubr | ROM | [Evaluation](#variables-assignment-and-evaluation) |
| `QUOTIENT` | Subr | ROM | [Arithmetic](#arithmetic) |
| `RANDOM` | Subr | ROM | [Arithmetic](#arithmetic) |
| `READ` | Subr | ROM | [Input](#keyboard-input) |
| `READLINE` | Subr | ROM | [Input](#keyboard-input) |
| `RECLAIM` | Subr | ROM | [Memory](#memory-images-and-the-machine) |
| `REMAINDER` | Subr | ROM | [Arithmetic](#arithmetic) |
| `REMPROP` | Subr | ROM | [Property lists](#property-lists) |
| `RESET` | Subr | ROM | [Timing](#timing) |
| `RPAR` | Variable | ROM | [Constants](#constants-and-variables) |
| `RPLACA` | Subr | ROM | [Lists](#lists) |
| `RPLACD` | Subr | ROM | [Lists](#lists) |
| `SAVE` | Subr | ROM | [Memory](#memory-images-and-the-machine) |
| `SET` | Fsubr | ROM | [Evaluation](#variables-assignment-and-evaluation) |
| `SETQ` | Fsubr | ROM | [Evaluation](#variables-assignment-and-evaluation) |
| `SOUND` | Subr | ROM | [Sound and graphics](#sound-and-graphics) |
| `SPRINT` | Expr | image | [Pretty-printer](#pretty-printer) |
| `SUB1` | Subr | ROM | [Arithmetic](#arithmetic) |
| `SUBRP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `T` | Variable | ROM | [Constants](#constants-and-variables) |
| `TIME` | Subr | ROM | [Timing](#timing) |
| `TIMES` | Subr | ROM | [Arithmetic](#arithmetic) |
| `UNDEFINED` | Variable | ROM | [Constants](#constants-and-variables) |
| `UNQUOTE` | Variable | ROM | [Quasiquote](#quasiquote) |
| `UNQUOTE-SPLICING` | Variable | ROM | [Quasiquote](#quasiquote) |
| `UNTIL` | Fsubr | ROM | [Logic](#logic-and-control) |
| `USR` | Subr | ROM | [Memory](#memory-images-and-the-machine) |
| `VDU` | Subr | ROM | [Sound and graphics](#sound-and-graphics) |
| `VERSION` | Variable | image | [Constants](#constants-and-variables) |
| `WHILE` | Fsubr | ROM | [Logic](#logic-and-control) |
| `WRITE` | Subr | ROM | [Files](#files) |
| `WRITE0` | Subr | ROM | [Files](#files) |
| `XTAB` | Expr | image | [Pretty-printer](#pretty-printer) |
| `ZEROP` | Subr | ROM | [Predicates](#predicates-and-tests) |
| `! ` `!(` `!)` `!.` `$` and RETURN | Variable | ROM | [Constants](#constants-and-variables) |

## D.2 Names added by UTILS

```lisp
(* 'EXEC! UTILS)
```

adds 18 functions, all written in LISP. Of these, 13 are from Appendix B of the book, `LAMBDAP` and `FLAMBDAP` are from its chapter 22, and `MACROP`, `TRACER` and `EXPANSION` are new. The [README](../README.md#utils-compared-with-the-book) lists the differences from the book.

### Lists and equality

| Call | Kind | What it does |
|---|---|---|
| `(EQUAL x y)` | Expr | `x` and `y` print the same: `(EQUAL '(A (B)) '(A (B)))` gives T. |
| `(MEMBER x list)` | Expr | T if `x` is `EQUAL` to an element of the list: `(MEMBER '(B) '(A (B) C))` gives T. |
| `(DELETE x list)` | Expr | List with the first element `EQUAL` to `x` left out: `(DELETE 'B '(A B C))` gives (A C). |
| `(SUBST new old tree)` | Expr | Copy of `tree` with every `old` (by `EQ`) replaced by `new`: `(SUBST 'X 'B '(A B (B)))` gives (A X (X)). |
| `(REVERSE list)` | Expr | List in reverse order: `(REVERSE '(A B C))` gives (C B A). |
| `(LAST list)` | Expr | Last element: `(LAST '(A B C))` gives C. |
| `(FLATTEN tree)` | Expr | All the atoms in a tree, in order: `(FLATTEN '(A (B (C)) D))` gives (A B C D). |

### Names and digits

| Call | Kind | What it does |
|---|---|---|
| `(CONCAT a b)` | Expr | Identifier whose name joins two names: `(CONCAT 'FOO 'BAR)` gives FOOBAR. |
| `(DIGIT ch)` | Expr | Value of a digit character, or NIL if it isn't one: `(DIGIT (CHARACTER 55))` gives 7. |
| `(NUMOB chars)` | Expr | Number from a list of digit characters: `(NUMOB (CDR (EXPLODE 'X456)))` gives 456. |

### Reading files

| Call | Kind | What it does |
|---|---|---|
| `(RDF name)` | Expr | Reads a file of LISP expressions and evaluates each one, stopping at the first error or at the end of the file. Unlike `(* 'EXEC! name)`, it doesn't print each expression's value. Under jsbeeb's VDFS it doesn't stop at the end of the file; press ESCAPE (the expressions have all been evaluated by then). On a DFS disc it stops by itself. |

### Kinds of function

| Call | Kind | What it does |
|---|---|---|
| `(LAMBDAP x)` | Expr | `x` is a LAMBDA whose arguments are evaluated: its parameter part is a list or NIL. `(LAMBDAP SUBST)` gives T, once `UTILS` is loaded. |
| `(FLAMBDAP x)` | Expr | `x` is a LAMBDA with a single atom as its parameter, a Fexpr, which is given its arguments unevaluated. `(FLAMBDAP TRACE)` gives T. |
| `(MACROP x)` | Expr **(6.00)** | `x` is a macro, a list that starts with `MACRO`. |

### Tracing

| Call | Kind | What it does |
|---|---|---|
| `(TRACE name)` | Fexpr | Makes the function `name` (not quoted) print its arguments when it is called and its value when it returns. Gives `(name ALREADY-TRACED)` or `(name NOT-A-FUNCTION)` and changes nothing if it can't. |
| `(UNTRACE name)` | Fexpr | Puts the original definition back. Gives `(name NOT-TRACED)` if `name` isn't traced. |
| `(TRACER def)` | Expr **(6.00)** | The template of the tracing function `TRACE` uses for `def`, or NIL if `def` isn't a function. |
| `(EXPANSION macro args)` | Expr **(6.00)** | What `macro` expands into for the unevaluated arguments `args`. `(EXPANSION INC '(N))` gives (SETQ N (ADD1 N)) for the `INC` of [Macros](#macros). |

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
- **A macro:** the arguments are shown unevaluated, and the value shown is the expansion, which is then evaluated as usual:

```
Evaluate : (TRACE INC)
Value is : INC
Evaluate : (INC N)
INC (N)
INC=(SETQ N (ADD1 N))
Value is : 42
```

The book's `TRACE` evaluated the arguments of every function, so a traced Fsubr, Fexpr or macro got the wrong arguments. Tracing a function that `TRACE` itself uses, such as `CAR` or `COND`, works but also shows those calls.

### The names added by EDIT

The file `EDIT` isn't part of `UTILS`, and its two names aren't counted above. Load it with `(* 'EXEC! EDIT)`.

| Call | Kind | What it does |
|---|---|---|
| `(EDIT name)` | Fexpr, file `EDIT` | Edits the definition of `name` (not quoted), then stores the result back. Single-key commands: A moves into the `CAR`; D moves into the `CDR`; B goes back up a level (B at the top ends the edit); R reads a new expression to replace the current one; C reads one to put in front; X removes the first element; RETURN prints the current expression. |
| `(SED x)` | Expr, file `EDIT` | The editor itself, called by `EDIT`. Returns the edited copy of `x`. |
