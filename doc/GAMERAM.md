# Moving shapes with GAMERAM

`GAMERAM` is a machine-code program for the BBC Microcomputer that moves shapes over the screen for other programs. A program says where each shape is and which way it goes, and `GAMERAM` moves it there smoothly, 50 times a second. Meanwhile the program can do something else, such as working out what must happen next. That makes it useful for games.

It sits in sideways RAM, and does not belong to any language. A program calls it through `OSWORD`, a routine of the operating system. BASIC can do that, and so can assembler, LISP and most other languages.

- [Chapter 1](#chapter-1-setting-up-and-calling-gameram) is for everyone. It explains how to set `GAMERAM` up, how to call it, and what it can do.
- [Chapter 2](#chapter-2-gameram-from-basic) has an example in BASIC.
- [Chapter 3](#chapter-3-gameram-from-lisp) explains how to use it from LISP 6.00.
- [Chapter 4](#chapter-4-how-munchg-works) shows how a complete game in LISP, `MUNCHG`, is built on it.

You need a computer with sideways RAM. `GAMERAM` and all the programs in this book are on the disc [`GAMERAM.ssd`](GAMERAM.ssd). The sources are also in the folders [`gameram/basic`](../gameram/basic) and [`gameram/lispsrc`](../gameram/lispsrc).

- [Chapter 1: Setting up and calling GAMERAM](#chapter-1-setting-up-and-calling-gameram)
  - [1.1 Loading it](#11-loading-it)
  - [1.2 How a program calls it](#12-how-a-program-calls-it)
  - [1.3 All operations](#13-all-operations)
  - [1.4 Shapes](#14-shapes)
  - [1.5 Things that glide](#15-things-that-glide)
  - [1.6 Text and scrolling](#16-text-and-scrolling)
  - [1.7 How GAMERAM works](#17-how-gameram-works)
  - [1.8 Points to remember](#18-points-to-remember)
- [Chapter 2: GAMERAM from BASIC](#chapter-2-gameram-from-basic)
  - [2.1 The complete listing of BBALL](#21-the-complete-listing-of-bball)
  - [2.2 How it works](#22-how-it-works)
  - [2.3 Suggestions for further work](#23-suggestions-for-further-work)
- [Chapter 3: GAMERAM from LISP](#chapter-3-gameram-from-lisp)
  - [3.1 Setting it up](#31-setting-it-up)
  - [3.2 Error messages](#32-error-messages)
  - [3.3 How LISP calls GAMERAM](#33-how-lisp-calls-gameram)
  - [3.4 Shapes](#34-shapes)
  - [3.5 Things that glide](#35-things-that-glide)
  - [3.6 Two examples: BOUNCE and STEER](#36-two-examples-bounce-and-steer)
  - [3.7 Making it fast enough](#37-making-it-fast-enough)
  - [3.8 Points to remember](#38-points-to-remember)
  - [3.9 The complete listing of GLIDE](#39-the-complete-listing-of-glide)
- [Chapter 4: How MUNCHG works](#chapter-4-how-munchg-works)
  - [4.1 Playing the game](#41-playing-the-game)
  - [4.2 Shapes](#42-shapes)
  - [4.3 One list for a whole step](#43-one-list-for-a-whole-step)
  - [4.4 Working while things move](#44-working-while-things-move)
  - [4.5 Dots and ghosts](#45-dots-and-ghosts)
  - [4.6 Two processors: MUNCHG2](#46-two-processors-munchg2)
  - [4.7 Points to remember](#47-points-to-remember)
  - [4.8 The complete listing of MUNCHG](#48-the-complete-listing-of-munchg)

# Chapter 1: Setting up and calling GAMERAM

This chapter is for every language. It describes how to load `GAMERAM`, how a program calls it, and what it can do.

## 1.1 Loading it

`GAMERAM` is 2K long. It occupies a sideways bank of its own, and keeps its shapes and tables in that same bank. It therefore takes none of the memory that a program can use, but the bank must be RAM, and it must be possible to write to it. `GAMERAM` would not work in a ROM or an EPROM.

The program is the file `R.GAMERAM` on the disc [`GAMERAM.ssd`](GAMERAM.ssd). On a Master, put the disc in the drive and load the program into one of the banks 4 to 7:

```
*SRLOAD R.GAMERAM 8000 5
```

This takes a few seconds. Then press CTRL-BREAK, to let the computer find the new program. On a Model B, use the loader supplied with the sideways RAM board to load the file at &8000, leave the bank writable, and press CTRL-BREAK. `GAMERAM` stays there until the computer is switched off.

`*HELP` shows whether all is well. Its list should contain the line

```
GAMES 0.01
```

as `GAMES` is the name by which `GAMERAM` announces itself. If the line is `GAMES 0.01 needs sideways RAM`, the bank cannot be written to. Many sideways RAM boards have a switch for this.

## 1.2 How a program calls it

`GAMERAM` answers to `OSWORD` with the number 180, or &B4. `OSWORD` is a routine of the operating system at &FFF1. It is given the number in the A register, and in X and Y the address of a *block*: some bytes of memory with what the routine needs to know. The system offers each number that it does not know to the programs in the sideways banks. Any language that can call `OSWORD`, or a machine-code routine, can therefore use `GAMERAM`.

The block always begins in the same way:

| Byte | Contents |
|---|---|
| 0 | how many bytes are sent |
| 1 | how many bytes come back, at least 4 |
| 2 | the operation |
| 3 | 255. `GAMERAM` replaces it by the *status* |
| 4 on | what the operation needs |

The status is 0 if all went well, 1 for an unknown operation, and 2 for a wrong number or screen mode. If it is still 255, there is no `GAMERAM` to answer.

In assembler, a call is

```
LDA #180
LDX #block MOD 256
LDY #block DIV 256
JSR &FFF1
```

With a second processor the program runs there, while `GAMERAM` stays in the computer itself. This needs no special care, as `OSWORD` carries the block across. That is what bytes 0 and 1 are for. DFS 0.90 takes every `OSWORD` number above 127 for its own, so `GAMERAM` may not work with it.

## 1.3 All operations

| Operation | What it does | Block, from byte 4 on |
|---|---|---|
| 0 | tells what it can do | afterwards: the version, the number of things (5) and of shapes (16). Byte 1 must be 7 |
| 1 | starts | |
| 2 | takes a shape | its number, and 16 rows |
| 3 | waits for the end of the last step, and begins the next | see section 1.5 |
| 4 | takes everything away, and stops | |
| 5 | waits for the end of the last step | |

A program chooses MODE 5, or MODE 133 on a Master, gives its shapes with operation 2, and starts with operation 1. Then it uses operation 3 again and again, and ends with operation 4. `GAMERAM` works in no other modes.

Until operation 4, `GAMERAM` goes on working at every picture, and it must not do that when the mode is changed. A program should therefore also use operation 4 after an error or ESCAPE.

## 1.4 Shapes

A shape is 8 pixels wide and 16 lines high. As a pixel of MODE 5 is twice as wide as it is high, that is a square. Each line is one byte, just like the numbers after `VDU 23`: 128 for the pixel at the left, then 64, 32, 16, 8, 4, 2 and 1. There can be 16 shapes, numbered from 1.

Once `GAMERAM` has a shape, it keeps it until the computer is switched off.

## 1.5 Things that glide

A *thing* is a shape somewhere on the screen, and there can be five. Operation 3 moves them all. Byte 4 is how many things there are, and byte 5 during how many pictures they move. The television shows 50 pictures a second. Byte 6 is 0, or a larger number of pictures, over which the movement is spread: with 8 and 12, everything moves 8 times in the time of 12 pictures. Then there are eight bytes for each thing:

| Byte | Name | Meaning |
|---|---|---|
| 0 | `x` | from 0 at the left to 152 at the right |
| 1 | `y` | from 0 at the top to 240 at the bottom |
| 2, 3 | `dx`, `dy` | what is added to `x` and `y` in each picture. 255 is −1, 254 is −2 and so on |
| 4 | shape | its number, or 0 for none |
| 5 | middle | the shape for the middle half of the step, or 0 if it does not change |
| 6 | colour | from 1 to 3 |
| 7 | eaten | 0, or a shape of colour 2 that is rubbed out half way |

The place is that of the top left corner. Note that `y` is counted from the top, and in lines, unlike the numbers of `PLOT`. A thing with a `dx` of 1 crosses the whole screen in three seconds. With an `x` of more than 152 a thing is not shown. It can therefore leave the screen at the right and come back at the left. There is no such freedom for `y`, which must stay between 0 and 240.

The *middle* shape is for things that move their legs or their mouth. The *eaten* shape is for things that eat: it is drawn in exclusive-or exactly where the thing is going, so it must be there already.

**The program goes on.** Operation 3 does not wait until the things have arrived. It returns as soon as they have begun, so the program can work out the next step while they are on their way. If the next call comes too early, it waits for the end of the last step. A program that is always in time therefore keeps an even speed without looking at the clock. If it is late, everything stands still for a moment, and nothing else goes wrong.

**The same order.** `GAMERAM` knows the things only by their place in the block. One that is left out at the end stays where it is. To take a thing away, give it shape 0.

**Things on top of each other.** Things are drawn in exclusive-or, so they can pass over each other and over anything else on the screen without damage. Where they overlap, the colours mix: 1 and 2 make 3, and two things of the same colour make a hole.

## 1.6 Text and scrolling

When text reaches the bottom of the screen, everything moves up. `GAMERAM` does not notice this, and the things leave pieces behind. So clear the screen before operation 1, and do not let it scroll or clear it again before operation 4. Text can be printed anywhere with `VDU 31`, which is `PRINT TAB(x,y)` in BASIC, as long as it stays away from the last character of the bottom line.

## 1.7 How GAMERAM works

### Fifty times a second

Each time the television begins a new picture, the operating system can call a program: this is *event 4*. Operation 1 puts `GAMERAM` in line for it. From then on, whatever the program is doing is interrupted 50 times a second for a few thousandths of a second. `GAMERAM` adds `dx` and `dy` to every place, draws, and lets the program continue. The program notices nothing, except that it works a little more slowly. On a Model B, moving five things takes up to a quarter of the computer's time.

Operation 4 puts everything back as it was. This is why it must not be forgotten.

### Drawing without flicker

Everything is drawn in exclusive-or, so drawing something a second time takes it away. The simplest way to move a shape would be to take it away completely, and then to draw it in its new place. But then there are moments when it is not there at all, and it flickers. `GAMERAM` works line by line: in each line of a shape, the old one is taken away and the new one drawn at once.

Things that have not moved or changed are not drawn again.

### On a Master

In MODE 133 the screen is in shadow memory, at the same addresses as the program's own memory. `GAMERAM` switches to it before drawing, and back again afterwards. On other computers it accepts MODE 5 only, and refuses if the screen is not where it expects it, rather than drawing into the program.

## 1.8 Points to remember

- Load `GAMERAM` into sideways RAM that can be written to, in a bank of its own, and press CTRL-BREAK.
- Choose the mode and clear the screen first, then start. The screen must not scroll while things are on it.
- Stop before changing the mode, and after an error or ESCAPE.
- Do the thinking while things move.
- Put 255 in byte 3 before every call, and look at it afterwards.

The [guide to GAMES](../gameram/README.md) describes the same in a shorter form.

# Chapter 2: GAMERAM from BASIC

This program lets a ball bounce about until the space bar is pressed. It is on the `GAMERAM` disc. Start it with `CHAIN`:

```
CHAIN "BBALL"
```

It also works on a Master. With `MODE 133` in line 30, the screen takes none of BASIC's memory there.

## 2.1 The complete listing of BBALL

```basic
   10 REM A bouncing ball, with GAMERAM
   20 DIM block 40
   30 MODE 5
   40 ON ERROR PROCcall(4):REPORT:PRINT:END
   50 REM Shape 1: 16 rows of 8 pixels
   60 block?4=1
   70 FOR i=5 TO 20:READ n:block?i=n:NEXT
   80 PROCcall(2)
   90 VDU 23,1,0;0;0;0;
  100 PROCcall(1)
  110 x=72:y=120:dx=1:dy=2
  120 REPEAT
  130 REM Turn round at the edges
  140 IF x+8*dx<0 OR x+8*dx>152 dx=-dx
  150 IF y+8*dy<0 OR y+8*dy>240 dy=-dy
  160 REM One thing, 8 pictures
  170 block?4=1:block?5=8:block?6=0
  180 block?7=x:block?8=y
  190 block?9=dx:block?10=dy
  200 block?11=1:block?12=0
  210 block?13=2:block?14=0
  220 PROCcall(3)
  230 REM The ball moves while BASIC goes on
  240 x=x+8*dx:y=y+8*dy
  250 UNTIL INKEY(-99)
  260 PROCcall(4)
  270 END
  280 DATA 0,60,126,126,126,255,255,255
  290 DATA 255,255,255,126,126,126,60,0
  300 :
  310 DEF PROCcall(op)
  320 block?0=40:block?1=7
  330 block?2=op:block?3=255
  340 A%=180:X%=block:Y%=block DIV 256
  350 CALL &FFF1
  360 IF block?3=255 PRINT "No GAMERAM":END
  370 IF block?3 PRINT "Error ";block?3:END
  380 ENDPROC
```

## 2.2 How it works

`PROCcall` makes all the calls. `CALL` passes the values of `A%`, `X%` and `Y%` to the machine-code routine in the A, X and Y registers, and that is all `OSWORD` needs.

- **Lines 60 to 80** give `GAMERAM` the ball as shape 1. The `DATA` lines are its 16 rows.
- **Line 90** switches off the cursor, and line 100 starts.
- **Lines 140 and 150** look where the ball would be after the next 8 pictures. If that is outside the screen, it turns round.
- **Lines 170 to 220** fill in the block and send the ball on its way. `?` stores only the low byte of a number, so −1 becomes 255 by itself.
- **Line 240** works out where the ball will be. It is still on its way there. The next time round, `GAMERAM` waits for it to arrive, and that keeps the speed even.
- **Line 40** stops `GAMERAM` after an error or ESCAPE, before BASIC does anything else.

On a Model B, BASIC needs about 0.04 seconds of each step of 0.16 for all this. In a game, the rest of the time is for reading the keys and deciding what the other things must do.

## 2.3 Suggestions for further work

1. Add a second ball. Byte 4 becomes 2, and its eight bytes begin at byte 15.
2. Steer the ball with the cursor keys: `INKEY(-26)` is left, `INKEY(-122)` right, `INKEY(-58)` up and `INKEY(-42)` down.
3. Make the ball fall, by adding 1 to `dy` before every step.

# Chapter 3: GAMERAM from LISP

LISP 6.00 can call `OSWORD` as well. The file `GLIDE` has functions that make the calls, and this chapter shows how to use them.

## 3.1 Setting it up

LISP 6.00 is on the disc [`LISP600BOOK.ssd`](LISP600BOOK.ssd). It goes into another bank than `GAMERAM`. On a Master, for example, type

```
*SRLOAD R.LISP600 8000 4
```

and press CTRL-BREAK. LISP itself is described in *LISP on the BBC Microcomputer* by Arthur Norman and Gillian Cattell (Acornsoft, 1983), and in the [addendum](ADDENDUM.md) to that book, which is about what LISP 6.00 has added.

The file `GLIDE`, on the `GAMERAM` disc, has LISP functions that call `GAMERAM`. After `*LISP`, load it in MODE 7:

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

## 3.2 Error messages

A mistake stops the program with error 15 and one of these messages:

| Message | Meaning |
|---|---|
| `(GAMERAM IS NOT IN SIDEWAYS RAM)` | it is not loaded, or its bank cannot be written to |
| `(WRONG NUMBER OR MODE)` | there is no shape with that number, there are more than five things, or the mode is not 5 or 133 |

After any error, or after ESCAPE, type `(GLIDE-OFF)`. Until then `GAMERAM` goes on working at every picture, and it must not do that when the mode is changed.

## 3.3 How LISP calls GAMERAM

`(OSWORD n list)` stores the numbers in the list as bytes in a buffer at 1536, and calls `OSWORD` with the number *n*. The list is the block of section 1.2. This call asks what `GAMERAM` can do:

```lisp
(PROGN
   (OSWORD 180 '(7 7 0 255 0 0 0))
   (BYTES 1539 4))
```

The value is `(0 1 5 16)`: all went well, this is version 1, and there can be 5 things and 16 shapes. In `GLIDE`, all calls are made by one function:

```lisp
(DEFUN G-CALL (OP L (S))
   (OSWORD 180 (CONS 48 (CONS 7 (CONS OP (CONS 255 L)))))
   (SETQ S (PEEK 1539))
   (COND
      ((ZEROP S))
      ((EQ S 255) (ERROR '(GAMERAM IS NOT IN SIDEWAYS RAM)))
      (T (ERROR '(WRONG NUMBER OR MODE)))))
```

## 3.4 Shapes

`SHAPE` takes a shape as a picture of 16 rows, in which `#` is a dot and any other letter or `_` is not:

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

LISP reads each row as an identifier. `ROW-BYTE` takes it apart with `EXPLODE`, and works out the number that stands for it, as section 1.4 describes:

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

## 3.5 Things that glide

### A first try

A *thing* is a shape somewhere on the screen. `THING` makes one from its place, its speed, its shape and its colour. With shape 2 from the last section, and in MODE 5:

```lisp
(VDU 12)
(GLIDE-ON)
(SETQ A (THING 20 200 1 -1 2 1))
(GLIDE (LIST A) 100)
```

The arrow glides upwards and to the right for two seconds. `(GLIDE-OFF)` takes it away.

The numbers are `x`, `y`, `dx`, `dy`, the shape and the colour, as in section 1.5.

`(VDU 12)` clears the screen, so that nothing scrolls while the arrow is there. `VDU 31` can print text anywhere without scrolling.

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

## 3.6 Two examples: BOUNCE and STEER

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

## 3.7 Making it fast enough

Movement is only even if LISP has the next step ready in time. These are the times that a call of `GLIDE` takes, measured in pictures of 1/50 second:

| Things | Model B | Second processor |
|---|---|---|
| 1 | 3 | 2 |
| 3 | 9 | 5 |
| 5 | 14 | 8 |

A step must take at least as many pictures as this, plus the time for the program's own work. That is why `BOUNCE` uses 20. If a program is late, everything stands still for a moment, and nothing else goes wrong.

`GLIDE` was written to be easy to use, and not to be fast. Most of its time goes into making a new list of numbers for each step, which also means garbage. If that is too slow, do as `MUNCHG` does in section 4.3: keep one list for `OSWORD`, and only change the numbers in it with `RPLACA`. `MUNCHG2` moves five things in steps of 8 pictures in that way, and has time left to let four ghosts think.

These also help:

- **Longer steps** leave more time, but keys are then obeyed later.
- **A second processor** does not lose any time to the drawing, as `GAMERAM` works in the BBC Micro itself. On a Model B, moving five things takes up to a quarter of the computer's time.
- **Fewer things** make every step shorter. What does not move can be drawn once with `VDU` or `PLOT`.

## 3.8 Points to remember

- Load LISP and `GAMERAM` into different banks.
- Use `GLIDE-ON` after choosing the mode and clearing the screen, and `GLIDE-OFF` before changing the mode, and after an error or ESCAPE.
- `GLIDE` returns at once. Do the thinking while things move.
- Give the things in the same order every time.
- If movement is not even, use more pictures in a step, or make less garbage.

### Suggestions for further work

1. Make a ball that falls: add 1 to its `dy` before every step, and let it bounce on the bottom of the screen.
2. Give `STEER` a second shape, such as an arrow for each direction, and let the ball change into it.
3. Write a function `MEET` that tells whether two things overlap. How far apart must their `x` or `y` be?
4. With `MEET` and `RANDOM`, write a game in which you catch things that fall down, or avoid them.
5. Write a version of `GLIDE` that uses the same list for every call. How much faster is it?

## 3.9 The complete listing of GLIDE

```lisp
; GLIDE - shapes that glide over the screen, for LISP 6.00
; Needs the program GAMERAM in sideways RAM.
; See chapter 3 of the GAMERAM book.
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

# Chapter 4: How MUNCHG works

`MUNCH`, on the LISP disc, is a game in the style of Pac-Man, written in LISP. You steer a muncher through a maze, and eat all the dots while ghosts chase you. [Chapter 24 of the addendum](ADDENDUM.md#chapter-24-how-munch-works) takes it apart.

However cleverly `MUNCH` is written, LISP has to draw every picture itself, and while it draws it cannot think. `MUNCHG` and `MUNCHG2` are versions of the game that leave the drawing to `GAMERAM`. LISP tells it where things are and which way they go, and then works out the next step while they glide there. Sideways, things now move by one pixel at a time, and up or down by two lines.

The maze, the ghosts and the score work as in `MUNCH`. This chapter is about what is different.

## 4.1 Playing the game

With LISP and `GAMERAM` loaded as described in sections 1.1 and 3.1, load the version of the game for your machine in MODE 7, with nothing else loaded, and play:

```lisp
(* 'EXEC! MUNCHG)
(MODE 5)
(MUNCH)
```

On a Master, use `(MODE 133)` instead of `(MODE 5)`. With a second processor, load `MUNCHG2`, and always use `(MODE 5)`. The cursor keys move the muncher, and ESCAPE stops the game. If the value of `(MUNCH)` is `GAMERAM AND MODE 5 NEEDED`, `GAMERAM` was not found, or the mode is another one. The games call `GAMERAM` themselves, and do not need the file `GLIDE`.

| Program | For | Ghosts | Steps a second | Pieces in a step |
|---|---|---|---|---|
| `MUNCHG` | a Model B or a Master | 3 | 3½ | 8 |
| `MUNCHG2` | a second processor | 4 | 6 | 8 |

A step is from one place in the maze to the next, and the last column shows in how many pieces it is made. The more there are, the more smoothly things move. `MUNCH` makes only 2. Start LISP again after playing, as the files throw away some parts of LISP to make room.

## 4.2 Shapes

The games call `OSWORD` directly. Each list is a block of section 1.2, and operation 2 defines a shape. This is the muncher with its mouth shut, shape 1:

```lisp
(OSWORD 180 '(21 4 2 255 1
   0 60 126 126 126 255 255 255
   255 255 255 126 126 126 60 0))
```

These lines are in the file, and not in a function, so LISP can forget them.

## 4.3 One list for a whole step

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

As [section 24.5 of the addendum](ADDENDUM.md#245-memory-and-garbage) explains, new lists and numbers would bring the garbage collector into the game. The same list is therefore used all the time, and `RPLACA` changes the numbers in it. As the numbers themselves come from the lists that describe the places and directions, nothing new is made at all:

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

## 4.4 Working while things move

```lisp
(DEFUN GO ()
   (OSWORD 180 STEP))
```

*Go* does not wait until the step has been made. It returns at once, and LISP reads the keys and lets the ghosts choose their next way while everything is still gliding. If LISP is ready first, the next *go* waits for the end of the step. This keeps the game at an even speed, and there is no need for `TICK`, the function with which `MUNCH` waits.

It also means that LISP is always one step ahead of the screen. `MUNCHG` and `MUNCHG2` therefore compare the place that a ghost is leaving, and not only the one it goes to, with that of the muncher.

## 4.5 Dots and ghosts

`GAMERAM` draws in exclusive-or, so ghosts can cross each other and the dots without damage. A dot shows in another colour as long as a ghost is over it. Section 1.7 explains how this works.

## 4.6 Two processors: MUNCHG2

A second processor has about 34,000 bytes left with the game loaded, and works faster. `MUNCHG2` therefore has a fourth ghost, and so much memory that it can count with ordinary numbers and still never stop to collect garbage. With a second processor, the screen takes none of LISP's memory.

It has both speed and smoothness. For every step it sends one list of 47 numbers to the BBC Micro, and no pictures at all. While `GAMERAM` moves the muncher and four ghosts there, the second processor works out the next step undisturbed. In `MUNCHG` one processor has to do both, so it is a little slower than `MUNCH`, although it moves in smaller pieces.

## 4.7 Points to remember

- Let something else do what LISP is slow at, and give it a whole step's work in one call.
- Keep one list for `OSWORD`, and change the numbers in it, instead of making a new list for every step.
- If a program can go on while its last request is being carried out, two processors really do work at the same time.

### Suggestions for further work

1. Change the 8 pictures in a step of `MUNCHG2` to 16, with `dx` and `dy` half as large. Why is that not possible sideways?
2. Give the ghosts of `MUNCHG` a second shape for the middle of a step, with their feet in another position.
3. Write another game with `GAMERAM`. Section 3.8 has some suggestions.

## 4.8 The complete listing of MUNCHG

`MUNCHG2` is on the disc, in the same form, and much of it is the same. `*TYPE MUNCHG2` shows it.

```lisp
; MUNCHG - the maze game MUNCH with GAMERAM, for a BBC Micro without
; a second processor.  See chapter 4 of the GAMERAM book.
;
; GAMERAM must be in sideways RAM.  Load this in MODE 7, with nothing
; else loaded, then:
;   (MODE 5)     on a Model B
;   (MODE 133)   on a Master
;   (MUNCH)
; Use the cursor keys to move, and ESCAPE to stop.
;
; GAMERAM moves the muncher and the ghosts while LISP works out the
; next step.
;
; To have enough memory on a Model B, the end of this file throws
; away the parts of LISP that the game does not use: SPRINT, XTAB,
; CHARCOUNT, BYTES, OSBYTE, APPEND, DEFUN, DEFMACRO and QUASIQUOTE.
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
; x and y are in pixels, as GAMERAM needs them
;
; Where there is a wall, it has NIL.  These lists go round in
; circles, so never let LISP print one!

; ---- Characters ----
;
; All but the wall are two characters, one above the other
;
; A wall, and the two halves of a dot and a pill
(VDU 23 224 0 126 66 66 66 66 126 0)
(VDU 23 226 0 0 0 0 0 0 24 24)
(VDU 23 227 24 24 0 0 0 0 0 0)
(VDU 23 228 0 0 0 0 24 60 60 60)
(VDU 23 229 60 60 60 24 0 0 0 0)
; ---- Shapes ----
;
; GAMERAM keeps these.  Each has 16 lines of 8 pixels
; The muncher: mouth shut
(OSWORD 180 '(21 4 2 255 1
   0 60 126 126 126 255 255 255
   255 255 255 126 126 126 60 0))
; up
(OSWORD 180 '(21 4 2 255 2
   0 0 66 66 66 231 231 255
   255 255 255 126 126 126 60 0))
; left
(OSWORD 180 '(21 4 2 255 3
   0 60 126 62 62 31 31 15
   15 31 31 62 62 126 60 0))
; down
(OSWORD 180 '(21 4 2 255 4
   0 60 126 126 126 255 255 255
   255 231 231 66 66 66 0 0))
; right
(OSWORD 180 '(21 4 2 255 5
   0 60 126 124 124 248 248 240
   240 248 248 124 124 126 60 0))
; A ghost
(OSWORD 180 '(21 4 2 255 6
   0 60 126 126 90 90 219 219
   255 255 255 255 255 255 182 182))
; A frightened ghost
(OSWORD 180 '(21 4 2 255 7
   0 60 126 126 90 90 219 255
   255 170 170 85 255 255 182 182))
; A dot
(OSWORD 180 '(21 4 2 255 8
   0 0 0 0 0 0 24 24
   24 24 0 0 0 0 0 0))
; A pill
(OSWORD 180 '(21 4 2 255 9
   0 0 0 0 24 60 60 60
   60 60 60 24 0 0 0 0))
; ---- Pictures ----
;
; What can be in a place: (colour top bottom . shape), where the
; shape is the one that rubs it out
(SETQ DOT '(2 226 227 . 8))
(SETQ PILL '(2 228 229 . 9))
(SETQ SPACE '(2 32 32 . 0))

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
(DEFUN BUILD (ROWS (ABOVE) (Y . 32) (L))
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
      (SETQ Y (PLUS Y 16))
      (SETQ ROWS (CDR ROWS)))
   ; The first place first: the garbage collector follows the links
   ; from there, and that is the quickest order for it
   ; The pills follow the dots, in the same list
   (SETQ DOTS (TURN-ONTO DOTS PILLS))
   (SETQ SPACES (TURN-ONTO SPACES NIL))
   'DONE)

; All places in a column share the number in COLUMNS, which saves
; memory
(SETQ COLUMNS '(0 8 16 24 32 40 48 56 64 72 80 88 96 104
   112 120 128 136 144))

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
; A way is (move back key shape dx . dy).  Dx and dy are added to x
; and y in each picture; 255 is -1.  Move is the function
; that takes a place to the next one, and back is the opposite way
(DEFUN MAKE-WAYS ()
   (SETQ UP (CONS CAADR '(NIL -58 2 0 . 254)))
   (SETQ LEFT (CONS CDADR '(NIL -26 3 255 . 0)))
   (SETQ DOWN (CONS CADDR '(NIL -42 4 0 . 2)))
   (SETQ RIGHT (CONS CDDDR '(NIL -122 5 1 . 0)))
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

; A list of N noughts
(DEFUN NOUGHTS (N (L))
   (LOOP
      (UNTIL (ZEROP N) L)
      (SETQ L (CONS 0 L))
      (SETQ N (SUB1 N))))

; ---- Drawing ----
;
; Draw the picture S at the place P.  VDU 10 and 8 move down and
; back for the bottom half
(DEFUN DRAW (P S)
   (VDU 31 (QUOTIENT (CADAR P) 8) (QUOTIENT (CDDAR P) 8)
      17 (CAR S) (CADR S) 10 8 (CADDR S)))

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

; ---- Things that move ----
;
; This is what GAMERAM is sent for each step.  First 7 numbers: two
; lengths, the operation, the status, how many things there are, in
; how many pictures they move, and over how many those are spread.
; Then 8 for each thing: x y dx dy shape middle colour eaten.
; The same list is used over and over, so that it makes no garbage
(SETQ STEP
   (APPEND '(39 4 3 255 4 8 12) (NOUGHTS 32)))
(SETQ COUNT (CDDDR (CDR STEP)))
(SETQ THINGS (CDDDR COUNT))

; Put the thing S at the place P, going the way W, or staying there
; if W is NIL.  GAMERAM does not show it if it leaves the screen, so
; the tunnel needs nothing special
(DEFUN PUT (S P W)
   (SETQ W (COND (W (CDR (CDDDR W))) (T '(0 . 0))))
   (RPLACA S (CADAR P))
   (SETQ S (CDR S))
   (RPLACA S (CDDAR P))
   (RPLACA (CDR S) (CAR W))
   (RPLACA (CDDR S) (CDR W)))

; The thing S looks like the shape C, and M in the middle of a step.
; Its colour is K, and it eats the shape E
(DEFUN PAINT (S C M K E)
   (SETQ S (CDDDR S))
   (RPLACA (CDR S) C)
   (RPLACA (CDDR S) M)
   (SETQ S (CDDDR S))
   (RPLACA S K)
   (RPLACA (CDR S) E))

; Begin the next step.  This waits until the last one has ended, but
; not for the new one
(DEFUN GO ()
   (OSWORD 180 STEP))

; Other operations: 1 is start and 4 is end.  The value is 0 if all
; is well
(DEFUN GLIDING (N)
   (OSWORD 180 (LIST 5 4 N 255 0))
   (PEEK 1539))

; ---- The muncher ----
;
; It is at PAC, came from OLD, and is going the way GOING.  WANT is
; the way of the last key pressed, which it takes as soon as there
; is an opening
(DEFUN LOOK (W)
   (COND ((INKEY (CADDR W)) (SETQ LUCK (CDR LUCK)) (SETQ WANT W))))

(DEFUN MOVE-PAC ((P))
   (COND (((CAR WANT) PAC) (SETQ GOING WANT)))
   (SETQ P ((CAR GOING) PAC))
   (SETQ OLD PAC)
   (COND
      (P (SETQ PAC P)
         (PUT THINGS OLD GOING)
         (PAINT THINGS (CAR (CDDDR GOING)) 1 2 (EAT (CAAR P))))
      (T (PUT THINGS PAC NIL)
         (PAINT THINGS (CAR (CDDDR GOING)) 0 2 0))))

; What was in the place that it has come to.  The value is the
; shape that it eats, or 0
(DEFUN EAT (TILE)
   (COND
      ((EQ TILE SPACE) 0)
      (T (RPLACA (CAR PAC) SPACE)
         (SETQ LEFT-OVER (CDR LEFT-OVER))
         (COND
            ((EQ TILE DOT)
               (ADD-SCORE SCORE '(T))
               (SOUND 17 -8 (COND ((CAR SLOW) 100) (T 120)) 1))
            (T (ADD-SCORE SCORE '(T T T T T))
               (SETQ FRIGHT FRIGHT-TIME)
               (ALL-GHOSTS PAINT-GHOST)))
         (CDDDR TILE))))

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
; A ghost is a list (place way side-first thing . old): where it
; will be after this step, how it gets there, whether it prefers to
; go sideways or up and down, and where it was.
;
; F is a function to be done for every ghost
(DEFUN ALL-GHOSTS (F (L))
   (SETQ L GHOSTS)
   (LOOP
      (WHILE L)
      (F (CAR L))
      (SETQ L (CDR L))))

; Put the ghost G into the list for the next step
(DEFUN SEND-GHOST (G)
   (PUT (CAR (CDDDR G)) (CDR (CDDDR G)) (COND (RUN (CADR G)))))

(DEFUN PAINT-GHOST (G)
   (SETQ G (CAR (CDDDR G)))
   (COND
      (FRIGHT (PAINT G 7 0 3 0))
      (T (PAINT G 6 0 1 0))))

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
   (RPLACA G ((CAR NEXT) P)))

; If there is an opening the way W, that is the NEXT way
(DEFUN TRY (W)
   (COND
      ((EQ W BACK) NIL)
      (((CAR W) P) (SETQ NEXT W) T)))

; Has the ghost G met the muncher, or have they changed places?
(DEFUN TOUCH (G)
   (COND
      ((OR (EQ (CAR G) PAC)
          (AND (EQ (CAR G) OLD) (EQ (CDR (CDDDR G)) PAC)))
         (COND
            (FRIGHT
               (ADD-SCORE (CDR SCORE) '(T T))
               (SOUND 17 -15 200 4)
               (RPLACA G HOME))
            (T (SETQ ALIVE NIL))))))

; Keep the place where the ghost G is now as the old one
(DEFUN KEEP (G)
   (RPLACD (CDDDR G) (CAR G)))

; TH is the thing before that of the new ghost
(DEFUN MAKE-GHOST (P W S)
   (SETQ TH (CDDDR (CDDDR (CDDR TH))))
   (CONS P (CONS W (CONS S (CONS TH P)))))

; ---- The game ----
;
; One life.  ALIVE is NIL at the end if it was caught.  RUN is NIL
; when the ghosts rest
(DEFUN PLAY ((OLD) (RUN) (FRIGHT) (GHOSTS) (STRAY) (TH))
   (SETQ TH THINGS)
   (SETQ ALIVE T)
   (SETQ GOING LEFT)
   (SETQ WANT LEFT)
   (SETQ PAC START)
   (SETQ GHOSTS
      (LIST (MAKE-GHOST HOME LEFT T)
            (MAKE-GHOST (CDADR HOME) RIGHT NIL)
            (MAKE-GHOST (CDDDR HOME) LEFT NIL)))
   (PUT THINGS PAC NIL)
   (PAINT THINGS 1 0 2 0)
   (ALL-GHOSTS SEND-GHOST)
   (ALL-GHOSTS PAINT-GHOST)
   (GLIDING 1)
   (GO)
   (MESSAGE 'READY!!)
   ; Collect the garbage now, and not in the middle of the chase.
   ; It takes nearly a second, which is time to read the message
   (RECLAIM)
   (MESSAGE '! ! ! ! ! ! )
   (LOOP
      (LOOK UP) (LOOK LEFT) (LOOK DOWN) (LOOK RIGHT)
      (UNTIL (INKEY -113) (SETQ ALIVE NIL) (SETQ LIVES 1))
      (MOVE-PAC)
      (GO)
      ; From here on it works out the next step in the meantime
      (ALL-GHOSTS TOUCH)
      (WHILE ALIVE (DIE))
      (WHILE LEFT-OVER)
      (COND
         (FRIGHT
            (SETQ FRIGHT (CDR FRIGHT))
            (COND ((NOT FRIGHT) (ALL-GHOSTS PAINT-GHOST)))))
      (SETQ BEAT (CDR BEAT))
      (SETQ SLOW (CDR SLOW))
      (SETQ RUN (CAR (COND (FRIGHT SLOW) (T BEAT))))
      (ALL-GHOSTS KEEP)
      (COND
         (RUN (ALL-GHOSTS MOVE-GHOST))
         ; While they rest, choose which one goes astray
         (T (SETQ LUCK (CDR LUCK))
            (SETQ STRAY ((CAR LUCK) GHOSTS))))
      (ALL-GHOSTS SEND-GHOST))
   (GLIDING 4))

; GO waits, so this keeps time by itself
(DEFUN DIE ((N . 140))
   (PUT THINGS PAC NIL)
   ; Only the muncher now
   (RPLACA COUNT 1)
   (LOOP
      (UNTIL (ZEROP N))
      (SOUND 17 -12 N 5)
      (PAINT THINGS (COND ((SETQ OLD (NOT OLD)) 1) (T 0)) 0 2 0)
      (GO)
      (SETQ N (DIFFERENCE N 20)))
   (RPLACA COUNT 4))

; First ESCAPE becomes an ordinary key, blue takes the place of
; white, and the cursor is switched off
(DEFUN MUNCH ((SCORE) (LIVES . 3) (FRIGHT-TIME)
              (LEFT-OVER) (ALIVE . T))
   (COND
      ((ZEROP (GLIDING 1)) (RUN-GAME) 'BYE)
      (T 'GAMERAM! AND! MODE! 5! NEEDED)))

(DEFUN RUN-GAME ()
   (* 'FX229!,1)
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
   (* 'FX21)
   (* 'FX229)
   (VDU 23 1 1 0 0 0 0 0 0 0 31 0 31))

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
   '(DRAW FILL DRAW-MAZE MESSAGE PUT PAINT GO GLIDING LOOK
     MOVE-PAC EAT BUMP ADD-SCORE SHOW ALL-GHOSTS SEND-GHOST
     PAINT-GHOST MOVE-GHOST TRY TOUCH KEEP MAKE-GHOST PLAY DIE
     MUNCH RUN-GAME))

; Throw away what is no longer needed
(MAPC '(LAMBDA (N) (SET N NIL))
   '(SHARE FIND SEEN DEFUN MAZE COLUMNS TURN-ONTO
     BUILD BUILD-ROW PLACE JOIN
     MAKE-WAYS NOUGHTS MAKE-RINGS
     SPRINT CHARCOUNT XTAB QUASIQUOTE QQ_ DEFMACRO BYTES
     OSBYTE APPEND))
(RECLAIM)
```
