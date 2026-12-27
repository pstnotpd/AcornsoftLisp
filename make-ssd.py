"""Build an Acorn DFS disc image of 80 tracks: single-sided (.ssd) or double-sided (.dsd).

Usage: python3 make-ssd.py out.ssd TITLE [--boot N] NAME=path[,load[,exec]] ... [--side2 TITLE NAME=path ...]

Load and exec addresses are hex and default to FF8000 (the ROM area of the
I/O processor). Names may carry a directory, e.g. R.LISP600; the default is $.
A path ending in .bas is the text of a BASIC program, stored so that CHAIN runs
it; its addresses default to 1900,8023.  DFS sees side 2 as another disc, in drive 2,
and a .dsd has the tracks of the two sides in turn.
"""
import sys

from basic import tokenise

SECTOR = 256
SECTORS = 800  # 80 tracks x 10 sectors
TRACK = 10 * SECTOR
MAX_FILES = 31


def parse_file(spec):
    name, _, rest = spec.partition("=")
    path, *addrs = rest.split(",")
    data = open(path, "rb").read()
    if path.endswith(".bas"):
        data = tokenise(data.decode("ascii"))
        addrs = addrs or ["1900", "8023"]
    load = int(addrs[0], 16) if addrs else 0xFF8000
    exe = int(addrs[1], 16) if len(addrs) > 1 else load
    directory, name = (name.split(".", 1) if "." in name[1:2] else ("$", name))
    if len(name) > 7 or not name:
        sys.exit(f"bad DFS file name: {name!r}")
    return directory, name, data, load, exe


def build(title, files, boot):
    if len(files) > MAX_FILES:
        sys.exit("too many files for one DFS catalogue")
    disc = bytearray(SECTOR * SECTORS)
    title = title.encode("ascii")[:12].ljust(12, b" ")
    disc[0:8] = title[:8]
    disc[SECTOR:SECTOR + 4] = title[8:]
    disc[SECTOR + 4] = 0  # catalogue cycle number
    disc[SECTOR + 5] = len(files) * 8
    disc[SECTOR + 6] = (boot << 4) | (SECTORS >> 8)
    disc[SECTOR + 7] = SECTORS & 0xFF

    # DFS keeps files with the highest start sector first in the catalogue.
    sector = 2
    placed = []
    for directory, name, data, load, exe in files:
        placed.append((directory, name, data, load, exe, sector))
        sector += (len(data) + SECTOR - 1) // SECTOR
    if sector > SECTORS:
        sys.exit("files do not fit on the disc")
    for i, (directory, name, data, load, exe, start) in enumerate(reversed(placed)):
        entry = 8 + i * 8
        disc[entry:entry + 7] = name.encode("ascii").ljust(7, b" ")
        disc[entry + 7] = ord(directory)
        info = SECTOR + 8 + i * 8
        length = len(data)
        disc[info:info + 6] = bytes([load & 0xFF, (load >> 8) & 0xFF, exe & 0xFF, (exe >> 8) & 0xFF,
                                     length & 0xFF, (length >> 8) & 0xFF])
        disc[info + 6] = (((exe >> 16) & 3) << 6) | (((length >> 16) & 3) << 4) | (((load >> 16) & 3) << 2) | (start >> 8)
        disc[info + 7] = start & 0xFF
        disc[start * SECTOR:start * SECTOR + length] = data
    # A .ssd need only hold the sectors in use.
    return bytes(disc[:sector * SECTOR])


def interleave(sides):
    """The two sides as a .dsd: track 0 of side 1, track 0 of side 2, track 1 of side 1 ..."""
    sides = [side.ljust(SECTOR * SECTORS, b"\0") for side in sides]
    return b"".join(side[i:i + TRACK] for i in range(0, SECTOR * SECTORS, TRACK) for side in sides)


def main(argv):
    if len(argv) < 3:
        sys.exit(__doc__)
    out, title, *rest = argv[1:]
    boot = 0
    if rest[:1] == ["--boot"]:
        boot = int(rest[1])
        rest = rest[2:]
    side2 = None
    if "--side2" in rest:
        i = rest.index("--side2")
        rest, side2 = rest[:i], rest[i + 1:]
    if (side2 is not None) != out.endswith(".dsd"):
        sys.exit("a .dsd needs --side2, and only a .dsd can have it")
    data = build(title, [parse_file(s) for s in rest], boot)
    if side2 is not None:
        data = interleave([data, build(side2[0], [parse_file(s) for s in side2[1:]], 0)])
    with open(out, "wb") as f:
        f.write(data)


if __name__ == "__main__":
    main(sys.argv)
