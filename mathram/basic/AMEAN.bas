   10 REM The mean of numbers, in assembler, with MATHRAM
   20 DIM block 40,code 400
   30 osnewl=&FFE7:oswrch=&FFEE:osword=&FFF1
   40 FOR pass=0 TO 2 STEP 2
   50 P%=code
   60 [OPT pass
   70 .start
   80 \ Begin with a total and a count of 0
   90 LDA #0:LDX #6
  100 .clear
  110 STA total,X:DEX:BPL clear
  120 .next
  130 LDA #ASC"?":JSR oswrch
  140 \ Read a line into the block, from byte 10
  150 LDX #line MOD 256:LDY #line DIV 256
  160 LDA #0:JSR osword
  170 BCS done \ ESCAPE
  180 CPY #0:BNE typed
  190 .done
  200 RTS
  210 .typed
  220 \ Turn the text into a number
  230 STY block+9
  240 LDA #0:STA block+4
  250 LDA #36:JSR maths
  260 \ Move it to byte 9, as the second number
  270 LDX #0
  280 .move
  290 LDA block+10,X:STA block+9,X
  300 INX:CPX #5:BNE move
  310 \ Add it to the total
  320 JSR first
  330 LDA #1:JSR maths
  340 LDX #4
  350 .keep
  360 LDA block+4,X:STA total,X
  370 DEX:BPL keep
  380 \ Count it, and make the count a 5-byte number
  390 INC count:BNE counted
  400 INC count+1
  410 .counted
  420 LDA count:STA block+4
  430 LDA count+1:STA block+5
  440 LDA #5:JSR maths
  450 \ Divide the total by it
  460 LDX #4
  470 .second
  480 LDA block+4,X:STA block+9,X
  490 DEX:BPL second
  500 JSR first
  510 LDA #4:JSR maths
  520 JSR show
  530 JMP next
  540 \
  550 \ Make the total the first number
  560 .first
  570 LDX #4
  580 .copy
  590 LDA total,X:STA block+4,X
  600 DEX:BPL copy
  610 RTS
  620 \
  630 \ Print the number at byte 4
  640 .show
  650 LDX #4
  660 .shift
  670 LDA block+4,X:STA block+10,X
  680 DEX:BPL shift
  690 LDA #1:STA block+7:STA block+8
  700 LDA #16:JSR maths \ make a matrix
  710 LDA #1:STA block+9
  720 LDA #0:STA block+7:STA block+8
  730 LDA #19:JSR maths \ put the number in
  740 LDA #22:JSR maths \ get it as text
  750 LDA #17:JSR maths \ free the matrix
  760 LDX #0
  770 .print
  780 LDA block+10,X:JSR oswrch
  790 INX:CPX block+9:BNE print
  800 JMP osnewl
  810 \
  820 \ Call MATHRAM with the operation in A
  830 .maths
  840 STA block+2
  850 LDA #40:STA block:STA block+1
  860 LDA #255:STA block+3
  870 LDX #block MOD 256:LDY #block DIV 256
  880 LDA #179:JSR osword
  890 LDA block+3:BNE wrong
  900 RTS
  910 .wrong
  920 CMP #255:BEQ absent
  930 STA failed+1 \ the status becomes ERR
  940 .failed
  950 BRK:EQUB 0
  960 EQUS "Wrong number":EQUB 0
  970 .absent
  980 BRK:EQUB 255
  990 EQUS "No MATHRAM":EQUB 0
 1000 \
 1010 .total
 1020 EQUD 0:EQUB 0
 1030 .count
 1040 EQUW 0
 1050 \ For OSWORD 0, the address, length and characters
 1060 .line
 1070 EQUW block+10
 1080 EQUB 28:EQUB 32:EQUB 126
 1090 ]
 1100 NEXT
 1110 CALL start
