This directory is for development of the Acornsoft Lisp ROM beyond 4.06.

The initial commit corresponds to 4.06, but does not produce a ROM that is byte-for-byte identical
with the original because of minor variations in the production process.

## Version 6.00

This branch builds LISP 6.00. It is 4.08 with the shadow screen mode fix from 5.01, plus:

- comments, read macros for quasiquote (`~`, `,` and `,@`) and macros (`DEFMACRO`);
- decimals such as `3.14`, read as one item;
- `OSWORD` and `OSBYTE`, which call the operating system, `BYTES`, which reads memory as a list, and `RANDOM`;
- a faster interpreter.

The editor, `EDIT`, has moved from the image to a file on the disc.

The [addendum](../doc/ADDENDUM.md) to the book describes what is new and every built-in name, and [Changes](Changes) lists every change since 4.06 with how it works.

[`make-ssd.py`](make-ssd.py) puts the ROM on a DFS disc image. Run it here, where the ROM is built:

```
python3 make-ssd.py LISP600.ssd "LISP 6.00" R.LISP600=LISP600
```

The [main README](../README.md#running-lisp-600) explains how to load and start it.
