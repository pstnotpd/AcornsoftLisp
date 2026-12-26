   10 REM Square roots in assembler, with MATHRAM
   20 DIM block 40,code 250
   30 osnewl=&FFE7:oswrch=&FFEE:osword=&FFF1
   40 FOR pass=0 TO 2 STEP 2
   50 P%=code
   60 [OPT pass
   70 .start
   80 LDA #ASC"?":JSR oswrch
   90 \ Read a line into the block, from byte 10
  100 LDX #line MOD 256:LDY #line DIV 256
  110 LDA #0:JSR osword
  120 BCS done \ ESCAPE
  130 CPY #0:BEQ done \ nothing typed
  140 \ Turn the text into a number
  150 STY block+9
  160 LDA #0:STA block+4
  170 LDA #36:JSR maths
  180 \ Take its square root, function 4
  190 LDA #4:STA block+9
  200 LDA #37:JSR maths
  210 \ Make a matrix of 1 row and 1 column
  220 LDA #1:STA block+7:STA block+8
  230 LDA #16:JSR maths
  240 \ Put the number in, and get it as text
  250 LDA #1:STA block+9
  260 LDA #0:STA block+7:STA block+8
  270 LDA #19:JSR maths
  280 LDA #22:JSR maths
  290 \ Free the matrix
  300 LDA #17:JSR maths
  310 \ Print the text
  320 LDX #0
  330 .print
  340 LDA block+10,X:JSR oswrch
  350 INX:CPX block+9:BNE print
  360 JSR osnewl
  370 JMP start
  380 .done
  390 RTS
  400 \
  410 \ Call MATHRAM with the operation in A
  420 .maths
  430 STA block+2
  440 LDA #40:STA block:STA block+1
  450 LDA #255:STA block+3
  460 LDX #block MOD 256:LDY #block DIV 256
  470 LDA #179:JSR osword
  480 LDA block+3:BNE wrong
  490 RTS
  500 .wrong
  510 CMP #255:BEQ absent
  520 STA failed+1 \ the status becomes ERR
  530 .failed
  540 BRK:EQUB 0
  550 EQUS "No square root":EQUB 0
  560 .absent
  570 BRK:EQUB 255
  580 EQUS "No MATHRAM":EQUB 0
  590 \
  600 \ For OSWORD 0, the address, length and characters
  610 .line
  620 EQUW block+10
  630 EQUB 28:EQUB 32:EQUB 126
  640 ]
  650 NEXT
  660 CALL start
