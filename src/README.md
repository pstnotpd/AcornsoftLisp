This directory is for development of the Acornsoft Lisp ROM beyond 4.06.

The initial commit corresponds to 4.06, but does not produce a ROM that is byte-for-byte identical
with the original because of minor variations in the production process.

## Version 5.10

This branch builds LISP 5.10: 4.08 with the shadow screen mode fix from 5.01, plus comments, read macros for quasiquote (`~`, `,` and `,@`) and macros (`DEFMACRO`). [LISP510.md](LISP510.md) explains how to use them, [OBLIST.md](OBLIST.md) is a reference for every built-in name, [ADDENDUM.md](ADDENDUM.md) adds three sections to the book's chapter 23 (macros, FILTER and LET), and [Changes](Changes) lists every change since 4.06 with how it works.
