# Build the LISP 6.00 ROM.  Everything made goes in $(BUILD); nothing outside this folder is needed.
#
#   make                      makes $(BUILD)/LISP600, and LISP600lc with lower-case names
#   make BUILD=folder         puts the results in another folder
#   make MAKEIMAGE=command    runs INIT with another emulator; see IMAGE below
#   make clean                removes $(BUILD)

BUILD=	build
B=	$(BUILD)
CFLAGS=	-Wall -g -O3

all:	$(B)/LISP600 $(B)/LISP600lc

$(B)/LISP600:	$(B)/tlisp $(B)/IMAGE $(B)/reltab.bin $(B)/combine
	$(B)/combine -i a600 -r b800 $(B)/tlisp $(B)/IMAGE $(B)/reltab.bin >$@

$(B)/LISP600lc:	$(B)/LISP600 $(B)/convert-to-lc
	$(B)/convert-to-lc <$(B)/LISP600 >$@

$(B)/tlisp:	lisp*.a | $(B)/vdfs
	acme -DLISVAL='$$8000' -r $(B)/tlisp.rep -l $(B)/tlisp.sym -o $@ lisp.a

$(B)/tlisphigh:	lisp*.a | $(B)/vdfs
	acme -DLISVAL='$$8100' -o $@ lisp.a

# IMAGE is what LISP saves after reading init.lsp, so it is made by running
# LISP on a BBC computer or emulator.  There are three ways:
# - with the run-bbc program, which is the default;
# - with MAKEIMAGE, a command that is given a ROM and a folder.  It must run
#   the ROM without a second processor, with the folder as its disc, and do
#   (* 'EXEC! INIT), which saves IMAGE in the folder;
# - by hand: "make bootstrap", then do the same with $(BUILD)/bootstrap.rom and
#   $(BUILD)/vdfs/INIT, put IMAGE in $(BUILD), and run make again.
# Ignore the error about (* 'EXIT).

$(B)/IMAGE:	$(B)/bootstrap.rom $(B)/vdfs/INIT
	rm -f $(B)/vdfs/IMAGE
ifdef MAKEIMAGE
	$(MAKEIMAGE) $(B)/bootstrap.rom $(B)/vdfs
else
	cd $(B)/vdfs && run-bbc -c -i $(CURDIR)/init.lsp ../tlisp
endif
	cp $(B)/vdfs/IMAGE $@

bootstrap:	$(B)/bootstrap.rom $(B)/vdfs/INIT

# LISP with only the image that is in the assembler source
$(B)/bootstrap.rom:	$(B)/tlisp $(B)/reltab.bin $(B)/combine
	dd if=$(B)/tlisp of=$(B)/image0 bs=1 skip=9728 2>/dev/null
	$(B)/combine -i a600 -r b800 $(B)/tlisp $(B)/image0 $(B)/reltab.bin >$@

$(B)/vdfs/INIT:	init.lsp | $(B)/vdfs
	tr '\012a-z' '\015A-Z' <init.lsp >$@

$(B)/reltab.bin:	$(B)/tlisp $(B)/tlisphigh $(B)/build-reltab
	$(B)/build-reltab -b -e a400 -h d600 $(B)/tlisp $(B)/tlisphigh >$@

$(B)/reltab.asm:	$(B)/tlisp $(B)/tlisphigh $(B)/build-reltab
	$(B)/build-reltab -a -e a400 -h d600 $(B)/tlisp $(B)/tlisphigh >$@

$(B)/build-reltab $(B)/combine $(B)/convert-to-lc:	$(B)/%:	%.c | $(B)/vdfs
	$(CC) $(CFLAGS) -o $@ $<

$(B)/vdfs:
	mkdir -p $@

clean:
	rm -rf $(BUILD)

.PHONY:	all bootstrap clean
.DELETE_ON_ERROR:
