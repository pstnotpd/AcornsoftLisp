# MATHS: arithmetic, matrices and turning shapes for sideways RAM

`MATHS` adds floating-point arithmetic, matrix calculations and fast drawing of turned shapes to the BBC Micro as OSWORD &B3 (179), for LISP 6.00's `OSWORD` or any other language. The LISP file `MATHS` has functions that make it easy to use from LISP.

**It is not a ROM image.** It must run from sideways RAM, because it keeps its workspace and matrices in its own 16K bank and so takes no memory from the language. If its bank can't be written to, it ignores its OSWORD and `*HELP` shows `MATHS 0.04 needs sideways RAM`.

## Using it from LISP

The disc image [LISP600BOOK.ssd](../../doc/LISP600BOOK.ssd) has the program as `MATHRAM`, and the LISP functions as `MATHS`. On a Master:

1. Load LISP and `MATHRAM` into two different sideways RAM banks:
   ```
   *SRLOAD LISP600 8000 4
   *SRLOAD MATHRAM 8000 5
   ```
2. Press CTRL-BREAK. `*ROMS` should now list `MATHS 01`.
3. Type `*LISP`, and then `(* 'EXEC! MATHS)`. This takes about 20 seconds.

On a Model B, load both with the loader that came with the sideways RAM board.

To solve 2x + y = 3 and x + 3y = 5:

```lisp
(SETQ A (MATRIX '((2 1) (1 3))))
(SETQ B (MATRIX '((3) (5))))
(MPRINT (SOLVE A B))
```

This prints 0.8 and 1.4. The value of `MATRIX` and of each calculation is the matrix's number. An element is an integer, or a pair with a power of ten: `(314 . -2)` is 3.14. Rows and columns are counted from 1.

| Call | What it does |
|---|---|
| `(MATRIX rows)` | Makes a matrix from a list of rows |
| `(MZERO r c)` | Makes a matrix of `r` rows and `c` columns, all 0 |
| `(MMUL a b)`, `(MADD a b)`, `(MSUB a b)` | Product, sum and difference |
| `(MSCALE a x)` | `a` with every element multiplied by the number `x` |
| `(TRANSPOSE a)` | `a` with its rows and columns exchanged |
| `(SOLVE a b)` | The matrix X for which `a` × X = `b` |
| `(INVERSE a)` | The inverse of `a` |
| `(DET a)` | The determinant of `a` |
| `(MREF a r c)` | An element: a number if it is an integer LISP can hold, or else an identifier such as `3.14`, for printing |
| `(MSET a r c x)` | Changes an element to `x` |
| `(MPRINT a w)` | Prints `a` in columns `w` characters wide, or 10 without `w` |
| `(MSIZE a)`, `(MCOUNT)` | List of `a`'s rows and columns; how many matrices there are |
| `(MFREE a)` | Frees `a` and all matrices made after it, or all matrices without `a` |
| `(WITH-MATRICES x …)` | Evaluates the `x`s, frees the matrices they made, and returns the last value |

The calculations that give a matrix also take the number of an existing matrix as an extra last argument, and then store the result there instead of making a new one.

LISP's garbage collector doesn't know about matrices, and there can be 16 at most, so use `MFREE` or `WITH-MATRICES`:

```lisp
(WITH-MATRICES (DET (MMUL A A)))
```

The functions in `MATHS` take 6,203 bytes of LISP's heap, which leaves 13,960 bytes free on a Model B in MODE 7. The matrices themselves take none.

A mistake gives error 15, with a message such as `(MATRIX IS SINGULAR)`.

Small rounding errors can show: `(MMUL A (INVERSE A))` prints 5.82076609E-11 where the exact answer is 0.

### Turning shapes

The file `MSHAPES` draws shapes that turn, in two or three dimensions. Load it after `MATHS`, with `(* 'EXEC! MSHAPES)`; it takes another 2,733 bytes. On a Model B type `(MODE 4)`, on a Master `(MODE 129)`, and then try:

| Call | What it does |
|---|---|
| `(FAST-CUBE 60)` | A cube turning once round, like `SPIN-CUBE` in `CUBE` |
| `(FAST-SPIN ARROW 10 36)` | 36 pictures of the arrow, 10 degrees apart, like `SPIN` in `SHAPES` |
| `(FAST-ROSETTE ARROW 45)` | The arrow at every 45 degrees, like `ROSETTE` |
| `(FAST-CIRCLE 640 512 400)` | A circle as a 36-sided polygon, like `POLY-CIRCLE` |

A shape is a matrix with a point in each row: x and y, or x, y and z, measured from the middle of the shape. x is to the right, y up, and z towards you. There is no perspective. These functions work on any such matrix:

| Call | What it does |
|---|---|
| `(ROTATION z y x)` | Makes the matrix that turns a shape by `z` degrees in the plane of the screen, then `y` about the upright axis, then `x` about the level one. Leave out `x`, or `y` and `x`, if they are 0 |
| `(POLYGON n r)` | Makes a shape with `n` corners, each `r` from the middle. 360 must be a multiple of `n` |
| `(MDRAW a r path x y pic faces)` | Draws shape `a`, turned by the matrix `r`, with its middle at (`x`, `y`) |
| `(PICTURE a)` | Makes an empty picture for shape `a`, for the last argument of `MDRAW` and `MSPIN` |
| `(MSPIN a path n angles steps pic x y faces)` | Draws `n` pictures of `a`. `angles` is a list `(z y x)`, and `steps` is the list to add to it after each picture. Returns the angles for the next picture |

- Only `a` is needed for `MDRAW`, and the first five arguments for `MSPIN`. 0 stands for no rotation, path or picture, and the middle is at (640, 512) unless you give another.
- A path is a matrix of point numbers, counted from 1. Each means "draw to this point", or with a minus "move there". Without a path the points are joined in order, and back to the first.
- With a picture, the previous drawing is drawn again first. In exclusive-or, after `(VDU 18 3 1)`, that rubs it out. Make a new picture after clearing the screen.
- Lines are drawn without their last point, so that corners aren't rubbed out in exclusive-or.

- With `faces`, hidden lines are left out. This works for solid shapes without hollows. `faces` is a matrix with the direction `(x y z)` in which each face points, in whole numbers. The path must then be a list of edges, each with its two points and the numbers of its two faces, or 0 for none. It's quickest if an edge starts where the last one ended. Leaving lines out usually saves more time than finding them takes: in a test with a solid of 20 edges, pictures were drawn 16% faster.

A pyramid, for example:

```lisp
(SETQ P (MATRIX '((-200 -150 -200) (200 -150 -200)
   (200 -150 200) (-200 -150 200) (0 250 0))))
(SETQ E (MATRIX '((1 2 3 4 1 5 3 -2 5 4))))
(MDRAW P (ROTATION 0 30 20) E)
```

The same without its hidden lines. The faces are the bottom, back, right, front and left:

```lisp
(SETQ E (MATRIX '((1 2 1 2) (2 3 1 3) (3 4 1 4) (4 1 1 5)
   (1 5 2 5) (5 2 2 3) (3 5 3 4) (5 4 4 5))))
(SETQ F (MATRIX '((0 -1 0) (0 1 -2) (2 1 0) (0 1 2) (-2 1 0))))
(MDRAW P (ROTATION 0 30 20) E 640 512 0 F)
```

Times on a Model B in jsbeeb, in MODE 4, including making the matrices and collecting garbage:

| Drawing | Ordinary LISP | With `MATHRAM` | Second processor: ordinary LISP | With `MATHRAM` |
|---|---|---|---|---|
| Cube, 60 pictures | 34.3 s | 15.9 s | 14.5 s | 13.8 s |
| Arrow, 36 pictures | 74.1 s | 5.3 s | 39.5 s | 4.2 s |
| Rosette of 8 arrows | 7.9 s | 2.2 s | 3.8 s | 1.1 s |
| Circle | 1.2 s | 0.7 s | 0.7 s | 0.5 s |

Of the cube's 0.21 s a picture, about 0.16 s is the operating system drawing lines. Making the matrices takes 1 to 3 seconds in some of these; once they exist, `(MDRAW A (ROTATION 30))` takes 0.11 s.

## Assembling it

`acme -o MATHRAM maths.a` here makes the program; `maths.a` includes `matrix.a` and `shape.a`. The rest of this guide describes the OSWORD calls, for use from other languages.

## Numbers

Numbers are in BBC BASIC's 5-byte format, with about 9 digits: the exponent plus 128, then the 32-bit mantissa, top byte first, with the sign in place of its top bit. An exponent of 0 means the number 0. For example, 3.5 is `130 96 0 0 0`.

## Arithmetic

| Byte | Meaning |
|---|---|
| 0, 1 | number of bytes sent and returned (14 for all of these) |
| 2 | operation |
| 3 | status; set it to 255 first. If it is still 255 afterwards, `MATHS` isn't there |
| 4–8 | first number, and the result |
| 9–13 | second number |

| Operation | Result |
|---|---|
| 0 | bytes 4, 5: version (4); bytes 6, 7: free workspace in bytes, low byte first; byte 8: number of matrices |
| 1, 2, 3, 4 | first number +, −, ×, ÷ second number |
| 5 | the 16-bit integer in bytes 4, 5 as a floating-point number |
| 6 | the floating-point number as the nearest 16-bit integer, in bytes 4, 5 |

From LISP, 7 ÷ 2:

```lisp
(PROGN (OSWORD 179 '(14 14 4 255 131 96 0 0 0 130 0 0 0 0))
   (LIST (PEEK 1539) (PEEK 1540) (PEEK 1541)))
```

The value is `(0 130 96)`: status 0, then the start of 3.5.

## Matrices

A matrix is known by a number, from 1 to 16. Freeing a matrix also frees all those made after it. Matrices survive BREAK, but not switching off.

| Byte | Meaning |
|---|---|
| 0, 1 | number of bytes sent and returned: at least 10, plus any data; at most 127 with a second processor |
| 2, 3 | operation and status, as above |
| 4, 5, 6 | matrices A, B and C |
| 7, 8 | row and column, counted from 0 |
| 9 | count |
| 10 on | data |

| Operation | What it does |
|---|---|
| 16 | Makes a matrix filled with 0, with the number of rows in byte 7 and of columns in byte 8. Returns its number in byte 4 |
| 17 | Frees A and all matrices made after it |
| 18 | Returns A's rows in byte 7 and columns in byte 8 |
| 19, 20 | Puts numbers in A, or gets them: as many as the count, 5 bytes each, from the row and column on. At the end of a row they go on with the next. At most 23 fit in 127 bytes |
| 21 | Puts integers in A, 3 bytes each: a 16-bit integer, low byte first, and a power of ten from −128 to 127. `58 1 -2` is 314 × 10⁻² = 3.14. At most 39 fit in 127 bytes |
| 22 | Returns one element of A as text from byte 10, up to 16 characters, with its length in byte 9 |
| 23 | C = A × B |
| 24, 25 | C = A + B, C = A − B |
| 26 | C = A × the 5-byte number at byte 10 |
| 27 | C = A with its rows and columns exchanged |
| 28 | Solves A × C = B for C, which can have several columns. If B is 0, C is the inverse of A |
| 29 | Returns the determinant of A, a 5-byte number, at byte 10 |

For operations 23 to 28, if C is 0 a new matrix is made and its number is returned in byte 6. Otherwise C must already have the right size. C can be the same matrix as A or B in operations 24 to 26, and the same as B in 28.

Solving uses LU decomposition with row exchanges, and needs room for a temporary copy of A. So does the determinant.

## Turning and drawing

A shape is a matrix with 2 or 3 columns and a point in each row. Angles are whole degrees, and angles and screen positions are 16-bit integers, low byte first.

| Operation | What it does |
|---|---|
| 30 | C = the 3 × 3 matrix that turns a shape by the angle at byte 10 in the plane of the screen, then the one at 12 about the y axis, then the one at 14 about the x axis |
| 31 | Draws shape A, turned by matrix B, along path C, with its middle at the x at byte 10 and the y at 12. Byte 9 is the `PLOT` code for the lines, or 0 for 13. Byte 14 is a picture. B, C and the picture can be 0. Byte 7 is a matrix of faces, or 0 to draw all lines |
| 32 | C = a regular polygon with the number of corners in byte 7, and the integer at byte 10 as its radius |
| 33 | Draws as many pictures of A as the number at byte 27. Bytes 6, 7 and 9 to 14 are as for 31. The angles are at 15, 17 and 19, in the order of operation 30, and those at 21, 23 and 25 are added to them after each picture. Returns the next angles at 15 to 20 |

For operations 30 and 32, C is as for 23 to 28. A path is a matrix of any shape with point numbers from 1, negative to move instead of draw. With a matrix of faces, which has 3 columns with the direction each face points in, C has 4 columns instead: the two points of an edge and the numbers of its two faces, or 0. An edge is drawn if one of its faces points towards the front. A shape can have at most twice as many faces as points. Point and face numbers must be integers. A picture is a matrix with 2 columns and as many rows as A, filled with 0 to begin with. Operations 31 and 33 keep the screen positions in it in a form of their own, which calculations take as 0.

Drawing needs room for 10 bytes a point and a free matrix number while it works, and operation 33 for a 3 × 3 matrix as well. All positions are worked out before the old picture is rubbed out. If ESCAPE is pressed, a picture may be left half drawn.

## Status

| Status | Meaning |
|---|---|
| 0 | done |
| 1 | unknown operation |
| 2 | overflow |
| 3 | division by zero |
| 4 | too big for a 16-bit integer |
| 5 | the matrix is singular, as far as 32 bits can tell |
| 6 | ESCAPE was pressed |
| 7 | no matrix with that number |
| 8 | the sizes don't match, or C may not be the same matrix as A or B |
| 9 | no room, or 16 matrices already |
| 10 | elements outside the matrix |

If the status isn't 0, any matrix the operation made is freed again.

## Size and speed

The program is 9.2K, 2K of it a table of squares, which leaves 6,929 bytes of the bank for matrices. That is room for three of 21 × 21, or for solving 25 equations. Measured in jsbeeb at 2 MHz:

| Size | Multiply | Solve, one right-hand side | Inverse | Determinant |
|---|---|---|---|---|
| 3 × 3 | 0.02 s | 0.03 s | 0.05 s | 0.02 s |
| 10 × 10 | 0.6 s | 0.5 s | 1.1 s | 0.4 s |
| 20 × 20 | 4.6 s | 2.6 s | 7.0 s | 2.3 s |

| Routine | Cycles | Time |
|---|---|---|
| Multiply two numbers | 887 | 0.44 ms |
| Divide | 3,311 | 1.7 ms |
| One term of a dot product, fractions | 1,136 | 0.57 ms |
| One term of a dot product, small integers | 725 | 0.36 ms |

| Rotation about two axes | 19,000 | 9.5 ms |
| Working out a cube's 8 points and sending 16 `PLOT`s, without the time to draw them | 71,600 | 36 ms |

`MATHS` itself adds about 1 ms to each call; the operating system and LISP take some time as well.

Dot products are added up with 40-bit mantissas and rounded to 32 bits at the end.
