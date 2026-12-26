# GAMES: gliding shapes for sideways RAM

`GAMES` moves up to five shapes smoothly over a MODE 5 screen, while the program that started them does something else. It answers to OSWORD &B4 (180), so any language that can call `OSWORD` can use it, such as BASIC, assembler or LISP 6.00, also in a second processor. It does not depend on any language or game.

**It is not a ROM image.** It must run from sideways RAM, because it keeps the shapes and its tables in its own bank and so takes no memory from the language. If its bank can't be written to, it ignores its OSWORD, and `*HELP` shows `GAMES 0.01 needs sideways RAM`.

The disc image [GAMERAM.ssd](../doc/GAMERAM.ssd) has it as `R.GAMERAM`. On a Master, type `*SRLOAD R.GAMERAM 8000 5` and press CTRL-BREAK. On a Model B, use the loader that came with the sideways RAM board, and leave the bank writable.

The book [Moving shapes with GAMERAM](../doc/GAMERAM.md) is an introduction: setting it up, calling it from any language, an example in BASIC, and then its use from LISP. The BASIC program is in [basic](basic), and the LISP programs in [lispsrc](lispsrc).

## The parameter block

X and Y point to a block that starts like this:

| Byte | Contents |
|---|---|
| 0 | the length of the block |
| 1 | the length of the answer, at least 4 |
| 2 | the operation |
| 3 | the status afterwards. Store 255 here first: if it is still 255 after the call, `GAMES` is not there |

The status is 0 if all is well, 1 for an unknown operation, and 2 for a number or a screen mode that can't be used. Byte 0 and 1 are for the second processor, which uses them to copy the block.

| Operation | What it does | From byte 4 on |
|---|---|---|
| 0 | Identify | answer: the version, the number of things (5) and the number of shapes (16). The answer is 7 bytes long |
| 1 | Start, after choosing the mode or clearing the screen | nothing |
| 2 | Define a shape | its number, 1 to 16, and 16 bytes: its lines of 8 pixels, from the top down |
| 3 | Go: wait until the last step has ended, and begin the next | see below |
| 4 | End: take all things away, and stop | nothing |
| 5 | Wait until the last step has ended | nothing |

Start works in MODE 5, and in its shadow version, MODE 133, on a Master. In other modes, and in shadow modes of other machines, it gives status 2. Always use End before changing the mode or leaving the program. The screen must not scroll between Start and End, because `GAMES` takes it to begin at &5800.

For Go, byte 4 is the number of things, byte 5 the number of pictures in the step, and byte 6 is 0 or a larger number of pictures to spread them over. A picture of the television takes 1/50 second. Then follow 8 bytes for each thing:

| Byte | Contents |
|---|---|
| 0, 1 | x and y of its top left corner, in pixels from the top left of the screen. y is from 0 to 240. x is from 0 to 152, and with a larger x it isn't shown |
| 2, 3 | what is added to x and y in each picture; 255 is −1 |
| 4 | its shape, or 0 for none |
| 5 | the shape for the middle half of the step, or 0 for the same one |
| 6 | its colour, 1 to 3 |
| 7 | 0, or a shape in colour 2 that it rubs out half way. That shape must be exactly where the thing is going |

Go returns at once if the last step has ended, so there is time to work out the next one while things move. Things that are left out of the list stay where they are.

## An example in BASIC

This moves shape 1 across the screen, in MODE 5 and after operation 1, while BASIC goes on. `block` is an area of at least 15 bytes:

```basic
block?0=15:block?1=4:block?2=3:block?3=255
block?4=1:block?5=128:block?6=0
block?7=8:block?8=100:block?9=1:block?10=0
block?11=1:block?12=0:block?13=2:block?14=0
A%=180:X%=block:Y%=block DIV 256:CALL &FFF1
```

[BBALL](basic/BBALL.bas) is a complete program, with a ball that bounces about.

## An example in LISP

This defines shape 1, a ball, and moves it across the screen while LISP has its hands free:

```lisp
(MODE 5)
(OSWORD 180 '(21 4 2 255 1 0 60 126 126 126 255 255 255 255 255 255 126 126 126 60 0))
(OSWORD 180 '(5 4 1 255 0))
(OSWORD 180 '(15 4 3 255 1 128 0 8 100 1 0 1 0 2 0))
(OSWORD 180 '(5 4 4 255 0))
```

The last line waits until the ball has arrived, and takes it away. To see the status, read it in the same expression as the call, because typing at the prompt uses the same buffer: `(PROGN (OSWORD 180 '(5 4 1 255 0)) (PEEK 1539))` should give 0.

## How it works

Everything is drawn in exclusive-or during event 4, which comes at the start of each picture of the television. In each line of a shape the old picture is taken out just before the new one is put in, so there is hardly any flicker, and things can cross each other and the background. Where they do, the colours mix. Moving five things takes at most about 5 ms of the 20 ms between two pictures.

`GAMES` uses the event vector from Start until End, and passes all events on to the program that had it before. It borrows 15 bytes of zero page from &30, and puts them back each time.

## Building it

`make` here makes the program as `build/GAMERAM`, with the [ACME](https://sourceforge.net/projects/acme-crossass/) assembler. `acme -o GAMERAM games.a` does the same without `make`. The program is 2K long.
