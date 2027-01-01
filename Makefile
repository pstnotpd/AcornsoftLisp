# Build the disc images in doc.  Each needs only its own folder:
#
#   make                       makes all four
#   make doc/LISP600BOOK.dsd   LISP, the book's programs and the addendum's, and the
#                              compiler on side 2
#   make doc/MATHRAM.ssd       MATHRAM and the programs that need it
#   make doc/GAMERAM.ssd       GAMERAM and the programs that need it
#   make doc/HEXAROM.ssd       HEXAROM and the programs that need it.  HEXAROM itself is
#                              ready-made: its source is not here
#
# To build only a program, run make in its folder.  LISP needs an emulator:
# see lisp/Makefile.  MAKEIMAGE=command is passed on to it.

BOOK=	ADVENT ANIMALS ARITH BENCH BIG CODEGEN CUBE EDIT FILTER GRAPH \
	LETFINL MACROS PARSER PRETTY ROUTE SHAPES SORT UTILS CHANCE INLINE RESERVE SIEVE \
	MUNCH MUNCH2 BOING BOING5
COMP=	COMPILE CODE OPTIMIZ COMPDEM CUBEC
MATHS=	MATHS REALS MFUNCS TRIG LINEFIT MSHAPES DODECA
GAMES=	GLIDE MUNCHG MUNCHG2
HEXAS=	HEXFUNS HEXTOUR HEXWAR
MBASIC=	BSOLVE BSPIN AROOT AMEAN AMATRIX ASINE ACUBE
GBASIC=	BBALL

SSD=	python3 make-ssd.py

discs:	doc/LISP600BOOK.dsd doc/MATHRAM.ssd doc/GAMERAM.ssd doc/HEXAROM.ssd

# On the disc LETFINAL is LETFINL and OPTIMIZE is OPTIMIZ, as DFS names have at
# most 7 characters.  Side 2, which is drive 2, has the compiler.
doc/LISP600BOOK.dsd:	lisp/build/LISP600 lisp/lispsrc/* make-ssd.py basic.py
	$(SSD) $@ "LISP 6.00" R.LISP600=lisp/build/LISP600 '!INDEX=lisp/lispsrc/!INDEX,0' \
	$(foreach f,$(BOOK),$(f)=lisp/lispsrc/$(f:LETFINL=LETFINAL),0) \
	--side2 COMPILER $(foreach f,$(COMP),$(f)=lisp/lispsrc/$(f:OPTIMIZ=OPTIMIZE),0)

doc/MATHRAM.ssd:	mathram/build/MATHRAM mathram/lispsrc/* mathram/basic/* make-ssd.py basic.py
	$(SSD) $@ MATHRAM R.MATHRAM=mathram/build/MATHRAM $(foreach f,$(MBASIC),$(f)=mathram/basic/$(f).bas) \
	$(foreach f,$(MATHS),$(f)=mathram/lispsrc/$(f),0)

doc/GAMERAM.ssd:	gameram/build/GAMERAM gameram/lispsrc/* gameram/basic/* make-ssd.py basic.py
	$(SSD) $@ GAMERAM R.GAMERAM=gameram/build/GAMERAM $(foreach f,$(GBASIC),$(f)=gameram/basic/$(f).bas) \
	$(foreach f,$(GAMES),$(f)=gameram/lispsrc/$(f),0)

doc/HEXAROM.ssd:	hexarom/HEXAROM hexarom/MAP hexarom/HEXES hexarom/COLOURS hexarom/lispsrc/* make-ssd.py basic.py
	$(SSD) $@ HEXAROM R.HEXAROM=hexarom/HEXAROM,8000 MAP=hexarom/MAP,8000 HEXES=hexarom/HEXES,A000 COLOURS=hexarom/COLOURS,A780 \
	$(foreach f,$(HEXAS),$(f)=hexarom/lispsrc/$(f),0)

lisp/build/LISP600:	FORCE
	$(MAKE) -C lisp

mathram/build/MATHRAM:	FORCE
	$(MAKE) -C mathram

gameram/build/GAMERAM:	FORCE
	$(MAKE) -C gameram

FORCE:

.PHONY:	discs FORCE
.DELETE_ON_ERROR:
