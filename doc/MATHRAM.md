# Calculating with MATHRAM

`MATHRAM` is a machine-code program for the BBC Microcomputer that calculates for other programs. It can do four things:

- arithmetic with fractions, to about nine digits;
- calculations with whole tables of numbers, such as solving equations;
- sines, logarithms, square roots and similar functions;
- turning shapes and drawing them.

It sits in sideways RAM, and does not belong to any language. A program calls it through `OSWORD`, a routine of the operating system. BASIC can do that, and so can assembler, LISP and most other languages.

- [Chapter 1](#chapter-1-setting-up-and-calling-mathram) is for everyone. It explains how to set `MATHRAM` up and how to call it.
- [Chapter 2](#chapter-2-mathram-from-basic) has two examples in BASIC.
- [Chapter 3](#chapter-3-mathram-from-lisp) explains how to use it from LISP 6.00, and chapters 4 to 7 have LISP functions and examples for each of the four subjects.

You need a computer with sideways RAM. `MATHRAM` and all the programs in this book are on the disc [`MATHRAM.ssd`](MATHRAM.ssd). The sources are also in the folders [`mathram/basic`](../mathram/basic) and [`mathram/lispsrc`](../mathram/lispsrc).

- [Chapter 1: Setting up and calling MATHRAM](#chapter-1-setting-up-and-calling-mathram)
  - [1.1 Why sideways RAM](#11-why-sideways-ram)
  - [1.2 Loading it](#12-loading-it)
  - [1.3 How a program calls it](#13-how-a-program-calls-it)
  - [1.4 The operations](#14-the-operations)
  - [1.5 When something goes wrong](#15-when-something-goes-wrong)
  - [1.6 With a second processor](#16-with-a-second-processor)
  - [1.7 Points to remember](#17-points-to-remember)
- [Chapter 2: MATHRAM from BASIC](#chapter-2-mathram-from-basic)
  - [2.1 Solving equations: BSOLVE](#21-solving-equations-bsolve)
  - [2.2 A shape that turns: BSPIN](#22-a-shape-that-turns-bspin)
  - [2.3 Suggestions for further work](#23-suggestions-for-further-work)
- [Chapter 3: MATHRAM from LISP](#chapter-3-mathram-from-lisp)
  - [3.1 The LISP files](#31-the-lisp-files)
  - [3.2 How LISP calls MATHRAM](#32-how-lisp-calls-mathram)
  - [3.3 Error messages](#33-error-messages)
  - [3.4 Making good use of it](#34-making-good-use-of-it)
  - [3.5 Points to remember](#35-points-to-remember)
- [Chapter 4: Calculating with fractions: REALS](#chapter-4-calculating-with-fractions-reals)
  - [4.1 Floating-point numbers](#41-floating-point-numbers)
  - [4.2 Doing sums](#42-doing-sums)
  - [4.3 Sines and logarithms](#43-sines-and-logarithms)
  - [4.4 Returning to whole numbers](#44-returning-to-whole-numbers)
  - [4.5 Two examples](#45-two-examples)
  - [4.6 Rounding](#46-rounding)
  - [4.7 Points to remember](#47-points-to-remember)
  - [4.8 Suggestions for further work](#48-suggestions-for-further-work)
  - [4.9 The complete listing](#49-the-complete-listing)
- [Chapter 5: Tables of numbers: matrices](#chapter-5-tables-of-numbers-matrices)
  - [5.1 Making a matrix](#51-making-a-matrix)
  - [5.2 Solving equations](#52-solving-equations)
  - [5.3 The other calculations](#53-the-other-calculations)
  - [5.4 Clearing up](#54-clearing-up)
  - [5.5 A line through measurements](#55-a-line-through-measurements)
  - [5.6 Points to remember](#56-points-to-remember)
  - [5.7 Suggestions for further work](#57-suggestions-for-further-work)
  - [5.8 The complete listing](#58-the-complete-listing)
- [Chapter 6: Sines, roots and logarithms: MFUNCS](#chapter-6-sines-roots-and-logarithms-mfuncs)
  - [6.1 The seven functions](#61-the-seven-functions)
  - [6.2 One number at a time](#62-one-number-at-a-time)
  - [6.3 A whole matrix at a time](#63-a-whole-matrix-at-a-time)
  - [6.4 Distances and powers](#64-distances-and-powers)
  - [6.5 Speed](#65-speed)
  - [6.6 Points to remember](#66-points-to-remember)
  - [6.7 Suggestions for further work](#67-suggestions-for-further-work)
  - [6.8 The complete listing](#68-the-complete-listing)
- [Chapter 7: Shapes that turn: MSHAPES and DODECA](#chapter-7-shapes-that-turn-mshapes-and-dodeca)
  - [7.1 Old shapes, faster](#71-old-shapes-faster)
  - [7.2 A shape of your own](#72-a-shape-of-your-own)
  - [7.3 Hidden lines](#73-hidden-lines)
  - [7.4 A tumbling dodecahedron](#74-a-tumbling-dodecahedron)
  - [7.5 Points to remember](#75-points-to-remember)
  - [7.6 Suggestions for further work](#76-suggestions-for-further-work)
  - [7.7 The complete listing](#77-the-complete-listing)

# Chapter 1: Setting up and calling MATHRAM

This chapter is for every language. It describes how to load `MATHRAM`, how to find out whether it works, and how a program calls it.

## 1.1 Why sideways RAM

The BBC Microcomputer has room for several programs at the same addresses, from &8000 to &BFFF, in what are called sideways *banks*. BASIC occupies one bank, and `MATHRAM` another. As the operating system switches between them, `MATHRAM` takes none of the memory that a program can use.

`MATHRAM` is about 10.7K long, and keeps its numbers and tables in the rest of its own bank, where 5,416 bytes are free for them. The bank must therefore be RAM, and it must be possible to write to it. `MATHRAM` would not work in a ROM or an EPROM.

## 1.2 Loading it

The program is the file `R.MATHRAM` on the disc [`MATHRAM.ssd`](MATHRAM.ssd). On a Master, put the disc in the drive and load the program into one of the banks 4 to 7:

```
*SRLOAD R.MATHRAM 8000 5
```

This takes about 10 seconds. Then press CTRL-BREAK, to let the computer find the new program. On a Model B, use the loader supplied with the sideways RAM board to load the file at &8000, leave the bank writable, and press CTRL-BREAK. `MATHRAM` stays there until the computer is switched off.

`*HELP` shows whether all is well. Its list should contain the line

```
MATHS 0.06
```

as `MATHS` is the name by which `MATHRAM` announces itself. If the line is `MATHS 0.06 needs sideways RAM`, the bank cannot be written to. Many sideways RAM boards have a switch for this.

## 1.3 How a program calls it

`MATHRAM` answers to `OSWORD` with the number 179, or &B3. `OSWORD` is a routine of the operating system at &FFF1. It is given the number in the A register, and in X and Y the address of a *block*: some bytes of memory with what the routine needs to know. The system offers each number that it does not know to the programs in the sideways banks. Any language that can call `OSWORD`, or a machine-code routine, can therefore use `MATHRAM`.

The block always begins in the same way:

| Byte | Contents |
|---|---|
| 0 | how many bytes are sent |
| 1 | how many bytes come back |
| 2 | the operation |
| 3 | 255. `MATHRAM` replaces it by the *status*, which is 0 if all went well |
| 4 on | what the operation needs, and afterwards its answer |

If byte 3 is still 255 after the call, there is no `MATHRAM` to answer.

In assembler, a call is

```
LDA #179
LDX #block MOD 256
LDY #block DIV 256
JSR &FFF1
```

`MATHRAM` borrows some zero page while it works, and puts it back. The next chapter shows the same call in BASIC, and chapter 3 in LISP.

## 1.4 The operations

| Operations | What they do |
|---|---|
| 0 | tells the version and the free space |
| 1 to 6 | adds, subtracts, multiplies and divides two numbers, and converts to and from whole numbers |
| 16 to 22 | makes a matrix, which is a table of numbers, frees it, and puts numbers in it or gets them |
| 23 to 29 | calculates with whole matrices, and solves equations |
| 30 to 33 | turns shapes, and draws them |
| 34, 35, 37 | sines, square roots, logarithms and so on, of a matrix or of one number |
| 36 | turns a number written as text, such as `3.14` or `6.02E23`, into one that it can calculate with |

A matrix is known by a number from 1 to 16, which `MATHRAM` gives it when it is made. The table itself stays in the sideways RAM. A single number takes five bytes, in the same form as in BASIC. The [guide to MATHS](../mathram/README.md) gives the block for every operation.

## 1.5 When something goes wrong

| Status | Meaning |
|---|---|
| 0 | all went well |
| 1 | there is no such operation |
| 2 | the answer is too large |
| 3 | division by zero |
| 4 | the answer does not fit in a 16-bit whole number |
| 5 | the equations have no single solution |
| 6 | ESCAPE was pressed |
| 7 | there is no matrix with that number |
| 8 | the sizes of the matrices do not fit together |
| 9 | there is no room, or there are 16 matrices already |
| 10 | the place is outside the matrix |
| 11 | the square root of a negative number, or the logarithm of 0 or less |
| 12 | the text is not a number |
| 255 | `MATHRAM` is not in sideways RAM, or its bank cannot be written to |

## 1.6 With a second processor

With a second processor the program runs there, while `MATHRAM` stays in the computer itself. This needs no special care, as `OSWORD` carries the block across. That is what bytes 0 and 1 are for. Neither should be more than 127.

DFS 0.90 takes every `OSWORD` number above 127 for its own, so `MATHRAM` may not work with it.

## 1.7 Points to remember

- Load `MATHRAM` into sideways RAM that can be written to, in a bank of its own, and press CTRL-BREAK.
- It must be loaded again after the computer has been switched off.
- Put 255 in byte 3 before every call, and look at it afterwards.
- One call for a lot of work is much faster than many small ones.
- Free the matrices that are no longer needed. They even survive BREAK.

# Chapter 2: MATHRAM from BASIC

BASIC has fractions, sines and logarithms of its own. What `MATHRAM` can add is work on whole tables of numbers, and shapes that turn. This chapter has an example of each. Both are on the `MATHRAM` disc. Start them with `CHAIN`:

```
CHAIN "BSOLVE"
CHAIN "BSPIN"
```

## 2.1 Solving equations: BSOLVE

This program solves two equations at once:

- 2*x* + *y* = 3
- *x* + 3*y* = 5

The multipliers go into one matrix, with two rows and two columns, and the right-hand sides into another. Operation 28 does the rest.

```basic
   10 REM Solve 2x+y=3 and x+3y=5 with MATHRAM
   20 DIM block 40
   30 a=FNmatrix(2,2)
   40 b=FNmatrix(2,1)
   50 block?4=a:block?5=b:block?6=0
   60 PROCcall(28)
   70 c=block?6
   80 PRINT "x = ";FNelement(c,0,0)
   90 PRINT "y = ";FNelement(c,1,0)
  100 block?4=a:PROCcall(17)
  110 END
  120 REM The numbers of the two matrices
  130 DATA 2,1,1,3
  140 DATA 3,5
  150 :
  160 REM Call operation op
  170 DEF PROCcall(op)
  180 block?0=40:block?1=40
  190 block?2=op:block?3=255
  200 A%=179:X%=block:Y%=block DIV 256
  210 CALL &FFF1
  220 IF block?3=255 PRINT "No MATHRAM":END
  230 IF block?3 PRINT "Error ";block?3:END
  240 ENDPROC
  250 :
  260 REM Make a matrix, and fill it from DATA
  270 DEF FNmatrix(rows,cols)
  280 LOCAL m,r,c,n$
  290 block?7=rows:block?8=cols:PROCcall(16)
  300 m=block?4
  310 FOR r=0 TO rows-1:FOR c=0 TO cols-1
  320 READ n$
  330 block?4=m:block?7=r:block?8=c
  340 block?9=LEN n$:$(block+10)=n$
  350 PROCcall(36)
  360 NEXT:NEXT
  370 =m
  380 :
  390 REM An element as text
  400 DEF FNelement(m,r,c)
  410 block?4=m:block?7=r:block?8=c
  420 PROCcall(22)
  430 block?(10+block?9)=13
  440 =$(block+10)
```

It prints

```
x = 0.8
y = 1.4
```

`PROCcall` makes all the calls. `CALL` passes the values of `A%`, `X%` and `Y%` to the machine-code routine in the A, X and Y registers, and that is all `OSWORD` needs. The block is 40 bytes for every operation here, although most of them use less.

- **Operation 16** makes a matrix of the size in bytes 7 and 8, and gives its number in byte 4.
- **Operation 36** turns the text at byte 10 into a number. As byte 4 is not 0, it also puts the number into that matrix, at the row and column in bytes 7 and 8. These are counted from 0. Byte 9 is the length of the text.
- **Operation 28** solves the equations. Bytes 4 and 5 are the two matrices, and the 0 in byte 6 asks for a new one for the answer. Its number comes back in the same place.
- **Operation 22** gives an element as text. Line 430 puts a carriage return behind it, as BASIC expects at the end of a string.
- **Operation 17** frees a matrix, and all that were made after it. Line 100 therefore frees all three.

To solve more equations, change only the sizes in lines 30 and 40, the numbers in the `DATA` lines, and the printing. There is room for 23.

## 2.2 A shape that turns: BSPIN

Here `MATHRAM` works out the corners of a triangle and draws it in 120 positions, all in one call:

```basic
   10 REM A triangle that turns, with MATHRAM
   20 DIM block 40
   30 MODE 4
   40 GCOL 3,1
   50 REM The shape: 3 corners, 400 from the middle
   60 block?6=0:block?7=3
   70 block!10=400:PROCcall(32)
   80 s=block?6
   90 REM The picture: 3 rows and 2 columns
  100 block?7=3:block?8=2:PROCcall(16)
  110 p=block?4
  120 REM Draw it 120 times, 3 degrees further each time
  130 FOR i=0 TO 36 STEP 4:block!i=0:NEXT
  140 block?4=s:block?14=p
  150 block!10=640+512*65536
  160 block!21=3:block?27=120
  170 PROCcall(33)
  180 block?4=s:PROCcall(17)
  190 END
  200 :
  210 DEF PROCcall(op)
  220 block?0=40:block?1=40
  230 block?2=op:block?3=255
  240 A%=179:X%=block:Y%=block DIV 256
  250 CALL &FFF1
  260 IF block?3=255 PRINT "No MATHRAM":END
  270 IF block?3 PRINT "Error ";block?3:END
  280 ENDPROC
```

On a Model B the triangle turns once round in about 10 seconds. On a Master, `MODE 129` works as well.

- **Operation 32** makes a shape with as many corners as byte 7 says. Bytes 10 and 11 are the distance from the middle.
- **A picture** is an empty matrix with a row for each corner. `MATHRAM` remembers in it what it has drawn. In exclusive-or, which `GCOL 3,1` chooses, drawing something again rubs it out.
- **Operation 33** does all the drawing. Its block has the shape in byte 4, the middle of the screen from byte 10 on, the picture in byte 14, and the number of drawings in byte 27. The two bytes from 21 on are the angle to turn between one drawing and the next, in degrees. The other bytes, which line 130 makes 0, are for tilting a solid shape, joining its corners in another order, and leaving out hidden lines.

`block!10` stores four bytes at once: the *x* and *y* of the middle, of two bytes each.

## 2.3 Suggestions for further work

1. Change `BSPIN` to draw a pentagon. The picture needs as many rows as there are corners.
2. Use operation 23, which multiplies two matrices, to check the answer of `BSOLVE`.
3. Operation 37 finds the function of a number of five bytes. Is it faster than `SIN` in BASIC, if all of `PROCcall` is counted?

# Chapter 3: MATHRAM from LISP

LISP 6.00 can call `OSWORD` as well, and `MATHRAM` gives it what it lacks or does slowly: arithmetic with fractions, sines and logarithms, tables of numbers and turning shapes. This chapter explains how the two work together. The chapters after it each have functions and example programs for one of these subjects.

## 3.1 The LISP files

LISP 6.00 is on the disc [`LISP600BOOK.ssd`](LISP600BOOK.ssd). It goes into another bank than `MATHRAM`. On a Master, for example, type

```
*SRLOAD R.LISP600 8000 4
```

and press CTRL-BREAK. LISP itself is described in *LISP on the BBC Microcomputer* by Arthur Norman and Gillian Cattell (Acornsoft, 1983), and in the [addendum](ADDENDUM.md) to that book, which is about what LISP 6.00 has added.

A block of bytes is not a natural thing for a LISP program, so the `MATHRAM` disc has some LISP functions that make the calls. With that disc in the drive, type `*LISP`, and then load the file `MATHS`:

```lisp
(* 'EXEC! MATHS)
```

This takes about 20 seconds, and is needed for all the LISP programs that follow. `(MCOUNT)`, which counts the tables in the sideways RAM, is a quick test: the value should be 0 to begin with. If `MATHRAM` cannot be found, any such call gives the error `(MATHRAM IS NOT IN SIDEWAYS RAM)`.

The other files are loaded after `MATHS`, and only when they are needed:

| File | What it is for | Chapter | Memory |
|---|---|---|---|
| `MATHS` | tables of numbers, and calling `MATHRAM` | 5 | 6,362 bytes |
| `REALS` | calculating with fractions | 4 | 2,344 bytes |
| `MFUNCS` | sines, roots and logarithms | 6 | 1,565 bytes |
| `MSHAPES` | turning shapes | 7 | 2,733 bytes |

The last column is the part of LISP's memory that the functions take. A Model B in MODE 7 has 14,359 bytes left with `MATHS` loaded. A graphics mode takes much more, so load only what a program uses, and load it in MODE 7. `SAVE` can keep a workspace with all the files in it, to save the time of loading them again.

## 3.2 How LISP calls MATHRAM

The link between LISP and `MATHRAM` is the function `OSWORD`, new in LISP 6.00. `(OSWORD n list)` stores the numbers in the list as bytes in a buffer at 1536, and calls the operating system's `OSWORD` routine with the number *n*. The list is the block of section 1.3, and the reply is left in the buffer, where `PEEK` can read a single byte, and `(BYTES address n)`, another new function, gives a list of several. This call asks for the whole number 7 in floating point:

```lisp
(PROGN
   (OSWORD 179 '(14 14 5 255 7 0 0 0 0 0 0 0 0 0))
   (BYTES 1539 6))
```

The 5 is the operation. Then follows the number 7, as a low and a high byte, and the rest is not used.

The value is `(0 131 96 0 0 0)`. The 0 has taken the place of the 255, and says that all went well. If it were still 255, there would be no `MATHRAM` to answer. The others are the five bytes of the number 7, as BASIC would store it. The `PROGN` is necessary: LISP uses the same buffer to read what is typed, so the reply would be gone by the time a second line had been entered.

There is seldom any need to do this by hand. `MATHS` makes such calls in the function `M-CALL`, and `REALS` has a similar function, `F-CALL`. Both also turn a bad reply into an error message. The [guide to MATHS](../mathram/README.md) describes every operation, for those who want to add functions of their own.

## 3.3 Error messages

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

## 3.4 Making good use of it

`MATHRAM` is fast, but each call to it is slow, because LISP must first build the list of numbers to send. On a Model B, 20 calls for one sine each take 0.8 seconds, while one call for 20 sines takes 0.09. The general rule is to ask for a lot of work in each call.

## 3.5 Points to remember

- Load LISP and `MATHRAM` into different banks.
- Load the file `MATHS` before any of the others.
- Read the reply to `OSWORD` in the same expression as the call.

# Chapter 4: Calculating with fractions: REALS

LISP's numbers are whole numbers from −32768 to 32767. The programs `SHAPES` and `CUBE` got round this by scaling their sines, at the cost of some care to avoid overflow. This chapter describes another way: `MATHRAM` calculates in *floating point*, as BASIC does. With `MATHRAM` and `MATHS` loaded as described in chapters 1 and 3, load the functions of this chapter with

```lisp
(* 'EXEC! REALS)
```

## 4.1 Floating-point numbers

Scientists write very large and very small numbers as a few digits and a power of ten, such as 3.14 × 10⁶. The power says where the decimal point belongs, so that the point can "float" to wherever it is needed. The computer does the same with powers of two. Each number takes five bytes, one for the power and four for the digits, which is enough for about nine decimal digits and for numbers of up to 38 figures.

In LISP such a number is a list of its five bytes. `FLOAT` makes one from a whole number: `(FLOAT 7)` is `(131 96 0 0 0)`. The first byte is 128 more than the power of two, and the others are the digits, in binary. There is no need to understand these lists, any more than there is in BASIC, as `FSHOW` turns one into something that can be read.

A fraction is typed with a decimal point: `'3.14`, `'-0.5` or, with a power of ten, `'6.02E23`. There must be a digit before the point. To LISP itself such a thing is not a number, but an identifier with an unusual name. It therefore needs a quote, just like any other identifier that stands for itself, and `PLUS` can do nothing with it. Only `MATHRAM` knows how to read it. `(FLOAT '3.14)` gives its list of bytes, but this is seldom needed, as the functions below also take decimals as they are.

A point straight after a digit is always read in this way. A dotted pair of numbers must therefore be written with spaces, as in `(1 . 2)`, since `(1.2)` is a list containing the fraction 1.2. This is new in LISP 6.00.

A fraction can also be given as a dotted pair of a whole number and a power of ten: `'(314 . -2)` is 314 hundredths, or 3.14. This is convenient when a program has to make a fraction out of whole numbers, for it can do so with `CONS`.

## 4.2 Doing sums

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

The function `M-DECIMAL` in `MATHS` recognises a decimal, as it is an atom but not a number, and sends its characters to `MATHRAM`. For anything else its value is NIL. An identifier that is no number, such as `FRED`, gives the error `(NOT A NUMBER)`. A whole number is recognised by `NUMBERP`, and a pair by having a number as its `CDR`. Anything else must be a list of bytes already, and is left alone. For these two the conversion is also done by `MATHRAM`, which is asked to put the number into a table of one element, and to give back its five bytes. Chapter 5 is about such tables.

Converting is slow: on a Model B, `(FADD 1 2)` and `(FADD '1.5 '2.25)` each take about 0.4 seconds, but a sum takes only 0.07 seconds if both numbers have been converted. A program that uses a number many times should therefore convert it once, and keep the result:

```lisp
(SETQ RATE (FLOAT '1.05))
```

`REALS` does this for two constants: `PI`, which is 3.14159265, and `EXP1`, which is 2.71828183, the number *e*.

## 4.3 Sines and logarithms

`REALS` also has seven functions of one number, with a floating-point answer: `FSIN`, `FCOS`, `FTAN`, `FATN`, `FSQRT`, `FEXP` for *e* to the power *x*, and `FLN` for the natural logarithm. Angles are in degrees:

| Expression | Value |
|---|---|
| `(FSHOW (FSIN '30.5))` | `0.507538363` |
| `(FSHOW (FATN 1))` | `45` |
| `(FSHOW (FSQRT 2))` | `1.41421356` |
| `(FSHOW (FLN 10))` | `2.30258509` |

Chapter 6 has forms of the same functions that give whole numbers, or work on many numbers at once.

## 4.4 Returning to whole numbers

The value of `FSHOW` is meant for printing. It is a proper number if the answer happens to be a whole number that LISP can hold, but `0.3` is only an identifier, and `PLUS` cannot add anything to it. The functions of `REALS` can, but the digits that `FSHOW` left out are lost, so it is better to go on with the original list of bytes.

To carry on in ordinary LISP, use `FIX`, which gives the nearest whole number. `(FIX (FDIV 22 7))` is 3. To keep some decimal places, multiply first: `(FIX (FMUL (FDIV 22 7) 1000))` is 3143. The answer must fit in LISP's range, so `(FIX (FMUL 300 300))` gives the error `(TOO LARGE FOR AN INTEGER)`.

`FLESS` compares two numbers. It subtracts them, and looks at the sign of the answer, which is in the second byte:

```lisp
(DEFUN FLESS (X Y)
   (GREATERP (CADR (FSUB X Y)) 127))
```

## 4.5 Two examples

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

## 4.6 Rounding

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

## 4.7 Points to remember

- `MATHS` must be loaded before `REALS`.
- Write 3.14 as `'3.14`, and put spaces round the dot of a dotted pair.
- Do not use `PI` or `EXP1` as the names of variables of your own, or their values will be lost.
- `FSHOW` is for printing, and `FIX` for returning to whole numbers.
- Convert a constant once with `FLOAT`, and not every time round a loop.
- Do not test calculated fractions for equality.

## 4.8 Suggestions for further work

1. Write `CELSIUS` and `FAHRENHEIT` to convert temperatures. `(FSHOW (FADD (FMUL (FDIV 9 5) 37) 32))` should be 98.6.
2. Make `ROOT` stop by itself when an improvement changes the guess by less than a given amount.
3. Add 1 + 1/1 + 1/2 + 1/6 + 1/24 and so on, dividing each term by the next whole number to get the one after it. How many terms does it take to find *e*, 2.71828183?

## 4.9 The complete listing

```lisp
; REALS - calculating with fractions, for LISP 6.00
; See chapter 4 of the MATHRAM book.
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

# Chapter 5: Tables of numbers: matrices

`MATHRAM` can work on whole tables of numbers at once. This saves a great deal of time, because LISP has to make only one call for a calculation with hundreds of steps. This chapter needs `MATHRAM` and the file `MATHS`, loaded as described in chapters 1 and 3. The example at the end is kept in the file `LINEFIT`:

```lisp
(* 'EXEC! LINEFIT)
```

## 5.1 Making a matrix

A *matrix* is a table of numbers in rows and columns. `MATRIX` makes one from a list of its rows:

```lisp
(SETQ A (MATRIX '((2 1) (1 3))))
```

The value is 1, and this is all LISP ever sees of the matrix: a number by which to refer to it. The table itself is in the sideways RAM. `MPRINT` prints it. The rows may also contain fractions, as in `(MATRIX '((2 1.5) (0.25 3)))`. They need no quotes of their own, as the whole list is quoted already.

## 5.2 Solving equations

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

## 5.3 The other calculations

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

`(MREF A 2 1)` gives the element in row 2 and column 1. Like `FSHOW` in chapter 4, it gives a number if the element is a whole number that LISP can hold, and otherwise an identifier for printing, such as `0.8`. `(MSET A 2 1 X)` changes the element to `X`. The [guide to MATHS](../mathram/README.md#using-it-from-lisp) describes all the functions.

## 5.4 Clearing up

LISP's garbage collector finds lists that are no longer needed, but it knows nothing about matrices. To LISP, the matrix `A` is just the number 1. The programmer must therefore clear up, and since there can be only 16 matrices at a time, forgetting to do so is soon noticed. `(MFREE)` frees all the matrices, and `(MFREE A)` frees `A` together with every matrix made after it.

The macro `WITH-MATRICES` is usually more convenient. It works through a series of actions like `PROGN`, frees the matrices that were made on the way, and returns the value of the last action:

```lisp
(WITH-MATRICES (DET (MMUL A A)))
```

The product is freed as soon as its determinant is known. Note that the value of `WITH-MATRICES` should not be a matrix made inside it, as that will just have been freed. The next example shows what to do instead.

## 5.5 A line through measurements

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

which is close to the 2 and 5 that the measurements were made from. Without any errors, `(MPRINT (FIT (MEASURE 8 0)))` prints 2 and 5.00000001. The last digit is a rounding error of the kind described in chapter 4.

## 5.6 Points to remember

- A matrix is only a number to LISP. The table is in sideways RAM.
- There can be 16 matrices at most. Free them with `MFREE`, or use `WITH-MATRICES`.
- The value of `WITH-MATRICES` should not be a matrix made inside it.
- Rows and columns are counted from 1.
- One large request to `MATHRAM` is much faster than many small ones.

## 5.7 Suggestions for further work

1. Use `SOLVE` to find three numbers from their sums in pairs.
2. Multiply a matrix by its inverse. Are the answers exactly 0 and 1?
3. Extend `FIT` to find the best curve *y* = *ax*² + *bx* + *c*. Only `X-ROW` and the size of `R` need to change.

## 5.8 The complete listing

```lisp
; LINEFIT - the best line through measurements, for LISP 6.00
; See chapter 5 of the MATHRAM book.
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

# Chapter 6: Sines, roots and logarithms: MFUNCS

`SHAPES`, on the LISP disc, had to work out its own sines, from a formula, in whole numbers. `MATHRAM` has sines and six other functions of the kind found on a scientific calculator. They are used through the file `MFUNCS`, which is loaded after `MATHS` (see chapter 3). The examples in this chapter are in the file `TRIG`:

```lisp
(* 'EXEC! MFUNCS)
(* 'EXEC! TRIG)
```

## 6.1 The seven functions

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

## 6.2 One number at a time

The functions for a number have names that begin with `I`, for *integer*. The sine of 30 degrees is 0.5, which is not a whole number, so these functions multiply the answer by *m* before rounding it to the nearest whole number. `(ISIN 30)` is 500, or 0.5 × 1000, and `(ISIN 30 200)` is 100. The number *x* may be a fraction: `(ISIN '30.5)` is the sine of 30.5 degrees, 508.

Often there is a natural choice for *m*. A point 400 units from the origin, at an angle of 37 degrees, is

```lisp
(LIST (ICOS 37 400) (ISIN 37 400))
```

which gives `(319 241)`: compare this with the work that `SHAPES` had to do in [section 23.16 of the addendum](ADDENDUM.md#2316-drawing-with-whole-numbers-shapes). In the same way, if the top of a tree is seen at an angle of 38 degrees from 25 metres away, its height above the eye is `(ITAN 38 25)`, or 20 metres. Giving the distance in centimetres, `(ITAN 38 2500)`, gives the more precise 1953. In the other direction, a road that climbs 12 metres in every 100 has a slope of 0.12, and `(IATN '0.12 10)` gives 68, for an angle of 6.8 degrees. The file `TRIG` has this as a function:

```lisp
(DEFUN SLOPE (UP) (IATN (CONS UP -2) 10))
```

The `CONS` makes a pair with a power of ten, as in chapter 4, to divide `UP` by 100. So `(SLOPE 12)` is 68.

Since both numbers in a division can be scaled alike, their scales cancel. At 5% interest, money doubles in

```lisp
(QUOTIENT (ILN 2 10000) (ILN '1.05 10000))
```

or 14 years. The result of each function must still fit in LISP's whole numbers: `(IEXP 11)` gives the error `(TOO LARGE FOR AN INTEGER)`. A square root of a negative number, or a logarithm of 0 or less, gives `(NO ROOT OR LOGARITHM)`.

## 6.3 A whole matrix at a time

The functions for a matrix have names that begin with `M`. They make a new matrix, with the function of every element to about nine digits. `(MPRINT (MSIN (MATRIX '((0) (15) (30) (45)))) 12)` prints a small table of sines, in a column 12 characters wide:

```
           0
 0.258819045
         0.5
 0.707106781
```

## 6.4 Distances and powers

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

## 6.5 Speed

The matrix form is much faster for many numbers. On a Model B, 20 calls of `ISIN` take 0.8 seconds, and `MSIN` of a matrix with 20 elements takes 0.09. The sines themselves take the same time in both. The difference is the time LISP needs to make 20 calls instead of one.

## 6.6 Points to remember

- Angles are in degrees.
- The functions whose names begin with `I` give a scaled whole number, and those that begin with `M` work on whole matrices. For one number to nine digits, `REALS` has a third set, whose names begin with `F` (chapter 4).
- The scale can be any whole number, such as the length of a line.
- `ISIN`, `ICOS`, `ITAN` and `ILN` multiply by 1000 if no scale is given; the others by 1.

## 6.7 Suggestions for further work

1. Draw a clock face, using `ICOS` and `ISIN` to find the positions of the hours and hands.
2. Draw a random walk: start in the middle of the screen, and draw a short line in a random direction again and again.
3. Rewrite `ROSETTE` from [section 23.16 of the addendum](ADDENDUM.md#2316-drawing-with-whole-numbers-shapes) with `ISIN` and `ICOS`. Is it faster?

## 6.8 The complete listing

```lisp
; TRIG - distances, slopes and powers, for LISP 6.00
; See chapter 6 of the MATHRAM book.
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

# Chapter 7: Shapes that turn: MSHAPES and DODECA

The arrow of [section 23.16 of the addendum](ADDENDUM.md#2316-drawing-with-whole-numbers-shapes) and the cube of [section 23.17 of the addendum](ADDENDUM.md#2317-a-spinning-cube-cube) spent most of their time in LISP, working out where their corners were. `MATHRAM` can do this as well: given a matrix of points, and a matrix that says how to join them, it turns the shape, finds the points on the screen, and draws the lines. The LISP functions for this are in the file `MSHAPES`. With `MATHRAM` and `MATHS` loaded as in chapters 1 and 3, type in MODE 7

```lisp
(* 'EXEC! MSHAPES)
```

and then `(MODE 4)` on a Model B, or `(MODE 129)` on a Master.

## 7.1 Old shapes, faster

The file has new versions of the earlier examples:

| Call | Like | Before | With `MATHRAM` |
|---|---|---|---|
| `(FAST-CUBE 60)` | `(SPIN-CUBE 60)` | 34.3 s | 15.9 s |
| `(FAST-SPIN ARROW 10 36)` | `(SPIN ARROW 10 36)` | 74.1 s | 5.3 s |
| `(FAST-ROSETTE ARROW 45)` | `(ROSETTE ARROW 45)` | 7.9 s | 2.2 s |
| `(FAST-CIRCLE 640 512 400)` | `(POLY-CIRCLE 640 512 400)` | 1.2 s | 0.7 s |

The times are for a Model B. What remains is mostly the time that the operating system needs to draw the lines. Do not load `SHAPES` or `CUBE` together with `MSHAPES`: there is little memory to spare on a Model B, and both `SHAPES` and `MSHAPES` have an `ARROW`, written in different ways.

## 7.2 A shape of your own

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

## 7.3 Hidden lines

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

## 7.4 A tumbling dodecahedron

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

## 7.5 Points to remember

- Load the files in MODE 7. A Model B has only about 1,800 bytes left in MODE 4 with `DODECA` loaded, so do not load `MFUNCS` or the examples of the earlier chapters as well.
- `(MFREE)` also frees the dodecahedron. Load `DODECA` again to get it back.
- Points and faces are counted from 1.
- The rule for hidden lines is only right for solids without hollows. A star, for example, would show lines that should be hidden.
- There is no perspective: the back of a shape is as large as its front.

## 7.6 Suggestions for further work

1. Draw the octahedron, which has 6 corners, 8 faces and 12 edges, and make it tumble like the dodecahedron.
2. Give `FAST-DODECA` a larger or smaller `TWIST`. When does the movement become too jerky?
3. Write a function that works out the direction of a face from three of its corners.

## 7.7 The complete listing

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
