# MATHS: arithmetic and matrices for sideways RAM

`MATHS` adds floating-point arithmetic and matrix calculations to the BBC Micro as OSWORD &B3 (179), for LISP 6.00's `OSWORD` or any other language. The LISP file `MATHS` has functions that make it easy to use from LISP.

**It is not a ROM image.** It must run from sideways RAM, because it keeps its workspace and matrices in its own 16K bank and so takes no memory from the language. If its bank can't be written to, it ignores its OSWORD and `*HELP` shows `MATHS 0.02 needs sideways RAM`.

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

The functions in `MATHS` take 6,071 bytes of LISP's heap, which leaves 14,179 bytes free on a Model B in MODE 7. The matrices themselves take none.

A mistake gives error 15, with a message such as `(MATRIX IS SINGULAR)`.

Small rounding errors can show: `(MMUL A (INVERSE A))` prints 5.82076609E-11 where the exact answer is 0.

## Assembling it

`acme -o MATHRAM maths.a` here makes the program; `maths.a` includes `matrix.a`. The rest of this guide describes the OSWORD calls, for use from other languages.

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
| 0 | bytes 4, 5: version (2); bytes 6, 7: free workspace in bytes, low byte first; byte 8: number of matrices |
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

The program is 7.2K, 2K of it a table of squares, which leaves 9,018 bytes of the bank for matrices. That is room for three of 24 × 24, or for solving 29 equations. Measured in jsbeeb at 2 MHz:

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

`MATHS` itself adds about 1 ms to each call; the operating system and LISP take some time as well.

Dot products are added up with 40-bit mantissas and rounded to 32 bits at the end.
