# Maps of hexes with HEXAROM

`HEXAROM` is a machine-code program for the BBC Master 128 that draws a map of hexes in colour, and scrolls it smoothly. It can put units with a number on the map, show borders and lines between the hexes, and show the whole map at once. That makes it useful for war games and other games on a board of hexes. This book uses it from LISP 6.00, with the set of hexes that is built into it.

- [Chapter 1](#chapter-1-setting-up-and-calling-hexarom) explains how to set `HEXAROM` up, how a program calls it, and what it can do.
- [Chapter 2](#chapter-2-hexarom-from-lisp) describes `HEXFUNS`, a file with a LISP function for every call.
- [Chapter 3](#chapter-3-a-tour-hextour) is about `HEXTOUR`, a program that shows everything `HEXAROM` can do.
- [Chapter 4](#chapter-4-a-game-hexwar) shows how a complete game, `HEXWAR`, is built on it.

`HEXAROM` and all the programs in this book are on the disc [`HEXAROM.ssd`](HEXAROM.ssd). The LISP sources are also in the folder [`hexarom/lispsrc`](../hexarom/lispsrc).

- [Chapter 1: Setting up and calling HEXAROM](#chapter-1-setting-up-and-calling-hexarom)
  - [1.1 Loading it](#11-loading-it)
  - [1.2 How a program calls it](#12-how-a-program-calls-it)
  - [1.3 All calls](#13-all-calls)
  - [1.4 The hexes](#14-the-hexes)
  - [1.5 The map](#15-the-map)
- [Chapter 2: HEXAROM from LISP](#chapter-2-hexarom-from-lisp)
  - [2.1 Setting it up](#21-setting-it-up)
  - [2.2 How LISP calls HEXAROM](#22-how-lisp-calls-hexarom)
  - [2.3 Error messages](#23-error-messages)
  - [2.4 Hexes without a map](#24-hexes-without-a-map)
  - [2.5 Choosing and showing a map](#25-choosing-and-showing-a-map)
  - [2.6 Cells and units](#26-cells-and-units)
  - [2.7 Borders and lines](#27-borders-and-lines)
  - [2.8 Pictures and hexes of your own](#28-pictures-and-hexes-of-your-own)
  - [2.9 Points to remember](#29-points-to-remember)
  - [2.10 The complete listing of HEXFUNS](#210-the-complete-listing-of-hexfuns)
- [Chapter 3: A tour: HEXTOUR](#chapter-3-a-tour-hextour)
  - [3.1 Taking the tour](#31-taking-the-tour)
  - [3.2 How it works](#32-how-it-works)
  - [3.3 The complete listing of HEXTOUR](#33-the-complete-listing-of-hextour)
- [Chapter 4: A game: HEXWAR](#chapter-4-a-game-hexwar)
  - [4.1 Playing the game](#41-playing-the-game)
  - [4.2 The board](#42-the-board)
  - [4.3 Units](#43-units)
  - [4.4 How the enemies find you](#44-how-the-enemies-find-you)
  - [4.5 Scrolling](#45-scrolling)
  - [4.6 Points to remember](#46-points-to-remember)
  - [4.7 The complete listing of HEXWAR](#47-the-complete-listing-of-hexwar)

The `HEXAROM` on this disc is a copy of version 0.14. It might not match the official version, which is developed separately and may have changed since. This book describes the one on the disc, and its programs have been tested with that.

# Chapter 1: Setting up and calling HEXAROM

## 1.1 Loading it

`HEXAROM` needs a Master 128. It takes one sideways bank of 16K, which also holds the pictures of the hexes. The map can be in a second bank, or in main memory. With LISP in bank 4, `HEXAROM` in bank 6 and the map in bank 7, bank 5 is still free.

Put the disc [`HEXAROM.ssd`](HEXAROM.ssd) in the drive, and type

```
*SRLOAD R.HEXAROM 8000 6
*SRLOAD MAP 8000 7
```

`MAP` is the example map. Then put the disc with LISP 6.00, [`LISP600BOOK.dsd`](LISP600BOOK.dsd), in the drive, and type

```
*SRLOAD R.LISP600 8000 4
```

The two large files take about 16 seconds each. Press CTRL-BREAK when all three are loaded, so that the computer finds the new programs. `HEXAROM` needs that too: it then claims a page of the Master's private memory for itself. Everything stays there until the computer is switched off.

`*HELP` shows whether all is well. Its list should contain `HEXAROM Hex Sprites 0.14`. Press SHIFT if the list stops before that.

`HEXAROM` can also be in a real ROM, but then its hexes cannot be changed. The programs in this book have only been tested in an emulator.

## 1.2 How a program calls it

`HEXAROM` answers to `OSWORD` with the number 194, or &C2. `OSWORD` is a routine of the operating system, which gets the address of a *block*: some bytes of memory with what the routine needs to know.

| Byte | Contents |
|---|---|
| 0 | how many bytes are sent. 8 is right for every call but the picture (8) |
| 1 | how many bytes come back: 8 |
| 2 | the number of the call |
| 3 | 255. `HEXAROM` replaces it by the *result* |
| 4 to 7 | what the call needs |

| Result | Meaning |
|---|---|
| 0 | all is well |
| 1 | there is no call with that number |
| 2 | a number is out of range |
| 3 | the screen is not in MODE 2 or 130 |
| 4 | the block is too short |
| 5 | there is no usable map in the place that was given |
| 6 | `HEXAROM` has no private memory yet: press CTRL-BREAK |
| 7 | no place was given for the map |
| 8 | the hexes cannot be changed, as `HEXAROM` is in a ROM |
| 255 | nobody answered: `HEXAROM` is not there |

With a second processor the program runs there, while `HEXAROM` and the map stay in the computer itself. `OSWORD` carries the block across, so this needs no special care.

## 1.3 All calls

The last column is the function in `HEXFUNS` that makes the call.

| Call | What it does | Byte 4 | Byte 5 | Byte 6 | Byte 7 | In LISP |
|---|---|---|---|---|---|---|
| 0 | a hex in a fixed place, exclusive-or | hex | place | | | `HEX-XOR` |
| 1 | the same, but black is transparent | hex | place | | | `HEX-OVER` |
| 2 | the same, the whole hex | hex | place | | | `HEX-FULL` |
| 3 | draws the map | x, low | x, high | y, low | y, high | `DRAW-MAP`, `SHOW` |
| 4 | scrolls the map | the same | | | | `SCROLL` |
| 5 | changes a cell of the map | column | row | hex | | `SET-CELL` |
| 6 | reads a cell of the map | column | row | *the answer* | | `CELL` |
| 7 | puts a hex with a number on a cell | column | row | hex | number | `PLACE`, `GROUND` |
| 8 | puts a picture on the screen | x | line | width | *the data* | `PICTURE` |
| 9 | draws a part of the map again | x | line | width | height | `REDRAW` |
| 10 | shows borders, or hides them | 1, 0 or a colour | | | | `BORDERS` |
| 11 | shows the whole map on one screen | | | | | `WHOLE-MAP` |
| 12 | puts a spot on that whole map | column | row | colour | width | `SPOT` |
| 13 | says where the map is | bank + 128, or 192 | with 192: its page | | | `MAP-BANK`, `MAP-PAGE` |
| 14 | makes an empty map there | width | height | hex | page to stay below, or 0 | `NEW-MAP` |
| 15 | loads hexes from memory | first hex | address, low | address, high | how many | `DRAW-HEX` |
| 16 | draws lines along the sides of a cell | column | row | sides | colour | `LINES` |

There is also a command, `*HEXLOAD`, which loads hexes from a file. See section 2.8.

## 1.4 The hexes

A hex is 12 pixels wide and 24 lines high. There can be 64 of them. The set that is built in is meant for a game with units, bases and special weapons:

| Hex | What it is | Hex | What it is |
|---|---|---|---|
| 0 | empty | 7 | rocket |
| 1 | unit, cyan | 8 | health pack |
| 2 | unit, magenta | 9 | star |
| 3 | base, cyan | 10 | clone |
| 4 | base, magenta | 11 | bombs |
| 5 | source | 12 | nuke |
| 6 | production | 13 | cyan unit with rocket and bomb |

Hexes 14 to 63 are black, and are free for your own. Hex 14 is also what is shown outside the map. The cells of the map can hold hexes 0 to 31. All 64 can be put on top of them.

### More colours

Three of the built-in shapes only come in one, two or three colours: the filled unit, the ring of the bases and the source, and the ring with a middle of the production hex. The file `COLOURS` on the disc has them in the colours that are missing. It also has a hex that is completely black. It is made for hexes 15 to 30, which are free, so that the built-in hexes keep their numbers. All of these can also be in the cells of a map.

| Shape | Red | Green | Yellow | Blue | Magenta | Cyan | White |
|---|---|---|---|---|---|---|---|
| unit | 15 | 16 | 17 | 18 | 2 | 1 | 19 |
| base or source | 20 | 21 | 5 | 22 | 4 | 3 | 23 |
| production | 24 | 25 | 6 | 26 | 27 | 28 | 29 |

Hex 30 is the black one. In a cell of the map it makes a hole, such as a lake or a cell that nobody can enter. Hex 14 looks the same, but is also what is outside the map, so with 30 a program can tell the two apart. On top of a cell (call 7) a black hex shows nothing, because black is transparent there.

Load them with

```
*HEXLOAD COLOURS 15
```

They stay until `HEXAROM` or other hexes are loaded in their place. On the whole map on one screen (call 11) they are black, because the colours there belong to the program and do not change with the hexes.

## 1.5 The map

A map has columns and rows, which are both counted from 0. The odd columns are half a hex lower than the even ones. It is at least 17 by 12 hexes, and at most 254 by 254 if there is room.

The *view* is the place on the map of the top left corner of the screen. Its x counts bytes, which are 2 pixels wide, and its y counts lines of text. So a cell is 5 further in x than its neighbour to the left, and 3 further in y than the cell above it. The screen shows about 16 columns and 10 rows.

A map takes 2 bytes, 4 more for each row, and 1 for each cell. The example map is 40 by 30 hexes. It leaves out the empty corners, so it takes only 1,058 bytes.

`HEXAROM` keeps the map, but not what is put on top of it. A program must remember where its units are, and draw them again when they come back into view.

# Chapter 2: HEXAROM from LISP

## 2.1 Setting it up

Load `HEXAROM`, the example map and LISP as in section 1.1. LISP itself is described in *LISP on the BBC Microcomputer* by Arthur Norman and Gillian Cattell (Acornsoft, 1983), and in the [addendum](ADDENDUM.md) to that book, which is about what LISP 6.00 has added.

Type `*LISP`, put the disc `HEXAROM.ssd` in the drive, and load the functions:

```lisp
(* 'EXEC! HEXFUNS)
```

This takes about 23 seconds. Then type these lines one by one. `MODE` must be on a line of its own, because the mode only changes when LISP is ready for the next line.

```lisp
(MODE 130)
(MAP-BANK 7)
(SHOW 80 20)
(PLACE 24 11 1 75)
```

You should see a part of the example map, with a cyan unit on it that has the number 75. The four lines at the bottom are for text. `(ROAM)` scrolls over the map with the cursor keys, until you press the space bar. `(MODE 7)` brings the normal screen back.

MODE 130 is MODE 2 with its screen in shadow memory, so that LISP keeps all of its own memory. It also works with a second processor.

## 2.2 How LISP calls HEXAROM

`(OSWORD n list)` stores the numbers in the list as bytes in a buffer at 1536, and calls `OSWORD` with the number *n*. The answer comes back in the same place. All functions in `HEXFUNS` use this one:

```lisp
(DEFUN HEX (L (N . 8) (S))
   (OSWORD 194 (CONS N (CONS 8 L)))
   (SETQ S (PEEK 1539))
   (COND
      ((ZEROP S))
      ((SETQ S (LOOK-UP S HEX-ERRORS)) (ERROR (CDR S)))
      (T (ERROR '(HEXAROM DOES NOT ANSWER)))))
```

`L` begins with the number of the call and 255, and has six numbers. `HEX` puts the two lengths in front of it. Then it looks at the result, in byte 3 of the block, so at 1539.

You can also use `HEX` directly. This puts a star in the middle of the screen:

```lisp
(HEX '(2 255 9 72 0 0))
```

An answer must be read in the same expression as the call, inside a function or a `PROGN`. LISP uses the same buffer for the line that you type, so at the next prompt the answer is gone.

`LOOK-UP` finds the message for a result. LISP has `ASSOC` for that, but it only finds names, not numbers.

## 2.3 Error messages

A mistake stops the program with error 15 and one of these messages:

| Message | Meaning |
|---|---|
| `(NUMBER OUT OF RANGE)` | there is no such hex, cell or place, or the map does not fit |
| `(CHOOSE MODE 130 FIRST)` | the screen is in another mode |
| `(USE MAP-BANK OR MAP-PAGE FIRST)` | `HEXAROM` does not know where the map is. CTRL-BREAK makes it forget that |
| `(THERE IS NO MAP IN THAT PLACE)` | load a map there, or make one with `NEW-MAP` |
| `(PRESS CTRL-BREAK FIRST)` | that was not done after loading `HEXAROM` |
| `(HEXAROM IS NOT IN SIDEWAYS RAM)` | its hexes cannot be changed |
| `(HEXAROM DOES NOT ANSWER)` | it is not loaded, or there is no call with that number |

The rest of the message shows what LISP was doing, and is long. When the text window is full, LISP waits: press SHIFT to go on. `(MESSOFF 16)` makes such messages much shorter.

## 2.4 Hexes without a map

These three put a hex in one of 150 fixed places on the screen. They need no map.

| Call | What it does |
|---|---|
| `(HEX-FULL h p)` | puts all of hex *h* in place *p* |
| `(HEX-OVER h p)` | leaves out what is black, so that you still see what was there |
| `(HEX-XOR h p)` | mixes the hex with what is there. The same call again brings back what was there |

The places go down the screen in columns of ten. Place 0 is at the top left, 9 is at the bottom of the first column, and 10 is at the top of the second. In general the place is 10 times the column plus the row, with columns 0 to 14.

```lisp
(HEX-FULL 1 72)
(HEX-OVER 9 72)
```

This puts a star on a cyan hex. The star itself is black, so it becomes cyan.

## 2.5 Choosing and showing a map

| Call | What it does |
|---|---|
| `(MAP-BANK b)` | the map is in sideways bank *b* |
| `(MAP-PAGE p)` | the map is in main memory, from page *p* on. A page is 256 bytes |
| `(NEW-MAP w h v)` | makes a map there of *w* by *h* cells, which all hold hex *v* |
| `(DRAW-MAP x y)` | draws the map with the view at *x* and *y* |
| `(SHOW x y)` | the same, and keeps the four bottom lines for text |
| `(SCROLL x y)` | scrolls to that view |
| `(ROAM)` | lets you scroll with the cursor keys, until the space bar |
| `(REDRAW x y w h)` | draws a part of the screen again: *w* bytes wide and *h* lines of text high |
| `(WHOLE-MAP)` | shows all of the map, very small |
| `(SPOT c r k w)` | puts a spot on that, in colour *k* and *w* pixels wide |

`HEXAROM` never goes past the edge of the map. For a map of *w* by *h* cells, x goes from 1 to 5*w* − 80 and y from 2 to 3*h* − 32. After `DRAW-MAP`, `SHOW` and `SCROLL`, the variables `VX` and `VY` hold the view that you really have.

A small step with `SCROLL` moves the picture smoothly. For a longer way, take many small steps:

```lisp
(DEFUN GLIDE-TO (X Y)
   (LOOP
      (UNTIL (AND (EQ VX X) (EQ VY Y)))
      (SCROLL (PLUS VX (SIGN (DIFFERENCE X VX)))
         (PLUS VY (SIGN (DIFFERENCE Y VY))))))
```

`(VDU 26)` before scrolling gives the whole screen to the map. Text at the bottom scrolls along with the map, so take it away first, or use `SHOW` afterwards.

The scrolling stops for a moment now and then, when LISP collects garbage.

After `WHOLE-MAP`, `SHOW` or `DRAW-MAP` brings the hexes back.

### A map in main memory

LISP uses nearly all of the main memory, so ask it to leave some free. The file `RESERVE` on the disc of LISP does that. With `HEXFUNS` loaded as well, and the disc of LISP in the drive, type

```lisp
(* 'EXEC! RESERVE)
(RESERVE 108 130)
(MAP-PAGE 108)
(NEW-MAP 60 60 0 124)
(SHOW 80 20)
```

`(RESERVE 108 130)` keeps LISP below page 108, and chooses MODE 130. The last number for `NEW-MAP` is the page that the map must stay below. It can be left out for a map in a bank.

## 2.6 Cells and units

| Call | What it does |
|---|---|
| `(CELL c r)` | the hex in column *c* and row *r* |
| `(SET-CELL c r v)` | puts hex *v* there, and draws it if it is in view |
| `(PLACE c r h n)` | draws hex *h* on top of the cell, with number *n*, from 1 to 100. Leave *n* out for no number |
| `(GROUND c r)` | draws the cell again, without what was on top of it |
| `(NEXT-TO c r d)` | the column and row of the cell next to it, in direction *d* |
| `(STEPS c r c2 r2)` | how many steps it is from one cell to another |

`SET-CELL` changes the map, but `PLACE` does not. So use `SET-CELL` for the land, and `PLACE` for what moves over it. A cell that is out of view is no error.

To move a unit, use `GROUND` for the old cell and `PLACE` for the new one:

```lisp
(DEFUN MARCH (CELLS N (OLD))
   (LOOP
      (WHILE CELLS)
      (COND (OLD (GROUND (CAR OLD) (CADR OLD))))
      (SETQ OLD (CAR CELLS))
      (PLACE (CAR OLD) (CADR OLD) 1 N)
      (PAUSE 25)
      (SETQ CELLS (CDR CELLS))))
```

`NEXT-TO` and `STEPS` do not use `HEXAROM`, but nearly every game needs them. The directions go round with the clock: 0 is north, 1 north-east, 2 south-east, 3 south, 4 south-west and 5 north-west. As the odd columns are half a hex lower, the way to the north-east of an even column goes one row up, but from an odd column it stays in the same row:

```lisp
(DEFUN NEXT-TO (C R D (ODD))
   (SETQ ODD (BAND C 1))
   (COND
      ((ZEROP D) (LIST C (SUB1 R)))
      ((EQ D 1) (LIST (ADD1 C) (SUB1 (PLUS R ODD))))
      ((EQ D 2) (LIST (ADD1 C) (PLUS R ODD)))
      ((EQ D 3) (LIST C (ADD1 R)))
      ((EQ D 4) (LIST (SUB1 C) (PLUS R ODD)))
      (T (LIST (SUB1 C) (SUB1 (PLUS R ODD))))))
```

## 2.7 Borders and lines

There is a narrow black space between the hexes. *Borders* and *lines* both fill it, but in a different way.

**Borders** belong to the map. A cell keeps those on three of its sides. Add 32 to its hex for the north side, 64 for the north-east and 128 for the south-east:

```lisp
(SET-CELL 25 14 (PLUS 0 32 64 128))
```

The other three sides belong to the cells next to it. `FENCE` in [HEXTOUR](#33-the-complete-listing-of-hextour) puts a border all round a cell. `CELL` leaves the borders out of its answer. `(BORDERS 0)` hides them all, and `(BORDERS k)` shows them in colour *k*. The colour 1 is an exception, and gives magenta. This shows from the next drawing on.

**Lines** are only on the screen. `(LINES c r s k)` draws them along the sides that *s* adds up: 1 north, 2 north-east, 4 south-east, 8 south, 16 south-west and 32 north-west. So 63 is all round. This suits a cursor, or the cell that a player has chosen:

```lisp
(LINES 24 14 63 7)
(LINES 24 14 63 0)
```

The second line takes the white lines away again, by making them black. If there may be borders in that place, use colour 26 to draw the lines, and 37 to take them away. The 16 in 26 means OR, so that the bits of colour 10 are added to what is there. The 32 in 37 means AND, so that only the bits of colour 5 are left. Those are the borders. The lines then flash, unless you change colours 10 and 15 with `(VDU 19 10 7 0 0 0)` and `(VDU 19 15 7 0 0 0)`.

## 2.8 Pictures and hexes of your own

`(PICTURE x y rows)` puts a picture anywhere on the screen. `x` counts bytes of 2 pixels, from 0 to 79, and `y` lines of text, from 0 to 31. `rows` is a list of 8 rows, with a letter for each pixel: `_` black, `R` red, `G` green, `Y` yellow, `B` blue, `M` magenta, `C` cyan and `W` white. A row has an even number of pixels, and at most 28:

```lisp
(PICTURE 36 12 '(
   RRRRRRRR RRRRRRRR RRRRRRRR WWWWWWWW
   WWWWWWWW BBBBBBBB BBBBBBBB BBBBBBBB))
```

`(DRAW-HEX h rows)` makes a new hex in the same way, of 24 rows of 12 pixels. Outside the shape of the hex the pixels must be `_`. `TREE` in [HEXTOUR](#33-the-complete-listing-of-hextour) is an example. LISP needs about 13 seconds for this, or 5 with a second processor. `HEXAROM` has the hexes in its own bank, so a new one stays there, also after BREAK, and shows wherever that hex is drawn from then on. Use numbers from 15 on, to keep the built-in hexes, or from 31 on if you also use `COLOURS`.

`*HEXLOAD` loads hexes from a file instead, which is much faster. A number after the name says which is the first hex that it replaces. The file `HEXES` on the disc has all 64 hexes of the built-in set, so this brings them back, and takes away all others:

```lisp
(* 'HEXLOAD! HEXES)
```

The file `COLOURS` has the units, bases and production hexes in all other colours, as the table in section 1.4 shows. This loads them and puts a red unit with the number 50 on the map:

```lisp
(* 'HEXLOAD! COLOURS! 15)
(PLACE 24 11 15 50)
```

### How it works

The bytes of a picture do not go from left to right, but down each column of 8 lines, just as they are in the memory of the screen. `ROW-BYTES` first makes the bytes of each row, two pixels in each. `COLUMNS` then takes the first byte of every row, the second byte of every row, and so on:

```lisp
(DEFUN COLUMNS (ROWS)
   (COND ((CAR ROWS)
      (APPEND (MAPC CAR ROWS) (COLUMNS (MAPC CDR ROWS))))))
```

A hex is divided into six bands of four lines, and in each of them the bytes also go down the columns. The four corners are always black, so `HEXAROM` leaves them out, and `MIDDLE` does so too. That leaves 128 bytes. They must be in the memory of the computer itself, but with a second processor LISP is not there. `DRAW-HEX` therefore uses `OSWORD` 6, which stores one byte in the computer's own memory, with or without a second processor. It uses page 10, which the system only needs for the serial port and cassettes.

## 2.9 Points to remember

- Choose MODE 130, and begin with `SHOW` or `DRAW-MAP` after every change of mode.
- Use `MAP-BANK` or `MAP-PAGE` again after CTRL-BREAK.
- `HEXAROM` does not remember what `PLACE`, `LINES` and `PICTURE` draw. After scrolling, draw it again.
- Changes with `SET-CELL` stay in the map until it is loaded again. `(* 'SRLOAD! MAP! 8000! 7)` loads the example map from the disc.
- `SAVE` does not save the map or the hexes.
- `PAUSE` uses `RESET`, so it sets `TIME` and `CLOCK` back to zero.

## 2.10 The complete listing of HEXFUNS

```lisp
; HEXFUNS - maps of hexes, for LISP 6.00
; Needs the program HEXAROM in a sideways bank of a Master.
; See chapter 2 of the HEXAROM book.
;
; Load this in MODE 7.  Then type (MODE 130), and on a new line:
;   (MAP-BANK 7)   the map is in bank 7
;   (SHOW 80 20)   draw it
;   (ROAM)         scroll with the cursor keys, until the space bar

; ---- Calling HEXAROM ----

; Do the call that L describes: its number, 255, and what the call
; needs.  N bytes are sent, and 8 come back.  The result is at 1539
(DEFUN HEX (L (N . 8) (S))
   (OSWORD 194 (CONS N (CONS 8 L)))
   (SETQ S (PEEK 1539))
   (COND
      ((ZEROP S))
      ((SETQ S (LOOK-UP S HEX-ERRORS)) (ERROR (CDR S)))
      (T (ERROR '(HEXAROM DOES NOT ANSWER)))))

; The member of L that begins with the number N, or NIL.  ASSOC does
; this for names, but it does not find numbers
(DEFUN LOOK-UP (N L)
   (LOOP
      (WHILE L)
      (UNTIL (EQ N (CAAR L)) (CAR L))
      (SETQ L (CDR L))))

(SETQ HEX-ERRORS '(
   (2 NUMBER OUT OF RANGE)
   (3 CHOOSE MODE 130 FIRST)
   (5 THERE IS NO MAP IN THAT PLACE)
   (6 PRESS CTRL-BREAK FIRST)
   (7 USE MAP-BANK OR MAP-PAGE FIRST)
   (8 HEXAROM IS NOT IN SIDEWAYS RAM)))

; The high byte of N, and the number in two bytes at A
(DEFUN HI (N) (QUOTIENT N 256))
(DEFUN WORD (A)
   (PLUS (PEEK A) (TIMES 256 (PEEK (ADD1 A)))))

; ---- Hexes in a fixed place, without a map ----

; Hex H in place P of the screen, from 0 to 149.  HEX-FULL puts all
; of it there, HEX-OVER leaves out what is black, and HEX-XOR takes
; it away again when it is done twice
(DEFUN HEX-XOR (H P) (HEX (LIST 0 255 H P 0 0)))
(DEFUN HEX-OVER (H P) (HEX (LIST 1 255 H P 0 0)))
(DEFUN HEX-FULL (H P) (HEX (LIST 2 255 H P 0 0)))

; ---- The place of the map ----

; In bank B, or in main memory from page P on
(DEFUN MAP-BANK (B)
   (HEX (LIST 13 255 (PLUS 128 B) 0 0 0)))
(DEFUN MAP-PAGE (P)
   (HEX (LIST 13 255 192 P 0 0)))

; Make a map of W by H cells there, with hex V in all of them.  In
; main memory it must end before page E
(DEFUN NEW-MAP (W H V (E . 0))
   (HEX (LIST 14 255 W H V E)))

; ---- Looking at the map ----

; Draw it all, with X and Y at the top left, or scroll to X and Y.
; HEXAROM stays on the map: VX and VY are where it really is
(DEFUN DRAW-MAP (X Y) (VIEW 3 X Y))
(DEFUN SCROLL (X Y) (VIEW 4 X Y))
(DEFUN VIEW (K X Y)
   (HEX (LIST K 255 X (HI X) Y (HI Y)))
   (SETQ VX (WORD 1540))
   (SETQ VY (WORD 1542)))

; Draw it all, and keep the four bottom lines for text
(DEFUN SHOW (X Y)
   (VDU 26)
   (DRAW-MAP X Y)
   (VDU 28 0 31 19 28 12))

; Draw a part again: W bytes wide and H lines of text high
(DEFUN REDRAW (X Y W H)
   (HEX (LIST 9 255 X Y W H)))

; The whole map on one screen, and a spot on it of W pixels wide
(DEFUN WHOLE-MAP () (HEX (LIST 11 255 0 0 0 0)))
(DEFUN SPOT (C R K W)
   (HEX (LIST 12 255 C R K W)))

; ---- Cells: column C and row R ----

; The hex that is there, and another hex
(DEFUN CELL (C R)
   (HEX (LIST 6 255 C R 0 0))
   (BAND (PEEK 1542) 31))
(DEFUN SET-CELL (C R V)
   (HEX (LIST 5 255 C R V 0)))

; Hex H with number N on top of it, and only the ground again
(DEFUN PLACE (C R H (N . 0))
   (HEX (LIST 7 255 C R H N)))
(DEFUN GROUND (C R) (PLACE C R 128))

; Lines in colour K along the sides that S adds up
(DEFUN LINES (C R S K)
   (HEX (LIST 16 255 C R S K)))

; Show the borders of the map in colour K, or 0 for none
(DEFUN BORDERS (K)
   (HEX (LIST 10 255 K 0 0 0)))

; The cell next to C and R in direction D.  From 0 to 5 these are
; north, north-east, south-east, south, south-west and north-west.
; The odd columns are half a hex lower
(DEFUN NEXT-TO (C R D (ODD))
   (SETQ ODD (BAND C 1))
   (COND
      ((ZEROP D) (LIST C (SUB1 R)))
      ((EQ D 1) (LIST (ADD1 C) (SUB1 (PLUS R ODD))))
      ((EQ D 2) (LIST (ADD1 C) (PLUS R ODD)))
      ((EQ D 3) (LIST C (ADD1 R)))
      ((EQ D 4) (LIST (SUB1 C) (PLUS R ODD)))
      (T (LIST (SUB1 C) (SUB1 (PLUS R ODD))))))

; How many steps it is from one cell to the other
(DEFUN STEPS (C R C2 R2 (DX) (DY))
   (SETQ DX (SIZE (DIFFERENCE C2 C)))
   (SETQ DY (SIZE (DIFFERENCE
      (PLUS R2 R2 (BAND C2 1)) (PLUS R R (BAND C 1)))))
   (COND
      ((GREATERP DY DX)
         (PLUS DX (QUOTIENT (DIFFERENCE DY DX) 2)))
      (T DX)))
(DEFUN SIZE (N) (COND ((MINUSP N) (MINUS N)) (T N)))

; ---- Pictures and hexes of your own ----

; Colours: _ black, R red, G green, Y yellow, B blue, M magenta,
; C cyan and W white.  Each has its bits for the left pixel
(MAP '(LAMBDA (P) (PUT (CAR P) 'INK (CDR P)))
   '((_ . 0) (R . 2) (G . 8) (Y . 10)
     (B . 32) (M . 34) (C . 40) (W . 42)))

; The bytes for a row of pixels, two in each
(DEFUN ROW-BYTES (ROW)
   (PIXELS (EXPLODE ROW)))
(DEFUN PIXELS (L)
   (COND (L (CONS
      (PLUS (GET (CAR L) 'INK) (QUOTIENT (GET (CADR L) 'INK) 2))
      (PIXELS (CDDR L))))))

; The first four or eight ROWS, turned into columns
(DEFUN COLUMNS (ROWS)
   (COND ((CAR ROWS)
      (APPEND (MAPC CAR ROWS) (COLUMNS (MAPC CDR ROWS))))))

; Put a picture of 8 rows at byte X of line Y
(DEFUN PICTURE (X Y ROWS (L))
   (SETQ L (COLUMNS (MAPC ROW-BYTES ROWS)))
   (SETQ ROWS (QUOTIENT (HOW-MANY L) 8))
   (HEX (APPEND (LIST 8 255 X Y ROWS) L)
      (PLUS 7 (HOW-MANY L))))
(DEFUN HOW-MANY (L (N . 0))
   (LOOP
      (WHILE L N)
      (SETQ N (ADD1 N))
      (SETQ L (CDR L))))

; Make hex H of 24 ROWS of 12 pixels.  Its 128 bytes go by way of
; page 10 of the computer itself, also with a second processor
(DEFUN DRAW-HEX (H ROWS (A . 2560) (N . 0) (L))
   (LOOP
      (UNTIL (EQ N 6))
      (SETQ L (COLUMNS (MAPC ROW-BYTES (LIST (CAR ROWS)
         (CADR ROWS) (CADDR ROWS) (CAR (CDDDR ROWS))))))
      (COND ((OR (ZEROP N) (EQ N 5)) (SETQ L (MIDDLE L))))
      (LOOP
         (WHILE L)
         (OSWORD 6 (LIST A (HI A) 0 0 (CAR L)))
         (SETQ A (ADD1 A))
         (SETQ L (CDR L)))
      (SETQ ROWS (CDR (CDDDR ROWS)))
      (SETQ N (ADD1 N)))
   (HEX (LIST 15 255 H 0 10 1)))

; Without the first and the last four: the corners of a hex, which
; HEXAROM leaves out
(DEFUN MIDDLE (L (N . 16) (M))
   (SETQ L (CDR (CDDDR L)))
   (LOOP
      (UNTIL (ZEROP N) (REV M))
      (SETQ M (CONS (CAR L) M))
      (SETQ L (CDR L))
      (SETQ N (SUB1 N))))
(DEFUN REV (L (M))
   (LOOP
      (WHILE L M)
      (SETQ M (CONS (CAR L) M))
      (SETQ L (CDR L))))

; ---- Scrolling and waiting ----

; Scroll with the cursor keys, until the space bar.  Use SHOW first
(DEFUN ROAM ()
   (VDU 26)
   (DRAW-MAP VX VY)
   (LOOP
      (UNTIL (INKEY -99) (OSBYTE 15 1) (SHOW VX VY))
      (SCROLL
         (PLUS VX (KEYS -122 -26))
         (PLUS VY (KEYS -42 -58)))))
(DEFUN KEYS (A B)
   (DIFFERENCE (COND ((INKEY A) 1) (T 0))
      (COND ((INKEY B) 1) (T 0))))

; Wait N hundredths of a second
(DEFUN PAUSE (N)
   (RESET)
   (LOOP (UNTIL (NOT (LESSP (TIME) N)))))
```

# Chapter 3: A tour: HEXTOUR

## 3.1 Taking the tour

`HEXTOUR` uses every call of `HEXAROM`, with the built-in hexes. Load it after `HEXFUNS`, with the example map in bank 7 and the disc `HEXAROM.ssd` in the drive:

```lisp
(* 'EXEC! HEXTOUR)
(MODE 130)
(HEXTOUR)
```

Loading takes about 34 seconds. The text at the bottom says what you see, and any key goes on to the next part. Leave the disc in the drive, as the tour loads the hexes of `COLOURS` from it, and at the end the example map.

| Part | What you see | Calls |
|---|---|---|
| `TOUR-HEXES` | the 14 built-in hexes, a second row where cyan shows through the black, and one that blinks | 2, 1, 0 |
| `TOUR-COLOURS` | the units, bases and production hexes in all seven colours | `*HEXLOAD`, 2 |
| `TOUR-MAP` | the example map | 13, 10, 3 |
| `TOUR-SCROLL` | the map scrolls | 4 |
| `TOUR-CELLS` | reading a cell, and turning it into a source | 6, 5, 16 |
| `TOUR-UNITS` | units with a number, and one that marches | 7 |
| `TOUR-BORDERS` | a border round a cell, in another colour, and hidden | 5, 10 |
| `TOUR-LINES` | lines on the six sides, and lines over a border | 16 |
| `TOUR-PICTURE` | a flag, which disappears again | 8, 9 |
| `TOUR-WHOLE` | the whole map, with a spot that flashes | 11, 12 |
| `TOUR-OWN-HEX` | a new hex: a tree | 15 |
| `TOUR-NEW-MAP` | an empty map with some trees, a blue lake and a black hole | 14, 5 |

After `(TOUR-MAP)` you can also call most parts by themselves, such as `(TOUR-LINES)`. `TOUR-NEW-MAP` uses the tree of `TOUR-OWN-HEX`, and the hexes of `TOUR-COLOURS`. Making the tree takes about 13 seconds. It stays in hex 31 until you load `HEXES`, as in section 2.8.

## 3.2 How it works

`SAY` prints a list of words in the four lines at the bottom. The lines have only 20 characters in this mode, so it starts a new line before a word that would not fit.

`TOUR-COLOURS` loads 16 hexes with one command, and `ROW-OF` puts a list of hexes next to each other. The lists mix old and new numbers, as some of the colours are in the built-in set.

`TOUR-CELLS` puts back the hex that it changed, and then uses `REDRAW` to take away the lines that it drew around it. The `28` keeps the four lines of text out of the way.

`TOUR-LINES` draws a line on each side with `S`, which begins as 1 and doubles every time. Then it draws lines over the border of another cell with colour 26, and takes them away with 37, as in section 2.7. The border is still there afterwards.

`TOUR-NEW-MAP` makes its map in bank 7, in the place of the example map. In a program of your own you could put it in main memory instead.

### Suggestions for further work

1. Make a part that lets you walk a cursor of white lines over the map, with six keys.
2. Draw a wood, a hill and a lake with `DRAW-HEX`, and make a small landscape with them.
3. Save your hexes: how would you turn `DRAW-HEX` around, to make a file for `*HEXLOAD`?

## 3.3 The complete listing of HEXTOUR

```lisp
; HEXTOUR - everything that HEXAROM can do, for LISP 6.00
; See chapter 3 of the HEXAROM book.
;
; Load HEXFUNS first, and then this, in MODE 7.  The example map must
; be in bank 7, and the HEXAROM disc in the drive.  Then type
; (MODE 130), and on a new line:
;   (HEXTOUR)
; A key goes on to the next part.  Each part also works by itself,
; after (TOUR-MAP), such as (TOUR-LINES).

(DEFUN HEXTOUR ()
   (VDU 23 1 0 0 0 0 0 0 0 0)
   (TOUR-HEXES)
   (TOUR-COLOURS)
   (TOUR-MAP)
   (TOUR-SCROLL)
   (TOUR-CELLS)
   (TOUR-UNITS)
   (TOUR-BORDERS)
   (TOUR-LINES)
   (TOUR-PICTURE)
   (TOUR-WHOLE)
   (TOUR-OWN-HEX)
   (TOUR-NEW-MAP)
   (SHOW 80 20)
   (SAY '(THAT WAS ALL!. TYPE !(MODE 7!) TO STOP!.))
   (VDU 23 1 1 0 0 0 0 0 0 0)
   (PRINT)
   'GOODBYE)

; ---- Text in the four lines at the bottom ----

; Print a list of words, and go to a new line before a word that
; does not fit in the 20 columns
(DEFUN SAY (L (X . 0) (N))
   (VDU 12)
   (LOOP
      (WHILE L)
      (SETQ N (LENGTH-OF (CAR L)))
      (COND
         ((ZEROP X))
         ((GREATERP (PLUS X N) 19) (PRINTC) (SETQ X 0))
         (T (PRINC BLANK) (SETQ X (ADD1 X))))
      (PRINC (CAR L))
      (SETQ X (PLUS X N))
      (SETQ L (CDR L))))

; Numbers here have two digits at most
(DEFUN LENGTH-OF (X)
   (COND ((NUMBERP X) 2) (T (CHARS X))))

(DEFUN NEXT-KEY () (OSBYTE 15 1) (GETCHAR))

; ---- Calls 2, 1 and 0: hexes without a map ----

(DEFUN TOUR-HEXES ((H . 0))
   (VDU 26 12 28 0 31 19 28)
   (SAY '(THE HEXES OF THE ROM: 0 TO 13))
   (LOOP
      (UNTIL (EQ H 14))
      (HEX-FULL H (PLACE-OF H 0))
      (SETQ H (ADD1 H)))
   (NEXT-KEY)
   (SAY '(HEX-OVER LETS CYAN SHOW WHERE A HEX IS BLACK))
   (SETQ H 7)
   (LOOP
      (UNTIL (EQ H 14))
      (HEX-FULL 1 (PLACE-OF (DIFFERENCE H 7) 5))
      (HEX-OVER H (PLACE-OF (DIFFERENCE H 7) 5))
      (SETQ H (ADD1 H)))
   (NEXT-KEY)
   (SAY '(HEX-XOR TWICE BRINGS BACK WHAT WAS THERE))
   (SETQ H 0)
   (LOOP
      (UNTIL (EQ H 10))
      (HEX-XOR 1 (PLACE-OF 3 5))
      (PAUSE 25)
      (SETQ H (ADD1 H)))
   (NEXT-KEY))

; Seven hexes in a row, in every second column.  ROW is the first
; row: a column has ten places
(DEFUN PLACE-OF (H ROW)
   (PLUS ROW (TIMES 2 (QUOTIENT H 7))
      (TIMES 20 (REMAINDER H 7))))

; ---- The command *HEXLOAD: more colours from the disc ----

(DEFUN TOUR-COLOURS ()
   (VDU 26 12 28 0 31 19 28)
   (SAY '(LOADING MORE HEXES FROM THE DISC))
   (* 'HEXLOAD! COLOURS! 15)
   (ROW-OF '(15 16 17 18 2 1 19) 0)
   (ROW-OF '(20 21 5 22 4 3 23) 2)
   (ROW-OF '(24 25 6 26 27 28 29) 4)
   (SAY '(UNITS!, BASES AND PRODUCTION IN ALL COLOURS))
   (NEXT-KEY))

; Put the hexes of list L next to each other in row R
(DEFUN ROW-OF (L R (N . 0))
   (LOOP
      (WHILE L)
      (HEX-FULL (CAR L) (PLACE-OF N R))
      (SETQ N (ADD1 N))
      (SETQ L (CDR L))))

; ---- Calls 13, 3 and 4: the map ----

(DEFUN TOUR-MAP ()
   (MAP-BANK 7)
   (BORDERS 1)
   (SHOW 80 20)
   (SAY '(THE EXAMPLE MAP!, 40 BY 30 HEXES!, IN BANK 7))
   (NEXT-KEY))

(DEFUN TOUR-SCROLL ()
   (VDU 26)
   (DRAW-MAP 80 20)
   (GLIDE-TO 110 20)
   (GLIDE-TO 110 40)
   (GLIDE-TO 80 20)
   (SHOW 80 20)
   (SAY '(IT SCROLLS IN ALL DIRECTIONS))
   (NEXT-KEY))

; Scroll to X and Y, one step at a time
(DEFUN GLIDE-TO (X Y)
   (LOOP
      (UNTIL (AND (EQ VX X) (EQ VY Y)))
      (SCROLL (PLUS VX (SIGN (DIFFERENCE X VX)))
         (PLUS VY (SIGN (DIFFERENCE Y VY))))))
(DEFUN SIGN (N)
   (COND ((ZEROP N) 0) ((MINUSP N) -1) (T 1)))

; ---- Calls 5 and 6: cells ----

(DEFUN TOUR-CELLS ((OLD))
   (SETQ OLD (CELL 24 14))
   (SAY (LIST 'COLUMN 24 'ROW 14 'HOLDS 'HEX OLD))
   (LINES 24 14 63 7)
   (NEXT-KEY)
   (SET-CELL 24 14 5)
   (SAY '(NOW IT IS HEX 5!, A SOURCE))
   (NEXT-KEY)
   (SET-CELL 24 14 OLD)
   (REDRAW 0 0 80 28))

; ---- Call 7: units with a number ----

(DEFUN TOUR-UNITS ()
   (SAY '(UNITS GO OVER THE MAP!, WITH A NUMBER))
   (PLACE 28 12 2 60)
   (PLACE 21 14 13 100)
   (MARCH '((22 11) (23 11) (24 12) (25 12) (26 13) (27 12)) 75)
   (NEXT-KEY)
   (MAP '(LAMBDA (P) (GROUND (CAR P) (CADR P)))
      '((28 12) (21 14) (27 12)))
   (SAY '(GROUND TAKES THEM AWAY))
   (NEXT-KEY))

; March a unit with number N along a list of cells
(DEFUN MARCH (CELLS N (OLD))
   (LOOP
      (WHILE CELLS)
      (COND (OLD (GROUND (CAR OLD) (CADR OLD))))
      (SETQ OLD (CAR CELLS))
      (PLACE (CAR OLD) (CADR OLD) 1 N)
      (PAUSE 25)
      (SETQ CELLS (CDR CELLS))))

; ---- Call 10: borders, which belong to the map ----

(DEFUN TOUR-BORDERS ()
   (SAY '(BORDERS ARE KEPT IN THE MAP))
   (FENCE 25 11)
   (NEXT-KEY)
   (BORDERS 3)
   (REDRAW 0 0 80 28)
   (SAY '(IN ANOTHER COLOUR))
   (NEXT-KEY)
   (BORDERS 0)
   (REDRAW 0 0 80 28)
   (SAY '(HIDDEN!, BUT STILL IN THE MAP))
   (NEXT-KEY)
   (BORDERS 1))

; A border all round a cell.  A cell keeps only those on its north
; (32), north-east (64) and south-east side (128).  The others belong
; to the cells next to it
(DEFUN FENCE (C R)
   (ADD-BORDER (LIST C R) 224)
   (ADD-BORDER (NEXT-TO C R 3) 32)
   (ADD-BORDER (NEXT-TO C R 4) 64)
   (ADD-BORDER (NEXT-TO C R 5) 128))
(DEFUN ADD-BORDER (P B)
   (SET-CELL (CAR P) (CADR P)
      (BOR B (CELL-AND-BORDERS (CAR P) (CADR P)))))
(DEFUN CELL-AND-BORDERS (C R)
   (HEX (LIST 6 255 C R 0 0))
   (PEEK 1542))

; ---- Call 16: lines, which are only on the screen ----

(DEFUN TOUR-LINES ((D . 0) (S . 1))
   (SAY '(LINES SHOW A CHOICE!. THEY ARE NOT IN THE MAP))
   (LOOP
      (UNTIL (EQ D 6))
      (LINES 22 12 S (ADD1 D))
      (PAUSE 40)
      (SETQ S (PLUS S S))
      (SETQ D (ADD1 D)))
   (LINES 25 11 63 26)
   (NEXT-KEY)
   (LINES 22 12 63 0)
   (LINES 25 11 63 37)
   (SAY '(THE LINES ARE GONE!, THE BORDER IS BACK))
   (NEXT-KEY))

; ---- Calls 8 and 9: a picture, and a part of the map again ----

(SETQ FLAG '(
   RRRRRRRRRRRRRRRR
   RRRRRRRRRRRRRRRR
   RRRRRRRRRRRRRRRR
   WWWWWWWWWWWWWWWW
   WWWWWWWWWWWWWWWW
   BBBBBBBBBBBBBBBB
   BBBBBBBBBBBBBBBB
   BBBBBBBBBBBBBBBB))

(DEFUN TOUR-PICTURE ()
   (PICTURE 36 12 FLAG)
   (SAY '(A PICTURE CAN BE ANYWHERE))
   (NEXT-KEY)
   (REDRAW 36 12 8 1)
   (SAY '(REDRAW DRAWS ONLY THAT PART OF THE MAP))
   (NEXT-KEY))

; ---- Calls 11 and 12: the whole map ----

(DEFUN TOUR-WHOLE ((N . 0))
   (VDU 26)
   (WHOLE-MAP)
   (LOOP
      (UNTIL (EQ N 9))
      (SPOT 24 14 (COND ((ZEROP (BAND N 1)) 1) (T 7)) 4)
      (PAUSE 30)
      (SETQ N (ADD1 N)))
   (NEXT-KEY)
   (SHOW 80 20))

; ---- Call 15: a hex of your own ----

(SETQ TREE '(
   ____________
   ___GGGGGG___
   ___GGGGGG___
   __GGGGGGGG__
   __GGGGGGGG__
   __GGG__GGG__
   _GGG____GGG_
   _GGG____GGG_
   _GG______GG_
   GGG______GGG
   GG________GG
   GG________GG
   GG________GG
   G__________G
   G__________G
   _GGGGRRGGGG_
   _GGGGRRGGGG_
   _GGGGRRGGGG_
   __GGGRRGGG__
   __GGGRRGGG__
   __GGGGGGGG__
   ___GGGGGG___
   ___GGGGGG___
   ____________))

(DEFUN TOUR-OWN-HEX ()
   (SAY '(A HEX OF YOUR OWN!. WAIT A MOMENT!.!.!.))
   (DRAW-HEX 31 TREE)
   (MAP '(LAMBDA (P) (PLACE (CAR P) (CADR P) 31))
      '((22 11) (23 11) (23 12) (24 13)))
   (SAY '(HEX 31 IS NOW A TREE))
   (NEXT-KEY))

; ---- Call 14: an empty map ----

; This takes the place of the example map in bank 7, so that is
; loaded from the disc again afterwards
(DEFUN TOUR-NEW-MAP ()
   (SAY '(AN EMPTY MAP!. WAIT A MOMENT!.!.!.))
   (NEW-MAP 20 14 0)
   (SHOW 1 2)
   (MAP '(LAMBDA (P) (SET-CELL (CAR P) (CADR P) 31))
      '((3 3) (4 3) (4 4) (9 5) (10 6) (12 4)))
   (MAP '(LAMBDA (P) (SET-CELL (CAR P) (CADR P) 18))
      '((6 6) (7 6) (7 7) (8 7)))
   (MAP '(LAMBDA (P) (SET-CELL (CAR P) (CADR P) 30))
      '((12 7) (13 7)))
   (SAY '(TREES!, A LAKE AND A HOLE ON A MAP OF 20 BY 14))
   (NEXT-KEY)
   (SAY '(LOADING THE EXAMPLE MAP AGAIN))
   (* 'SRLOAD! MAP! 8000! 7))
```

# Chapter 4: A game: HEXWAR

## 4.1 Playing the game

Load `HEXWAR` after `HEXFUNS`. It does not need `HEXTOUR` or the example map, as it makes its own map in bank 7. Leave the disc `HEXAROM.ssd` in the drive while it loads, because the file also loads the hexes of `COLOURS`.

```lisp
(* 'EXEC! HEXWAR)
(MODE 130)
(HEXWAR)
```

Loading takes about 45 seconds. You are the cyan unit with the white lines round it, on your own base. The number is your power. There are four stars on the map. Get them all, and bring them back to a cyan base. Three armies come after you: a green, a red and a magenta one. New units come out of their bases, which are rings in the same colour. When your power is less than 25, you turn yellow.

| Key | What it does |
|---|---|
| Q W E | moves up to the left, straight up, and up to the right |
| A S D | moves down to the left, straight down, and down to the right |
| space bar | fires a rocket at the nearest enemy, if it is at most 5 steps away. This takes 40 from its power |
| M | shows the whole map: you are the white spot, and the others have the colour of their army. The largest spots are their bases. Any key goes back |
| ESCAPE | stops the game |

If an enemy reaches you, it is gone, but you lose as much power as it had. If you attack it first, by moving onto it, you lose only half of that. At 0 you have lost.

The hexes on the map do what their pictures say:

| Hex | What it does when you come there |
|---|---|
| star | one of the four that you need |
| health pack | 40 more power. 100 is the most you can have |
| source (yellow ring) | 20 more power. Then it is empty, and turns white |
| clone | doubles your power |
| rocket | two more rockets |
| production (yellow ring with a middle) | a new rocket. Then it is empty, and turns white |
| bombs | take 40 from every enemy at most 4 steps away |
| nuke | takes 40 from every enemy on the map |
| green, red or magenta base | becomes yours. No more enemies come from it, and you can bring the stars there too |

Every 16 turns the source and the production hex are filled again, and turn yellow. You cannot cross the blue lakes and the black holes, and neither can your enemies.

## 4.2 The board

`BOARD` is a list with an entry for each kind of hex: its number, and then the cells where it is. `MAKE-BOARD` makes a map full of hex 0, and goes through that list:

```lisp
(DEFUN MAKE-BOARD ()
   (MAP-BANK 7)
   (NEW-MAP 24 18 0)
   (MAP '(LAMBDA (KIND)
         (MAP '(LAMBDA (P) (SET-CELL (CAR P) (CADR P) (CAR KIND)))
            (CDR KIND)))
      BOARD))
```

The lakes are hex 18, the blue unit of `COLOURS`. Without a number on it, nobody will take it for a unit. The holes are hex 30, which is black. The corners are hex 14, which is also what is outside the map. `BLOCKED` tells whether a cell is one of these three, or is not on the board at all. To make another board, you only have to change the list.

The source and the production hex show in the map itself whether they are empty: `USE-UP` changes hex 5 into 23 and hex 6 into 29, which are the same shapes in white. `REFILL` changes them back. So the game needs no variables for that, and the player can see it too.

## 4.3 Units

An army is a list of three numbers: the hex of its bases, the hex of its units, and its colour on the whole map. The red one is `(20 15 1)`. Another army only needs another list, and a base on the board.

Each enemy is a list of its column, its row, its power and its army, such as `(14 13 20 (20 15 1))`. `FOES` is the list of all of them. `BASES` has the same kind of lists, with a power of 0, so that the function `ARMY` works for both. All units of an army share one list. When an enemy moves, `RPLACA` changes the numbers in its list, so that no new lists are needed.

The units are not in the map. That is why `GO-TO` can ask `CELL` what the ground is where you arrive, whoever has been there. For the same reason `SHOW-UNITS` must draw all units again after scrolling.

## 4.4 How the enemies find you

`TOWARDS` looks only at the signs of two differences. If you are to the right of an enemy and higher, it goes north-east. If you are in the same column, it goes straight up or down. The rows are counted in half hexes, because the odd columns are half a hex lower:

```lisp
(DEFUN TOWARDS (U (DX) (DY))
   (SETQ DX (DIFFERENCE (CAR ME) (CAR U)))
   (SETQ DY (DIFFERENCE
      (PLUS (CADR ME) (CADR ME) (BAND (CAR ME) 1))
      (PLUS (CADR U) (CADR U) (BAND (CAR U) 1))))
   (COND
      ((ZEROP DX) (COND ((MINUSP DY) 0) (T 3)))
      ((MINUSP DX) (COND ((MINUSP DY) 5) (T 4)))
      (T (COND ((MINUSP DY) 1) (T 2)))))
```

If there is a lake, a hole or another unit in the way, `MOVE-FOE` tries the direction to the right of that, and then the one to the left. It uses `COND` for this and not `OR`, because in this LISP the value of `OR` is `T`, and not the cell that was found.

One in three times an enemy stays where it is, so you can escape from it.

## 4.5 Scrolling

`FOLLOW` scrolls only if you are far from the middle of the screen. It first uses `REDRAW` to draw the map over the two lines of text, which would otherwise scroll along. Then it takes small steps until the view is right, draws the units, and `STATUS` writes the text again:

```lisp
(DEFUN FOLLOW ((X) (Y))
   (SETQ X (WANT-X))
   (SETQ Y (WANT-Y))
   (COND
      ((OR (GREATERP (SIZE (DIFFERENCE X VX)) 14)
           (GREATERP (SIZE (DIFFERENCE Y VY)) 5))
         (REDRAW 0 30 80 2)
         (LOOP
            (UNTIL (AND (EQ X VX) (EQ Y VY)))
            (SCROLL (NEARER VX X) (NEARER VY Y)))
         (SHOW-UNITS))))
```

`WANT-X` and `WANT-Y` stay within the limits of section 2.5. That is necessary, as the loop would never end if it waited for a view that `HEXAROM` does not allow.

## 4.6 Points to remember

- Keep what moves in lists, and only the land in the map.
- Draw the units again after scrolling and after showing the whole map.
- If you loaded `HEXES` or `HEXAROM` again after `HEXWAR`, load `COLOURS` again too.
- On the whole map `HEXAROM` shows the new hexes in black, so the game puts spots there for the bases.
- After the game, `(* 'SRLOAD! MAP! 8000! 7)` brings back the example map.
- After ESCAPE, type `(MODE 7)`.

### Suggestions for further work

1. Make a board of your own, with a long lake that has only one opening.
2. Add a blue or a white army, with hexes of `COLOURS`. Which colour would be a bad choice on this board?
3. Give the player two units, and a key to change between them. Use `LINES` to show which one is moving.
4. Let enemies that are more than 8 steps away wait, instead of coming after you. `STEPS` can tell you how far they are.
5. Put a border round each base with `FENCE`. What must `SET-CELL` keep when the base changes sides?

## 4.7 The complete listing of HEXWAR

```lisp
; HEXWAR - a small war on a map of hexes, for LISP 6.00
; See chapter 4 of the HEXAROM book.
;
; Load HEXFUNS first, and then this, in MODE 7, from the disc that
; also has the file COLOURS: this loads its hexes.  Then type
; (MODE 130), and on a new line:
;   (HEXWAR)
;
; You are the cyan unit.  Get the four stars, and bring them back to
; the cyan base.  Green, red and magenta units come after you.
;   Q W E    move: up to the left, up, up to the right
;   A S D    down to the left, down, down to the right
;   SPACE    fire a rocket at the nearest unit
;   M        the whole map
;   ESCAPE   stop.  Then type (MODE 7)
; The game makes its own map in bank 7.  To have the example map
; back, type (* 'SRLOAD! MAP! 8000! 7)

; The hexes in more colours, from hex 15 on
(* 'HEXLOAD! COLOURS! 15)

; ---- The board: 24 columns and 18 rows ----

; Each begins with the number of a hex.  Then come the cells that
; have it, as columns and rows.  14 is outside the board, 18 is a
; blue lake, and 30 a black hole
(SETQ BOARD '(
   (14 (0 0) (0 1) (1 0) (22 0) (23 0) (23 1)
       (0 17) (0 16) (1 17) (22 17) (23 17) (23 16))
   (18 (8 5) (9 5) (9 6) (10 6) (14 8) (14 9) (15 8) (15 9))
   (30 (6 10) (6 11) (7 11) (17 12) (18 12) (18 13))
   (3 (2 8))
   (4 (21 4))
   (20 (20 14))
   (21 (12 1))
   (9 (9 2) (12 15) (21 9) (17 6))
   (8 (5 13) (16 10))
   (7 (4 4) (13 3))
   (5 (11 8))
   (6 (8 15))
   (10 (16 15))
   (11 (12 11))
   (12 (18 2))))

(DEFUN MAKE-BOARD ()
   (MAP-BANK 7)
   (NEW-MAP 24 18 0)
   (MAP '(LAMBDA (KIND)
         (MAP '(LAMBDA (P) (SET-CELL (CAR P) (CADR P) (CAR KIND)))
            (CDR KIND)))
      BOARD))

; The armies that come after me: the hex of their base, the hex of
; their units, and their colour on the whole map
(SETQ MAGENTA '(4 2 5))
(SETQ RED '(20 15 1))
(SETQ GREEN '(21 16 2))
(SETQ ARMIES (LIST MAGENTA RED GREEN))

; ---- The game ----

; ME is my cell, POWER my strength and ROCKETS what I have of those.
; STARS are still to be found.  FOES is a list of (column row
; strength army), and BASES where they come from, with strength 0
(DEFUN HEXWAR ()
   (VDU 23 1 0 0 0 0 0 0 0 0)
   (VDU 26 12)
   (PRINC 'WAIT! A! MOMENT!.!.!.)
   (MAKE-BOARD)
   (SETQ ME (LIST 2 8))
   (SETQ POWER 60)
   (SETQ ROCKETS 1)
   (SETQ STARS 4)
   (SETQ TURN 0)
   (SETQ BASES (LIST (LIST 21 4 0 MAGENTA) (LIST 20 14 0 RED)
      (LIST 12 1 0 GREEN)))
   (SETQ FOES (LIST (LIST 12 5 15 GREEN) (LIST 14 13 20 RED)
      (LIST 19 7 25 MAGENTA)))
   (SETQ NEWS 'GET! THE! STARS)
   (SHOW-ALL)
   (LOOP
      (UNTIL (LESSP POWER 1) (FINISH 'YOU! HAVE! LOST))
      (UNTIL (AND (ZEROP STARS) (EQ (CELL (CAR ME) (CADR ME)) 3))
         (FINISH 'YOU! HAVE! WON!!))
      (COND ((MY-TURN) (THEIR-TURN)))
      (STATUS)))

(DEFUN FINISH (TEXT)
   (SETQ NEWS TEXT)
   (STATUS)
   (PRINTC)
   (VDU 23 1 1 0 0 0 0 0 0 0)
   (LIST 'AFTER TURN 'TURNS))

; ---- My turn ----

; Wait for a key.  The value is NIL if it does not take a turn
(DEFUN MY-TURN ((K) (D))
   (SETQ K (BAND (ORDINAL (GETCHAR)) 95))
   (SETQ D (LOOK-UP K
      '((87 . 0) (69 . 1) (68 . 2) (83 . 3) (65 . 4) (81 . 5))))
   (COND
      (D (GO-TO (NEXT-TO (CAR ME) (CADR ME) (CDR D))))
      ((EQ K 77) (OVERVIEW) NIL)
      ((ZEROP K) (FIRE))))

(DEFUN GO-TO (P (U))
   (SETQ NEWS BLANK)
   (SETQ U (FOE-AT P))
   (COND
      ((BLOCKED P) NIL)
      (U (SETQ NEWS 'YOU! ATTACK)
         (FIGHT U (QUOTIENT (ADD1 (CADDR U)) 2)) T)
      (T (GROUND (CAR ME) (CADR ME))
         (LINES (CAR ME) (CADR ME) 63 0)
         (SETQ ME P)
         (FIND-HERE (CELL (CAR P) (CADR P)))
         (SHOW-ME)
         (FOLLOW)
         T)))

; Outside the board, in a lake or in a hole
(DEFUN BLOCKED (P (H))
   (COND
      ((OR (MINUSP (CAR P)) (MINUSP (CADR P))
         (GREATERP (CAR P) 23) (GREATERP (CADR P) 17)))
      (T (SETQ H (CELL (CAR P) (CADR P)))
         (OR (EQ H 14) (EQ H 18) (EQ H 30)))))

; What hex H does for me when I come there
(DEFUN FIND-HERE (H)
   (COND
      ((LOOK-UP H ARMIES) (SETQ NEWS 'BASE! TAKEN)
         (SETQ BASES (WITHOUT ME BASES))
         (SET-CELL (CAR ME) (CADR ME) 3))
      ((EQ H 5) (USE-UP 'POWER! +20 23) (STRONGER 20))
      ((EQ H 6) (USE-UP 'A! NEW! ROCKET 29)
         (SETQ ROCKETS (ADD1 ROCKETS)))
      ((EQ H 7) (USE-UP 'TWO! ROCKETS)
         (SETQ ROCKETS (PLUS ROCKETS 2)))
      ((EQ H 8) (USE-UP 'POWER! +40) (STRONGER 40))
      ((EQ H 9) (USE-UP 'A! STAR!!) (SETQ STARS (SUB1 STARS))
         (COND ((ZEROP STARS) (SETQ NEWS 'NOW! GO! TO! BASE))))
      ((EQ H 10) (USE-UP 'DOUBLE! POWER) (STRONGER POWER))
      ((EQ H 11) (USE-UP 'BOMBS!!)
         (HIT-ALL '(LAMBDA (U)
            (LESSP (STEPS (CAR ME) (CADR ME) (CAR U) (CADR U)) 5))))
      ((EQ H 12) (USE-UP 'NUKE!!) (HIT-ALL '(LAMBDA (U) T)))))

; What was here is used up, and hex V is left
(DEFUN USE-UP (TEXT (V . 0))
   (SETQ NEWS TEXT)
   (SOUND 1 -10 150 3)
   (SET-CELL (CAR ME) (CADR ME) V))

; The source and the production hex turned white when I used them.
; Make them yellow again, but not under a unit
(DEFUN REFILL (C R EMPTY FULL)
   (COND ((AND (EQ (CELL C R) EMPTY) (NOT (FOE-AT (LIST C R)))
            (NOT (AND (EQ C (CAR ME)) (EQ R (CADR ME)))))
      (SET-CELL C R FULL))))

(DEFUN STRONGER (N)
   (SETQ POWER (PLUS POWER N))
   (COND ((GREATERP POWER 100) (SETQ POWER 100))))

; ---- Fighting ----

; Fight with U, which costs me N.  U is gone
(DEFUN FIGHT (U N)
   (SOUND 0 -12 5 5)
   (SETQ POWER (DIFFERENCE POWER N))
   (COND ((MINUSP POWER) (SETQ POWER 0)))
   (REMOVE-FOE U)
   (SHOW-ME))

(DEFUN REMOVE-FOE (U)
   (SETQ FOES (WITHOUT U FOES))
   (GROUND (CAR U) (CADR U)))

; Foe U loses 40
(DEFUN HIT (U)
   (FLASH U)
   (RPLACA (CDDR U) (DIFFERENCE (CADDR U) 40))
   (COND
      ((LESSP (CADDR U) 1) (REMOVE-FOE U))
      (T (SHOW-FOE U))))

; Hit all the foes for which TEST is true
(DEFUN HIT-ALL (TEST)
   (MAP '(LAMBDA (U) (COND ((TEST U) (HIT U)))) FOES))

; Red and white lines round a cell, and then none
(DEFUN FLASH (U)
   (MAP '(LAMBDA (K)
         (LINES (CAR U) (CADR U) 63 K)
         (SOUND 0 -12 4 2)
         (PAUSE 12))
      '(1 7 1 7 0)))

; Fire at the nearest foe, if there is one within 5 steps
(DEFUN FIRE ((BEST) (D) (MIN . 6))
   (MAP '(LAMBDA (U)
         (SETQ D (STEPS (CAR ME) (CADR ME) (CAR U) (CADR U)))
         (COND ((LESSP D MIN) (SETQ MIN D) (SETQ BEST U))))
      FOES)
   (COND
      ((ZEROP ROCKETS) (SETQ NEWS 'NO! ROCKETS) NIL)
      ((NULL BEST) (SETQ NEWS 'NONE! IN! RANGE) NIL)
      (T (SETQ ROCKETS (SUB1 ROCKETS))
         (SETQ NEWS 'ROCKET! AWAY)
         (HIT BEST)
         (SHOW-ME)
         T)))

; ---- Their turn ----

; Two out of three foes move, and every eighth turn a base sends a
; new one, if there are fewer than five
(DEFUN THEIR-TURN ((B))
   (SETQ TURN (ADD1 TURN))
   (COND ((ZEROP (BAND TURN 15))
      (REFILL 11 8 23 5)
      (REFILL 8 15 29 6)))
   (MAP '(LAMBDA (U) (COND ((RANDOM-MOVE) (MOVE-FOE U)))) FOES)
   (COND ((AND BASES (ZEROP (BAND TURN 7))
            (LESSP (HOW-MANY FOES) 5))
      (SETQ B (CAR BASES))
      (SETQ BASES (APPEND (CDR BASES) (LIST B)))
      (COND ((NOT (FOE-AT B))
         (SETQ B (LIST (CAR B) (CADR B)
            (PLUS 10 (RANDOM 30)) (ARMY B)))
         (SETQ FOES (CONS B FOES))
         (SHOW-FOE B))))))

(DEFUN RANDOM-MOVE () (NOT (ZEROP (RANDOM 3))))

; Towards me, or one direction to the side of that
(DEFUN MOVE-FOE (U (D) (P))
   (SETQ D (TOWARDS U))
   (SETQ P (FREE U D))
   (COND ((NULL P) (SETQ P (FREE U (ADD1 D)))))
   (COND ((NULL P) (SETQ P (FREE U (PLUS D 5)))))
   (COND
      ((NULL P))
      ((AND (EQ (CAR P) (CAR ME)) (EQ (CADR P) (CADR ME)))
         (SETQ NEWS 'THEY! ATTACK)
         (FIGHT U (CADDR U)))
      (T (GROUND (CAR U) (CADR U))
         (RPLACA U (CAR P))
         (RPLACA (CDR U) (CADR P))
         (SHOW-FOE U))))

; The cell next to U in direction D, or NIL if U cannot go there
(DEFUN FREE (U D (P))
   (SETQ P (NEXT-TO (CAR U) (CADR U) (REMAINDER D 6)))
   (COND ((OR (BLOCKED P) (FOE-AT P)) NIL) (T P)))

; The direction from U to me.  DY counts in half hexes
(DEFUN TOWARDS (U (DX) (DY))
   (SETQ DX (DIFFERENCE (CAR ME) (CAR U)))
   (SETQ DY (DIFFERENCE
      (PLUS (CADR ME) (CADR ME) (BAND (CAR ME) 1))
      (PLUS (CADR U) (CADR U) (BAND (CAR U) 1))))
   (COND
      ((ZEROP DX) (COND ((MINUSP DY) 0) (T 3)))
      ((MINUSP DX) (COND ((MINUSP DY) 5) (T 4)))
      (T (COND ((MINUSP DY) 1) (T 2)))))

; ---- Lists ----

(DEFUN FOE-AT (P (L))
   (SETQ L FOES)
   (LOOP
      (WHILE L)
      (UNTIL (AND (EQ (CAAR L) (CAR P)) (EQ (CADAR L) (CADR P)))
         (CAR L))
      (SETQ L (CDR L))))

; The list L without the member that is in the same cell as P
(DEFUN WITHOUT (P L)
   (COND
      ((NULL L) NIL)
      ((AND (EQ (CAAR L) (CAR P)) (EQ (CADAR L) (CADR P))) (CDR L))
      (T (CONS (CAR L) (WITHOUT P (CDR L))))))

; ---- On the screen ----

; The army of a unit or a base
(DEFUN ARMY (U) (CAR (CDDDR U)))

; I am yellow when I am weak, and look different with rockets
(DEFUN SHOW-ME ()
   (PLACE (CAR ME) (CADR ME)
      (COND ((LESSP POWER 25) 17) ((ZEROP ROCKETS) 1) (T 13))
      POWER)
   (LINES (CAR ME) (CADR ME) 63 7))
(DEFUN SHOW-FOE (U)
   (PLACE (CAR U) (CADR U) (CADR (ARMY U)) (CADDR U)))

(DEFUN SHOW-ALL ()
   (VDU 26)
   (DRAW-MAP (WANT-X) (WANT-Y))
   (SHOW-UNITS)
   (STATUS))
(DEFUN SHOW-UNITS ()
   (MAP SHOW-FOE FOES)
   (SHOW-ME))

; The view with me in the middle, as far as the map allows
(DEFUN WANT-X () (BETWEEN 1 (DIFFERENCE (TIMES 5 (CAR ME)) 37) 40))
(DEFUN WANT-Y () (BETWEEN 2 (DIFFERENCE (TIMES 3 (CADR ME)) 13) 22))
(DEFUN BETWEEN (A N B)
   (COND ((LESSP N A) A) ((GREATERP N B) B) (T N)))

; Scroll when I am far from the middle.  The text must go first, or
; it would scroll along
(DEFUN FOLLOW ((X) (Y))
   (SETQ X (WANT-X))
   (SETQ Y (WANT-Y))
   (COND
      ((OR (GREATERP (SIZE (DIFFERENCE X VX)) 14)
           (GREATERP (SIZE (DIFFERENCE Y VY)) 5))
         (REDRAW 0 30 80 2)
         (LOOP
            (UNTIL (AND (EQ X VX) (EQ Y VY)))
            (SCROLL (NEARER VX X) (NEARER VY Y)))
         (SHOW-UNITS))))
(DEFUN NEARER (A B)
   (PLUS A (BETWEEN -1 (DIFFERENCE B A) 1)))

; Two lines at the bottom
(DEFUN STATUS ()
   (VDU 28 0 31 19 30 12)
   (PRINC 'STARS BLANK STARS BLANK BLANK 'ROCKETS BLANK ROCKETS)
   (PRINTC)
   (PRINC NEWS))

; The whole map, with a spot for everybody, and a larger one for
; the bases.  HEXAROM itself shows the new hexes there in black
(DEFUN OVERVIEW ()
   (VDU 26)
   (WHOLE-MAP)
   (MAP '(LAMBDA (U) (ARMY-SPOT U 3)) BASES)
   (MAP '(LAMBDA (U) (ARMY-SPOT U 1)) FOES)
   (SPOT (CAR ME) (CADR ME) 7 2)
   (GETCHAR)
   (SHOW-ALL))
(DEFUN ARMY-SPOT (U W)
   (SPOT (CAR U) (CADR U) (CADDR (ARMY U)) W))
```
