# Build the disc images in doc.  Each needs only its own folder:
#
#   make                       makes all three
#   make doc/LISP600BOOK.ssd   LISP, the book's programs and the addendum's
#   make doc/COMPILER.ssd      LISP, the compiler and programs to try it with
#   make doc/MATHRAM.ssd       MATHRAM and the programs that need it
#   make doc/GAMERAM.ssd       GAMERAM and the programs that need it
#
# To build only a program, run make in its folder.  LISP needs an emulator:
# see lisp/Makefile.  MAKEIMAGE=command is passed on to it.

BOOK=	ADVENT ANIMALS ARITH BENCH BIG CODEGEN CUBE EDIT FILTER GRAPH \
	LETFINL MACROS PARSER PRETTY ROUTE SHAPES SORT UTILS CHANCE INLINE RESERVE SIEVE COMPILE CODE COMPDEM \
	MUNCH MUNCH2 BOING BOING5
COMP=	COMPILE CODE OPTIMIZ COMPDEM MACROS SHAPES BENCH
MATHS=	MATHS REALS MFUNCS TRIG LINEFIT MSHAPES DODECA
GAMES=	GLIDE MUNCHG MUNCHG2
MBASIC=	BSOLVE BSPIN AROOT AMEAN AMATRIX ASINE ACUBE
GBASIC=	BBALL

SSD=	python3 make-ssd.py

discs:	doc/LISP600BOOK.ssd doc/COMPILER.ssd doc/MATHRAM.ssd doc/GAMERAM.ssd

# On the disc LETFINAL is LETFINL, as DFS names have at most 7 characters
doc/LISP600BOOK.ssd:	lisp/build/LISP600 lisp/lispsrc/* make-ssd.py basic.py
	$(SSD) $@ "LISP 6.00" R.LISP600=lisp/build/LISP600 '!INDEX=lisp/lispsrc/!INDEX,0' \
	$(foreach f,$(BOOK),$(f)=lisp/lispsrc/$(f:LETFINL=LETFINAL),0)

# OPTIMIZE is OPTIMIZ on the disc, for the same reason
doc/COMPILER.ssd:	lisp/build/LISP600 lisp/lispsrc/* make-ssd.py basic.py
	$(SSD) $@ COMPILER R.LISP600=lisp/build/LISP600 \
	$(foreach f,$(COMP),$(f)=lisp/lispsrc/$(f:OPTIMIZ=OPTIMIZE),0)

doc/MATHRAM.ssd:	mathram/build/MATHRAM mathram/lispsrc/* mathram/basic/* make-ssd.py basic.py
	$(SSD) $@ MATHRAM R.MATHRAM=mathram/build/MATHRAM $(foreach f,$(MBASIC),$(f)=mathram/basic/$(f).bas) \
	$(foreach f,$(MATHS),$(f)=mathram/lispsrc/$(f),0)

doc/GAMERAM.ssd:	gameram/build/GAMERAM gameram/lispsrc/* gameram/basic/* make-ssd.py basic.py
	$(SSD) $@ GAMERAM R.GAMERAM=gameram/build/GAMERAM $(foreach f,$(GBASIC),$(f)=gameram/basic/$(f).bas) \
	$(foreach f,$(GAMES),$(f)=gameram/lispsrc/$(f),0)

lisp/build/LISP600:	FORCE
	$(MAKE) -C lisp

mathram/build/MATHRAM:	FORCE
	$(MAKE) -C mathram

gameram/build/GAMERAM:	FORCE
	$(MAKE) -C gameram

FORCE:

.PHONY:	discs FORCE
.DELETE_ON_ERROR:
