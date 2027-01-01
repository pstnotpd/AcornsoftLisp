# HEXAROM: maps of hexes for the BBC Master

`HEXAROM` draws a map of hexes in MODE 2 or 130 on a Master 128, and scrolls it. It answers to `OSWORD` &C2 (194), so any language that can call `OSWORD` can use it. The book [Maps of hexes with HEXAROM](../doc/HEXAROM.md) explains how to set it up and how to use it from LISP 6.00.

`HEXAROM`, `MAP` and `HEXES` are ready-made copies from the project HEXAROM itself, version 0.14, and `COLOURS` is made from `HEXES`. There is nothing to build here:

The `HEXAROM` that is distributed here is a copy of version 0.14. It might not match the official version, which is developed separately and may have changed since.

| File | On the disc | What it is |
|---|---|---|
| `HEXAROM` | `R.HEXAROM` | the program with its hexes, 16K for a sideways bank |
| `MAP` | `MAP` | an example map of 40 by 30 hexes, for a bank of its own |
| `HEXES` | `HEXES` | the built-in set of hexes, for `*HEXLOAD` |
| `COLOURS` | `COLOURS` | the units, bases and production hexes in all other colours, and a black hex, for hexes 15 to 30: `*HEXLOAD COLOURS 15` |

The LISP programs are in [lispsrc](lispsrc): `HEXFUNS`, `HEXTOUR` and `HEXWAR`. `make doc/HEXAROM.ssd` in the main folder puts everything on the disc [HEXAROM.ssd](../doc/HEXAROM.ssd).
