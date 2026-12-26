   10 REM A bouncing ball, with GAMERAM
   20 DIM block 40
   30 MODE 5
   40 ON ERROR PROCcall(4):REPORT:PRINT:END
   50 REM Shape 1: 16 rows of 8 pixels
   60 block?4=1
   70 FOR i=5 TO 20:READ n:block?i=n:NEXT
   80 PROCcall(2)
   90 VDU 23,1,0;0;0;0;
  100 PROCcall(1)
  110 x=72:y=120:dx=1:dy=2
  120 REPEAT
  130 REM Turn round at the edges
  140 IF x+8*dx<0 OR x+8*dx>152 dx=-dx
  150 IF y+8*dy<0 OR y+8*dy>240 dy=-dy
  160 REM One thing, 8 pictures
  170 block?4=1:block?5=8:block?6=0
  180 block?7=x:block?8=y
  190 block?9=dx:block?10=dy
  200 block?11=1:block?12=0
  210 block?13=2:block?14=0
  220 PROCcall(3)
  230 REM The ball moves while BASIC goes on
  240 x=x+8*dx:y=y+8*dy
  250 UNTIL INKEY(-99)
  260 PROCcall(4)
  270 END
  280 DATA 0,60,126,126,126,255,255,255
  290 DATA 255,255,255,126,126,126,60,0
  300 :
  310 DEF PROCcall(op)
  320 block?0=40:block?1=7
  330 block?2=op:block?3=255
  340 A%=180:X%=block:Y%=block DIV 256
  350 CALL &FFF1
  360 IF block?3=255 PRINT "No GAMERAM":END
  370 IF block?3 PRINT "Error ";block?3:END
  380 ENDPROC
