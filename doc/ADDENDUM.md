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

## 23.18 Random numbers: RANDOM

The programs so far have done exactly the same thing every time they were run. LISP 6.00 has a function that changes this: `RANDOM` gives numbers that cannot be predicted, for games, simulations and pictures. It is built into LISP, so it needs no file and no extra hardware. The examples in this section are kept on the disc in the file `CHANCE`, which can be loaded with

```lisp
(* 'EXEC! CHANCE)
```

### Dice

`RANDOM` takes a number *n*, and gives one of the *n* numbers from 0 to *n* − 1, each as likely as the others. `(RANDOM 2)` is 0 or 1, like the toss of a coin. The numbers on a die start from 1 instead of 0, so 1 has to be added:

```lisp
(DEFUN DIE () (ADD1 (RANDOM 6)))
```

`(LIST (DIE) (DIE) (DIE) (DIE) (DIE))` might give `(2 1 4 5 4)`. More generally, a number from `LO` to `HI` is found by counting how many numbers there are to choose from:

```lisp
(DEFUN BETWEEN (LO HI)
   (PLUS LO (RANDOM (ADD1 (DIFFERENCE HI LO)))))
```

`(BETWEEN -10 10)` chooses from 21 numbers. The largest *n* that `RANDOM` accepts is 32767, and `(RANDOM 0)` gives an error, since there is nothing to choose from.

Is the die a fair one? `TALLY` throws it `N` times, and counts how often each number comes up:

```lisp
(DEFUN TALLY (N (L))
   (SETQ L (LIST 0 0 0 0 0 0))
   (LOOP
      (UNTIL (ZEROP N) L)
      (BUMP (NTH-TAIL L (RANDOM 6)))
      (SETQ N (SUB1 N))))
```

```lisp
(DEFUN BUMP (L) (RPLACA L (ADD1 (CAR L))))
```

```lisp
(DEFUN NTH-TAIL (L N)
   (LOOP
      (UNTIL (ZEROP N) L)
      (SETQ L (CDR L))
      (SETQ N (SUB1 N))))
```

The six counts are kept in a list. `NTH-TAIL` steps along it to a random place, and `BUMP` uses `RPLACA` to change the count that it finds there. Since `RPLACA` alters the list itself, `TALLY` must start by making a new one with `LIST`. If it started with the quoted list `'(0 0 0 0 0 0)`, the counts would be stored in the definition of `TALLY`, and the next call would carry on from them.

`(TALLY 600)` gave `(104 98 95 109 112 82)` on one occasion and `(99 94 106 99 110 92)` on another. The counts should be near 100, but it would be suspicious if they were all exactly 100: differences of 10 or so are what chance produces.

### Choosing from a list

A LISP program more often wants a random *thing* than a random number. `PICK` gives a random member of a list, using `NTH-TAIL` again, and `SIZE` to count the members:

```lisp
(DEFUN PICK (L) (CAR (NTH-TAIL L (RANDOM (SIZE L)))))
```

```lisp
(DEFUN SIZE (L (N . 0))
   (LOOP
      (WHILE L N)
      (SETQ N (ADD1 N))
      (SETQ L (CDR L))))
```

With a few words to choose from, and a quasiquoted template as in section 23.13, this is enough to make the computer talk:

```lisp
(SETQ NOUNS '(DOG ROBOT TEACHER PARROT))
(SETQ VERBS '(CHASES ADMIRES PAINTS))
```

```lisp
(DEFUN SENTENCE ()
   ~(THE ,(PICK NOUNS) ,(PICK VERBS) THE ,(PICK NOUNS)))
```

`(SENTENCE)` may give `(THE PARROT ADMIRES THE TEACHER)`, or `(THE DOG CHASES THE DOG)`.

### Where the numbers come from

A computer cannot throw dice. `RANDOM` keeps a number of 16 bits, and scrambles it each time by shifting its bits along and feeding some of them back in. On its own, such a scheme gives the same series after every start. `RANDOM` therefore also mixes in the computer's clock, which counts hundredths of a second, so the series depends on exactly when each number was asked for. The price is that a series cannot be repeated on purpose. A program that needs the same "random" numbers twice should keep them in a list.

### Points to remember

- `(RANDOM n)` gives a number from 0 to *n* − 1. Add 1 for a die.
- *n* can be from 1 to 32767.
- A series of random numbers cannot be repeated. Keep the numbers in a list if they are needed again.
- `RPLACA` changes the list it is given, so give it a list made with `LIST` or `CONS`, not a quoted one.

### Suggestions for further work

1. Throw two dice at a time, and count how often each total from 2 to 12 comes up. Why is 7 the commonest?
2. Write `SHUFFLE`, which puts the members of a list in a random order, and use it to deal hands of cards.
3. Make `SENTENCE` choose at random between several kinds of sentence, some of which contain other sentences.

### The complete listing

```lisp
; CHANCE - dice, choices and sentences with RANDOM, for LISP 6.00
; See section 23.18 of the addendum.

; A throw of a die
(DEFUN DIE () (ADD1 (RANDOM 6)))

; A random number from LO to HI
(DEFUN BETWEEN (LO HI)
   (PLUS LO (RANDOM (ADD1 (DIFFERENCE HI LO)))))

; Throw a die N times, and count how often each number comes up
(DEFUN TALLY (N (L))
   (SETQ L (LIST 0 0 0 0 0 0))
   (LOOP
      (UNTIL (ZEROP N) L)
      (BUMP (NTH-TAIL L (RANDOM 6)))
      (SETQ N (SUB1 N))))

(DEFUN BUMP (L) (RPLACA L (ADD1 (CAR L))))

; The list L without its first N members
(DEFUN NTH-TAIL (L N)
   (LOOP
      (UNTIL (ZEROP N) L)
      (SETQ L (CDR L))
      (SETQ N (SUB1 N))))

; A random member of the list L
(DEFUN PICK (L) (CAR (NTH-TAIL L (RANDOM (SIZE L)))))

(DEFUN SIZE (L (N . 0))
   (LOOP
      (WHILE L N)
      (SETQ N (ADD1 N))
      (SETQ L (CDR L))))

(SETQ NOUNS '(DOG ROBOT TEACHER PARROT))
(SETQ VERBS '(CHASES ADMIRES PAINTS))

(DEFUN SENTENCE ()
   ~(THE ,(PICK NOUNS) ,(PICK VERBS) THE ,(PICK NOUNS)))
```

## 23.19 Calculating with fractions: REALS and MATHRAM

LISP's numbers are whole numbers from −32768 to 32767. The programs `SHAPES` and `CUBE` got round this by scaling their sines, at the cost of some care to avoid overflow. This section describes another way. `MATHRAM` is a machine-code program of about 10K that sits in a bank of sideways RAM next to LISP, and calculates in *floating point*, as BASIC does. This and the next three sections all make use of it, and need LISP 6.00 and a computer with sideways RAM.

### Loading MATHRAM

`MATHRAM` must be in sideways *RAM*. It keeps its numbers in the rest of its own bank, so they take none of LISP's memory; it would not work as a ROM. On a Master, it is loaded together with LISP from the disc:

```
*SRLOAD R.LISP600 8000 4
*SRLOAD R.MATHRAM 8000 5
```

CTRL-BREAK must then be pressed, to let the computer find the new programs. On a Model B, use the loader supplied with the sideways RAM board, and leave the bank that holds `MATHRAM` writable. After `*LISP`, the file `MATHS` defines the LISP functions that make use of it:

```lisp
(* 'EXEC! MATHS)
```

This takes about 20 seconds, and is needed for everything that follows. The functions described in this section are in the file `REALS`, which is loaded after it:

```lisp
(* 'EXEC! REALS)
```

### Floating-point numbers

Scientists write very large and very small numbers as a few digits and a power of ten, such as 3.14 × 10⁶. The power says where the decimal point belongs, so that the point can "float" to wherever it is needed. The computer does the same with powers of two. Each number takes five bytes, one for the power and four for the digits, which is enough for about nine decimal digits and for numbers of up to 38 figures.

In LISP such a number is a list of its five bytes. `FLOAT` makes one from a whole number: `(FLOAT 7)` is `(131 96 0 0 0)`. The first byte is 128 more than the power of two, and the others are the digits, in binary. There is no need to understand these lists, any more than there is in BASIC, as `FSHOW` turns one into something that can be read.

A fraction is typed with a decimal point: `'3.14`, `'-0.5` or, with a power of ten, `'6.02E23`. There must be a digit before the point. To LISP itself such a thing is not a number, but an identifier with an unusual name. It therefore needs a quote, just like any other identifier that stands for itself, and `PLUS` can do nothing with it. Only `MATHRAM` knows how to read it. `(FLOAT '3.14)` gives its list of bytes, but this is seldom needed, as the functions below also take decimals as they are.

A point straight after a digit is always read in this way. A dotted pair of numbers must therefore be written with spaces, as in `(1 . 2)`, since `(1.2)` is a list containing the fraction 1.2. This is new in LISP 6.00.

A fraction can also be given as a dotted pair of a whole number and a power of ten: `'(314 . -2)` is 314 hundredths, or 3.14. This is convenient when a program has to make a fraction out of whole numbers, for it can do so with `CONS`.

### Doing sums

`FADD`, `FSUB`, `FMUL` and `FDIV` add, subtract, multiply and divide. Each takes two numbers and gives the answer as a list of bytes, which can be handed straight to the next calculation. For example,

| Expression | Value |
|---|---|
| `(FSHOW (FDIV 1 3))` | `0.333333333` |
| `(FSHOW (FADD '0.1 '0.2))` | `0.3` |
| `(FSHOW (FMUL '123.4567 '2.5))` | `308.64175` |
| `(FSHOW (FMUL 300 300))` | `90000` |
| `(FSHOW (FDIV 355 113))` | `3.14159292` |
| `(FSHOW (FMUL 30000 (FMUL 30000 30000)))` | `2.7E13` |

The product 300 × 300 would have given an overflow error with `TIMES`. In the last answer, `E13` means "times 10 to the power 13". 355 ÷ 113 is a well-known approximation to π, correct to six decimal places.

Note that the arguments can be of four kinds: whole numbers, decimals, pairs, and the lists of bytes that come from other calculations. `FLOAT` tells them apart, and every function uses it on its arguments:

```lisp
(DEFUN FLOAT (X (M))
   (COND
      ((M-DECIMAL X) (SETQ X (BYTES 1546 5)))
      ((OR (NUMBERP X) (NUMBERP (CDR X)))
         (SETQ M (MATRIX (LIST (LIST X))))
         (M-CALL 20 M 0 0 0 0 1)
         (SETQ X (BYTES 1546 5))
         (MFREE M)))
   X)
```

The function `M-DECIMAL` in `MATHS` recognises a decimal, as it is an atom but not a number, and sends its characters to `MATHRAM`. For anything else its value is NIL. An identifier that is no number, such as `FRED`, gives the error `(NOT A NUMBER)`. A whole number is recognised by `NUMBERP`, and a pair by having a number as its `CDR`. Anything else must be a list of bytes already, and is left alone. For these two the conversion is also done by `MATHRAM`, which is asked to put the number into a table of one element, and to give back its five bytes. Section 23.20 is about such tables.

Converting is slow: on a Model B, `(FADD 1 2)` takes 0.4 seconds and `(FADD '1.5 '2.25)` 0.6, but a sum takes only 0.07 seconds if both numbers have been converted. A program that uses a number many times should therefore convert it once, and keep the result:

```lisp
(SETQ RATE (FLOAT '1.05))
```

`REALS` does this for two constants: `PI`, which is 3.14159265, and `EXP1`, which is 2.71828183, the number *e*.

### Sines and logarithms

`REALS` also has seven functions of one number, with a floating-point answer: `FSIN`, `FCOS`, `FTAN`, `FATN`, `FSQRT`, `FEXP` for *e* to the power *x*, and `FLN` for the natural logarithm. Angles are in degrees:

| Expression | Value |
|---|---|
| `(FSHOW (FSIN '30.5))` | `0.507538363` |
| `(FSHOW (FATN 1))` | `45` |
| `(FSHOW (FSQRT 2))` | `1.41421356` |
| `(FSHOW (FLN 10))` | `2.30258509` |

Section 23.21 has forms of the same functions that give whole numbers, or work on many numbers at once.

### Returning to whole numbers

The value of `FSHOW` is meant for printing. It is a proper number if the answer happens to be a whole number that LISP can hold, but `0.3` is only an identifier, and `PLUS` cannot add anything to it. The functions of `REALS` can, but the digits that `FSHOW` left out are lost, so it is better to go on with the original list of bytes.

To carry on in ordinary LISP, use `FIX`, which gives the nearest whole number. `(FIX (FDIV 22 7))` is 3. To keep some decimal places, multiply first: `(FIX (FMUL (FDIV 22 7) 1000))` is 3143. The answer must fit in LISP's range, so `(FIX (FMUL 300 300))` gives the error `(TOO LARGE FOR AN INTEGER)`.

`FLESS` compares two numbers. It subtracts them, and looks at the sign of the answer, which is in the second byte:

```lisp
(DEFUN FLESS (X Y)
   (GREATERP (CADR (FSUB X Y)) 127))
```

### Two examples

`MEAN` finds the average of a list of numbers, and is an ordinary LISP loop:

```lisp
(DEFUN MEAN (L (SUM . 0) (N . 0))
   (LOOP
      (WHILE L (FDIV SUM N))
      (SETQ SUM (FADD SUM (CAR L)))
      (SETQ N (ADD1 N))
      (SETQ L (CDR L))))
```

`(FSHOW (MEAN '(3 4 4 5 6)))` is `4.4`. The variable `SUM` starts as the whole number 0, and becomes a list of bytes at the first addition.

`ROOT` finds a square root by a method known since antiquity. If the guess *g* is too small, then *x* ÷ *g* is too large, and the average of the two is a better guess than either:

```lisp
(DEFUN ROOT (X (N . 6) (G . 1))
   (SETQ X (FLOAT X))
   (LOOP
      (UNTIL (ZEROP N) G)
      (SETQ G (FMUL (FADD G (FDIV X G)) '0.5))
      (SETQ N (SUB1 N))))
```

Multiplying by 0.5 halves the sum. For the square root of 2, starting from 1, the first four improvements are

```
1.5
1.41666667
1.41421569
1.41421356
```

The number of correct digits roughly doubles at every step, and the fourth answer is right to all nine. `FSQRT` is much faster, as its method is built into `MATHRAM`.

### Rounding

Nine digits are plenty for most purposes, but they are not endless, and most fractions cannot be stored exactly. One tenth is an example: in binary it has a repeating pattern, just as one third has in decimal. The errors can be made visible by adding 0.1 ten times:

```lisp
(SETQ X 0)
(SETQ N 10)
(LOOP
   (UNTIL (ZEROP N) (FSHOW X))
   (SETQ X (FADD X '0.1))
   (SETQ N (SUB1 N)))
```

The value is 1, as expected. But `(FSHOW (FSUB X 1))` is `4.65661287E-10`, and not 0: the sum is too large by about half a thousand-millionth, too little for `FSHOW` to show. It follows that a program should never test whether two calculated fractions are *equal*. It should test whether they differ by less than some small amount.

### What happens underneath

All this rests on one function. The link between LISP and `MATHRAM` is the function `OSWORD`, also new in LISP 6.00. `(OSWORD n list)` stores the numbers in the list as bytes in a buffer at 1536, and calls the operating system's `OSWORD` routine with the number *n*. The system offers each number that it does not know to the programs in the sideways banks, and `MATHRAM` answers to 179. The reply is left in the buffer, where `PEEK` can read a single byte, and `(BYTES address n)`, another new function, gives a list of several. This call asks for the whole number 7 in floating point:

```lisp
(PROGN
   (OSWORD 179 '(14 14 5 255 7 0 0 0 0))
   (BYTES 1539 6))
```

The value is `(0 131 96 0 0 0)`. The 0 says that all went well, and the others are the five bytes of the number 7, as BASIC would store it. The `PROGN` is necessary: LISP uses the same buffer to read what is typed, so the reply would be gone by the time a second line had been entered.

`REALS` makes such calls in the function `F-CALL`, and `MATHS` has a similar function, `M-CALL`. Both also turn a bad reply into an error message such as `(DIVISION BY ZERO)`. The [guide to MATHS](../src/maths/README.md) describes every operation.

### Points to remember

- `MATHRAM` must be in sideways RAM that can be written to, and `MATHS` must be loaded before `REALS`.
- Write 3.14 as `'3.14`, and put spaces round the dot of a dotted pair.
- Do not use `PI` or `EXP1` as the names of variables of your own, or their values will be lost.
- `FSHOW` is for printing, and `FIX` for returning to whole numbers.
- Convert a constant once with `FLOAT`, and not every time round a loop.
- Do not test calculated fractions for equality.

### Suggestions for further work

1. Write `CELSIUS` and `FAHRENHEIT` to convert temperatures. `(FSHOW (FADD (FMUL (FDIV 9 5) 37) 32))` should be 98.6.
2. Make `ROOT` stop by itself when an improvement changes the guess by less than a given amount.
3. Add 1 + 1/1 + 1/2 + 1/6 + 1/24 and so on, dividing each term by the next whole number to get the one after it. How many terms does it take to find *e*, 2.71828183?

### The complete listing

```lisp
; REALS - calculating with fractions, for LISP 6.00
; See section 23.19 of the addendum.
; Needs MATHRAM in sideways RAM, and MATHS loaded.
;
; A floating-point number is a list of 5 bytes.  Every function
; here also takes an integer, a quoted decimal such as '3.14 or
; '6.02E23, or a pair such as (314 . -2) for 3.14.

; X as a list of 5 bytes
(DEFUN FLOAT (X (M))
   (COND
      ((M-DECIMAL X) (SETQ X (BYTES 1546 5)))
      ((OR (NUMBERP X) (NUMBERP (CDR X)))
         (SETQ M (MATRIX (LIST (LIST X))))
         (M-CALL 20 M 0 0 0 0 1)
         (SETQ X (BYTES 1546 5))
         (MFREE M)))
   X)

; X for printing: an integer, or an identifier such as 3.14
(DEFUN FSHOW (X (M))
   (SETQ X (FLOAT X))
   (SETQ M (MZERO 1 1))
   (M-CALL 19 M 0 0 0 0 1 X)
   (SETQ X (MREF M 1 1))
   (MFREE M)
   X)

; Do operation OP of MATHRAM on X and Y
(DEFUN F-CALL (OP X Y (S))
   (OSWORD 179
      (APPEND (LIST 14 14 OP 255) (APPEND (FLOAT X) (FLOAT Y))))
   (SETQ S (PEEK 1539))
   (COND
      ((ZEROP S) (BYTES 1540 5))
      (T (ERROR (M-MESSAGE S)))))

(DEFUN FADD (X Y) (F-CALL 1 X Y))
(DEFUN FSUB (X Y) (F-CALL 2 X Y))
(DEFUN FMUL (X Y) (F-CALL 3 X Y))
(DEFUN FDIV (X Y) (F-CALL 4 X Y))

; T if X is less than Y: if X - Y has a minus sign
(DEFUN FLESS (X Y)
   (GREATERP (CADR (FSUB X Y)) 127))

; The integer nearest to X
(DEFUN FIX (X)
   (SETQ X (F-CALL 6 X 0))
   (M-INTEGER (CAR X) (CADR X)))

; Functions, with angles in degrees
(DEFUN F-FUNC (N X)
   (M-CALL 37 0 0 0 0 0 N (FLOAT X))
   (BYTES 1546 5))

(DEFUN FSIN (X) (F-FUNC 0 X))
(DEFUN FCOS (X) (F-FUNC 1 X))
(DEFUN FTAN (X) (F-FUNC 2 X))
(DEFUN FATN (X) (F-FUNC 3 X))
(DEFUN FSQRT (X) (F-FUNC 4 X))
(DEFUN FEXP (X) (F-FUNC 5 X))
(DEFUN FLN (X) (F-FUNC 6 X))

(SETQ PI (FLOAT '3.14159265))
(SETQ EXP1 (FLOAT '2.71828183))

; ---- Examples ----

; The average of a list of numbers
(DEFUN MEAN (L (SUM . 0) (N . 0))
   (LOOP
      (WHILE L (FDIV SUM N))
      (SETQ SUM (FADD SUM (CAR L)))
      (SETQ N (ADD1 N))
      (SETQ L (CDR L))))

; The square root of X, from N improvements of a guess G
(DEFUN ROOT (X (N . 6) (G . 1))
   (SETQ X (FLOAT X))
   (LOOP
      (UNTIL (ZEROP N) G)
      (SETQ G (FMUL (FADD G (FDIV X G)) '0.5))
      (SETQ N (SUB1 N))))
```

## 23.20 Tables of numbers: matrices

`MATHRAM` can work on whole tables of numbers at once. This saves a great deal of time, because LISP has to make only one call for a calculation with hundreds of steps. This section needs `MATHRAM` and the file `MATHS`, loaded as described in section 23.19. The example at the end is kept in the file `LINEFIT`:

```lisp
(* 'EXEC! LINEFIT)
```

### Making a matrix

A *matrix* is a table of numbers in rows and columns. `MATRIX` makes one from a list of its rows:

```lisp
(SETQ A (MATRIX '((2 1) (1 3))))
```

The value is 1, and this is all LISP ever sees of the matrix: a number by which to refer to it. The table itself is in the sideways RAM. `MPRINT` prints it. The rows may also contain fractions, as in `(MATRIX '((2 1.5) (0.25 3)))`. They need no quotes of their own, as the whole list is quoted already.

### Solving equations

Matrices are the natural way to handle simultaneous equations. The equations

- 2*x* + *y* = 3
- *x* + 3*y* = 5

have the multipliers of `A` above, and the right-hand sides

```lisp
(SETQ B (MATRIX '((3) (5))))
```

and `(MPRINT (SOLVE A B))` prints the answer, *x* = 0.8 and *y* = 1.4:

```
       0.8
       1.4
```

There is room to solve 23 equations at once.

### The other calculations

| Call | What it gives |
|---|---|
| `(MADD a b)`, `(MSUB a b)` | sum and difference, element by element |
| `(MMUL a b)` | product: rows of `a` times columns of `b` |
| `(MSCALE a x)` | `a` with every element multiplied by `x` |
| `(TRANSPOSE a)` | `a` with rows and columns exchanged |
| `(INVERSE a)` | the matrix that `a` must be multiplied by to give 1s on the diagonal and 0s elsewhere |
| `(DET a)` | the determinant of `a` |

With `A` as above, `(DET A)` is 5, and `(MPRINT (INVERSE A))` prints

```
       0.6      -0.2
      -0.2       0.4
```

`(MREF A 2 1)` gives the element in row 2 and column 1. Like `FSHOW` in section 23.19, it gives a number if the element is a whole number that LISP can hold, and otherwise an identifier for printing, such as `0.8`. `(MSET A 2 1 X)` changes the element to `X`. The [guide to MATHS](../src/maths/README.md#using-it-from-lisp) describes all the functions.

### Clearing up

LISP's garbage collector finds lists that are no longer needed, but it knows nothing about matrices. To LISP, the matrix `A` is just the number 1. The programmer must therefore clear up, and since there can be only 16 matrices at a time, forgetting to do so is soon noticed. `(MFREE)` frees all the matrices, and `(MFREE A)` frees `A` together with every matrix made after it.

The macro `WITH-MATRICES` is usually more convenient. It works through a series of actions like `PROGN`, frees the matrices that were made on the way, and returns the value of the last action:

```lisp
(WITH-MATRICES (DET (MMUL A A)))
```

The product is freed as soon as its determinant is known. Note that the value of `WITH-MATRICES` should not be a matrix made inside it, as that will just have been freed. The next example shows what to do instead.

### A line through measurements

Suppose that something has been measured ten times, and that the results ought to lie on a straight line, *y* = *ax* + *b*, but that every measurement is a little wrong. What are the best values of *a* and *b*? `RANDOM` (section 23.18) can supply the measurements, by taking the line *y* = 2*x* + 5 and adding an error of up to `E` either way:

```lisp
(DEFUN MEASURE (N E (L))
   (LOOP
      (UNTIL (ZEROP N) L)
      (SETQ L (CONS
         (LIST N (PLUS (TIMES 2 N) 5 (WOBBLE E))) L))
      (SETQ N (SUB1 N))))
```

```lisp
(DEFUN WOBBLE (E) (DIFFERENCE (RANDOM (PLUS E E 1)) E))
```

For example, `(SETQ PTS (MEASURE 10 2))` gave

```lisp
((1 7) (2 9) (3 13) (4 13) (5 13) (6 16) (7 19) (8 21) (9 22) (10 27))
```

The usual choice of "best" is the line for which the squares of the errors add up to as little as possible. Put the *x* values in a matrix *A*, each followed by a 1, and the *y* values in a matrix *B*. If *A*ᵀ is *A* with its rows and columns exchanged, then *a* and *b* are the solution of the equations whose multipliers are *A*ᵀ*A* and whose right-hand sides are *A*ᵀ*B*. However many measurements there are, that leaves just two equations:

```lisp
(DEFUN FIT (POINTS (R) (A) (B) (AT))
   (SETQ R (MZERO 2 1))
   (WITH-MATRICES
      (SETQ A (MATRIX (MAPC X-ROW POINTS)))
      (SETQ B (MATRIX (MAPC CDR POINTS)))
      (SETQ AT (TRANSPOSE A))
      (SOLVE (MMUL AT A) (MMUL AT B) R))
   R)
```

```lisp
(DEFUN X-ROW (P) (LIST (CAR P) 1))
```

`MAPC` applies a function to each member of a list and makes a list of the results. For the point `(3 13)`, `X-ROW` gives the row `(3 1)`, and `CDR` gives the row `(13)`.

The result must outlive `WITH-MATRICES`, so `FIT` makes an empty matrix `R` for it first. Most of the calculations accept such a matrix as an extra last argument, and store their result in it instead of making a new one. All the others are made after `R`, inside `WITH-MATRICES`, and are freed.

For the measurements above, `(MPRINT (FIT PTS))` prints

```
2.01212121
4.93333332
```

which is close to the 2 and 5 that the measurements were made from. Without any errors, `(MPRINT (FIT (MEASURE 8 0)))` prints 2 and 5.00000001. The last digit is a rounding error of the kind described in section 23.19.

### Points to remember

- A matrix is only a number to LISP. The table is in sideways RAM.
- There can be 16 matrices at most. Free them with `MFREE`, or use `WITH-MATRICES`.
- The value of `WITH-MATRICES` should not be a matrix made inside it.
- Rows and columns are counted from 1.
- One large request to `MATHRAM` is much faster than many small ones.

### Suggestions for further work

1. Use `SOLVE` to find three numbers from their sums in pairs.
2. Multiply a matrix by its inverse. Are the answers exactly 0 and 1?
3. Extend `FIT` to find the best curve *y* = *ax*² + *bx* + *c*. Only `X-ROW` and the size of `R` need to change.

### The complete listing

```lisp
; LINEFIT - the best line through measurements, for LISP 6.00
; See section 23.20 of the addendum.
; Needs MATHRAM in sideways RAM, and MATHS loaded.

; N measurements (x y) of y = 2x + 5, each up to E wrong
(DEFUN MEASURE (N E (L))
   (LOOP
      (UNTIL (ZEROP N) L)
      (SETQ L (CONS
         (LIST N (PLUS (TIMES 2 N) 5 (WOBBLE E))) L))
      (SETQ N (SUB1 N))))

; A random number from -E to E
(DEFUN WOBBLE (E) (DIFFERENCE (RANDOM (PLUS E E 1)) E))

; The line y = ax + b that lies closest to the points: a matrix
; with a in its first row and b in its second
(DEFUN FIT (POINTS (R) (A) (B) (AT))
   (SETQ R (MZERO 2 1))
   (WITH-MATRICES
      (SETQ A (MATRIX (MAPC X-ROW POINTS)))
      (SETQ B (MATRIX (MAPC CDR POINTS)))
      (SETQ AT (TRANSPOSE A))
      (SOLVE (MMUL AT A) (MMUL AT B) R))
   R)

(DEFUN X-ROW (P) (LIST (CAR P) 1))
```

## 23.21 Sines, roots and logarithms: MFUNCS

`SHAPES` had to work out its own sines, from a formula, in whole numbers. `MATHRAM` has sines and six other functions of the kind found on a scientific calculator. They are used through the file `MFUNCS`, which is loaded after `MATHS` (see section 23.19). The examples in this section are in the file `TRIG`:

```lisp
(* 'EXEC! MFUNCS)
(* 'EXEC! TRIG)
```

### The seven functions

Each function comes in two forms, one for a single number and one for a whole matrix:

| Function | For a number | *m* if left out | For a matrix |
|---|---|---|---|
| Sine | `(ISIN x m)` | 1000 | `(MSIN a)` |
| Cosine | `(ICOS x m)` | 1000 | `(MCOS a)` |
| Tangent | `(ITAN x m)` | 1000 | `(MTAN a)` |
| Arctangent | `(IATN x m)` | 1 | `(MATN a)` |
| Square root | `(ISQRT x m)` | 1 | `(MSQRT a)` |
| *e* to the power *x* | `(IEXP x m)` | 1 | `(MEXP a)` |
| Natural logarithm | `(ILN x m)` | 1000 | `(MLN a)` |

Angles are in degrees, as in `SHAPES`, and not in radians as in BASIC.

### One number at a time

The functions for a number have names that begin with `I`, for *integer*. The sine of 30 degrees is 0.5, which is not a whole number, so these functions multiply the answer by *m* before rounding it to the nearest whole number. `(ISIN 30)` is 500, or 0.5 × 1000, and `(ISIN 30 200)` is 100. The number *x* may be a fraction: `(ISIN '30.5)` is the sine of 30.5 degrees, 508.

Often there is a natural choice for *m*. A point 400 units from the origin, at an angle of 37 degrees, is

```lisp
(LIST (ICOS 37 400) (ISIN 37 400))
```

which gives `(319 241)`: compare this with the work that `SHAPES` had to do in section 23.16. In the same way, if the top of a tree is seen at an angle of 38 degrees from 25 metres away, its height above the eye is `(ITAN 38 25)`, or 20 metres. Giving the distance in centimetres, `(ITAN 38 2500)`, gives the more precise 1953. In the other direction, a road that climbs 12 metres in every 100 has a slope of 0.12, and `(IATN '0.12 10)` gives 68, for an angle of 6.8 degrees. The file `TRIG` has this as a function:

```lisp
(DEFUN SLOPE (UP) (IATN (CONS UP -2) 10))
```

The `CONS` makes a pair with a power of ten, as in section 23.19, to divide `UP` by 100. So `(SLOPE 12)` is 68.

Since both numbers in a division can be scaled alike, their scales cancel. At 5% interest, money doubles in

```lisp
(QUOTIENT (ILN 2 10000) (ILN '1.05 10000))
```

or 14 years. The result of each function must still fit in LISP's whole numbers: `(IEXP 11)` gives the error `(TOO LARGE FOR AN INTEGER)`. A square root of a negative number, or a logarithm of 0 or less, gives `(NO ROOT OR LOGARITHM)`.

### A whole matrix at a time

The functions for a matrix have names that begin with `M`. They make a new matrix, with the function of every element to about nine digits. `(MPRINT (MSIN (MATRIX '((0) (15) (30) (45)))) 12)` prints a small table of sines, in a column 12 characters wide:

```
           0
 0.258819045
         0.5
 0.707106781
```

### Distances and powers

The matrix functions are the ones to use when the steps in between are too large or too precise for LISP. The distance between two points is a good example, for 300 × 300 alone is more than 32767. `DISTANCE` leaves the squares to `MATHRAM`: a matrix of one row, multiplied by itself turned into a column, gives the sum of its squares.

```lisp
(DEFUN DISTANCE (DX DY (A))
   (WITH-MATRICES
      (SETQ A (MATRIX (LIST (LIST DX DY))))
      (MREF (MSQRT (MMUL A (TRANSPOSE A))) 1 1)))
```

`(DISTANCE 300 400)` is 500, and `(DISTANCE 100 100)` is 141.421356. `POWER` raises a number to any power, by multiplying its logarithm:

```lisp
(DEFUN POWER (X Y)
   (WITH-MATRICES
      (MREF (MEXP (MSCALE (MLN (MATRIX (LIST (LIST X)))) Y)) 1 1)))
```

`(POWER 2 10)` is 1024, `(POWER 2 '0.5)` is 1.41421356, the square root of 2, and `(POWER '1.05 10)` shows that ten years at 5% multiply a sum of money by 1.62889462.

### Speed

The matrix form is much faster for many numbers. On a Model B, 20 calls of `ISIN` take 0.8 seconds, and `MSIN` of a matrix with 20 elements takes 0.09. The sines themselves take the same time in both. The difference is the time LISP needs to make 20 calls instead of one.

### Points to remember

- Angles are in degrees.
- The functions whose names begin with `I` give a scaled whole number, and those that begin with `M` work on whole matrices. For one number to nine digits, `REALS` has a third set, whose names begin with `F` (section 23.19).
- The scale can be any whole number, such as the length of a line.
- `ISIN`, `ICOS`, `ITAN` and `ILN` multiply by 1000 if no scale is given; the others by 1.

### Suggestions for further work

1. Draw a clock face, using `ICOS` and `ISIN` to find the positions of the hours and hands.
2. Draw a random walk: start in the middle of the screen, and draw a short line in a random direction again and again.
3. Rewrite `ROSETTE` from section 23.16 with `ISIN` and `ICOS`. Is it faster?

### The complete listing

```lisp
; TRIG - distances, slopes and powers, for LISP 6.00
; See section 23.21 of the addendum.
; Needs MATHRAM in sideways RAM, and MATHS and MFUNCS loaded.

; The distance between two points that are DX apart across and DY
; apart up
(DEFUN DISTANCE (DX DY (A))
   (WITH-MATRICES
      (SETQ A (MATRIX (LIST (LIST DX DY))))
      (MREF (MSQRT (MMUL A (TRANSPOSE A))) 1 1)))

; X to the power Y.  X must be greater than 0
(DEFUN POWER (X Y)
   (WITH-MATRICES
      (MREF (MEXP (MSCALE (MLN (MATRIX (LIST (LIST X)))) Y)) 1 1)))

; The angle in tenths of a degree of a slope that climbs UP for
; every 100 across
(DEFUN SLOPE (UP) (IATN (CONS UP -2) 10))
```

## 23.22 Shapes that turn: MSHAPES and DODECA

The arrow of section 23.16 and the cube of section 23.17 spent most of their time in LISP, working out where their corners were. `MATHRAM` can do this as well: given a matrix of points, and a matrix that says how to join them, it turns the shape, finds the points on the screen, and draws the lines. The LISP functions for this are in the file `MSHAPES`. With `MATHRAM` and `MATHS` loaded as in section 23.19, type in MODE 7

```lisp
(* 'EXEC! MSHAPES)
```

and then `(MODE 4)` on a Model B, or `(MODE 129)` on a Master.

### Old shapes, faster

The file has new versions of the earlier examples:

| Call | Like | Before | With `MATHRAM` |
|---|---|---|---|
| `(FAST-CUBE 60)` | `(SPIN-CUBE 60)` | 34.3 s | 15.9 s |
| `(FAST-SPIN ARROW 10 36)` | `(SPIN ARROW 10 36)` | 74.1 s | 5.3 s |
| `(FAST-ROSETTE ARROW 45)` | `(ROSETTE ARROW 45)` | 7.9 s | 2.2 s |
| `(FAST-CIRCLE 640 512 400)` | `(POLY-CIRCLE 640 512 400)` | 1.2 s | 0.7 s |

The times are for a Model B. What remains is mostly the time that the operating system needs to draw the lines. Do not load `SHAPES` or `CUBE` together with `MSHAPES`: there is little memory to spare on a Model B, and both `SHAPES` and `MSHAPES` have an `ARROW`, written in different ways.

### A shape of your own

A shape is a matrix with a point in each row: *x* to the right, *y* up, and *z* towards the viewer, all measured from the middle of the shape. This is a pyramid, with four corners at the bottom and one at the top:

```lisp
(SETQ P (MATRIX '((-200 -150 -200) (200 -150 -200)
   (200 -150 200) (-200 -150 200) (0 250 0))))
```

A second matrix, the *path*, says how to join the points. It is a list of point numbers, counted from 1. Each means "draw a line to this point", and a minus sign means "move there without drawing":

```lisp
(SETQ E (MATRIX '((1 2 3 4 1 5 3 -2 5 4))))
```

`MDRAW` draws the shape once. Its second argument says how the shape is turned, and is made by `ROTATION` from three angles:

```lisp
(MDRAW P (ROTATION 0 30 20) E)
```

The first angle turns the shape in the plane of the screen, the second about its upright axis, and the third tips it towards the viewer. `SPIN-SHAPE` makes it spin:

```lisp
(SPIN-SHAPE P E 60 '(0 0 20) '(0 6 0))
```

draws 60 pictures. The first list has the angles to start from, and the second what to add to them after each picture. As in section 23.16, each picture is drawn in exclusive-or, and rubbed out by drawing it again.

### Hidden lines

The pyramid is a wire model, in which the lines at the back show through. To leave them out, `MATHRAM` must know about the *faces* of the shape. Each row of the matrix of faces is the direction in which a face points. For the pyramid they are the bottom, back, right, front and left:

```lisp
(SETQ FS (MATRIX '((0 -1 0) (0 1 -2) (2 1 0) (0 1 2) (-2 1 0))))
```

The bottom points straight down. The others point outwards and a little up, since the sides of a pyramid lean inwards. The path is then written differently, with a row for each edge: the two points that it joins, and the numbers of the two faces that meet there.

```lisp
(SETQ E2 (MATRIX '((1 2 1 2) (2 3 1 3) (3 4 1 4) (4 1 1 5)
   (1 5 2 5) (5 2 2 3) (3 5 3 4) (5 4 4 5))))
```

```lisp
(MDRAW P (ROTATION 0 30 20) E2 640 512 0 FS)
```

now draws a solid pyramid in the middle of the screen, at (640, 512). When both faces of an edge point away from the viewer, the edge cannot be seen and is not drawn. This simple rule is right for any solid without hollows. It also saves time: an edge that is left out need not be drawn, and drawing is the slowest part.

### A tumbling dodecahedron

The file `DODECA` puts all this together with `RANDOM`. A *dodecahedron* is a solid with 12 five-sided faces, 20 corners and 30 edges. Return to MODE 7, free the matrices, load the file, and choose the graphics mode again:

```lisp
(MODE 7)
(MFREE)
(* 'EXEC! DODECA)
(MODE 4)
(FAST-DODECA 60)
```

The 60 pictures take about 24 seconds on a Model B. The file makes three matrices when it is loaded: `DODECA`, `DODECA-FACES` and `DODECA-EDGES`. The part of the program that makes it tumble is short:

```lisp
(DEFUN TWIST () (DIFFERENCE (RANDOM 17) 8))
```

```lisp
(DEFUN FAST-DODECA (N (A . (0 0 20)) (PIC) (K))
   (WITH-MATRICES
      (SETQ PIC (PICTURE DODECA))
      (VDU 12 18 3 1)
      (LOOP
         (UNTIL (LESSP N 1))
         (SETQ K (COND ((LESSP N 10) N) (T 10)))
         (SETQ A (MSPIN DODECA DODECA-EDGES K A
            (LIST (TWIST) (TWIST) (TWIST))
            PIC 640 512 DODECA-FACES))
         (SETQ N (DIFFERENCE N K)))
      (VDU 18 0 1))
   'DONE)
```

`TWIST` is a random number of degrees from −8 to 8. `MSPIN` draws `K` pictures, turning the shape by the same three twists between each one and the next, and returns the angles it has reached. `FAST-DODECA` calls it for 10 pictures at a time, with new twists each time, so that the solid keeps changing direction without jerking about.

`PICTURE` makes a matrix in which `MATHRAM` remembers what it has drawn, so that it can rub it out.

The number 10 is a compromise. Between two calls of `MSPIN`, LISP has to build a list of numbers to send to `MATHRAM`, and this takes much longer than the arithmetic it asks for. The general rule is to ask `MATHRAM` for a lot of work in each call.

### Points to remember

- Load the files in MODE 7. A Model B has only about 1,800 bytes left in MODE 4 with `DODECA` loaded, so do not load `MFUNCS` or the examples of the earlier sections as well.
- `(MFREE)` also frees the dodecahedron. Load `DODECA` again to get it back.
- Points and faces are counted from 1.
- The rule for hidden lines is only right for solids without hollows. A star, for example, would show lines that should be hidden.
- There is no perspective: the back of a shape is as large as its front.

### Suggestions for further work

1. Draw the octahedron, which has 6 corners, 8 faces and 12 edges, and make it tumble like the dodecahedron.
2. Give `FAST-DODECA` a larger or smaller `TWIST`. When does the movement become too jerky?
3. Write a function that works out the direction of a face from three of its corners.

### The complete listing

```lisp
; DODECA - a tumbling dodecahedron, for LISP 6.00
; Needs MATHRAM in sideways RAM, and MATHS and MSHAPES loaded.
;
; Load this in MODE 7, then:
;   (MODE 4)            on a Model B  (on a Master: (MODE 129))
;   (FAST-DODECA 100)   100 pictures, turning at random

; The matrices are made now, once, so that the lists needn't stay
; in LISP's memory.  (MFREE) frees them: then load DODECA again.

; The 20 corners: those of a cube, and 12 more
(SETQ DODECA (MATRIX '(
   (-220 -220 -220) (-220 -220 220) (-220 220 -220)
   (-220 220 220) (220 -220 -220) (220 -220 220)
   (220 220 -220) (220 220 220) (0 -136 -356)
   (-136 -356 0) (-356 0 -136) (0 -136 356) (-136 356 0)
   (356 0 -136) (0 136 -356) (136 -356 0) (-356 0 136)
   (0 136 356) (136 356 0) (356 0 136))))

; The directions that the 12 faces point in
(SETQ DODECA-FACES (MATRIX '(
   (0 -1618 -1000) (-1618 -1000 0) (-1000 0 -1618)
   (0 -1618 1000) (-1618 1000 0) (1000 0 -1618)
   (0 1618 -1000) (1618 -1000 0) (-1000 0 1618)
   (0 1618 1000) (1618 1000 0) (1000 0 1618))))

; The 30 edges: from one corner to another, between two faces.
; Most start where the last one ended, which saves moving there
(SETQ DODECA-EDGES (MATRIX '(
   (8 18 10 12) (18 4 9 10) (4 17 5 9) (17 2 2 9)
   (2 12 4 9) (12 18 9 12) (1 11 2 3) (11 3 3 5)
   (3 15 3 7) (15 7 6 7) (7 19 7 11) (19 8 10 11)
   (8 20 11 12) (20 14 8 11) (14 5 6 8) (5 9 1 6)
   (9 15 3 6) (5 16 1 8) (16 6 4 8) (6 12 4 12)
   (10 16 1 4) (2 10 2 4) (10 1 1 2) (1 9 1 3) (6 20 8 12)
   (11 17 2 5) (13 19 7 10) (4 13 5 10) (13 3 5 7)
   (7 14 6 11))))

; A random number of degrees, from -8 to 8
(DEFUN TWIST () (DIFFERENCE (RANDOM 17) 8))

; Draw N pictures.  After every 10 it gets a new twist about each
; of the three axes
(DEFUN FAST-DODECA (N (A . (0 0 20)) (PIC) (K))
   (WITH-MATRICES
      (SETQ PIC (PICTURE DODECA))
      (VDU 12 18 3 1)
      (LOOP
         (UNTIL (LESSP N 1))
         (SETQ K (COND ((LESSP N 10) N) (T 10)))
         (SETQ A (MSPIN DODECA DODECA-EDGES K A
            (LIST (TWIST) (TWIST) (TWIST))
            PIC 640 512 DODECA-FACES))
         (SETQ N (DIFFERENCE N K)))
      (VDU 18 0 1))
   'DONE)

; Clear out the garbage, so that there is room for MODE 4
(RECLAIM)
```
