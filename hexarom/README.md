# HEXAROM: maps of hexes for the BBC Master

`HEXAROM` draws a map of hexes in MODE 2 or 130 on a Master 128, and scrolls it. It answers to `OSWORD` &C2 (194), so any language that can call `OSWORD` can use it. The book [Maps of hexes with HEXAROM](../doc/HEXAROM.md) explains how to set it up and how to use it from LISP 6.00.

These files are ready-made copies from the project HEXAROM itself, version 0.14, so there is nothing to build here:

| File | On the disc | What it is |
|---|---|---|
| `HEXAROM` | `R.HEXAROM` | the program with its hexes, 16K for a sideways bank |
| `MAP` | `MAP` | an example map of 40 by 30 hexes, for a bank of its own |
| `HEXES` | `HEXES` | the built-in set of hexes, for `*HEXLOAD` |

The LISP programs are in [lispsrc](lispsrc): `HEXFUNS`, `HEXTOUR` and `HEXWAR`. `make doc/HEXAROM.ssd` in the main folder puts everything on the disc [HEXAROM.ssd](../doc/HEXAROM.ssd).
