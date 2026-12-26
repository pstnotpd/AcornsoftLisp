   10 REM A triangle that turns, with MATHRAM
   20 DIM block 40
   30 MODE 4
   40 GCOL 3,1
   50 REM The shape: 3 corners, 400 from the middle
   60 block?6=0:block?7=3
   70 block!10=400:PROCcall(32)
   80 s=block?6
   90 REM The picture: 3 rows and 2 columns
  100 block?7=3:block?8=2:PROCcall(16)
  110 p=block?4
  120 REM Draw it 120 times, 3 degrees further each time
  130 FOR i=0 TO 36 STEP 4:block!i=0:NEXT
  140 block?4=s:block?14=p
  150 block!10=640+512*65536
  160 block!21=3:block?27=120
  170 PROCcall(33)
  180 block?4=s:PROCcall(17)
  190 END
  200 :
  210 DEF PROCcall(op)
  220 block?0=40:block?1=40
  230 block?2=op:block?3=255
  240 A%=179:X%=block:Y%=block DIV 256
  250 CALL &FFF1
  260 IF block?3=255 PRINT "No MATHRAM":END
  270 IF block?3 PRINT "Error ";block?3:END
  280 ENDPROC
