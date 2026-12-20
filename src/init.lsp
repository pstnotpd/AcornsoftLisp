(setq version 5)

(setq linewidth 31)

(setq defun '(lambda x_ (set (car x_) (cons (quote lambda) (cdr x_))) (car x_)))

(defun charcount (x left)
  (cond
    ((atom x) (cond ((greaterp left (chars x)) (difference left (chars x)))))
    ((loop
      (until (atom x) (charcount x (difference left (cond (x 4) (t -2)))))
      (while (setq left (charcount (car x) (sub1 left))))
      (setq x (cdr x))))))

(defun edit l
  (sprint (eval (car l)))
  (printc)
  (set (car l) (sed (eval (car l)))))

(defun sprint (x (n . 0))
  (cond
    ((or (atom x) (charcount x (difference linewidth n))) (princ x))
    ((princ lpar)
     (sprint (car x) n)
     (setq n (plus n 3))
     (loop
      (setq x (cdr x))
      (cond ((and x (atom x)) (princ period x)))
      (until (atom x) (princ rpar))
      (xtab n)
      (sprint (car x) n)))))

(defun sed (a (q))
  (loop
   (setq q (princ (getchar)))
   (until (eq q (quote b)) a)
   (setq a (cond
	     ((eq q (quote r)) (printc) (read))
	     ((eq q cr) (sprint a) (printc) a)
	     ((eq q (quote c)) (printc) (cons (read) a))
	     ((atom a) (princ (quote *)) a)
	     ((eq q (quote d)) (cons (car a) (sed (cdr a))))
	     ((eq q (quote a)) (cons (sed (car a)) (cdr a)))
	     ((eq q (quote x)) (cdr a))
	     (t (princ '?) a)))))

(defun xtab (s)
  (printc)
  (loop
   (until (minusp (setq s (difference s 1))))
   (princ blank)))

(defun append (a b)
  (cond ((atom a) b)
        (t (cons (car a) (append (cdr a) b)))))

; ~x reads as (quasiquote x): qq_ turns the template into code
; that builds it, which is then evaluated where ~ was used
(defun qq_ (x_)
  (cond
    ((atom x_) (list (quote quote) x_))
    ((eq (car x_) (quote unquote)) (cadr x_))
    ((and (not (atom (car x_))) (eq (caar x_) (quote unquote-splicing)))
     (list (quote append) (cadr (car x_)) (qq_ (cdr x_))))
    (t (list (quote cons) (qq_ (car x_)) (qq_ (cdr x_))))))

(defun quasiquote x_ (eval (qq_ (car x_))))

; (defmacro name l body): l is bound to the list of unevaluated
; arguments; (defmacro name (a b) body): a and b are bound to one
; unevaluated argument each.  The value of body is evaluated in
; place of the call
(setq defmacro
  '(lambda x_ (set (car x_) (cons (quote macro) (cdr x_))) (car x_)))

(save 'image)

(* 'exit)
