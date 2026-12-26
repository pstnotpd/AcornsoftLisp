   10 REM Solve 2x+y=3 and x+3y=5 with MATHRAM
   20 DIM block 40
   30 a=FNmatrix(2,2)
   40 b=FNmatrix(2,1)
   50 block?4=a:block?5=b:block?6=0
   60 PROCcall(28)
   70 c=block?6
   80 PRINT "x = ";FNelement(c,0,0)
   90 PRINT "y = ";FNelement(c,1,0)
  100 block?4=a:PROCcall(17)
  110 END
  120 REM The numbers of the two matrices
  130 DATA 2,1,1,3
  140 DATA 3,5
  150 :
  160 REM Call operation op
  170 DEF PROCcall(op)
  180 block?0=40:block?1=40
  190 block?2=op:block?3=255
  200 A%=179:X%=block:Y%=block DIV 256
  210 CALL &FFF1
  220 IF block?3=255 PRINT "No MATHRAM":END
  230 IF block?3 PRINT "Error ";block?3:END
  240 ENDPROC
  250 :
  260 REM Make a matrix, and fill it from DATA
  270 DEF FNmatrix(rows,cols)
  280 LOCAL m,r,c,n$
  290 block?7=rows:block?8=cols:PROCcall(16)
  300 m=block?4
  310 FOR r=0 TO rows-1:FOR c=0 TO cols-1
  320 READ n$
  330 block?4=m:block?7=r:block?8=c
  340 block?9=LEN n$:$(block+10)=n$
  350 PROCcall(36)
  360 NEXT:NEXT
  370 =m
  380 :
  390 REM An element as text
  400 DEF FNelement(m,r,c)
  410 block?4=m:block?7=r:block?8=c
  420 PROCcall(22)
  430 block?(10+block?9)=13
  440 =$(block+10)
