"""Turn the text of a BBC BASIC program into the form that SAVE writes, for CHAIN.

Handles what the programs in this repository use. Line numbers after GOTO,
GOSUB, THEN, ELSE and RESTORE need a special form, and are refused.
"""
import re

# name, token, flags: C not before a letter or digit; M, S the middle or start
# of a statement follows; F a name follows; R the rest of the line is not
# tokenised; L a line number may follow; P add &40 at the start of a statement
KEYWORDS = """AND 80,ABS 94,ACS 95,ADVAL 96,ASC 97,ASN 98,ATN 99,AUTO C6 L,
BGET 9A C,BPUT D5 MC,COLOUR FB M,CALL D6 M,CHAIN D7 M,CHR$ BD,CLEAR D8 C,
CLOSE D9 MC,CLG DA C,CLS DB C,COS 9B,COUNT 9C C,DATA DC R,DEG 9D,DEF DD,
DELETE C7 L,DIV 81,DIM DE M,DRAW DF M,ENDPROC E1 C,END E0 C,ENVELOPE E2 M,
EVAL A0,ELSE 8B LS,ERROR 85 S,ERL 9E C,ERR 9F C,EOF C5 C,EOR 82,EXP A1,
EXT A2 C,FOR E3 M,FALSE A3 C,FN A4 F,GOTO E5 LM,GET$ BE,GET A5,GOSUB E4 LM,
GCOL E6 M,HIMEM 93 PMC,INPUT E8 M,IF E7 M,INKEY$ BF,INKEY A6,INT A8,INSTR( A7,
LIST C9 L,LINE 86,LOAD C8 M,LOMEM 92 PMC,LOCAL EA M,LEFT$( C0,LEN A9,LET E9 S,
LOG AB,LN AA,MID$( C1,MODE EB M,MOD 83,MOVE EC M,NEXT ED M,NEW CA C,NOT AC,
OLD CB C,ON EE M,OFF 87,OR 84,OPENIN 8E,OPENOUT AE,OPENUP AD,OSCLI FF M,
PRINT F1 M,PAGE 90 PMC,PTR 8F PMC,PI AF C,PLOT F0 M,POINT( B0,PROC F2 FM,
POS B1 C,RETURN F8 C,REPEAT F5,REPORT F6 C,READ F3 M,REM F4 R,RUN F9 C,
RAD B2,RESTORE F7 LM,RIGHT$( C2,RND B3 C,RENUMBER CC L,STEP 88,SAVE CD M,
SGN B4,SIN B5,SQR B6,SPC 89,STR$ C3,STRING$( C4,SOUND D4 M,STOP FA C,TAN B7,
THEN 8C LS,TO B8,TAB( 8A,TRACE FC LM,TIME 91 PMC,TRUE B9 C,UNTIL FD M,USR BA,
VDU EF M,VAL BB,VPOS BC C,WIDTH FE M"""
TABLE = [(k[0], int(k[1], 16), k[2] if len(k) > 2 else "")
         for k in (entry.split() for entry in KEYWORDS.replace("\n", "").split(","))]


def tokenise_line(text):
    out = bytearray()
    start = True  # at the start of a statement
    i = 0
    while i < len(text):
        c = text[i]
        if c == '"':
            end = text.find('"', i + 1) + 1 or len(text)
        elif c == "&":
            end = re.compile("&[0-9A-F]*").match(text, i).end()
        else:
            end = 0
        if end:
            out += text[i:end].encode("ascii")
            i, start = end, False
            continue
        for name, token, flags in TABLE:
            after = text[i + len(name):]
            if text.startswith(name, i) and not ("C" in flags and re.match("[A-Za-z0-9_]", after)):
                break
        else:
            if re.match("[A-Za-z_]", c):
                name = re.compile("[A-Za-z0-9_]+").match(text, i).group()
                start = False
            else:
                name = c
                start = c == ":" or (start and c in " *")
            out += name.encode("ascii")
            i += len(name)
            continue
        out.append(token + 0x40 if "P" in flags and start else token)
        i += len(name)
        if "L" in flags and re.match(" *[0-9]", after):
            raise ValueError(f"line number after {name}: {text}")
        if "R" in flags:
            return bytes(out) + after.encode("ascii")
        if "F" in flags:
            name = re.match("[A-Za-z0-9_]*", after).group()
            out += name.encode("ascii")
            i += len(name)
        start = False if "M" in flags else "S" in flags or start
    return bytes(out)


def tokenise(source):
    program = bytearray()
    for line in source.splitlines():
        number, text = re.match(r" *(\d+)(.*)", line).groups()
        body = tokenise_line(text)
        program += bytes([13, int(number) >> 8, int(number) & 255, len(body) + 4]) + body
    return bytes(program) + b"\r\xff"
