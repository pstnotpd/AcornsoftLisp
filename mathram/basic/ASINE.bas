   10 REM A sine curve in assembler, with MATHRAM
   20 MODE 4
   30 DIM block 40,code 250
   40 oswrch=&FFEE:osword=&FFF1
   50 FOR pass=0 TO 2 STEP 2
   60 P%=code
   70 [OPT pass
   80 .start
   90 LDA #0
  100 STA angle:STA angle+1
  110 STA x:STA x+1
  120 LDA #4:STA plot \ move to the first point
  130 .next
  140 \ The angle, in tenths of a degree
  150 LDA angle:STA block+10
  160 LDA angle+1:STA block+11
  170 LDA #255:STA block+12 \ times 10 to the power -1
  180 \ Multiply the sine by 400
  190 LDA #400 MOD 256:STA block+13
  200 LDA #400 DIV 256:STA block+14
  210 LDA #0:STA block+4
  220 STA block+9 \ function 0 is the sine
  230 LDA #35:JSR maths
  240 \ Add 512, for the middle of the screen
  250 CLC
  260 LDA block+11:ADC #2:STA block+11
  270 \ PLOT plot,x,y
  280 LDA #25:JSR oswrch
  290 LDA plot:JSR oswrch
  300 LDA x:JSR oswrch
  310 LDA x+1:JSR oswrch
  320 LDA block+10:JSR oswrch
  330 LDA block+11:JSR oswrch
  340 LDA #5:STA plot \ draw from now on
  350 \ The next angle is 4.5 degrees further
  360 CLC
  370 LDA angle:ADC #45:STA angle
  380 BCC across
  390 INC angle+1
  400 .across
  410 CLC
  420 LDA x:ADC #8:STA x
  430 BCC next
  440 INC x+1
  450 LDA x+1:CMP #5:BNE next \ up to 1280
  460 RTS
  470 \
  480 \ Call MATHRAM with the operation in A
  490 .maths
  500 STA block+2
  510 LDA #40:STA block:STA block+1
  520 LDA #255:STA block+3
  530 LDX #block MOD 256:LDY #block DIV 256
  540 LDA #179:JSR osword
  550 LDA block+3:BNE wrong
  560 RTS
  570 .wrong
  580 CMP #255:BEQ absent
  590 STA failed+1 \ the status becomes ERR
  600 .failed
  610 BRK:EQUB 0
  620 EQUS "MATHRAM error":EQUB 0
  630 .absent
  640 BRK:EQUB 255
  650 EQUS "No MATHRAM":EQUB 0
  660 \
  670 .angle
  680 EQUW 0
  690 .x
  700 EQUW 0
  710 .plot
  720 EQUB 0
  730 ]
  740 NEXT
  750 CALL start
