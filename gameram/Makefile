# Build GAMERAM, the program for sideways RAM.  Everything made goes in $(BUILD);
# nothing outside this folder is needed.
#
#   make                  makes $(BUILD)/GAMERAM and its symbols, GAMERAM.sym
#   make BUILD=folder     puts the results in another folder
#   make clean            removes $(BUILD)

BUILD=	build

$(BUILD)/GAMERAM:	games.a
	mkdir -p $(BUILD)
	acme -l $@.sym -o $@ games.a

clean:
	rm -rf $(BUILD)

.PHONY:	clean
.DELETE_ON_ERROR:
