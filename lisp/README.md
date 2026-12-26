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

## Building it

`make` here builds the ROM as `build/LISP600`; `make BUILD=folder` puts everything in another folder, and `make clean` removes it. It needs the [ACME](https://sourceforge.net/projects/acme-crossass/) assembler and a C compiler.

Part of the ROM, the image, is saved by LISP itself after it has read [`init.lsp`](init.lsp), so the build has to run LISP on an emulator. It uses the program `run-bbc` for that. If you don't have it, use another emulator with `make MAKEIMAGE=command`, or do that step by hand; the [Makefile](Makefile) explains both.

`make doc/LISP600BOOK.ssd` in the [main folder](..) builds the ROM and puts it on a disc with the programs.

The programs in [lispsrc](lispsrc) need only this LISP. Those that use a program in sideways RAM are with its source, in [mathram](../mathram) and [gameram](../gameram).

The [main README](../README.md#running-lisp-600) explains how to load and start it.
