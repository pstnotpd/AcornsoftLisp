# Calculating with MATHRAM: a book for LISP 6.00

`MATHRAM` is a machine-code program that calculates for LISP. It adds four things that LISP lacks or does slowly:

- arithmetic with fractions, to about nine digits ([chapter 2](#chapter-2-calculating-with-fractions-reals));
- calculations with whole tables of numbers ([chapter 3](#chapter-3-tables-of-numbers-matrices));
- sines, logarithms, square roots and similar functions ([chapter 4](#chapter-4-sines-roots-and-logarithms-mfuncs));
- turning shapes and drawing them ([chapter 5](#chapter-5-shapes-that-turn-mshapes-and-dodeca)).

[Chapter 1](#chapter-1-setting-up-and-using-mathram) explains how to set it up, and each of the others has example programs that use it.

You need LISP 6.00 and a computer with sideways RAM. LISP itself works without `MATHRAM`. It is described in *LISP on the BBC Microcomputer* by Arthur Norman and Gillian Cattell (Acornsoft, 1983), and in the [addendum](ADDENDUM.md) to that book, which is about what LISP 6.00 has added.

`MATHRAM` and all the programs in this book are on the disc [`MATHRAM.ssd`](MATHRAM.ssd). The LISP sources are also in the folder [`mathram/lispsrc`](../mathram/lispsrc). LISP itself is on [`LISP600BOOK.ssd`](LISP600BOOK.ssd).

- [Chapter 1: Setting up and using MATHRAM](#chapter-1-setting-up-and-using-mathram)
  - [1.1 Why sideways RAM](#11-why-sideways-ram)
  - [1.2 Loading it](#12-loading-it)
  - [1.3 The LISP files](#13-the-lisp-files)
  - [1.4 How LISP calls MATHRAM](#14-how-lisp-calls-mathram)
  - [1.5 Error messages](#15-error-messages)
  - [1.6 Making good use of it](#16-making-good-use-of-it)
  - [1.7 Points to remember](#17-points-to-remember)
- [Chapter 2: Calculating with fractions: REALS](#chapter-2-calculating-with-fractions-reals)
  - [2.1 Floating-point numbers](#21-floating-point-numbers)
  - [2.2 Doing sums](#22-doing-sums)
  - [2.3 Sines and logarithms](#23-sines-and-logarithms)
  - [2.4 Returning to whole numbers](#24-returning-to-whole-numbers)
  - [2.5 Two examples](#25-two-examples)
  - [2.6 Rounding](#26-rounding)
  - [2.7 Points to remember](#27-points-to-remember)
  - [2.8 Suggestions for further work](#28-suggestions-for-further-work)
  - [2.9 The complete listing](#29-the-complete-listing)
- [Chapter 3: Tables of numbers: matrices](#chapter-3-tables-of-numbers-matrices)
  - [3.1 Making a matrix](#31-making-a-matrix)
  - [3.2 Solving equations](#32-solving-equations)
  - [3.3 The other calculations](#33-the-other-calculations)
  - [3.4 Clearing up](#34-clearing-up)
  - [3.5 A line through measurements](#35-a-line-through-measurements)
  - [3.6 Points to remember](#36-points-to-remember)
  - [3.7 Suggestions for further work](#37-suggestions-for-further-work)
  - [3.8 The complete listing](#38-the-complete-listing)
- [Chapter 4: Sines, roots and logarithms: MFUNCS](#chapter-4-sines-roots-and-logarithms-mfuncs)
  - [4.1 The seven functions](#41-the-seven-functions)
  - [4.2 One number at a time](#42-one-number-at-a-time)
  - [4.3 A whole matrix at a time](#43-a-whole-matrix-at-a-time)
  - [4.4 Distances and powers](#44-distances-and-powers)
  - [4.5 Speed](#45-speed)
  - [4.6 Points to remember](#46-points-to-remember)
  - [4.7 Suggestions for further work](#47-suggestions-for-further-work)
  - [4.8 The complete listing](#48-the-complete-listing)
- [Chapter 5: Shapes that turn: MSHAPES and DODECA](#chapter-5-shapes-that-turn-mshapes-and-dodeca)
  - [5.1 Old shapes, faster](#51-old-shapes-faster)
  - [5.2 A shape of your own](#52-a-shape-of-your-own)
  - [5.3 Hidden lines](#53-hidden-lines)
  - [5.4 A tumbling dodecahedron](#54-a-tumbling-dodecahedron)
  - [5.5 Points to remember](#55-points-to-remember)
  - [5.6 Suggestions for further work](#56-suggestions-for-further-work)
  - [5.7 The complete listing](#57-the-complete-listing)

# Chapter 1: Setting up and using MATHRAM

This chapter describes how to load `MATHRAM`, how to find out whether it works, and how LISP uses it.

## 1.1 Why sideways RAM

The BBC Microcomputer has room for several programs at the same addresses, from &8000 to &BFFF, in what are called sideways *banks*. LISP occupies one bank, and `MATHRAM` another. As the operating system switches between them, `MATHRAM` takes none of LISP's memory.

`MATHRAM` is about 10.7K long, and keeps its numbers and tables in the rest of its own bank, where 5,416 bytes are free for them. The bank must therefore be RAM, and it must be possible to write to it. `MATHRAM` would not work in a ROM or an EPROM.

## 1.2 Loading it

LISP is on the disc `LISP600BOOK.ssd`, and `MATHRAM` on a disc of its own, `MATHRAM.ssd`. On a Master, they are loaded into two different banks. Any of the banks 4 to 7 will do. With the LISP disc in the drive, type

```
*SRLOAD R.LISP600 8000 4
```

and then, with the `MATHRAM` disc in the drive,

```
*SRLOAD R.MATHRAM 8000 5
```

Then press CTRL-BREAK, to let the computer find the new programs. On a Model B, use the loader supplied with the sideways RAM board to load both files at &8000, leave the bank that holds `MATHRAM` writable, and press CTRL-BREAK. Both programs stay there until the computer is switched off.

`*HELP` shows whether all is well. Its list should contain the lines

```
LISP 6.00
MATHS 0.06
```

as `MATHS` is the name by which `MATHRAM` announces itself. If the second line is `MATHS 0.06 needs sideways RAM`, the bank cannot be written to. Many sideways RAM boards have a switch for this.

## 1.3 The LISP files

`MATHRAM` is of little use without some LISP functions that call it. They are on the same disc, so leave it in the drive. After `*LISP`, load the file `MATHS`:

```lisp
(* 'EXEC! MATHS)
```

This takes about 20 seconds, and is needed for everything that follows. `(MCOUNT)`, which counts the tables in the sideways RAM, is a quick test: the value should be 0 to begin with. If `MATHRAM` cannot be found, any such call gives the error `(MATHRAM IS NOT IN SIDEWAYS RAM)`.

The other files are loaded after `MATHS`, and only when they are needed:

| File | What it is for | Chapter | Memory |
|---|---|---|---|
| `MATHS` | tables of numbers, and calling `MATHRAM` | 3 | 6,362 bytes |
| `REALS` | calculating with fractions | 2 | 2,344 bytes |
| `MFUNCS` | sines, roots and logarithms | 4 | 1,565 bytes |
| `MSHAPES` | turning shapes | 5 | 2,733 bytes |

The last column is the part of LISP's memory that the functions take. A Model B in MODE 7 has 14,359 bytes left with `MATHS` loaded. A graphics mode takes much more, so load only what a program uses, and load it in MODE 7. `SAVE` can keep a workspace with all the files in it, to save the time of loading them again.

## 1.4 How LISP calls MATHRAM

The link between LISP and `MATHRAM` is the function `OSWORD`, new in LISP 6.00. `(OSWORD n list)` stores the numbers in the list as bytes in a buffer at 1536, and calls the operating system's `OSWORD` routine with the number *n*. The system offers each number that it does not know to the programs in the sideways banks, and `MATHRAM` answers to 179. The reply is left in the buffer, where `PEEK` can read a single byte, and `(BYTES address n)`, another new function, gives a list of several. This call asks for the whole number 7 in floating point:

```lisp
(PROGN
   (OSWORD 179 '(14 14 5 255 7 0 0 0 0 0 0 0 0 0))
   (BYTES 1539 6))
```

The first two numbers say that 14 bytes are sent and 14 are to come back. The 5 is the operation, and the 255 is a place for `MATHRAM` to report how it went. Then follows the number 7, as a low and a high byte, and the rest is not used.

The value is `(0 131 96 0 0 0)`. The 0 has taken the place of the 255, and says that all went well. If it were still 255, there would be no `MATHRAM` to answer. The others are the five bytes of the number 7, as BASIC would store it. The `PROGN` is necessary: LISP uses the same buffer to read what is typed, so the reply would be gone by the time a second line had been entered.

There is seldom any need to do this by hand. `MATHS` makes such calls in the function `M-CALL`, and `REALS` has a similar function, `F-CALL`. Both also turn a bad reply into an error message. The [guide to MATHS](../mathram/README.md) describes every operation, for those who want to add functions of their own, or to use `MATHRAM` from another language.

## 1.5 Error messages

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

## 1.6 Making good use of it

`MATHRAM` is fast, but each call to it is slow, because LISP must first build the list of numbers to send. On a Model B, 20 calls for one sine each take 0.8 seconds, while one call for 20 sines takes 0.09. The general rule is to ask for a lot of work in each call.

With a second processor, LISP runs there, while `MATHRAM` stays in the computer itself. This needs no special care, as `OSWORD` carries the numbers across.

## 1.7 Points to remember

- Load `MATHRAM` into sideways RAM that can be written to, in a different bank from LISP, and press CTRL-BREAK.
- It must be loaded again after the computer has been switched off.
- Load the file `MATHS` before any of the others.
- Read the reply to `OSWORD` in the same expression as the call.

# Chapter 2: Calculating with fractions: REALS

LISP's numbers are whole numbers from −32768 to 32767. The programs `SHAPES` and `CUBE` got round this by scaling their sines, at the cost of some care to avoid overflow. This chapter describes another way: `MATHRAM` calculates in *floating point*, as BASIC does. With `MATHRAM` and `MATHS` loaded as described in chapter 1, load the functions of this chapter with

```lisp
(* 'EXEC! REALS)
```

## 2.1 Floating-point numbers

Scientists write very large and very small numbers as a few digits and a power of ten, such as 3.14 × 10⁶. The power says where the decimal point belongs, so that the point can "float" to wherever it is needed. The computer does the same with powers of two. Each number takes five bytes, one for the power and four for the digits, which is enough for about nine decimal digits and for numbers of up to 38 figures.

In LISP such a number is a list of its five bytes. `FLOAT` makes one from a whole number: `(FLOAT 7)` is `(131 96 0 0 0)`. The first byte is 128 more than the power of two, and the others are the digits, in binary. There is no need to understand these lists, any more than there is in BASIC, as `FSHOW` turns one into something that can be read.

A fraction is typed with a decimal point: `'3.14`, `'-0.5` or, with a power of ten, `'6.02E23`. There must be a digit before the point. To LISP itself such a thing is not a number, but an identifier with an unusual name. It therefore needs a quote, just like any other identifier that stands for itself, and `PLUS` can do nothing with it. Only `MATHRAM` knows how to read it. `(FLOAT '3.14)` gives its list of bytes, but this is seldom needed, as the functions below also take decimals as they are.

A point straight after a digit is always read in this way. A dotted pair of numbers must therefore be written with spaces, as in `(1 . 2)`, since `(1.2)` is a list containing the fraction 1.2. This is new in LISP 6.00.

A fraction can also be given as a dotted pair of a whole number and a power of ten: `'(314 . -2)` is 314 hundredths, or 3.14. This is convenient when a program has to make a fraction out of whole numbers, for it can do so with `CONS`.

## 2.2 Doing sums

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

The function `M-DECIMAL` in `MATHS` recognises a decimal, as it is an atom but not a number, and sends its characters to `MATHRAM`. For anything else its value is NIL. An identifier that is no number, such as `FRED`, gives the error `(NOT A NUMBER)`. A whole number is recognised by `NUMBERP`, and a pair by having a number as its `CDR`. Anything else must be a list of bytes already, and is left alone. For these two the conversion is also done by `MATHRAM`, which is asked to put the number into a table of one element, and to give back its five bytes. Chapter 3 is about such tables.

Converting is slow: on a Model B, `(FADD 1 2)` and `(FADD '1.5 '2.25)` each take about 0.4 seconds, but a sum takes only 0.07 seconds if both numbers have been converted. A program that uses a number many times should therefore convert it once, and keep the result:

```lisp
(SETQ RATE (FLOAT '1.05))
```

`REALS` does this for two constants: `PI`, which is 3.14159265, and `EXP1`, which is 2.71828183, the number *e*.

## 2.3 Sines and logarithms

`REALS` also has seven functions of one number, with a floating-point answer: `FSIN`, `FCOS`, `FTAN`, `FATN`, `FSQRT`, `FEXP` for *e* to the power *x*, and `FLN` for the natural logarithm. Angles are in degrees:

| Expression | Value |
|---|---|
| `(FSHOW (FSIN '30.5))` | `0.507538363` |
| `(FSHOW (FATN 1))` | `45` |
| `(FSHOW (FSQRT 2))` | `1.41421356` |
| `(FSHOW (FLN 10))` | `2.30258509` |

Chapter 4 has forms of the same functions that give whole numbers, or work on many numbers at once.

## 2.4 Returning to whole numbers

The value of `FSHOW` is meant for printing. It is a proper number if the answer happens to be a whole number that LISP can hold, but `0.3` is only an identifier, and `PLUS` cannot add anything to it. The functions of `REALS` can, but the digits that `FSHOW` left out are lost, so it is better to go on with the original list of bytes.

To carry on in ordinary LISP, use `FIX`, which gives the nearest whole number. `(FIX (FDIV 22 7))` is 3. To keep some decimal places, multiply first: `(FIX (FMUL (FDIV 22 7) 1000))` is 3143. The answer must fit in LISP's range, so `(FIX (FMUL 300 300))` gives the error `(TOO LARGE FOR AN INTEGER)`.

`FLESS` compares two numbers. It subtracts them, and looks at the sign of the answer, which is in the second byte:

```lisp
(DEFUN FLESS (X Y)
   (GREATERP (CADR (FSUB X Y)) 127))
```

## 2.5 Two examples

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

## 2.6 Rounding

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

## 2.7 Points to remember

- `MATHS` must be loaded before `REALS`.
- Write 3.14 as `'3.14`, and put spaces round the dot of a dotted pair.
- Do not use `PI` or `EXP1` as the names of variables of your own, or their values will be lost.
- `FSHOW` is for printing, and `FIX` for returning to whole numbers.
- Convert a constant once with `FLOAT`, and not every time round a loop.
- Do not test calculated fractions for equality.

## 2.8 Suggestions for further work

1. Write `CELSIUS` and `FAHRENHEIT` to convert temperatures. `(FSHOW (FADD (FMUL (FDIV 9 5) 37) 32))` should be 98.6.
2. Make `ROOT` stop by itself when an improvement changes the guess by less than a given amount.
3. Add 1 + 1/1 + 1/2 + 1/6 + 1/24 and so on, dividing each term by the next whole number to get the one after it. How many terms does it take to find *e*, 2.71828183?

## 2.9 The complete listing

```lisp
; REALS - calculating with fractions, for LISP 6.00
; See chapter 2 of the MATHRAM book.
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

# Chapter 3: Tables of numbers: matrices

`MATHRAM` can work on whole tables of numbers at once. This saves a great deal of time, because LISP has to make only one call for a calculation with hundreds of steps. This chapter needs `MATHRAM` and the file `MATHS`, loaded as described in chapter 1. The example at the end is kept in the file `LINEFIT`:

```lisp
(* 'EXEC! LINEFIT)
```

## 3.1 Making a matrix

A *matrix* is a table of numbers in rows and columns. `MATRIX` makes one from a list of its rows:

```lisp
(SETQ A (MATRIX '((2 1) (1 3))))
```

The value is 1, and this is all LISP ever sees of the matrix: a number by which to refer to it. The table itself is in the sideways RAM. `MPRINT` prints it. The rows may also contain fractions, as in `(MATRIX '((2 1.5) (0.25 3)))`. They need no quotes of their own, as the whole list is quoted already.

## 3.2 Solving equations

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

## 3.3 The other calculations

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

`(MREF A 2 1)` gives the element in row 2 and column 1. Like `FSHOW` in chapter 2, it gives a number if the element is a whole number that LISP can hold, and otherwise an identifier for printing, such as `0.8`. `(MSET A 2 1 X)` changes the element to `X`. The [guide to MATHS](../mathram/README.md#using-it-from-lisp) describes all the functions.

## 3.4 Clearing up

LISP's garbage collector finds lists that are no longer needed, but it knows nothing about matrices. To LISP, the matrix `A` is just the number 1. The programmer must therefore clear up, and since there can be only 16 matrices at a time, forgetting to do so is soon noticed. `(MFREE)` frees all the matrices, and `(MFREE A)` frees `A` together with every matrix made after it.

The macro `WITH-MATRICES` is usually more convenient. It works through a series of actions like `PROGN`, frees the matrices that were made on the way, and returns the value of the last action:

```lisp
(WITH-MATRICES (DET (MMUL A A)))
```

The product is freed as soon as its determinant is known. Note that the value of `WITH-MATRICES` should not be a matrix made inside it, as that will just have been freed. The next example shows what to do instead.

## 3.5 A line through measurements

Suppose that something has been measured ten times, and that the results ought to lie on a straight line, *y* = *ax* + *b*, but that every measurement is a little wrong. What are the best values of *a* and *b*? `RANDOM` ([section 23.18 of the addendum](ADDENDUM.md#2318-random-numbers-random)) can supply the measurements, by taking the line *y* = 2*x* + 5 and adding an error of up to `E` either way:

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

which is close to the 2 and 5 that the measurements were made from. Without any errors, `(MPRINT (FIT (MEASURE 8 0)))` prints 2 and 5.00000001. The last digit is a rounding error of the kind described in chapter 2.

## 3.6 Points to remember

- A matrix is only a number to LISP. The table is in sideways RAM.
- There can be 16 matrices at most. Free them with `MFREE`, or use `WITH-MATRICES`.
- The value of `WITH-MATRICES` should not be a matrix made inside it.
- Rows and columns are counted from 1.
- One large request to `MATHRAM` is much faster than many small ones.

## 3.7 Suggestions for further work

1. Use `SOLVE` to find three numbers from their sums in pairs.
2. Multiply a matrix by its inverse. Are the answers exactly 0 and 1?
3. Extend `FIT` to find the best curve *y* = *ax*² + *bx* + *c*. Only `X-ROW` and the size of `R` need to change.

## 3.8 The complete listing

```lisp
; LINEFIT - the best line through measurements, for LISP 6.00
; See chapter 3 of the MATHRAM book.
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

# Chapter 4: Sines, roots and logarithms: MFUNCS

`SHAPES`, on the LISP disc, had to work out its own sines, from a formula, in whole numbers. `MATHRAM` has sines and six other functions of the kind found on a scientific calculator. They are used through the file `MFUNCS`, which is loaded after `MATHS` (see chapter 1). The examples in this chapter are in the file `TRIG`:

```lisp
(* 'EXEC! MFUNCS)
(* 'EXEC! TRIG)
```

## 4.1 The seven functions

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

## 4.2 One number at a time

The functions for a number have names that begin with `I`, for *integer*. The sine of 30 degrees is 0.5, which is not a whole number, so these functions multiply the answer by *m* before rounding it to the nearest whole number. `(ISIN 30)` is 500, or 0.5 × 1000, and `(ISIN 30 200)` is 100. The number *x* may be a fraction: `(ISIN '30.5)` is the sine of 30.5 degrees, 508.

Often there is a natural choice for *m*. A point 400 units from the origin, at an angle of 37 degrees, is

```lisp
(LIST (ICOS 37 400) (ISIN 37 400))
```

which gives `(319 241)`: compare this with the work that `SHAPES` had to do in [section 23.16 of the addendum](ADDENDUM.md#2316-drawing-with-whole-numbers-shapes). In the same way, if the top of a tree is seen at an angle of 38 degrees from 25 metres away, its height above the eye is `(ITAN 38 25)`, or 20 metres. Giving the distance in centimetres, `(ITAN 38 2500)`, gives the more precise 1953. In the other direction, a road that climbs 12 metres in every 100 has a slope of 0.12, and `(IATN '0.12 10)` gives 68, for an angle of 6.8 degrees. The file `TRIG` has this as a function:

```lisp
(DEFUN SLOPE (UP) (IATN (CONS UP -2) 10))
```

The `CONS` makes a pair with a power of ten, as in chapter 2, to divide `UP` by 100. So `(SLOPE 12)` is 68.

Since both numbers in a division can be scaled alike, their scales cancel. At 5% interest, money doubles in

```lisp
(QUOTIENT (ILN 2 10000) (ILN '1.05 10000))
```

or 14 years. The result of each function must still fit in LISP's whole numbers: `(IEXP 11)` gives the error `(TOO LARGE FOR AN INTEGER)`. A square root of a negative number, or a logarithm of 0 or less, gives `(NO ROOT OR LOGARITHM)`.

## 4.3 A whole matrix at a time

The functions for a matrix have names that begin with `M`. They make a new matrix, with the function of every element to about nine digits. `(MPRINT (MSIN (MATRIX '((0) (15) (30) (45)))) 12)` prints a small table of sines, in a column 12 characters wide:

```
           0
 0.258819045
         0.5
 0.707106781
```

## 4.4 Distances and powers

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

## 4.5 Speed

The matrix form is much faster for many numbers. On a Model B, 20 calls of `ISIN` take 0.8 seconds, and `MSIN` of a matrix with 20 elements takes 0.09. The sines themselves take the same time in both. The difference is the time LISP needs to make 20 calls instead of one.

## 4.6 Points to remember

- Angles are in degrees.
- The functions whose names begin with `I` give a scaled whole number, and those that begin with `M` work on whole matrices. For one number to nine digits, `REALS` has a third set, whose names begin with `F` (chapter 2).
- The scale can be any whole number, such as the length of a line.
- `ISIN`, `ICOS`, `ITAN` and `ILN` multiply by 1000 if no scale is given; the others by 1.

## 4.7 Suggestions for further work

1. Draw a clock face, using `ICOS` and `ISIN` to find the positions of the hours and hands.
2. Draw a random walk: start in the middle of the screen, and draw a short line in a random direction again and again.
3. Rewrite `ROSETTE` from [section 23.16 of the addendum](ADDENDUM.md#2316-drawing-with-whole-numbers-shapes) with `ISIN` and `ICOS`. Is it faster?

## 4.8 The complete listing

```lisp
; TRIG - distances, slopes and powers, for LISP 6.00
; See chapter 4 of the MATHRAM book.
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

# Chapter 5: Shapes that turn: MSHAPES and DODECA

The arrow of [section 23.16 of the addendum](ADDENDUM.md#2316-drawing-with-whole-numbers-shapes) and the cube of [section 23.17 of the addendum](ADDENDUM.md#2317-a-spinning-cube-cube) spent most of their time in LISP, working out where their corners were. `MATHRAM` can do this as well: given a matrix of points, and a matrix that says how to join them, it turns the shape, finds the points on the screen, and draws the lines. The LISP functions for this are in the file `MSHAPES`. With `MATHRAM` and `MATHS` loaded as in chapter 1, type in MODE 7

```lisp
(* 'EXEC! MSHAPES)
```

and then `(MODE 4)` on a Model B, or `(MODE 129)` on a Master.

## 5.1 Old shapes, faster

The file has new versions of the earlier examples:

| Call | Like | Before | With `MATHRAM` |
|---|---|---|---|
| `(FAST-CUBE 60)` | `(SPIN-CUBE 60)` | 34.3 s | 15.9 s |
| `(FAST-SPIN ARROW 10 36)` | `(SPIN ARROW 10 36)` | 74.1 s | 5.3 s |
| `(FAST-ROSETTE ARROW 45)` | `(ROSETTE ARROW 45)` | 7.9 s | 2.2 s |
| `(FAST-CIRCLE 640 512 400)` | `(POLY-CIRCLE 640 512 400)` | 1.2 s | 0.7 s |

The times are for a Model B. What remains is mostly the time that the operating system needs to draw the lines. Do not load `SHAPES` or `CUBE` together with `MSHAPES`: there is little memory to spare on a Model B, and both `SHAPES` and `MSHAPES` have an `ARROW`, written in different ways.

## 5.2 A shape of your own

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

draws 60 pictures. The first list has the angles to start from, and the second what to add to them after each picture. As in [section 23.16 of the addendum](ADDENDUM.md#2316-drawing-with-whole-numbers-shapes), each picture is drawn in exclusive-or, and rubbed out by drawing it again.

## 5.3 Hidden lines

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

## 5.4 A tumbling dodecahedron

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

## 5.5 Points to remember

- Load the files in MODE 7. A Model B has only about 1,800 bytes left in MODE 4 with `DODECA` loaded, so do not load `MFUNCS` or the examples of the earlier chapters as well.
- `(MFREE)` also frees the dodecahedron. Load `DODECA` again to get it back.
- Points and faces are counted from 1.
- The rule for hidden lines is only right for solids without hollows. A star, for example, would show lines that should be hidden.
- There is no perspective: the back of a shape is as large as its front.

## 5.6 Suggestions for further work

1. Draw the octahedron, which has 6 corners, 8 faces and 12 edges, and make it tumble like the dodecahedron.
2. Give `FAST-DODECA` a larger or smaller `TWIST`. When does the movement become too jerky?
3. Write a function that works out the direction of a face from three of its corners.

## 5.7 The complete listing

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
