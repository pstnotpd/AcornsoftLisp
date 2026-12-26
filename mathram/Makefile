# Build MATHRAM, the program for sideways RAM.  Everything made goes in $(BUILD);
# nothing outside this folder is needed.
#
#   make                  makes $(BUILD)/MATHRAM and its symbols, MATHRAM.sym
#   make BUILD=folder     puts the results in another folder
#   make clean            removes $(BUILD)

BUILD=	build

$(BUILD)/MATHRAM:	maths.a matrix.a shape.a func.a text.a
	mkdir -p $(BUILD)
	acme -l $@.sym -o $@ maths.a

clean:
	rm -rf $(BUILD)

.PHONY:	clean
.DELETE_ON_ERROR:
