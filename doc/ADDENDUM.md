# LISP on the BBC Microcomputer: addendum for LISP 5.10 and 6.00

## 23.13 New control structures with macros

The control structures of Acornsoft LISP are `COND`, `LOOP`, `UNTIL`, `WHILE`, `AND`, `OR` and `PROGN`. They are built into the system, and a program written in LISP cannot add new ones by defining functions. The reason is that a function always has its arguments evaluated before it starts, while a control structure has to decide for itself which of its arguments are evaluated, and when. `COND` must not evaluate the actions of a clause whose condition is `NIL`, and `LOOP` must evaluate its arguments over and over again.

LISP 5.10 adds the *macro*, which removes this limitation. A macro is defined much like a function, but it is handed its arguments unevaluated. Its job is not to compute an answer but to build an expression: LISP then evaluates that expression in place of the call. A macro therefore lets the programmer describe a new piece of notation in terms of the notation LISP already understands.

This section develops a small collection of macros, kept on the disc in the file `MACROS`, and then uses them in two short programs. Along the way it introduces the three other facilities that make macros convenient: the read macros `~`, `,` and `,@`; the function `GENSYM`; and comments in program files. The complete file can be loaded with

```lisp
(* 'EXEC! MACROS)
```

### The read macros

Most macros build expressions that look much like a piece of program with a few gaps filled in. Building such a list with `CONS` and `LIST` soon becomes tedious, so LISP 5.10 provides a shorthand, known as *quasiquote*. In LISP 5.10 a quasiquoted expression is introduced by the character `~`, since the BBC Microcomputer's keyboard has no backquote character. (In mode 7 the `~` appears on the screen as `÷`.)

An expression preceded by `~` is treated like a quoted one, except that any part of it preceded by a comma is evaluated and its value put in its place. A part preceded by `,@` must evaluate to a list, and the members of that list are put in its place. Thus, if `B` has the value `2` and `C` the value `(X Y)`,

```lisp
~(A ,B ,@C)
```

has the value `(A 2 X Y)`, while `'(A B C)` would simply give `(A B C)`.

The characters `~`, `,` and `,@` are *read macros*: the reader turns them into ordinary LISP lists as it reads. This can be seen by quoting such an expression:

```lisp
'~(A ,B ,@C)
```

gives

```lisp
(QUASIQUOTE (A (UNQUOTE B) (UNQUOTE-SPLICING C)))
```

in just the same way as `'X` is read as `(QUOTE X)`. `QUASIQUOTE` is defined in LISP, as part of the system, and it does the work of filling in the gaps. Because `,` now has this special meaning, an identifier containing a comma has to be written with a `!` before the comma, as with brackets and spaces.

### WHEN and UNLESS

`COND` is very general, but a great many uses of it are of one of two simple forms: "if this is true do these things", and "unless this is true do these things". The macros `WHEN` and `UNLESS` provide these directly:

```lisp
(DEFMACRO WHEN L
   ~(COND (,(CAR L) ,@(CDR L))))

(DEFMACRO UNLESS L
   ~(COND (,(CAR L) NIL) (T ,@(CDR L))))
```

`DEFMACRO` is used in the same way as `DEFUN`. Here the parameter is the single identifier `L`, and so, as with a function defined with a single identifier as its parameter, `L` is bound to the whole list of arguments. The difference is that for a macro the arguments are not evaluated, so `L` is bound to the expressions exactly as they were written in the call. When

```lisp
(WHEN (ATOM 'X) (PRINT 'X) 'ATOM)
```

is evaluated, `L` is bound to `((ATOM (QUOTE X)) (PRINT (QUOTE X)) (QUOTE ATOM))`. The body of `WHEN` uses `CAR` and `CDR` to separate the condition from the actions, and builds the expression

```lisp
(COND ((ATOM (QUOTE X)) (PRINT (QUOTE X)) (QUOTE ATOM)))
```

LISP then evaluates this, printing `X` and returning `ATOM`. Similarly `(UNLESS (ATOM 'X) 'LIST)` builds a `COND` whose first clause is chosen, and so returns `NIL`.

### Looking at expansions

The expression a macro builds is called its *expansion*. When developing macros it is very useful to be able to see an expansion without evaluating it. A macro is stored as a list starting with the identifier `MACRO`, as a function is stored as a list starting with `LAMBDA`:

```lisp
WHEN
```

gives

```lisp
(MACRO L (QUASIQUOTE (COND ((UNQUOTE (CAR L)) (UNQUOTE-SPLICING (CDR L))))))
```

If `MACRO` is replaced by `LAMBDA`, the result is a function that builds the expansion but does not evaluate it. `EXPAND` does just this:

```lisp
(DEFUN EXPAND (X (D))
   (SETQ D (CONS 'LAMBDA (CDR (EVAL (CAR X)))))
   (COND
      ((ATOM (CADR D)) (EVAL (CONS D (CDR X))))
      (T (APPLY D (CDR X)))))
```

The argument to `EXPAND` is a quoted macro call. If the macro has a single identifier as its parameter, the new function is applied directly to the arguments of the call, which it receives unevaluated, just as the macro would. Otherwise `APPLY` is used, because `APPLY` hands its arguments over without evaluating them. So

```lisp
(EXPAND '(WHEN (ATOM X) (PRINT X) 'ATOM))
```

gives

```lisp
(COND ((ATOM X) (PRINT X) (QUOTE ATOM)))
```

`EXPAND` is the macro writer's equivalent of trying a function out at the keyboard, and it will be used for each of the macros that follow.

### PUSH: a macro with a parameter list

Lists are often used as stacks, with new items added to the front. This needs an expression of the form `(SETQ STACK (CONS item STACK))`, and the macro `PUSH` shortens it to `(PUSH item STACK)`:

```lisp
(DEFMACRO PUSH (ITEM PLACE)
   ~(SETQ ,PLACE (CONS ,ITEM ,PLACE)))
```

This time the macro has a parameter list, just like an ordinary function. Each parameter is bound to one argument, but again the argument is not evaluated. After `(SETQ STACK NIL)`,

```lisp
(PUSH 'A STACK)
(PUSH 'B STACK)
```

return `(A)` and then `(B A)`, and

```lisp
(EXPAND '(PUSH 'C STACK))
```

shows what is happening:

```lisp
(SETQ STACK (CONS (QUOTE C) STACK))
```

`PUSH` could not have been written as a function. A function would be handed the *value* of `STACK`, a list, and would have no way of finding out which variable to change. The macro is handed the identifier `STACK` itself, and can build a `SETQ` that assigns to it.

### SWAP, and the need for GENSYM

The next macro exchanges the values of two variables. A first attempt might be

```lisp
(DEFMACRO BADSWAP (A B)
   ~((LAMBDA (TEMP) (SETQ ,A ,B) (SETQ ,B TEMP)) ,A))
```

The expansion uses a `LAMBDA` expression to make a local variable `TEMP`, which holds the first value while the second is copied over it. A `LAMBDA` expression can be used as the function in a call, and its parameters are bound to the values of the arguments, so `((LAMBDA (A B) (LIST B A)) 1 2)` gives `(2 1)`. After `(SETQ X 1)` and `(SETQ Y 2)`, `(BADSWAP X Y)` does indeed leave `X` as `2` and `Y` as `1`.

But now try

```lisp
(SETQ TEMP 3)
(BADSWAP TEMP X)
(LIST TEMP X)
```

The result is `(3 2)`: nothing has been swapped. The expansion is

```lisp
((LAMBDA (TEMP) (SETQ TEMP X) (SETQ X TEMP)) TEMP)
```

and inside it `TEMP` means the macro's private variable, not the user's. The first `SETQ` changes the private copy, the second copies it straight back to `X`, and when the `LAMBDA` finishes the user's `TEMP` reappears, unchanged. This problem is known as *variable capture*, and it can happen whenever an expansion introduces a variable of its own: sooner or later some program will happen to use the same name.

The cure is to use a name that no program can be using. The function `GENSYM` provides one: each call returns a new identifier, `G0001`, then `G0002` and so on, skipping any name that already has a value or properties. The correct `SWAP` asks `GENSYM` for a name each time it is expanded:

```lisp
(DEFMACRO SWAP (A B (G))
   (SETQ G (GENSYM))
   ~((LAMBDA (,G) (SETQ ,A ,B) (SETQ ,B ,G)) ,A))
```

The parameter written `(G)` is an optional one, defaulting to `NIL`. It is never supplied by the caller and serves only as a local variable of the macro, the same trick that `REVERSE` and `SPRINT` use. Now

```lisp
(EXPAND '(SWAP X Y))
```

gives an expansion such as

```lisp
((LAMBDA (G0002) (SETQ X Y) (SETQ Y G0002)) X)
```

and `(SWAP TEMP X)` works as it should, leaving `TEMP` and `X` exchanged. The exact name will depend on how many times `GENSYM` has been called before.

### FOR: counting loops

The final macro provides a counting loop of the kind found in BASIC:

```lisp
(FOR (I 1 10) (PRINT I))
```

should print the numbers 1 to 10. The variable, the starting value and the final value are grouped in a list, so that the actions that follow can be of any number. The macro therefore takes its arguments as a single list, and leaves most of the work to a function:

```lisp
(DEFMACRO FOR L
   (FOR-EXPANSION (CAAR L) (CADAR L) (CADDR (CAR L))
      (CDR L)))

(DEFUN FOR-EXPANSION (V FROM TO BODY (G))
   (SETQ G (GENSYM))
   ~((LAMBDA (,V ,G)
        (LOOP
           (UNTIL (GREATERP ,V ,G))
           ,@BODY
           (SETQ ,V (ADD1 ,V))))
     ,FROM ,TO))
```

There is nothing special about `FOR-EXPANSION`: it is an ordinary function that happens to return a piece of program. Splitting a macro like this is often useful, since the function can be tested on its own, and it keeps the macro itself short. (`(CADDR (CAR L))` is needed here because LISP provides combinations of `CAR` and `CDR` only up to three levels deep.)

The expansion is clearest when prettyprinted:

```lisp
(SPRINT (EXPAND '(FOR (I 1 3) (PRINT I))))
```

prints

```lisp
((LAMBDA
   (I G0001)
   (LOOP
      (UNTIL
         (GREATERP I G0001))
      (PRINT I)
      (SETQ I (ADD1 I))))
   1
   3)
```

The `LAMBDA` makes the loop variable local, so a `FOR` loop does not disturb any other variable called `I`. The final value is stored in a second variable, named by `GENSYM`, so that it is evaluated only once, however many times the loop goes round. Without `GENSYM` it would be tempting to call this variable `LIMIT`, and then a loop such as

```lisp
(SETQ LIMIT 5)
(FOR (K 1 (TIMES 2 LIMIT)) (PRINC K BLANK))
```

would go wrong, since any use of `LIMIT` inside the loop would see the macro's variable instead of the user's. With `GENSYM` it prints `1 2 3 4 5 6 7 8 9 10` as intended. When the loop finishes, `UNTIL` returns the value of its condition, so a `FOR` loop has the value `T`.

### Using the new control structures

With these macros available, many programs can be written more directly. The first example finds all the prime numbers up to a given limit, testing each number against the primes found so far:

```lisp
(DEFUN DIVIDES-ANY (N L) (COND
   ((NULL L) NIL)
   ((ZEROP (REMAINDER N (CAR L))) T)
   (T (DIVIDES-ANY N (CDR L)))))

(DEFUN PRIMES (N (FOUND))
   (FOR (I 2 N)
      (UNLESS (DIVIDES-ANY I FOUND)
         (PUSH I FOUND)))
   FOUND)
```

`(PRIMES 30)` gives `(29 23 19 17 13 11 7 5 3 2)`. Since `PUSH` adds to the front of the list, the largest prime comes first.

The second example prints a multiplication table, with one `FOR` loop inside another and `WHEN` used to line the columns up:

```lisp
(DEFUN TABLE (N)
   (FOR (I 1 N)
      (FOR (J 1 N)
         (WHEN (LESSP (TIMES I J) 10) (PRINC BLANK))
         (PRINC BLANK (TIMES I J)))
      (PRINT)))
```

`(TABLE 6)` prints

```
  1  2  3  4  5  6
  2  4  6  8 10 12
  3  6  9 12 15 18
  4  8 12 16 20 24
  5 10 15 20 25 30
  6 12 18 24 30 36
```

Each of the two loops has its own variable for its final value, generated by `GENSYM`, so the inner loop cannot interfere with the outer one.

### Points to remember

Macros are a powerful tool, but they differ from functions in several ways which it is as well to keep in mind.

- A macro is expanded every time a call to it is evaluated. The `FOR` loop in `TABLE` is expanded afresh each time the outer loop goes round. For most programs this does not matter, but in a loop where speed is important it may be better to write out the expansion by hand.
- A macro must be defined before any call to it is evaluated. It can, however, be defined after a function that uses it, since the call is only expanded when the function runs.
- A macro is not a function, and cannot be handed to `APPLY`, `MAP` or `MAPC`.
- The expansion is evaluated after the macro's own parameters have been unbound. This is why the user's variable called `L` in `(WHEN L …)` causes no confusion with the parameter `L` of `WHEN`. Variables that the expansion itself introduces, as in `SWAP` and `FOR`, are a different matter, and should be named by `GENSYM`.
- An identifier made by `GENSYM` is an ordinary identifier, and it can be typed in like any other. `GENSYM` only guarantees that the name was not in use at the moment it was generated.

### Comments in program files

The file `MACROS` on the disc contains the definitions above, together with lines such as

```lisp
; (PUSH item variable) adds item to the front of a list
```

In LISP 5.10 a semicolon starts a *comment*: the reader ignores it and everything after it up to the end of the line. Comments are not kept in memory, so they cost nothing once a file has been read in, and they make program files much easier to understand when they are looked at later. A semicolon inside an identifier, as in `A;B`, is an ordinary character, and `!;` can be used to put one at the start of an identifier.

### Suggestions for further work

- Write a macro `POP`, so that `(POP STACK)` removes the first item from the list in `STACK` and returns it. It will need a variable of its own, named with `GENSYM`, to hold the item while `STACK` is changed.
- Write a macro `DOLIST`, so that `(DOLIST (X '(A B C)) (PRINT X))` evaluates its actions once for each member of a list, with `X` bound to each member in turn.
- Extend `FOR` to accept an optional step, as in `(FOR (I 10 1 -1) (PRINT I))`, counting downwards when the step is negative.
- Rewrite some of the programs in the earlier sections of this chapter using `WHEN`, `UNLESS`, `PUSH` and `FOR`, and compare the results.

### The complete listing

```lisp
; MACROS - new control structures for LISP 5.10
; Needs LISP 5.10: macros, ~ , ,@ and comments

; EXPAND shows the expression a macro call builds
(DEFUN EXPAND (X (D))
   (SETQ D (CONS 'LAMBDA (CDR (EVAL (CAR X)))))
   (COND
      ((ATOM (CADR D)) (EVAL (CONS D (CDR X))))
      (T (APPLY D (CDR X)))))

; (WHEN test action ...) and (UNLESS test action ...)
(DEFMACRO WHEN L
   ~(COND (,(CAR L) ,@(CDR L))))

(DEFMACRO UNLESS L
   ~(COND (,(CAR L) NIL) (T ,@(CDR L))))

; (PUSH item variable) adds item to the front of a list
(DEFMACRO PUSH (ITEM PLACE)
   ~(SETQ ,PLACE (CONS ,ITEM ,PLACE)))

; (SWAP a b) exchanges the values of two variables
(DEFMACRO SWAP (A B (G))
   (SETQ G (GENSYM))
   ~((LAMBDA (,G) (SETQ ,A ,B) (SETQ ,B ,G)) ,A))

; (FOR (var from to) action ...) counts var from to
(DEFMACRO FOR L
   (FOR-EXPANSION (CAAR L) (CADAR L) (CADDR (CAR L))
      (CDR L)))

(DEFUN FOR-EXPANSION (V FROM TO BODY (G))
   (SETQ G (GENSYM))
   ~((LAMBDA (,V ,G)
        (LOOP
           (UNTIL (GREATERP ,V ,G))
           ,@BODY
           (SETQ ,V (ADD1 ,V))))
     ,FROM ,TO))

; Using them: prime numbers and a times table
(DEFUN DIVIDES-ANY (N L) (COND
   ((NULL L) NIL)
   ((ZEROP (REMAINDER N (CAR L))) T)
   (T (DIVIDES-ANY N (CDR L)))))

(DEFUN PRIMES (N (FOUND))
   (FOR (I 2 N)
      (UNLESS (DIVIDES-ANY I FOUND)
         (PUSH I FOUND)))
   FOUND)

(DEFUN TABLE (N)
   (FOR (I 1 N)
      (FOR (J 1 N)
         (WHEN (LESSP (TIMES I J) 10) (PRINC BLANK))
         (PRINC BLANK (TIMES I J)))
      (PRINT)))
```

## 23.14 Searching for names: FILTER

`(OBLIST)` lists every name that LISP knows about. Once some programs have been loaded this can run to well over a hundred names, and it is often more useful to ask a narrower question: which names begin with `CA`, which contain `AD`, which end in `RP`? This section develops a function `FILTER` which answers such questions:

```lisp
(FILTER 'CA '(CAR CDR CAAR CONS CADR) 'PREFIX)
```

should give `(CAR CAAR CADR)`, the members of the list whose names start with `CA`. The final argument, `PREFIX`, `INFIX` or `SUFFIX`, says whether the pattern must come at the start of a name, anywhere in it, or at its end. The definitions are in the file `FILTER` on the disc, and can be loaded with

```lisp
(* 'EXEC! FILTER)
```

### Names as lists of characters

LISP cannot look inside an identifier directly, but `EXPLODE` turns its name into a list of characters, so that `(EXPLODE 'CADR)` is `(C A D R)`. Each question about names then becomes a question about lists of characters. The simplest is whether one list starts with another:

```lisp
(DEFUN MATCH-PREFIX (L1 L2)
  (COND
    ((NULL L2) T)
    ((NULL L1) NIL)
    ((EQ (CAR L1) (CAR L2))
     (MATCH-PREFIX (CDR L1) (CDR L2)))
    (T NIL)))
```

`MATCH-PREFIX` returns `T` if `L2` is the start of `L1`. It works along both lists together. If it reaches the end of `L2` every character has matched, and the answer is `T`; if it reaches the end of `L1` first, or finds two characters that differ, the answer is `NIL`. Thus

```lisp
(MATCH-PREFIX '(C A R) '(C A))
```

gives `T`, but `(MATCH-PREFIX '(C A) '(C A R))` gives `NIL`. Note that the characters are compared with `EQ`, which is correct here because each character is an identifier, and there is only one identifier with any given name.

A pattern that may come anywhere in a name is found by trying it as a prefix at each position in turn:

```lisp
(DEFUN MATCH-INFIX (L1 L2)
  (COND
    ((NULL L2) NIL)
    ((MATCH-PREFIX L2 L1) T)
    (T (MATCH-INFIX L1 (CDR L2)))))
```

Here `L1` is the pattern and `L2` the name, so `(MATCH-INFIX '(A D) '(C A D R))` gives `T`. Care is needed, because this is the opposite way round to `MATCH-PREFIX`, which takes the name first. Mixing conventions like this is an easy way to introduce errors, and it would be better style to choose one order and keep to it. It has been left as it is here so that the listings match the file on the disc.

A pattern at the end of a name is found in a similar way. Each tail of the name, `(C A D R)`, `(A D R)`, `(D R)` and so on, is compared with the whole pattern:

```lisp
(DEFUN MATCH-SUFFIX (L1 L2)
  (COND
    ((NULL L2) NIL)
    ((EQUAL-LISTS L1 L2) T)
    (T (MATCH-SUFFIX L1 (CDR L2)))))

(DEFUN EQUAL-LISTS (A B)
  (COND
    ((AND (NULL A) (NULL B)) T)
    ((OR (NULL A) (NULL B)) NIL)
    ((EQ (CAR A) (CAR B))
     (EQUAL-LISTS (CDR A) (CDR B)))
    (T NIL)))
```

`EQUAL-LISTS` is a simple version of `EQUAL` from Appendix B. It is enough for lists of characters, since it compares their members with `EQ`, and having it here means that `FILTER` does not depend on any other file being loaded. `(MATCH-SUFFIX '(D R) '(C A D R))` gives `T`, and `(EQUAL-LISTS '(A B) '(A B C))` gives `NIL`.

### Filtering a list

The function that does the real work goes through a list of names and keeps those that match. A first version, which can only handle prefixes, is

```lisp
(DEFUN FILTER-AUX (L PREFIX-CHARS)
  (COND
    ((NULL L) NIL)
    ((MATCH-PREFIX (EXPLODE (CAR L)) PREFIX-CHARS)
       (CONS (CAR L) (FILTER-AUX (CDR L) PREFIX-CHARS)))
    (T (FILTER-AUX (CDR L) PREFIX-CHARS))))
```

This has the shape of many list-processing functions: an empty list gives an empty result; a name that matches is kept and the rest of the list is filtered; and a name that does not match is simply skipped. Extending it to the other two kinds of match means adding a parameter, `CHOICE`, and one clause for each kind:

```lisp
(DEFUN FILTER-AUX (L PAT CHOICE)
  (COND
    ((NULL L) NIL)
    ((AND (EQ CHOICE 'PREFIX)
          (MATCH-PREFIX (EXPLODE (CAR L)) PAT))
     (CONS (CAR L) (FILTER-AUX (CDR L) PAT CHOICE)))
    ((AND (EQ CHOICE 'INFIX)
          (MATCH-INFIX PAT (EXPLODE (CAR L))))
     (CONS (CAR L) (FILTER-AUX (CDR L) PAT CHOICE)))
    ((AND (EQ CHOICE 'SUFFIX)
          (MATCH-SUFFIX PAT (EXPLODE (CAR L))))
     (CONS (CAR L) (FILTER-AUX (CDR L) PAT CHOICE)))
    (T (FILTER-AUX (CDR L) PAT CHOICE))))
```

The file on the disc contains both versions, one after the other, as a record of how the program was developed. When the file is read the second `DEFUN` simply gives `FILTER-AUX` a new value, replacing the first, so only the second version is ever used.

Finally, `FILTER` itself explodes the pattern, once, and hands over to `FILTER-AUX`:

```lisp
(DEFUN FILTER (PATTERN SYMBOLS TYPE)
  (FILTER-AUX SYMBOLS (EXPLODE PATTERN) TYPE))
```

Now

```lisp
(FILTER 'CA '(CAR CDR CAAR CONS CADR) 'PREFIX)
(FILTER 'AD '(CAR CDR CADR LOAD) 'INFIX)
(FILTER 'DR '(CAR CDR CADR CDDR) 'SUFFIX)
```

give `(CAR CAAR CADR)`, `(CADR LOAD)` and `(CDR CADR CDDR)`. If the last argument is none of the three expected words, no clause can match, and the result is `NIL`.

### Searching the whole system

The most useful list to search is the one returned by `OBLIST`. In LISP 5.10, with `FILTER` loaded,

```lisp
(FILTER 'CA (OBLIST) 'PREFIX)
```

gives

```lisp
(CALL CADDR CADAR CAADR CAAAR CADR CAAR CAR)
```

and `(FILTER 'RP (OBLIST) 'SUFFIX)` finds the type-testing functions `(FSUBRP CHARP GREATERP SUBRP NUMBERP)`.

These searches are not quick. On a BBC Model B each takes about half a minute, as `(RESET)` and `(TIME)` show. `GCTIME` shows that very little of this is garbage collection. Most of the time goes in exploding every name in the system into a fresh list of characters, and in working through those lists one character at a time.

### Suggestions for further work

- The three main clauses of `FILTER-AUX` are almost identical. Rewrite it so that the kind of match is decided once, and a single clause does the filtering.
- Make the searches faster by checking the first character of each name with `ORDINAL` before exploding it. This only helps for prefixes, but those are the commonest question.
- Allow a pattern to contain the character `?`, matching any single character, so that `(FILTER 'C?R (OBLIST) 'PREFIX)` finds `CAR`, `CDR` and the names that start with them.

### The complete listing

The file `FILTER` contains the definitions exactly as given above:

```lisp
(DEFUN MATCH-PREFIX (L1 L2)
  (COND
    ((NULL L2) T)
    ((NULL L1) NIL)
    ((EQ (CAR L1) (CAR L2))
     (MATCH-PREFIX (CDR L1) (CDR L2)))
    (T NIL)))

(DEFUN MATCH-INFIX (L1 L2)
  (COND
    ((NULL L2) NIL)
    ((MATCH-PREFIX L2 L1) T)
    (T (MATCH-INFIX L1 (CDR L2)))))

(DEFUN MATCH-SUFFIX (L1 L2)
  (COND
    ((NULL L2) NIL)
    ((EQUAL-LISTS L1 L2) T)
    (T (MATCH-SUFFIX L1 (CDR L2)))))

(DEFUN EQUAL-LISTS (A B)
  (COND
    ((AND (NULL A) (NULL B)) T)
    ((OR (NULL A) (NULL B)) NIL)
    ((EQ (CAR A) (CAR B))
     (EQUAL-LISTS (CDR A) (CDR B)))
    (T NIL)))


(DEFUN FILTER-AUX (L PREFIX-CHARS)
  (COND
    ((NULL L) NIL)
    ((MATCH-PREFIX (EXPLODE (CAR L)) PREFIX-CHARS)
       (CONS (CAR L) (FILTER-AUX (CDR L) PREFIX-CHARS)))
    (T (FILTER-AUX (CDR L) PREFIX-CHARS))))

(DEFUN FILTER-AUX (L PAT CHOICE)
  (COND
    ((NULL L) NIL)
    ((AND (EQ CHOICE 'PREFIX)
          (MATCH-PREFIX (EXPLODE (CAR L)) PAT))
     (CONS (CAR L) (FILTER-AUX (CDR L) PAT CHOICE)))
    ((AND (EQ CHOICE 'INFIX)
          (MATCH-INFIX PAT (EXPLODE (CAR L))))
     (CONS (CAR L) (FILTER-AUX (CDR L) PAT CHOICE)))
    ((AND (EQ CHOICE 'SUFFIX)
          (MATCH-SUFFIX PAT (EXPLODE (CAR L))))
     (CONS (CAR L) (FILTER-AUX (CDR L) PAT CHOICE)))
    (T (FILTER-AUX (CDR L) PAT CHOICE))))

(DEFUN FILTER (PATTERN SYMBOLS TYPE)
  (FILTER-AUX SYMBOLS (EXPLODE PATTERN) TYPE))
```

## 23.15 Local variables: LET

There are two ways for a LISP program to give itself local variables. One is the trick used by `REVERSE` and `SPRINT`, of adding optional parameters such as `(W)` that no caller ever supplies. The other is to call a `LAMBDA` expression directly:

```lisp
((LAMBDA (X Y) (PLUS X Y)) 1 2)
```

binds `X` to `1` and `Y` to `2` while `(PLUS X Y)` is evaluated, and gives `3`. This works, but it is awkward to read, because each variable is written a long way from its value. Most LISP systems provide `LET`, which says the same thing more clearly:

```lisp
(LET ((X 1) (Y 2)) (PLUS X Y))
```

The first argument of `LET` is a list of *bindings*, each a variable followed by an expression giving its initial value, and the remaining arguments are the expressions to be evaluated with those variables in force. This section shows how `LET` can be added to Acornsoft LISP, first as a function and then, more simply, as a macro. The function version is in the file `LETFINL` on the disc, which can be loaded with

```lisp
(* 'EXEC! LETFINL)
```

### Taking the bindings apart

Since a `LET` is just another way of writing a `LAMBDA` call, the first job is to separate the variables from the value expressions. Two short functions do this:

```lisp
(DEFUN PROC-VARS (BINDS (VARS))
   (COND
      ((LISTP BINDS)
         (PROC-VARS
            (CDR BINDS)
            (CONS (CAR (CAR BINDS)) VARS)))
      (T VARS)))

(DEFUN PROC-VALS (BINDS (VALS))
   (COND
      ((LISTP BINDS)
         (PROC-VALS
            (CDR BINDS)
            (CONS (CADR (CAR BINDS)) VALS)))
      (T VALS)))
```

Each goes down the list of bindings, collecting either the first or the second member of every binding in its optional parameter. Because each new item is added to the front of the collection, the results come out in reverse order:

```lisp
(PROC-VARS '((X 1) (Y 2)))
(PROC-VALS '((X 1) (Y 2)))
```

give `(Y X)` and `(2 1)`. This does no harm, since both lists are reversed in the same way, so the first variable still lines up with the first value.

### LET as a function

`LET` must not have its arguments evaluated: its first argument is a list of bindings, not an expression, and its body has to be evaluated only once the variables are in place. It is therefore defined with a single identifier as its parameter, which is bound to the unevaluated arguments, as `DEFUN` itself is:

```lisp
(DEFUN LET SEXPR
   (EVAL
      (CONS
         (CONS
            'LAMBDA
            (CONS
               (PROC-VARS (CAR SEXPR))
               (LIST (CONS 'PROGN (CDR SEXPR)))))
         (PROC-VALS (CAR SEXPR)))))
```

For `(LET ((X 1) (Y 2)) (PLUS X Y))`, `SEXPR` is bound to `(((X 1) (Y 2)) (PLUS X Y))`. The nested `CONS`es build

```lisp
((LAMBDA (Y X) (PROGN (PLUS X Y))) 2 1)
```

and `EVAL` then evaluates it, giving `3`. The body is wrapped in a `PROGN`, so that a `LET` can contain several expressions, of which the last gives the value. (A `LAMBDA` expression can itself contain several expressions, so the `PROGN` is not strictly needed.)

Some properties of this `LET` follow directly from the way it works:

- **The values are all evaluated before any variable is bound.** After `(SETQ X 10)`,

  ```lisp
  (LET ((X 1) (Y X)) (PRINT X Y) (LIST X Y))
  ```

  prints `110` and gives `(1 10)`: `Y` was given the outer value of `X`, not the new one.
- **The variables are restored afterwards.** `X` is still `10` once the `LET` has finished.
- **There need be no bindings at all.** `(LET () 5)` gives `5`.

### A hidden problem

There is one case where this `LET` goes wrong. Try

```lisp
(SETQ SEXPR 'MINE)
(LET ((Y SEXPR)) Y)
```

The answer should be `MINE`, but it is `(((Y SEXPR)) Y)`, the argument list of `LET` itself. The value expressions, and the body, are evaluated by the `EVAL` inside `LET`, at a time when `LET`'s own parameter `SEXPR` is bound. Any use of a variable called `SEXPR` in a `LET` therefore sees the wrong value. This is the same kind of variable capture that affected `BADSWAP` in section 23.13. With a function, the only defence is to give the parameter a name that nobody is likely to use. The definitions of `DEFUN` and `DEFMACRO` in LISP 5.10 use `X_` for this reason.

### LET as a macro

In LISP 5.10 there is a better solution. A macro builds an expression which is evaluated *after* the macro's own parameter has been unbound, so it cannot capture anything. Using quasiquote, and `MAPC` to pick out the variables and the values, the whole of `LET` fits on one line:

```lisp
(DEFMACRO LET2 L
   ~((LAMBDA ,(MAPC CAR (CAR L)) ,@(CDR L)) ,@(MAPC CADR (CAR L))))
```

It is called `LET2` here so that it can be compared with the function version, but once tested it could equally well be called `LET`. Using `EXPAND` from section 23.13,

```lisp
(EXPAND '(LET2 ((X 1) (Y 2)) (PLUS X Y)))
```

gives

```lisp
((LAMBDA (X Y) (PLUS X Y)) 1 2)
```

which is exactly the `LAMBDA` call that `LET` stands for, with the variables now in their original order. `(LET2 ((Y SEXPR)) Y)` gives `MINE` as it should, and even after `(SETQ L 'OURS)`, `(LET2 ((Y L)) Y)` gives `OURS`, though `L` is the name of the macro's own parameter. `LET2` behaves like `LET` in every other way: after `(SETQ X 10)`, `(LET2 ((X 1) (Y X)) (LIST X Y))` again gives `(1 10)`. `LET2` calls can also be nested:

```lisp
(LET2 ((A 1)) (LET2 ((B (ADD1 A))) (LIST A B)))
```

gives `(1 2)`.

The macro is shorter than the function version, needs no helper functions, and cannot capture variables. Its only cost is the one that all macros share: it is expanded again every time it is evaluated.

### The file LETFINL

The file is called `LETFINAL` in the repository's [`src/lispsrc`](../src/lispsrc) folder, and `LETFINL` on the disc, since DFS file names are limited to seven characters. It uses comments starting with `;`, including one at the end of a line, so it can be read only by LISP 5.10. Besides the definitions above it contains, commented out, an unfinished second version called `LET2`. That version collects the variables and the values in a single pass, and keeps its working list in a variable whose name comes from `GENSYM`. It is not needed now that `LET` can be written as a macro, and it shares its name with the macro version above, so it should be left commented out if both are to be used.

### Suggestions for further work

- Write a macro `LET*` in which each value can use the variables bound before it, so that `(LET* ((X 1) (Y X)) Y)` gives `1`. It can be built from nested `LET2`s, one for each binding.
- Allow a binding to be just a variable, as in `(LET2 (X (Y 2)) …)`, with `X` starting as `NIL`.
- Rewrite some of the functions from earlier chapters that use the `(W)` trick for local variables, using `LET2` instead, and compare the two styles.

## 23.16 Drawing with whole numbers: SHAPES

The `GRAPH` program of section 23.9 builds pictures out of boxes and circles. Its circles are really octagons, worked out with 7/10 as an approximation to the cosine of 45 degrees. Round circles, and shapes that turn round a point, need sines and cosines, and Acornsoft LISP has only whole numbers between −32768 and 32767. This section shows that whole numbers are enough. It builds a small collection of drawing functions, kept on the disc in the file `SHAPES`, which draw circles in two ways and turn any shape through any whole number of degrees. The file can be loaded with

```lisp
(* 'EXEC! SHAPES)
```

The drawings need a graphics mode. On a Model B use `(MODE 4)`. On a Master, `(MODE 1)` stops with the error "No room for MODE", as the screen would overlap LISP's memory, so use a shadow mode such as `(MODE 129)`. With a second processor any mode can be used.

### Plotting a point

Every drawing comes down to the operating system's `PLOT` command, which BBC BASIC writes as `PLOT k,x,y`. In LISP it is sent with `VDU 25`, followed by `k` and then each coordinate as two bytes, the low byte first. `VDU` sends only the low byte of each number it is given, so what is needed is a function that gives the high byte:

```lisp
(DEFUN GPLOT (K X Y)
   (VDU 25 K X (HIGH-BYTE X) Y (HIGH-BYTE Y)))

(DEFUN HIGH-BYTE (N)
   (QUOTIENT (DIFFERENCE N (BAND N 255)) 256))
```

`GRAPH` has a function `PLOT` that does the same job, by adding 16384 to each coordinate so that it is never negative. `SHAPES` uses a different name, `GPLOT`, so that both files can be loaded together. `HIGH-BYTE` takes away the low byte first, so that the division is exact. `(HIGH-BYTE 1000)` is `3`, since 1000 is 3 × 256 + 232, and `(HIGH-BYTE -191)` is `-1`, which `VDU` sends as 255: negative coordinates, just off the screen, work as they should. `(GPLOT 4 X Y)` moves to a point and `(GPLOT 5 X Y)` draws a line to it, in the screen's coordinates, from 0 to 1279 across and 0 to 1023 up.

### Circles drawn by the operating system

The Master's operating system, and a Model B with the Graphics Extension ROM, can draw circles by themselves. After a move to the centre, `PLOT` 145 draws a circle and `PLOT` 153 a filled disc, through a point whose position is given relative to the centre:

```lisp
(DEFUN OS-CIRCLE (X Y R)
   (GPLOT 4 X Y)
   (GPLOT 145 R 0))

(DEFUN OS-DISC (X Y R)
   (GPLOT 4 X Y)
   (GPLOT 153 R 0))
```

`(OS-CIRCLE 640 512 300)` draws a circle of radius 300 in the middle of the screen. This is the quickest way to draw a circle, about three hundredths of a second, as nearly all the work is done in machine code. On a Model B without the extra ROM, though, the two codes are ignored and nothing appears.

### Sines as whole numbers

To draw a circle on any BBC Micro, or to turn a shape, LISP must work out sines and cosines itself. A sine lies between −1 and 1, so it is kept as a whole number 10000 times larger: 5000 stands for 0.5, and 7071 for 0.7071. Four decimal places are more than the screen can show.

Working the sine out from a series would need many multiplications and divisions. It is quicker, and easier, to look it up. The file holds the sines of 0, 5, 10 … 90 degrees in a list:

```lisp
(SETQ SIN-TABLE '(0 872 1736 2588 3420 4226 5000 5736 6428 7071 7660 8192 8660 9063 9397 9659 9848 9962 10000))
```

and finds the sines of the angles in between by drawing a straight line between neighbouring entries:

```lisp
(DEFUN SIN-0-90 (D (L) (I))
   (SETQ L SIN-TABLE)
   (SETQ I (QUOTIENT D 5))
   (LOOP
      (UNTIL (ZEROP I))
      (SETQ L (CDR L))
      (SETQ I (SUB1 I)))
   (COND
      ((ZEROP (REMAINDER D 5)) (CAR L))
      (T (PLUS (CAR L)
         (QUOTIENT
            (TIMES (DIFFERENCE (CADR L) (CAR L)) (REMAINDER D 5))
            5)))))
```

The loop steps along the list to the entry for the multiple of 5 just below `D`. For 47 degrees this is the entry for 45, 7071. The next entry, for 50, is 7660, and 47 is two fifths of the way between them, so the result is 7071 + 589 × 2 ÷ 5, which is 7306. The true value is 0.7314. Between entries the error is never more than about 0.001, which is less than one screen unit for any circle that fits on the screen.

Every other angle can be brought into the range 0 to 90 degrees. The sine of 150 degrees is the same as that of 30, the sine of 210 degrees is minus that of 30, and so on round the circle:

```lisp
(DEFUN SIN (D)
   (COND
      ((MINUSP D) (MINUS (SIN (MINUS D))))
      (T (SIN-0-360 (REMAINDER D 360)))))

(DEFUN SIN-0-360 (D)
   (COND
      ((LESSP D 91) (SIN-0-90 D))
      ((LESSP D 181) (SIN-0-90 (DIFFERENCE 180 D)))
      ((LESSP D 271) (MINUS (SIN-0-90 (DIFFERENCE D 180))))
      (T (MINUS (SIN-0-90 (DIFFERENCE 360 D))))))

(DEFUN COS (D) (SIN (PLUS D 90)))
```

`REMAINDER` takes care of angles of a whole turn or more, so `(SIN 400)` is the same as `(SIN 40)`, 6428. It cannot be trusted with a negative angle, though: `(REMAINDER -30 360)` gives `30`, as the sign is lost. `SIN` therefore deals with negative angles first, using the fact that the sine of −30 degrees is minus the sine of 30. Now `(SIN 30)`, `(SIN 150)` and `(COS 60)` all give 5000, and `(SIN 210)` and `(SIN -30)` both give −5000.

### Multiplying without overflow

To use a sine, a length must be multiplied by it and the result divided by 10000. The obvious way fails at once:

```lisp
(TIMES 400 7071)
```

gives error 18, "Arithmetic overflow", since the answer, 2828400, is far larger than 32767. The way round this is the one used for long multiplication by hand: split each number into hundreds and units, and multiply the pieces separately. Each piece is small enough to fit:

```lisp
(DEFUN SMUL (X S (XH) (SH))
   (SETQ XH (QUOTIENT X 100))
   (SETQ SH (QUOTIENT S 100))
   (PLUS
      (TIMES XH SH)
      (QUOTIENT (TIMES XH (DIFFERENCE S (TIMES SH 100))) 100)
      (QUOTIENT (TIMES (DIFFERENCE X (TIMES XH 100)) SH) 100)))
```

`(SMUL X S)` works out `X` × `S` ÷ 10000. For 400 and 7071, `XH` is 4 and `SH` is 70. The hundreds multiplied together give 280, and the hundreds of each multiplied by the units of the other give 4 × 71 ÷ 100 and 0, so the answer is 282, close to the true 282.84. The units multiplied together would add less than 1, so they are left out.

The units are found with `DIFFERENCE` rather than `REMAINDER`, again because of the sign. `QUOTIENT` gives `(QUOTIENT -7071 100)` as −70, and −7071 take away −7000 leaves −71, so the units keep the sign of the number. That is why `(SMUL -400 7071)` gives −282 and `(SMUL 300 -5000)` gives −150, with no special care for negative numbers.

### A circle as a polygon

A circle can now be drawn as a polygon with many sides. Its points are at `X` + `R` × cos *a* and `Y` + `R` × sin *a* for angles *a* of 0, 10, 20 … 360 degrees, which gives 36 sides. With so many sides the corners cannot be seen.

Working out 37 sines and cosines, and twice as many `SMUL`s, for every circle would be slow. There is a better way. The cosines and sines of a single quarter, 0 to 90 degrees, are worked out once, when the file is loaded:

```lisp
(DEFUN MAKE-QUARTER ((A) (L))
   (SETQ A 90)
   (LOOP
      (UNTIL (MINUSP A) L)
      (SETQ L (CONS (CONS (COS A) (SIN A)) L))
      (SETQ A (DIFFERENCE A 10))))

(SETQ QUARTER (MAKE-QUARTER))
```

`QUARTER` is a list of dotted pairs, starting `((10000 . 0) (9848 . 1736) …`. `POLY-CIRCLE` multiplies them by the radius, which takes only 20 `SMUL`s, and then draws the same quarter four times, each time turned through a further 90 degrees:

```lisp
(DEFUN POLY-CIRCLE (X Y R (Q))
   (SETQ Q (MAPC '(LAMBDA (P) (CONS (SMUL R (CAR P)) (SMUL R (CDR P))))
                 QUARTER))
   (GPLOT 4 (PLUS X R) Y)
   (ARC 1 0 0 1)
   (ARC 0 -1 1 0)
   (ARC -1 0 0 -1)
   (ARC 0 1 -1 0))

(DEFUN ARC (A B C D (L))
   (SETQ L Q)
   (LOOP
      (SETQ L (CDR L))
      (WHILE L)
      (GPLOT 5
         (PLUS X (TIMES A (CAAR L)) (TIMES B (CDAR L)))
         (PLUS Y (TIMES C (CAAR L)) (TIMES D (CDAR L))))))
```

Turning a point (*x*, *y*) through 90 degrees gives (−*y*, *x*), and through 180 degrees gives (−*x*, −*y*). Each call of `ARC` is given the four numbers `A`, `B`, `C` and `D` that turn a point by the right amount. Each is 0, 1 or −1, so `TIMES` cannot overflow. `ARC` skips the first point of the quarter, since each arc starts where the last one finished.

Note that `ARC` uses the variables `Q`, `X` and `Y`, which are the parameters and local variable of `POLY-CIRCLE`. This works because Acornsoft LISP binds variables dynamically: while `POLY-CIRCLE` is running, its values of `X`, `Y` and `Q` are the ones that any function sees. It saves passing seven arguments to `ARC`, but it means that `ARC` only makes sense when it is called from `POLY-CIRCLE`.

`(POLY-CIRCLE 640 512 400)` takes about 1.2 seconds on a Model B. It works on every BBC Micro, but where `OS-CIRCLE` is available it is forty times faster.

### Turning shapes

A shape is described as a list of points, each a dotted pair of coordinates measured from the shape's own centre. The file defines two:

```lisp
(SETQ SQUARE '((-200 . -200) (200 . -200) (200 . 200) (-200 . 200)))

(SETQ ARROW '((0 . 300) (150 . 0) (50 . 0) (50 . -300)
              (-50 . -300) (-50 . 0) (-150 . 0)))
```

Turning a point (*x*, *y*) through an angle *a* moves it to

  (*x* cos *a* − *y* sin *a*,  *x* sin *a* + *y* cos *a*)

so a shape can be drawn turned through `A` degrees and moved to the point (`CX`, `CY`) by working out the sine and cosine once, and then turning each point in turn:

```lisp
(DEFUN DRAW-SHAPE (PTS CX CY A (S) (C) (P))
   (SETQ S (SIN A))
   (SETQ C (COS A))
   (SETQ P (CAR PTS))
   (GPLOT 4 (TURN-X P) (TURN-Y P))
   (LOOP
      (SETQ PTS (CDR PTS))
      (WHILE PTS)
      (GPLOT 5 (TURN-X (CAR PTS)) (TURN-Y (CAR PTS))))
   (GPLOT 5 (TURN-X P) (TURN-Y P)))

(DEFUN TURN-X (P)
   (PLUS CX (DIFFERENCE (SMUL (CAR P) C) (SMUL (CDR P) S))))

(DEFUN TURN-Y (P)
   (PLUS CY (PLUS (SMUL (CAR P) S) (SMUL (CDR P) C))))
```

The first point, `P`, is kept so that the shape can be closed with a line back to it. `TURN-X` and `TURN-Y` again rely on dynamic binding, for `CX`, `CY`, `S` and `C`. Now

```lisp
(DRAW-SHAPE ARROW 640 512 30)
```

draws an arrow in the middle of the screen, pointing 30 degrees anticlockwise from straight up, in about 0.8 seconds.

Drawing a shape at several angles makes a pattern:

```lisp
(DEFUN ROSETTE (PTS STEP (A))
   (VDU 12)
   (SETQ A 0)
   (LOOP
      (UNTIL (NOT (LESSP A 360)))
      (DRAW-SHAPE PTS 640 512 A)
      (SETQ A (PLUS A STEP))))
```

`ROSETTE` begins with `(VDU 12)`, which clears the screen as `CLS` does in BASIC, so each rosette is drawn on its own. `(ROSETTE ARROW 45)` draws eight arrows like the points of a compass, in about 8 seconds. `(ROSETTE SQUARE 15)` draws 24 squares, but a square looks the same after a quarter turn, so these are only six different squares, each drawn four times. The same picture could be drawn four times as fast by stopping at 90 degrees.

### Making a shape spin

To make a shape move, it must be drawn, then rubbed out, and drawn again in its new position. The simplest way to rub a shape out is to draw it in *exclusive-or*. `VDU 18 3 1` is BASIC's `GCOL 3,1`: each point drawn changes the colour that is already there, so drawing the same line twice leaves the screen as it was. Anything else on the screen is left as it was once the shape has moved on, although the shape shows a gap wherever it crosses another line.

```lisp
(DEFUN SPIN (PTS STEP N (A))
   (VDU 12)
   (VDU 18 3 1)
   (SETQ A 0)
   (LOOP
      (UNTIL (ZEROP N))
      (DRAW-SHAPE PTS 640 512 A)
      (DRAW-SHAPE PTS 640 512 A)
      (SETQ A (PLUS A STEP))
      (SETQ N (SUB1 N)))
   (VDU 18 0 1))
```

`SPIN` clears the screen first, with `(VDU 12)`, so that the shape does not have to cross lines left by an earlier drawing. `(SPIN ARROW 10 36)` then turns the arrow once round, 10 degrees at a time, and then sets the plotting back to normal with `GCOL 0,1`. Each step draws the arrow twice, and takes about 2 seconds on a Model B, so the movement is far from smooth. LISP is doing a great deal of work for every point: two `SMUL`s for each coordinate, each with its divisions, all of it interpreted. The time is only partly spent in the drawing itself.

### Points to remember

- Whole numbers can stand for fractions when they are all multiplied by the same scale, here 10000. Adding and comparing them needs no change; multiplying needs care to avoid overflow.
- A table and a little arithmetic are often quicker than a calculation, and symmetry keeps the table short.
- `REMAINDER` loses the sign of a negative number, but `QUOTIENT` keeps it, so `DIFFERENCE` and `QUOTIENT` together split a number into parts with the right signs.
- Work that does not change, such as the points of a quarter circle, can be done once, when the file is loaded.
- Dynamic binding lets a helper function such as `ARC` or `TURN-X` use the variables of the function that called it. It is convenient in a small program, but such helpers cannot be used on their own.

### Suggestions for further work

- Add a function `ELLIPSE` that draws an ellipse with different radii across and up, by using two radii in `POLY-CIRCLE`.
- Write `(POLYGON N R)` to draw a regular polygon with `N` sides, such as a pentagon or a hexagon, using `SIN` and `COS` of multiples of 360 ÷ `N` degrees.
- Make `SPIN` smoother by working out the turned points once and drawing them twice, instead of turning them all again to rub the shape out.
- Make the `CIRCLE` of section 23.9 draw with `POLY-CIRCLE`, and add a picture `TURN` to `GRAPH`, so that a picture can be turned through any angle, using the formula of `DRAW-SHAPE`.
- Measure how much time goes in `SMUL`, using `(RESET)` and `(TIME)`, by drawing the same shape with `SMUL` replaced by a function that simply returns 0.

### The complete listing

The file `SHAPES` contains the definitions exactly as given above, with comments:

```lisp
; SHAPES - fast circles and rotating shapes, LISP 5.10
; Sines are kept at scale 10000: 7071 means 0.7071

; (GPLOT k x y) is BASIC's PLOT k,x,y
(DEFUN GPLOT (K X Y)
   (VDU 25 K X (HIGH-BYTE X) Y (HIGH-BYTE Y)))

(DEFUN HIGH-BYTE (N)
   (QUOTIENT (DIFFERENCE N (BAND N 255)) 256))

; Circles drawn by the OS: Master, or Model B with GXR
(DEFUN OS-CIRCLE (X Y R)
   (GPLOT 4 X Y)
   (GPLOT 145 R 0))

(DEFUN OS-DISC (X Y R)
   (GPLOT 4 X Y)
   (GPLOT 153 R 0))

; Sine of 0, 5, 10 ... 90 degrees
(SETQ SIN-TABLE '(0 872 1736 2588 3420 4226 5000 5736 6428 7071 7660 8192 8660 9063 9397 9659 9848 9962 10000))

; (SIN d) for any whole number of degrees.  REMAINDER drops
; the sign, so negative angles are handled first
(DEFUN SIN (D)
   (COND
      ((MINUSP D) (MINUS (SIN (MINUS D))))
      (T (SIN-0-360 (REMAINDER D 360)))))

(DEFUN SIN-0-360 (D)
   (COND
      ((LESSP D 91) (SIN-0-90 D))
      ((LESSP D 181) (SIN-0-90 (DIFFERENCE 180 D)))
      ((LESSP D 271) (MINUS (SIN-0-90 (DIFFERENCE D 180))))
      (T (MINUS (SIN-0-90 (DIFFERENCE 360 D))))))

(DEFUN COS (D) (SIN (PLUS D 90)))

; Look up the table and interpolate between entries
(DEFUN SIN-0-90 (D (L) (I))
   (SETQ L SIN-TABLE)
   (SETQ I (QUOTIENT D 5))
   (LOOP
      (UNTIL (ZEROP I))
      (SETQ L (CDR L))
      (SETQ I (SUB1 I)))
   (COND
      ((ZEROP (REMAINDER D 5)) (CAR L))
      (T (PLUS (CAR L)
         (QUOTIENT
            (TIMES (DIFFERENCE (CADR L) (CAR L)) (REMAINDER D 5))
            5)))))

; (SMUL x s) is x times s/10000, without overflow.  It splits
; both into hundreds and units; DIFFERENCE, unlike REMAINDER,
; keeps the sign of the units
(DEFUN SMUL (X S (XH) (SH))
   (SETQ XH (QUOTIENT X 100))
   (SETQ SH (QUOTIENT S 100))
   (PLUS
      (TIMES XH SH)
      (QUOTIENT (TIMES XH (DIFFERENCE S (TIMES SH 100))) 100)
      (QUOTIENT (TIMES (DIFFERENCE X (TIMES XH 100)) SH) 100)))

; (COS . SIN) of 0, 10 ... 90 degrees, made once
(DEFUN MAKE-QUARTER ((A) (L))
   (SETQ A 90)
   (LOOP
      (UNTIL (MINUSP A) L)
      (SETQ L (CONS (CONS (COS A) (SIN A)) L))
      (SETQ A (DIFFERENCE A 10))))

(SETQ QUARTER (MAKE-QUARTER))

; A circle as a 36-sided polygon: works on any BBC Micro.
; One quarter is worked out and turned to make the others
(DEFUN POLY-CIRCLE (X Y R (Q))
   (SETQ Q (MAPC '(LAMBDA (P) (CONS (SMUL R (CAR P)) (SMUL R (CDR P))))
                 QUARTER))
   (GPLOT 4 (PLUS X R) Y)
   (ARC 1 0 0 1)
   (ARC 0 -1 1 0)
   (ARC -1 0 0 -1)
   (ARC 0 1 -1 0))

; Draw the quarter Q turned by the matrix (A B) (C D)
(DEFUN ARC (A B C D (L))
   (SETQ L Q)
   (LOOP
      (SETQ L (CDR L))
      (WHILE L)
      (GPLOT 5
         (PLUS X (TIMES A (CAAR L)) (TIMES B (CDAR L)))
         (PLUS Y (TIMES C (CAAR L)) (TIMES D (CDAR L))))))

; Draw a shape, a list of (x . y) points round (0 . 0),
; turned through A degrees and moved to (CX, CY)
(DEFUN DRAW-SHAPE (PTS CX CY A (S) (C) (P))
   (SETQ S (SIN A))
   (SETQ C (COS A))
   (SETQ P (CAR PTS))
   (GPLOT 4 (TURN-X P) (TURN-Y P))
   (LOOP
      (SETQ PTS (CDR PTS))
      (WHILE PTS)
      (GPLOT 5 (TURN-X (CAR PTS)) (TURN-Y (CAR PTS))))
   (GPLOT 5 (TURN-X P) (TURN-Y P)))

(DEFUN TURN-X (P)
   (PLUS CX (DIFFERENCE (SMUL (CAR P) C) (SMUL (CDR P) S))))

(DEFUN TURN-Y (P)
   (PLUS CY (PLUS (SMUL (CAR P) S) (SMUL (CDR P) C))))

(SETQ SQUARE '((-200 . -200) (200 . -200) (200 . 200) (-200 . 200)))

(SETQ ARROW '((0 . 300) (150 . 0) (50 . 0) (50 . -300)
              (-50 . -300) (-50 . 0) (-150 . 0)))

; A rosette: the shape drawn at every STEP degrees, on a clear
; screen
(DEFUN ROSETTE (PTS STEP (A))
   (VDU 12)
   (SETQ A 0)
   (LOOP
      (UNTIL (NOT (LESSP A 360)))
      (DRAW-SHAPE PTS 640 512 A)
      (SETQ A (PLUS A STEP))))

; Spin a shape: draw it in exclusive-or, then draw it again to
; rub it out, turning it STEP degrees each time.  It clears the
; screen first: in exclusive-or, lines left from an earlier
; picture would leave gaps where they cross
(DEFUN SPIN (PTS STEP N (A))
   (VDU 12)
   (VDU 18 3 1)
   (SETQ A 0)
   (LOOP
      (UNTIL (ZEROP N))
      (DRAW-SHAPE PTS 640 512 A)
      (DRAW-SHAPE PTS 640 512 A)
      (SETQ A (PLUS A STEP))
      (SETQ N (SUB1 N)))
   (VDU 18 0 1))
```

## 23.17 A spinning cube: CUBE

The shapes of section 23.16 are flat: they turn in the plane of the screen. This section draws a solid, a wire cube that turns round its upright axis while tipped towards the viewer, and redraws it fast enough to watch it spin. It is a small program, kept on the disc in the file `CUBE`, and it needs nothing else loaded. It also brings together most of what LISP 5.10 adds: comments, macros with parameter lists and default values, the read macros `~`, `,` and `,@`, `GENSYM`, and the built-in `APPEND`. The file can be loaded with

```lisp
(* 'EXEC! CUBE)
```

Then, on a Model B,

```lisp
(MODE 4)
(SPIN-CUBE 60)
```

turns the cube once round in 60 pictures, 6 degrees apart. On a Master use `(MODE 129)` instead, as in section 23.16. `(SPIN-CUBE 30 2)` turns it in steps of 12 degrees, twice as fast but less smoothly.

### A cube on a flat screen

The cube is centred on the point (640, 512) in the middle of the screen. Each of its eight corners lies a distance `S` either way along each of the cube's own three axes: *x* across, *y* up and *z* towards the viewer. The corners are numbered from 0 to 7, so that the three bits of the number say where the corner is: bit 0 for *x*, bit 1 for *y* and bit 2 for *z*, with 0 meaning −`S` and 1 meaning +`S`. Corner 0 is at the bottom left at the back, corner 7 at the top right at the front, and two corners are joined by an edge when their numbers differ in a single bit.

The screen has only two directions, so the cube's depth must be lost somehow. This program simply leaves it out: each point is drawn where it would be seen from a great distance, so that the far side of the cube looks the same size as the near side. Engineers' drawings are made the same way. What matters, then, is where each of the cube's axes points on the screen. When the cube has turned through an angle *a* about its upright axis, and is then tipped through an angle *t* towards the viewer, an axis of length `S` points

- along *x*: `S` × (cos *a*,  sin *a* sin *t*)
- along *y*: `S` × (0,  cos *t*)
- along *z*: `S` × (sin *a*,  −cos *a* sin *t*)

across and up the screen. The tip is fixed at 20 degrees, so its sine and cosine are worked out once:

```lisp
(SETQ TIP-S 34)
(SETQ TIP-C 94)
```

These are percentages: 34 stands for 0.34, the sine of 20 degrees.

### Sines in steps of 6 degrees

Section 23.16 kept sines at a scale of 10000 and worked them out for any angle. A spinning cube needs less: it turns by the same amount between pictures, and a picture on the screen is too small for four decimal places to show. `CUBE` therefore keeps the sines of 0, 6, 12 … 354 degrees as whole percentages:

```lisp
(SETQ SINES '(0 10 21 31 41 50 59 67 74 81 87 91 95 98 99
   100 99 98 95 91 87 81 74 67 59 50 41 31 21 10
   0 -10 -21 -31 -41 -50 -59 -67 -74 -81 -87 -91 -95 -98 -99
   -100 -99 -98 -95 -91 -87 -81 -74 -67 -59 -50 -41 -31 -21 -10))
```

Two variables, `SL` and `CL`, point into this list. `(CAR SL)` is the sine of the angle reached so far. The cosine of an angle is the sine of an angle 90 degrees further on, so `CL` is kept 15 places ahead of `SL`, and `(CAR CL)` is the cosine. Turning the cube is then a matter of moving both a step along the list, and starting again at the front when the end is reached:

```lisp
(DEFUN SKIP (L N)
   (LOOP
      (UNTIL (ZEROP N) L)
      (SETQ L (COND ((NULL (CDR L)) SINES) (T (CDR L))))
      (SETQ N (SUB1 N))))
```

`(SKIP L N)` gives the list `L` moved `N` places on. To make it read naturally it is wrapped in a macro with a default value:

```lisp
(DEFMACRO TURN (V (N . 1))
   (LIST 'SETQ V (LIST 'SKIP V N)))
```

`(TURN SL)` expands to `(SETQ SL (SKIP SL 1))`, and `(TURN SL 3)` to `(SETQ SL (SKIP SL 3))`. The expansion could have been written as the template `~(SETQ ,V (SKIP ,V ,N))`, but it is not, for a reason worth knowing. LISP expands a macro every time the call is evaluated, and the read macro `~` stands for a call of `QUASIQUOTE`, which works through the template to build the expansion. `TURN` is used twice in every picture, and with the template ten pictures took 7.6 seconds instead of 6.3. Building the expansion directly with `LIST` does the same job with less work. In a macro that is expanded only once, such as the two below, a template is clearer and costs nothing that matters.

### Two control structures

The cube is made to spin in the same way as the arrow of section 23.16: by drawing it in exclusive-or, so that drawing it a second time rubs it out. The `VDU 18` commands that switch exclusive-or on and off are put round the drawing by a macro:

```lisp
(DEFMACRO WITH-XOR L
   ~(PROGN (VDU 18 3 1) ,@L (VDU 18 0 1)))
```

`(WITH-XOR (DRAW-IT) (DRAW-IT))` expands to `(PROGN (VDU 18 3 1) (DRAW-IT) (DRAW-IT) (VDU 18 0 1))`: the parameter `L` holds the whole list of actions, and `,@` splices them in. The pictures are counted by another macro, which works like the `FOR` of section 23.13:

```lisp
(DEFMACRO REPEAT L
   (REPEAT-EXPANSION (CAR L) (CDR L)))
```

```lisp
(DEFUN REPEAT-EXPANSION (COUNT BODY (G))
   (SETQ G (GENSYM))
   ~((LAMBDA (,G)
        (LOOP
           (UNTIL (ZEROP ,G))
           ,@BODY
           (SETQ ,G (SUB1 ,G))))
     ,COUNT))
```

`(REPEAT 3 (PRINT 'HELLO))` prints `HELLO` three times. The counter is a variable made by `GENSYM`, such as `G0001`, so that it cannot be confused with a variable of the same name in the actions being repeated.

### Points on the screen

A point on the screen is a dotted pair (*x* . *y*), and two functions add and subtract them:

```lisp
(DEFUN ADD (P Q)
   (CONS (PLUS (CAR P) (CAR Q)) (PLUS (CDR P) (CDR Q))))
```

```lisp
(DEFUN SUB (P Q)
   (CONS (DIFFERENCE (CAR P) (CAR Q)) (DIFFERENCE (CDR P) (CDR Q))))
```

Plotting a point needs `VDU 25`, as `GPLOT` did in section 23.16:

```lisp
(DEFUN PLOT (K P)
   (VDU 25 K (CAR P) (QUOTIENT (CAR P) 256) (CDR P) (QUOTIENT (CDR P) 256)))
```

`GPLOT` took away the low byte before dividing by 256, so that negative coordinates worked. The corners of the cube are always on the screen, so their coordinates are never negative, and plain `QUOTIENT` gives the high byte. `VDU` sends only the low byte of each number, so the coordinate itself serves as its own low byte. `PLOT` has the same name as the function in `GRAPH` (section 23.9), so the two files should not be loaded together.

### Finding the corners

With the three axes worked out as on-screen steps, every corner can be reached from corner 0 by adding steps along them. `CORNERS` finds all eight for a cube of half-width `S`, using the sine `SA` and cosine `CA` of its turn:

```lisp
(SETQ CENTRE '(640 . 512))
```

```lisp
(DEFUN CORNERS (S (HX) (HY) (HZ) (P) (DX) (DY))
   (SETQ HX (CONS (QUOTIENT (TIMES S CA) 100)
                  (QUOTIENT (TIMES (QUOTIENT (TIMES S SA) 100) TIP-S) 100)))
   (SETQ HY (CONS 0 (QUOTIENT (TIMES S TIP-C) 100)))
   (SETQ HZ (CONS (QUOTIENT (TIMES S SA) 100)
                  (MINUS (QUOTIENT (TIMES (QUOTIENT (TIMES S CA) 100) TIP-S) 100))))
   (SETQ P (SUB (SUB (SUB CENTRE HX) HY) HZ))
   (SETQ DX (ADD HX HX))
   (SETQ DY (ADD HY HY))
   (APPEND (FACE P) (FACE (ADD P (ADD HZ HZ)))))
```

```lisp
(DEFUN FACE (P)
   (LIST P (ADD P DX) (ADD P DY) (ADD (ADD P DX) DY)))
```

`HX`, `HY` and `HZ` are the three axes of length `S` as on-screen steps, following the formulas above, with each product divided by 100 to undo the percentages. `S` is 200, so no product is larger than 200 × 100 = 20000, well inside the range of whole numbers. Corner 0, `P`, lies one step back along each axis from the centre. `DX` and `DY` are whole edges. `FACE` gives the four corners of a face, in the order of their numbers: 0, 1 (along *x*), 2 (along *y*) and 3 (along both). The back face starts at corner 0 and the front face at corner 4, a whole edge along *z*, and `APPEND` joins the two lists of four into the list of eight. `FACE` uses `DX` and `DY` from `CORNERS`, through dynamic binding, as `ARC` did in section 23.16.

### Drawing the edges

The cube has 12 edges. Drawing each with a move and a line would take 24 plots, but many edges can be drawn one after another without lifting the pen:

```lisp
(DEFUN DRAW-CUBE (P0 P1 P2 P3 P4 P5 P6 P7)
   (PLOT 4 P0) (PLOT 13 P1) (PLOT 13 P3) (PLOT 13 P2) (PLOT 13 P0)
   (PLOT 13 P4) (PLOT 13 P5) (PLOT 13 P7) (PLOT 13 P6) (PLOT 13 P4)
   (PLOT 4 P1) (PLOT 13 P5)
   (PLOT 4 P3) (PLOT 13 P7)
   (PLOT 4 P2) (PLOT 13 P6))
```

The path goes round the back face (0, 1, 3, 2), forward along the edge from 0 to 4, round the front face (4, 5, 7, 6), and then picks up the three edges left over with a move and a line each: 16 plots in all. A path round all 12 edges without lifting the pen is impossible, since three edges meet at every corner.

`PLOT 13` draws a line like `PLOT 5`, but leaves out its last point. In exclusive-or this matters: where two lines of the path meet, `PLOT 5` would plot the corner twice, and so rub it out again, leaving a gap at every corner. `DRAW-CUBE` takes the corners as eight separate arguments, so it is called with `APPLY`: `(APPLY DRAW-CUBE (CORNERS 200))`.

### Spinning the cube

```lisp
(DEFUN SPIN-CUBE (FRAMES (STEP . 1) (SL) (CL) (SA) (CA) (OLD) (NEW))
   (SETQ SL SINES)
   (SETQ CL (SKIP SINES 15))
   (VDU 12)
   (WITH-XOR
      (REPEAT FRAMES
         (SETQ SA (CAR SL))
         (SETQ CA (CAR CL))
         (SETQ NEW (CORNERS 200))
         (COND (OLD (APPLY DRAW-CUBE OLD)))
         (APPLY DRAW-CUBE NEW)
         (SETQ OLD NEW)
         (TURN SL STEP)
         (TURN CL STEP)))
   'DONE)
```

`STEP` has the default value 1, so that `(SPIN-CUBE 60)` turns the cube 6 degrees at a time. Like `SPIN`, `SPIN-CUBE` clears the screen first with `(VDU 12)`, so that the cube never has to cross lines left from an earlier drawing.

The order of the work in each picture is chosen to reduce flicker. The new corners are worked out while the old cube is still on the screen. Only then is the old cube rubbed out, by drawing it again from the corners kept in `OLD`, and the new one drawn straight away. The first time round, `OLD` is `NIL` and there is nothing to rub out. The last cube is left on the screen.

### How fast is it?

On a Model B each picture takes about 0.6 seconds, so a whole turn of 60 pictures takes about 35 seconds. About 0.1 seconds of each picture goes in `CORNERS`, and about 0.2 seconds in each of the two calls of `DRAW-CUBE`: the drawing costs more than the arithmetic. The rest goes in collecting garbage and in the loop itself.

A first version of this program was ten times slower, at about 6 seconds a picture. It drew a second, smaller cube inside the first, turned all 16 corners one by one through two angles, using the general `SIN` and `COS` of section 23.16, and plotted through `GPLOT`, which uses `HIGH-BYTE`. Every one of those choices was reasonable on its own, and every one cost time that a picture on the screen did not need. The lesson is the usual one: measure with `RESET` and `TIME`, as in section 23.16, before guessing where the time goes.

### Points to remember

- A solid can be drawn by working out where its axes point on the screen, and reaching every corner by adding steps along them.
- When a quantity only ever changes by a fixed step, a table of its values, walked one entry at a time, replaces all calculation.
- A macro is expanded every time it is used. One used inside a loop is better written with `LIST` and `CONS` than with a `~` template, which is worked out afresh each time.
- In exclusive-or, every point must be plotted the same number of times in each drawing. Leaving out the last point of each line, with `PLOT 13`, stops the corners being rubbed out.
- `APPLY` passes a list as separate arguments, so a function such as `DRAW-CUBE` can name each of its eight points.

### Suggestions for further work

- Make the cube tumble, by turning it about a second axis as well. The steps along the axes then need two sines and two cosines; keep a second pair of pointers into `SINES`.
- Add perspective, so that the near face looks larger than the far one, by scaling each corner according to how near it is. Watch for overflow.
- Draw other solids in the same way: a pyramid, with five corners and eight edges, or an octahedron, with six corners at a distance `S` along each axis.
- Write a function that works out a path through the edges of any solid, given a list of its edges as dotted pairs of corner numbers, and use it in place of `DRAW-CUBE`.
- Use `TIME` to measure how much of each picture goes in `PLOT`, and try sending all 16 plots of a cube in fewer calls of `VDU`.

### The complete listing

The file `CUBE` contains the definitions exactly as given above, with comments:

```lisp
; CUBE - a spinning wire cube, LISP 5.10
; Needs nothing else loaded.
;
;   (MODE 4)           on a Model B  (on a Master: (MODE 129))
;   (SPIN-CUBE 60)     60 pictures, 6 degrees apart: one whole turn
;   (SPIN-CUBE 30 2)   30 pictures, 12 degrees apart
;
; It shows what 5.10 adds: comments, the ~ , ,@ read macros,
; DEFMACRO with parameter lists and defaults, GENSYM, and the
; built-in APPEND.

; Sines of 0, 6, 12 ... 354 degrees, as whole percentages
(SETQ SINES '(0 10 21 31 41 50 59 67 74 81 87 91 95 98 99
   100 99 98 95 91 87 81 74 67 59 50 41 31 21 10
   0 -10 -21 -31 -41 -50 -59 -67 -74 -81 -87 -91 -95 -98 -99
   -100 -99 -98 -95 -91 -87 -81 -74 -67 -59 -50 -41 -31 -21 -10))

; The cube is tipped 20 degrees towards us: these are the sine
; and cosine of 20 degrees, as percentages
(SETQ TIP-S 34)
(SETQ TIP-C 94)

(SETQ CENTRE '(640 . 512))

; ---- Four small macros ----

; (TURN place) moves place one step on round the table of sines,
; and (TURN place 3) three steps.  After the last sine it starts
; again from the first.  A macro is expanded every time it is
; used, and TURN is used twice a picture, so it builds its
; expansion with LIST: a ~ template would be worked out afresh
; each time.  WITH-XOR and REPEAT below are expanded only once.
(DEFMACRO TURN (V (N . 1))
   (LIST 'SETQ V (LIST 'SKIP V N)))

(DEFUN SKIP (L N)
   (LOOP
      (UNTIL (ZEROP N) L)
      (SETQ L (COND ((NULL (CDR L)) SINES) (T (CDR L))))
      (SETQ N (SUB1 N))))

; (WITH-XOR action ...) plots in exclusive-or while the actions
; run, so plotting a line twice rubs it out.  Then it puts the
; plotting back to normal.
(DEFMACRO WITH-XOR L
   ~(PROGN (VDU 18 3 1) ,@L (VDU 18 0 1)))

; (REPEAT n action ...) does the actions n times.  The counter
; is a GENSYM, so it can't clash with the user's variables.
(DEFMACRO REPEAT L
   (REPEAT-EXPANSION (CAR L) (CDR L)))

(DEFUN REPEAT-EXPANSION (COUNT BODY (G))
   (SETQ G (GENSYM))
   ~((LAMBDA (,G)
        (LOOP
           (UNTIL (ZEROP ,G))
           ,@BODY
           (SETQ ,G (SUB1 ,G))))
     ,COUNT))

; ---- Points on the screen, as (x . y) ----

(DEFUN ADD (P Q)
   (CONS (PLUS (CAR P) (CAR Q)) (PLUS (CDR P) (CDR Q))))

(DEFUN SUB (P Q)
   (CONS (DIFFERENCE (CAR P) (CAR Q)) (DIFFERENCE (CDR P) (CDR Q))))

; (PLOT k point) is BASIC's PLOT k,x,y.  VDU sends the low byte
; of each number, so x and x/256 give the two bytes of x.
(DEFUN PLOT (K P)
   (VDU 25 K (CAR P) (QUOTIENT (CAR P) 256) (CDR P) (QUOTIENT (CDR P) 256)))

; ---- The cube ----

; The 8 corners of a cube of half-width S, turned so that SA and
; CA are the sine and cosine of its turn, as percentages.
; HX, HY and HZ are where the cube's own x, y and z axes point on
; the screen, each S long.  Corner number i is at -S or +S along
; each axis as bit 0 (x), bit 1 (y) and bit 2 (z) of i is 0 or 1.
(DEFUN CORNERS (S (HX) (HY) (HZ) (P) (DX) (DY))
   (SETQ HX (CONS (QUOTIENT (TIMES S CA) 100)
                  (QUOTIENT (TIMES (QUOTIENT (TIMES S SA) 100) TIP-S) 100)))
   (SETQ HY (CONS 0 (QUOTIENT (TIMES S TIP-C) 100)))
   (SETQ HZ (CONS (QUOTIENT (TIMES S SA) 100)
                  (MINUS (QUOTIENT (TIMES (QUOTIENT (TIMES S CA) 100) TIP-S) 100))))
   (SETQ P (SUB (SUB (SUB CENTRE HX) HY) HZ))
   (SETQ DX (ADD HX HX))
   (SETQ DY (ADD HY HY))
   (APPEND (FACE P) (FACE (ADD P (ADD HZ HZ)))))

; The four corners of a face, starting at its corner P
(DEFUN FACE (P)
   (LIST P (ADD P DX) (ADD P DY) (ADD (ADD P DX) DY)))

; Draw all 12 edges in one pen path: 4 moves, and 13 draws a line
; without its last point, so that in exclusive-or the corners
; where lines meet aren't rubbed out.
(DEFUN DRAW-CUBE (P0 P1 P2 P3 P4 P5 P6 P7)
   (PLOT 4 P0) (PLOT 13 P1) (PLOT 13 P3) (PLOT 13 P2) (PLOT 13 P0)
   (PLOT 13 P4) (PLOT 13 P5) (PLOT 13 P7) (PLOT 13 P6) (PLOT 13 P4)
   (PLOT 4 P1) (PLOT 13 P5)
   (PLOT 4 P3) (PLOT 13 P7)
   (PLOT 4 P2) (PLOT 13 P6))

; Spin the cube for FRAMES pictures, turning STEP times 6 degrees
; a picture.  Each picture is worked out while the old one is
; still on the screen; then the old one is rubbed out and the
; new one drawn.  The cosine is the sine 90 degrees (15 steps) on.
; The screen is cleared first, as in SPIN.
(DEFUN SPIN-CUBE (FRAMES (STEP . 1) (SL) (CL) (SA) (CA) (OLD) (NEW))
   (SETQ SL SINES)
   (SETQ CL (SKIP SINES 15))
   (VDU 12)
   (WITH-XOR
      (REPEAT FRAMES
         (SETQ SA (CAR SL))
         (SETQ CA (CAR CL))
         (SETQ NEW (CORNERS 200))
         (COND (OLD (APPLY DRAW-CUBE OLD)))
         (APPLY DRAW-CUBE NEW)
         (SETQ OLD NEW)
         (TURN SL STEP)
         (TURN CL STEP)))
   'DONE)
```
