   10 REM Matrices in assembler, with MATHRAM
   20 DIM block 40,code 600
   30 osnewl=&FFE7:oswrch=&FFEE:osword=&FFF1
   40 table=&70:item=&72:row=&73:col=&74
   50 FOR pass=0 TO 2 STEP 2
   60 P%=code
   70 [OPT pass
   80 .start
   90 LDA #0:STA a
  100 \ Make A and B from the tables
  110 LDX #left MOD 256:LDY #left DIV 256
  120 JSR make:STA a
  130 LDX #right MOD 256:LDY #right DIV 256
  140 JSR make:STA b
  150 LDX #text1 MOD 256:LDY #text1 DIV 256
  160 LDA a:JSR show
  170 \ The inverse of A, solving with B=0
  180 LDA #0:STA block+5
  190 LDA #28:JSR new
  200 LDX #text2 MOD 256:LDY #text2 DIV 256
  210 JSR show
  220 \ Solve A times X = B
  230 LDA b:STA block+5
  240 LDA #28:JSR new:STA x
  250 LDX #text3 MOD 256:LDY #text3 DIV 256
  260 JSR show
  270 \ Multiply A by X, which should give B
  280 LDA x:STA block+5
  290 LDA #23:JSR new
  300 LDX #text4 MOD 256:LDY #text4 DIV 256
  310 JSR show
  320 \ Free A, and all that were made after it
  330 LDA a:STA block+4
  340 LDA #17:JMP maths
  350 \
  360 \ Operation A on matrix a, with a new matrix
  370 \ for the answer. Its number is returned in A
  380 .new
  390 LDX a:STX block+4
  400 LDX #0:STX block+6
  410 JSR maths
  420 LDA block+6
  430 RTS
  440 \
  450 \ Print the text at X and Y, and matrix A
  460 .show
  470 STA block+4
  480 STX table:STY table+1
  490 LDY #0
  500 .letter
  510 LDA (table),Y:BEQ size
  520 JSR oswrch:INY:BNE letter
  530 .size
  540 JSR osnewl
  550 LDA #18:JSR maths \ rows and columns
  560 LDA block+7:STA rows
  570 LDA block+8:STA cols
  580 LDA #0:STA row
  590 .line
  600 LDA #0:STA col
  610 .element
  620 LDA row:STA block+7
  630 LDA col:STA block+8
  640 LDA #22:JSR maths \ get it as text
  650 \ Spaces up to a width of 13
  660 LDX block+9
  670 .space
  680 LDA #32:JSR oswrch
  690 INX:CPX #13:BCC space
  700 LDX #0
  710 .print
  720 LDA block+10,X:JSR oswrch
  730 INX:CPX block+9:BNE print
  740 INC col:LDA col
  750 CMP cols:BNE element
  760 JSR osnewl
  770 INC row:LDA row
  780 CMP rows:BNE line
  790 JMP osnewl
  800 \
  810 \ Make a matrix from the table at X and Y
  820 .make
  830 STX table:STY table+1
  840 LDY #0:LDA (table),Y:STA block+7
  850 INY:LDA (table),Y:STA block+8
  860 LDA #16:JSR maths
  870 LDA #2:STA item
  880 LDA #1:STA block+9
  890 LDA #0:STA block+7:STA block+8
  900 STA block+12 \ no power of ten
  910 .number
  920 LDY item:INC item
  930 LDX #0
  940 LDA (table),Y:STA block+10
  950 BPL positive
  960 DEX
  970 .positive
  980 STX block+11
  990 LDA #21:JSR maths
 1000 \ The next column, or the next row
 1010 INC block+8
 1020 LDY #1:LDA (table),Y
 1030 CMP block+8:BNE number
 1040 LDA #0:STA block+8
 1050 INC block+7
 1060 TAY:LDA (table),Y
 1070 CMP block+7:BNE number
 1080 LDA block+4
 1090 RTS
 1100 \
 1110 \ Call MATHRAM with the operation in A
 1120 .maths
 1130 JSR call:BNE wrong
 1140 RTS
 1150 .call
 1160 STA block+2
 1170 LDA #40:STA block:STA block+1
 1180 LDA #255:STA block+3
 1190 LDX #block MOD 256:LDY #block DIV 256
 1200 LDA #179:JSR osword
 1210 LDA block+3
 1220 RTS
 1230 .wrong
 1240 CMP #255:BEQ absent
 1250 STA failed+1 \ the status becomes ERR
 1260 LDA a:BEQ failed
 1270 STA block+4 \ free what has been made
 1280 LDA #17:JSR call
 1290 .failed
 1300 BRK:EQUB 0
 1310 EQUS "MATHRAM error":EQUB 0
 1320 .absent
 1330 BRK:EQUB 255
 1340 EQUS "No MATHRAM":EQUB 0
 1350 \
 1360 .a
 1370 EQUB 0
 1380 .b
 1390 EQUB 0
 1400 .x
 1410 EQUB 0
 1420 .rows
 1430 EQUB 0
 1440 .cols
 1450 EQUB 0
 1460 .text1
 1470 EQUS "A":EQUB 0
 1480 .text2
 1490 EQUS "Inverse of A":EQUB 0
 1500 .text3
 1510 EQUS "X, where A times X = B":EQUB 0
 1520 .text4
 1530 EQUS "A times X":EQUB 0
 1540 \
 1550 \ Tables of rows, columns and numbers
 1560 .left
 1570 EQUB 3:EQUB 3
 1580 EQUB 2:EQUB 1:EQUB -1
 1590 EQUB -3:EQUB -1:EQUB 2
 1600 EQUB -2:EQUB 1:EQUB 2
 1610 .right
 1620 EQUB 3:EQUB 1
 1630 EQUB 8:EQUB -11:EQUB -3
 1640 ]
 1650 NEXT
 1660 CALL start
