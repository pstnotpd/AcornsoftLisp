# Calculating with MATHRAM

`MATHRAM` is a machine-code program for the BBC Microcomputer that calculates for other programs. It can do four things:

- arithmetic with fractions, to about nine digits;
- calculations with whole tables of numbers, such as solving equations;
- sines, logarithms, square roots and similar functions;
- turning shapes and drawing them.

It sits in sideways RAM, and does not belong to any language. A program calls it through `OSWORD`, a routine of the operating system. BASIC can do that, and so can assembler, LISP and most other languages.

- [Chapter 1](#chapter-1-setting-up-and-calling-mathram) is for everyone. It explains how to set `MATHRAM` up and how to call it.
- [Chapter 2](#chapter-2-mathram-from-basic-and-assembler) has two examples in BASIC, and five in assembler.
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
- [Chapter 2: MATHRAM from BASIC and assembler](#chapter-2-mathram-from-basic-and-assembler)
  - [2.1 Solving equations: BSOLVE](#21-solving-equations-bsolve)
  - [2.2 A shape that turns: BSPIN](#22-a-shape-that-turns-bspin)
  - [2.3 From assembler: AROOT](#23-from-assembler-aroot)
  - [2.4 Arithmetic: AMEAN](#24-arithmetic-amean)
  - [2.5 Matrices: AMATRIX](#25-matrices-amatrix)
  - [2.6 Whole numbers: ASINE](#26-whole-numbers-asine)
  - [2.7 A turning cube: ACUBE](#27-a-turning-cube-acube)
  - [2.8 In programs of your own](#28-in-programs-of-your-own)
  - [2.9 Suggestions for further work](#29-suggestions-for-further-work)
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

`MATHRAM` borrows some zero page while it works, and puts it back. The next chapter shows the same call in BASIC, with complete programs in assembler from section 2.3 on, and chapter 3 in LISP.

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

# Chapter 2: MATHRAM from BASIC and assembler

BASIC has fractions, sines and logarithms of its own. What `MATHRAM` can add is work on whole tables of numbers, and shapes that turn. This chapter has an example of each. Machine code has no fractions at all, and the other examples show how `MATHRAM` provides them there. They use the assembler that is part of BASIC. All the programs are on the `MATHRAM` disc:

| Program | Language | What it does |
|---|---|---|
| `BSOLVE` | BASIC | solves two equations |
| `BSPIN` | BASIC | turns a triangle |
| `AROOT` | assembler | square roots |
| `AMEAN` | assembler | the mean of the numbers that you type |
| `AMATRIX` | assembler | inverts and multiplies matrices, and solves three equations |
| `ASINE` | assembler | draws a sine curve |
| `ACUBE` | assembler | turns a cube, without its hidden lines |

The names of the programs in BASIC begin with a B, and those of the programs in assembler with an A. Start them all with `CHAIN`, for example

```
CHAIN "BSOLVE"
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

## 2.3 From assembler: AROOT

The only arithmetic of the 6502 is adding and subtracting whole numbers. A machine-code program that needs fractions, square roots or sines can leave them to `MATHRAM`. This program asks for a number, prints its square root, and asks for the next one, until RETURN is pressed on an empty line:

```
>CHAIN "AROOT"
?2
1.41421356
?0.25
0.5
?
```

BASIC only assembles it. From `CALL start` on, everything is done by the machine code and `MATHRAM`. It needs BASIC II or later, because of `EQUB`, `EQUW` and `EQUS`.

```basic
   10 REM Square roots in assembler, with MATHRAM
   20 DIM block 40,code 250
   30 osnewl=&FFE7:oswrch=&FFEE:osword=&FFF1
   40 FOR pass=0 TO 2 STEP 2
   50 P%=code
   60 [OPT pass
   70 .start
   80 LDA #ASC"?":JSR oswrch
   90 \ Read a line into the block, from byte 10
  100 LDX #line MOD 256:LDY #line DIV 256
  110 LDA #0:JSR osword
  120 BCS done \ ESCAPE
  130 CPY #0:BEQ done \ nothing typed
  140 \ Turn the text into a number
  150 STY block+9
  160 LDA #0:STA block+4
  170 LDA #36:JSR maths
  180 \ Take its square root, function 4
  190 LDA #4:STA block+9
  200 LDA #37:JSR maths
  210 \ Make a matrix of 1 row and 1 column
  220 LDA #1:STA block+7:STA block+8
  230 LDA #16:JSR maths
  240 \ Put the number in, and get it as text
  250 LDA #1:STA block+9
  260 LDA #0:STA block+7:STA block+8
  270 LDA #19:JSR maths
  280 LDA #22:JSR maths
  290 \ Free the matrix
  300 LDA #17:JSR maths
  310 \ Print the text
  320 LDX #0
  330 .print
  340 LDA block+10,X:JSR oswrch
  350 INX:CPX block+9:BNE print
  360 JSR osnewl
  370 JMP start
  380 .done
  390 RTS
  400 \
  410 \ Call MATHRAM with the operation in A
  420 .maths
  430 STA block+2
  440 LDA #40:STA block:STA block+1
  450 LDA #255:STA block+3
  460 LDX #block MOD 256:LDY #block DIV 256
  470 LDA #179:JSR osword
  480 LDA block+3:BNE wrong
  490 RTS
  500 .wrong
  510 CMP #255:BEQ absent
  520 STA failed+1 \ the status becomes ERR
  530 .failed
  540 BRK:EQUB 0
  550 EQUS "No square root":EQUB 0
  560 .absent
  570 BRK:EQUB 255
  580 EQUS "No MATHRAM":EQUB 0
  590 \
  600 \ For OSWORD 0, the address, length and characters
  610 .line
  620 EQUW block+10
  630 EQUB 28:EQUB 32:EQUB 126
  640 ]
  650 NEXT
  660 CALL start
```

### The subroutine maths

All the calls go through the subroutine `maths`, with the operation in A. It fills in the first four bytes of the block, and calls `OSWORD` with 179 in A and the address of the block in X and Y. Afterwards it looks at the status. It is short enough to copy into any program.

If the status is not 0, the program stops with an ordinary error, which is a `BRK` followed by a number and a message. Line 520 makes the status the number of the error, so that it is in `ERR`. For −4 that is 11, and for a word instead of a number it is 12, as in the table of section 1.5.

### Six calls for a square root

The rest of the block stays as it is between two calls, except for the bytes that an operation answers in. Each call can therefore use what the last one left:

| Operation | What it does here |
|---|---|
| 36 | turns the text from byte 10 on into a number of five bytes, in the same place. Byte 4 is 0, so that it isn't put in a matrix as well |
| 37 | replaces that number by its square root, as byte 9 is 4 |
| 16 | makes a matrix of one row and one column |
| 19 | puts the number in it |
| 22 | turns it into text, again from byte 10 on, with the length in byte 9 |
| 17 | frees the matrix |

The matrix is there only because operation 22 takes its number from one. A program that goes on calculating with the result needs only the first two calls.

The text is typed straight into the block. `OSWORD` with 0 in A, which reads a line from the keyboard, has a block of its own at `line`: the address for the text, the greatest length, and the lowest and highest character that it accepts.

## 2.4 Arithmetic: AMEAN

This program prints the mean of all the numbers that have been typed so far, each time that another is added:

```
>CHAIN "AMEAN"
?2
2
?5
3.5
?1E3
335.666667
?
```

It keeps the total in five bytes of its own, at `total`. The arithmetic of `MATHRAM` takes its first number from bytes 4 to 8, and its second from bytes 9 to 13. The result takes the place of the first number.

- **Operation 1** adds the new number to the total. The text has been turned into a number at byte 10, so it must first move down by one byte.
- **Operation 5** makes a 5-byte number of the count, which is an ordinary 16-bit number.
- **Operation 4** divides the total by the count.
- **The subroutine `show`** prints the result, in the same way as `AROOT`.

```basic
   10 REM The mean of numbers, in assembler, with MATHRAM
   20 DIM block 40,code 400
   30 osnewl=&FFE7:oswrch=&FFEE:osword=&FFF1
   40 FOR pass=0 TO 2 STEP 2
   50 P%=code
   60 [OPT pass
   70 .start
   80 \ Begin with a total and a count of 0
   90 LDA #0:LDX #6
  100 .clear
  110 STA total,X:DEX:BPL clear
  120 .next
  130 LDA #ASC"?":JSR oswrch
  140 \ Read a line into the block, from byte 10
  150 LDX #line MOD 256:LDY #line DIV 256
  160 LDA #0:JSR osword
  170 BCS done \ ESCAPE
  180 CPY #0:BNE typed
  190 .done
  200 RTS
  210 .typed
  220 \ Turn the text into a number
  230 STY block+9
  240 LDA #0:STA block+4
  250 LDA #36:JSR maths
  260 \ Move it to byte 9, as the second number
  270 LDX #0
  280 .move
  290 LDA block+10,X:STA block+9,X
  300 INX:CPX #5:BNE move
  310 \ Add it to the total
  320 JSR first
  330 LDA #1:JSR maths
  340 LDX #4
  350 .keep
  360 LDA block+4,X:STA total,X
  370 DEX:BPL keep
  380 \ Count it, and make the count a 5-byte number
  390 INC count:BNE counted
  400 INC count+1
  410 .counted
  420 LDA count:STA block+4
  430 LDA count+1:STA block+5
  440 LDA #5:JSR maths
  450 \ Divide the total by it
  460 LDX #4
  470 .second
  480 LDA block+4,X:STA block+9,X
  490 DEX:BPL second
  500 JSR first
  510 LDA #4:JSR maths
  520 JSR show
  530 JMP next
  540 \
  550 \ Make the total the first number
  560 .first
  570 LDX #4
  580 .copy
  590 LDA total,X:STA block+4,X
  600 DEX:BPL copy
  610 RTS
  620 \
  630 \ Print the number at byte 4
  640 .show
  650 LDX #4
  660 .shift
  670 LDA block+4,X:STA block+10,X
  680 DEX:BPL shift
  690 LDA #1:STA block+7:STA block+8
  700 LDA #16:JSR maths \ make a matrix
  710 LDA #1:STA block+9
  720 LDA #0:STA block+7:STA block+8
  730 LDA #19:JSR maths \ put the number in
  740 LDA #22:JSR maths \ get it as text
  750 LDA #17:JSR maths \ free the matrix
  760 LDX #0
  770 .print
  780 LDA block+10,X:JSR oswrch
  790 INX:CPX block+9:BNE print
  800 JMP osnewl
  810 \
  820 \ Call MATHRAM with the operation in A
  830 .maths
  840 STA block+2
  850 LDA #40:STA block:STA block+1
  860 LDA #255:STA block+3
  870 LDX #block MOD 256:LDY #block DIV 256
  880 LDA #179:JSR osword
  890 LDA block+3:BNE wrong
  900 RTS
  910 .wrong
  920 CMP #255:BEQ absent
  930 STA failed+1 \ the status becomes ERR
  940 .failed
  950 BRK:EQUB 0
  960 EQUS "Wrong number":EQUB 0
  970 .absent
  980 BRK:EQUB 255
  990 EQUS "No MATHRAM":EQUB 0
 1000 \
 1010 .total
 1020 EQUD 0:EQUB 0
 1030 .count
 1040 EQUW 0
 1050 \ For OSWORD 0, the address, length and characters
 1060 .line
 1070 EQUW block+10
 1080 EQUB 28:EQUB 32:EQUB 126
 1090 ]
 1100 NEXT
 1110 CALL start
```

## 2.5 Matrices: AMATRIX

Multiplying matrices is a lot of work in assembler, and solving equations is much more. Here each is one call. The program takes a table of three rows and three columns, *A*, and prints its inverse. Then it solves these equations:

- 2*x* + *y* − *z* = 8
- −3*x* − *y* + 2*z* = −11
- −2*x* + *y* + 2*z* = −3

Last, it multiplies *A* by the answer, to check it:

```
X, where A times X = B
            2
            3
           -1

A times X
            8
          -11
           -3
```

Some elements of the inverse are printed as 0.999999999 instead of 1. Those are rounding errors in the last of the nine digits.

- **The subroutine `make`** makes a matrix from a table in the program: the number of rows, the number of columns, and then the numbers, of one byte each. Operation 21 puts them in the matrix one at a time. It needs the number as 16 bits, so `make` puts 0 or 255 in byte 11, for a positive or a negative one.
- **The subroutine `new`** does a calculation that begins with *A*. The 0 in byte 6 asks for a new matrix for the result, and its number comes back there. A matrix is therefore as easy to pass from one subroutine to another as a single byte.
- **Operation 28** solves the equations. With 0 as the second matrix, it gives the inverse.
- **Operation 23** multiplies two matrices.
- **The subroutine `show`** prints a matrix of any size. Operation 18 tells how many rows and columns it has.

At the end operation 17 frees *A*, and with it all the matrices that were made later. If a call goes wrong, `wrong` does the same before it reports the error.

```basic
   10 REM Matrices in assembler, with MATHRAM
   20 DIM block 40,code 600
   30 osnewl=&FFE7:oswrch=&FFEE:osword=&FFF1
   40 table=&70:item=&72:row=&73:col=&74
   50 FOR pass=0 TO 2 STEP 2
   60 P%=code
   70 [OPT pass
   80 .start
   90 LDA #0:STA a
  100 \ Make A and B from the tables
  110 LDX #left MOD 256:LDY #left DIV 256
  120 JSR make:STA a
  130 LDX #right MOD 256:LDY #right DIV 256
  140 JSR make:STA b
  150 LDX #text1 MOD 256:LDY #text1 DIV 256
  160 LDA a:JSR show
  170 \ The inverse of A, solving with B=0
  180 LDA #0:STA block+5
  190 LDA #28:JSR new
  200 LDX #text2 MOD 256:LDY #text2 DIV 256
  210 JSR show
  220 \ Solve A times X = B
  230 LDA b:STA block+5
  240 LDA #28:JSR new:STA x
  250 LDX #text3 MOD 256:LDY #text3 DIV 256
  260 JSR show
  270 \ Multiply A by X, which should give B
  280 LDA x:STA block+5
  290 LDA #23:JSR new
  300 LDX #text4 MOD 256:LDY #text4 DIV 256
  310 JSR show
  320 \ Free A, and all that were made after it
  330 LDA a:STA block+4
  340 LDA #17:JMP maths
  350 \
  360 \ Operation A on matrix a, with a new matrix
  370 \ for the answer. Its number is returned in A
  380 .new
  390 LDX a:STX block+4
  400 LDX #0:STX block+6
  410 JSR maths
  420 LDA block+6
  430 RTS
  440 \
  450 \ Print the text at X and Y, and matrix A
  460 .show
  470 STA block+4
  480 STX table:STY table+1
  490 LDY #0
  500 .letter
  510 LDA (table),Y:BEQ size
  520 JSR oswrch:INY:BNE letter
  530 .size
  540 JSR osnewl
  550 LDA #18:JSR maths \ rows and columns
  560 LDA block+7:STA rows
  570 LDA block+8:STA cols
  580 LDA #0:STA row
  590 .line
  600 LDA #0:STA col
  610 .element
  620 LDA row:STA block+7
  630 LDA col:STA block+8
  640 LDA #22:JSR maths \ get it as text
  650 \ Spaces up to a width of 13
  660 LDX block+9
  670 .space
  680 LDA #32:JSR oswrch
  690 INX:CPX #13:BCC space
  700 LDX #0
  710 .print
  720 LDA block+10,X:JSR oswrch
  730 INX:CPX block+9:BNE print
  740 INC col:LDA col
  750 CMP cols:BNE element
  760 JSR osnewl
  770 INC row:LDA row
  780 CMP rows:BNE line
  790 JMP osnewl
  800 \
  810 \ Make a matrix from the table at X and Y
  820 .make
  830 STX table:STY table+1
  840 LDY #0:LDA (table),Y:STA block+7
  850 INY:LDA (table),Y:STA block+8
  860 LDA #16:JSR maths
  870 LDA #2:STA item
  880 LDA #1:STA block+9
  890 LDA #0:STA block+7:STA block+8
  900 STA block+12 \ no power of ten
  910 .number
  920 LDY item:INC item
  930 LDX #0
  940 LDA (table),Y:STA block+10
  950 BPL positive
  960 DEX
  970 .positive
  980 STX block+11
  990 LDA #21:JSR maths
 1000 \ The next column, or the next row
 1010 INC block+8
 1020 LDY #1:LDA (table),Y
 1030 CMP block+8:BNE number
 1040 LDA #0:STA block+8
 1050 INC block+7
 1060 TAY:LDA (table),Y
 1070 CMP block+7:BNE number
 1080 LDA block+4
 1090 RTS
 1100 \
 1110 \ Call MATHRAM with the operation in A
 1120 .maths
 1130 JSR call:BNE wrong
 1140 RTS
 1150 .call
 1160 STA block+2
 1170 LDA #40:STA block:STA block+1
 1180 LDA #255:STA block+3
 1190 LDX #block MOD 256:LDY #block DIV 256
 1200 LDA #179:JSR osword
 1210 LDA block+3
 1220 RTS
 1230 .wrong
 1240 CMP #255:BEQ absent
 1250 STA failed+1 \ the status becomes ERR
 1260 LDA a:BEQ failed
 1270 STA block+4 \ free what has been made
 1280 LDA #17:JSR call
 1290 .failed
 1300 BRK:EQUB 0
 1310 EQUS "MATHRAM error":EQUB 0
 1320 .absent
 1330 BRK:EQUB 255
 1340 EQUS "No MATHRAM":EQUB 0
 1350 \
 1360 .a
 1370 EQUB 0
 1380 .b
 1390 EQUB 0
 1400 .x
 1410 EQUB 0
 1420 .rows
 1430 EQUB 0
 1440 .cols
 1450 EQUB 0
 1460 .text1
 1470 EQUS "A":EQUB 0
 1480 .text2
 1490 EQUS "Inverse of A":EQUB 0
 1500 .text3
 1510 EQUS "X, where A times X = B":EQUB 0
 1520 .text4
 1530 EQUS "A times X":EQUB 0
 1540 \
 1550 \ Tables of rows, columns and numbers
 1560 .left
 1570 EQUB 3:EQUB 3
 1580 EQUB 2:EQUB 1:EQUB -1
 1590 EQUB -3:EQUB -1:EQUB 2
 1600 EQUB -2:EQUB 1:EQUB 2
 1610 .right
 1620 EQUB 3:EQUB 1
 1630 EQUB 8:EQUB -11:EQUB -3
 1640 ]
 1650 NEXT
 1660 CALL start
```

## 2.6 Whole numbers: ASINE

This program draws a sine curve. The screen needs whole numbers only, and so does operation 35. It takes a 16-bit number and a power of ten, works out the function, multiplies it by another 16-bit number, and gives the nearest whole number:

| Bytes | Contents here |
|---|---|
| 4 | 0 |
| 9 | the function: 0 for the sine |
| 10, 11 | the angle, in tenths of a degree |
| 12 | 255, which is −1: the angle is multiplied by 10⁻¹ |
| 13, 14 | 400, the height of the curve |

The answer, from −400 to 400, is in bytes 10 and 11. Adding 512 to it puts the curve in the middle of the screen. As 512 is &200, only the high byte changes. The numbers are then sent to the screen as `VDU 25`, which is `PLOT`.

```basic
   10 REM A sine curve in assembler, with MATHRAM
   20 MODE 4
   30 DIM block 40,code 250
   40 oswrch=&FFEE:osword=&FFF1
   50 FOR pass=0 TO 2 STEP 2
   60 P%=code
   70 [OPT pass
   80 .start
   90 LDA #0
  100 STA angle:STA angle+1
  110 STA x:STA x+1
  120 LDA #4:STA plot \ move to the first point
  130 .next
  140 \ The angle, in tenths of a degree
  150 LDA angle:STA block+10
  160 LDA angle+1:STA block+11
  170 LDA #255:STA block+12 \ times 10 to the power -1
  180 \ Multiply the sine by 400
  190 LDA #400 MOD 256:STA block+13
  200 LDA #400 DIV 256:STA block+14
  210 LDA #0:STA block+4
  220 STA block+9 \ function 0 is the sine
  230 LDA #35:JSR maths
  240 \ Add 512, for the middle of the screen
  250 CLC
  260 LDA block+11:ADC #2:STA block+11
  270 \ PLOT plot,x,y
  280 LDA #25:JSR oswrch
  290 LDA plot:JSR oswrch
  300 LDA x:JSR oswrch
  310 LDA x+1:JSR oswrch
  320 LDA block+10:JSR oswrch
  330 LDA block+11:JSR oswrch
  340 LDA #5:STA plot \ draw from now on
  350 \ The next angle is 4.5 degrees further
  360 CLC
  370 LDA angle:ADC #45:STA angle
  380 BCC across
  390 INC angle+1
  400 .across
  410 CLC
  420 LDA x:ADC #8:STA x
  430 BCC next
  440 INC x+1
  450 LDA x+1:CMP #5:BNE next \ up to 1280
  460 RTS
  470 \
  480 \ Call MATHRAM with the operation in A
  490 .maths
  500 STA block+2
  510 LDA #40:STA block:STA block+1
  520 LDA #255:STA block+3
  530 LDX #block MOD 256:LDY #block DIV 256
  540 LDA #179:JSR osword
  550 LDA block+3:BNE wrong
  560 RTS
  570 .wrong
  580 CMP #255:BEQ absent
  590 STA failed+1 \ the status becomes ERR
  600 .failed
  610 BRK:EQUB 0
  620 EQUS "MATHRAM error":EQUB 0
  630 .absent
  640 BRK:EQUB 255
  650 EQUS "No MATHRAM":EQUB 0
  660 \
  670 .angle
  680 EQUW 0
  690 .x
  700 EQUW 0
  710 .plot
  720 EQUB 0
  730 ]
  740 NEXT
  750 CALL start
```

## 2.7 A turning cube: ACUBE

A cube turns about two axes until a key is pressed, and only the sides that can be seen are drawn. `MATHRAM` works out the corners, decides which lines are hidden, and draws the others. The program has little more to do than to supply four matrices:

| Matrix | Size | Contents |
|---|---|---|
| corners | 8 rows of 3 | *x*, *y* and *z*, in hundreds: *x* is to the right, *y* up, and *z* towards you |
| edges | 12 rows of 4 | two corners, and the two sides that meet there. All are counted from 1 |
| sides | 6 rows of 3 | the direction in which each side faces |
| picture | 8 rows of 2 | nothing: `MATHRAM` remembers in it what it has drawn |

`make` is the subroutine of `AMATRIX`, with a power of ten for each table. The numbers come from `DATA` lines. `FNbytes` puts them in the program while it is assembled: `OPT` only gives the assembler a reason to call it.

The block for operation 33 is laid out in advance at `spin`, and the numbers of the matrices are put into it as they are made. `MATHRAM` leaves the angles for the next picture in bytes 15 to 20, so the same block can be sent again and again. Each call draws five pictures. In between, `OSBYTE` with 129 looks whether a key has been pressed.

After ESCAPE, operation 33 stops with status 6. The program then frees its matrices and returns, and BASIC reports the ESCAPE.

```basic
   10 REM A turning cube in assembler, with MATHRAM
   20 MODE 4
   30 GCOL 3,1
   40 VDU 23,1,0;0;0;0;
   50 DIM block 40,code 500
   60 osbyte=&FFF4:osword=&FFF1
   70 table=&70:item=&72
   80 FOR pass=0 TO 2 STEP 2
   90 P%=code
  100 [OPT pass
  110 .start
  120 \ Make the matrices
  130 LDA #0:STA cube
  140 LDX #corners MOD 256:LDY #corners DIV 256
  150 JSR make:STA cube
  160 LDX #edges MOD 256:LDY #edges DIV 256
  170 JSR make:STA path
  180 LDX #sides MOD 256:LDY #sides DIV 256
  190 JSR make:STA faces
  200 LDA #8:STA block+7
  210 LDA #2:STA block+8
  220 LDA #16:JSR maths
  230 LDA block+4:STA picture
  240 \ Fill in the block for operation 33
  250 LDX #27
  260 .fill
  270 LDA spin,X:STA block,X
  280 DEX:CPX #3:BNE fill
  290 .turn
  300 LDA #33:JSR call
  310 BNE stop \ ESCAPE
  320 \ Go on until a key is pressed
  330 LDX #0:LDY #0
  340 LDA #129:JSR osbyte
  350 BCS turn
  360 .stop
  370 \ Free all four matrices
  380 LDA cube:STA block+4
  390 LDA #17:JMP maths
  400 \
  410 \ Make a matrix from the table at X and Y
  420 .make
  430 STX table:STY table+1
  440 LDY #0:LDA (table),Y:STA block+7
  450 INY:LDA (table),Y:STA block+8
  460 INY:LDA (table),Y:STA block+12
  470 LDA #16:JSR maths
  480 LDA #3:STA item
  490 LDA #1:STA block+9
  500 LDA #0:STA block+7:STA block+8
  510 .number
  520 LDY item:INC item
  530 LDX #0
  540 LDA (table),Y:STA block+10
  550 BPL positive
  560 DEX
  570 .positive
  580 STX block+11
  590 LDA #21:JSR maths
  600 \ The next column, or the next row
  610 INC block+8
  620 LDY #1:LDA (table),Y
  630 CMP block+8:BNE number
  640 LDA #0:STA block+8
  650 INC block+7
  660 TAY:LDA (table),Y
  670 CMP block+7:BNE number
  680 LDA block+4
  690 RTS
  700 \
  710 \ Call MATHRAM with the operation in A
  720 .maths
  730 JSR call:BNE wrong
  740 RTS
  750 .call
  760 STA block+2
  770 LDA #40:STA block:STA block+1
  780 LDA #255:STA block+3
  790 LDX #block MOD 256:LDY #block DIV 256
  800 LDA #179:JSR osword
  810 LDA block+3
  820 RTS
  830 .wrong
  840 CMP #255:BEQ absent
  850 STA failed+1 \ the status becomes ERR
  860 LDA cube:BEQ failed
  870 STA block+4 \ free what has been made
  880 LDA #17:JSR call
  890 .failed
  900 BRK:EQUB 0
  910 EQUS "MATHRAM error":EQUB 0
  920 .absent
  930 BRK:EQUB 255
  940 EQUS "No MATHRAM":EQUB 0
  950 \
  960 \ Tables of rows, columns, power of ten, numbers
  970 .corners
  980 EQUB 8:EQUB 3:EQUB 2
  990 OPT FNbytes(24)
 1000 .edges
 1010 EQUB 12:EQUB 4:EQUB 0
 1020 OPT FNbytes(48)
 1030 .sides
 1040 EQUB 6:EQUB 3:EQUB 0
 1050 OPT FNbytes(18)
 1060 \
 1070 \ The block for operation 33, from byte 0
 1080 .spin
 1090 EQUD 0
 1100 .cube
 1110 EQUB 0:EQUB 0
 1120 .path
 1130 EQUB 0
 1140 .faces
 1150 EQUB 0:EQUB 0:EQUB 0
 1160 EQUW 640:EQUW 512 \ the middle
 1170 .picture
 1180 EQUB 0
 1190 EQUW 0:EQUW 20:EQUW 20 \ the first angles
 1200 EQUW 0:EQUW 4:EQUW 2 \ added each time
 1210 EQUB 5 \ pictures in a call
 1220 ]
 1230 RESTORE
 1240 NEXT
 1250 CALL start
 1260 END
 1270 REM The corners, in hundreds
 1280 DATA -2,-2,-2, 2,-2,-2, 2,2,-2, -2,2,-2
 1290 DATA -2,-2,2, 2,-2,2, 2,2,2, -2,2,2
 1300 REM The edges: two corners and two sides
 1310 DATA 1,2,1,3, 2,3,1,6, 3,4,1,4, 4,1,1,5
 1320 DATA 1,5,3,5, 5,6,2,3, 6,7,2,6, 7,8,2,4
 1330 DATA 8,5,2,5, 2,6,3,6, 3,7,4,6, 4,8,4,5
 1340 REM The sides: the way they face
 1350 DATA 0,0,-1, 0,0,1, 0,-1,0, 0,1,0
 1360 DATA -1,0,0, 1,0,0
 1370 :
 1380 REM Put n bytes from DATA in the code
 1390 DEF FNbytes(n)
 1400 LOCAL i,b
 1410 FOR i=1 TO n
 1420 READ b:?P%=b:P%=P%+1
 1430 NEXT
 1440 =pass
```

## 2.8 In programs of your own

- `OSWORD` does not keep A, X and Y. Save them if they are still needed.
- `MATHRAM` borrows the 50 bytes of zero page from &30 to &61, and puts them back before it returns. A program can use them, but its interrupt and event routines can't.
- Don't call `MATHRAM` from an interrupt or event routine.
- A program for a language ROM or a second processor makes the call in the same way. The block must be in memory that can be written to.
- Another assembler needs other words for `EQUB`, `EQUW`, `EQUS`, `MOD` and `DIV`, and the instructions are the same.

## 2.9 Suggestions for further work

1. Change `BSPIN` to draw a pentagon. The picture needs as many rows as there are corners.
2. Use operation 23, which multiplies two matrices, to check the answer of `BSOLVE`.
3. Operation 37 finds the function of a number of five bytes. Is it faster than `SIN` in BASIC, if all of `PROCcall` is counted?
4. Change `AROOT` to print sines. Only one line has to be different, apart from the message.
5. Let `AROOT` read two numbers and print their product, with operation 3. The numbers must be in bytes 4 to 8 and 9 to 13.
6. Let `AMATRIX` print the determinant of *A* as well. Operation 29 gives it as a number at byte 10.
7. Change the tables of `ACUBE` to make a pyramid.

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
