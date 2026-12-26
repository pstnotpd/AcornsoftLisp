   10 REM A turning cube in assembler, with MATHRAM
   20 MODE 4
   30 GCOL 3,1
   40 VDU 23,1,0;0;0;0;
   50 DIM block 40,code 500
   60 osbyte=&FFF4:osword=&FFF1
   70 table=&70:item=&72
   80 FOR pass=0 TO 2 STEP 2
   90 P%=code
  100 [OPT pass
  110 .start
  120 \ Make the matrices
  130 LDA #0:STA cube
  140 LDX #corners MOD 256:LDY #corners DIV 256
  150 JSR make:STA cube
  160 LDX #edges MOD 256:LDY #edges DIV 256
  170 JSR make:STA path
  180 LDX #sides MOD 256:LDY #sides DIV 256
  190 JSR make:STA faces
  200 LDA #8:STA block+7
  210 LDA #2:STA block+8
  220 LDA #16:JSR maths
  230 LDA block+4:STA picture
  240 \ Fill in the block for operation 33
  250 LDX #27
  260 .fill
  270 LDA spin,X:STA block,X
  280 DEX:CPX #3:BNE fill
  290 .turn
  300 LDA #33:JSR call
  310 BNE stop \ ESCAPE
  320 \ Go on until a key is pressed
  330 LDX #0:LDY #0
  340 LDA #129:JSR osbyte
  350 BCS turn
  360 .stop
  370 \ Free all four matrices
  380 LDA cube:STA block+4
  390 LDA #17:JMP maths
  400 \
  410 \ Make a matrix from the table at X and Y
  420 .make
  430 STX table:STY table+1
  440 LDY #0:LDA (table),Y:STA block+7
  450 INY:LDA (table),Y:STA block+8
  460 INY:LDA (table),Y:STA block+12
  470 LDA #16:JSR maths
  480 LDA #3:STA item
  490 LDA #1:STA block+9
  500 LDA #0:STA block+7:STA block+8
  510 .number
  520 LDY item:INC item
  530 LDX #0
  540 LDA (table),Y:STA block+10
  550 BPL positive
  560 DEX
  570 .positive
  580 STX block+11
  590 LDA #21:JSR maths
  600 \ The next column, or the next row
  610 INC block+8
  620 LDY #1:LDA (table),Y
  630 CMP block+8:BNE number
  640 LDA #0:STA block+8
  650 INC block+7
  660 TAY:LDA (table),Y
  670 CMP block+7:BNE number
  680 LDA block+4
  690 RTS
  700 \
  710 \ Call MATHRAM with the operation in A
  720 .maths
  730 JSR call:BNE wrong
  740 RTS
  750 .call
  760 STA block+2
  770 LDA #40:STA block:STA block+1
  780 LDA #255:STA block+3
  790 LDX #block MOD 256:LDY #block DIV 256
  800 LDA #179:JSR osword
  810 LDA block+3
  820 RTS
  830 .wrong
  840 CMP #255:BEQ absent
  850 STA failed+1 \ the status becomes ERR
  860 LDA cube:BEQ failed
  870 STA block+4 \ free what has been made
  880 LDA #17:JSR call
  890 .failed
  900 BRK:EQUB 0
  910 EQUS "MATHRAM error":EQUB 0
  920 .absent
  930 BRK:EQUB 255
  940 EQUS "No MATHRAM":EQUB 0
  950 \
  960 \ Tables of rows, columns, power of ten, numbers
  970 .corners
  980 EQUB 8:EQUB 3:EQUB 2
  990 OPT FNbytes(24)
 1000 .edges
 1010 EQUB 12:EQUB 4:EQUB 0
 1020 OPT FNbytes(48)
 1030 .sides
 1040 EQUB 6:EQUB 3:EQUB 0
 1050 OPT FNbytes(18)
 1060 \
 1070 \ The block for operation 33, from byte 0
 1080 .spin
 1090 EQUD 0
 1100 .cube
 1110 EQUB 0:EQUB 0
 1120 .path
 1130 EQUB 0
 1140 .faces
 1150 EQUB 0:EQUB 0:EQUB 0
 1160 EQUW 640:EQUW 512 \ the middle
 1170 .picture
 1180 EQUB 0
 1190 EQUW 0:EQUW 20:EQUW 20 \ the first angles
 1200 EQUW 0:EQUW 4:EQUW 2 \ added each time
 1210 EQUB 5 \ pictures in a call
 1220 ]
 1230 RESTORE
 1240 NEXT
 1250 CALL start
 1260 END
 1270 REM The corners, in hundreds
 1280 DATA -2,-2,-2, 2,-2,-2, 2,2,-2, -2,2,-2
 1290 DATA -2,-2,2, 2,-2,2, 2,2,2, -2,2,2
 1300 REM The edges: two corners and two sides
 1310 DATA 1,2,1,3, 2,3,1,6, 3,4,1,4, 4,1,1,5
 1320 DATA 1,5,3,5, 5,6,2,3, 6,7,2,6, 7,8,2,4
 1330 DATA 8,5,2,5, 2,6,3,6, 3,7,4,6, 4,8,4,5
 1340 REM The sides: the way they face
 1350 DATA 0,0,-1, 0,0,1, 0,-1,0, 0,1,0
 1360 DATA -1,0,0, 1,0,0
 1370 :
 1380 REM Put n bytes from DATA in the code
 1390 DEF FNbytes(n)
 1400 LOCAL i,b
 1410 FOR i=1 TO n
 1420 READ b:?P%=b:P%=P%+1
 1430 NEXT
 1440 =pass
