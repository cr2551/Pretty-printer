(define primitive-int? number?)


(define rational 'rational)

(define (rational? l) 
  (cond
  ((primitive-int? l) #t)
   ((not (pair? l)) #f )
   ((null? l) #f)
   ((not (b= (length l) 3)) #f)
   ((not(eq? (car l) rational)) #f)
   ((not (primitive-int? (cadr l)) ) #f)
   ((not (primitive-int? (caddr l))) #f)
   ((b= (caddr l) 0) #f)
   (else #t)
   
   )
)



(define (number? x)
  (cond
    ((primitive-int? x) #t)
    ((rational? x) #t)
    (else #f)
  )
)

(define (simplify x)
  (if (primitive-int? x) x
    (make-rational (cadr x) (caddr x)))
)


(define (numerator r)
  (define num (simplify r))

  (cond
  ((primitive-int? num) num)
  ((rational? num) (cadr num))
  )
)



(define (denominator r)
  (define num (simplify r))
  (cond
    ((primitive-int? num) 1)
    ((rational? num) (caddr num))
  )
)

(define (eqv? x y)
  (if (and (primitive-int? x) (primitive-int? y)) (b= x y)
    (if (and (rational? x) (rational? y)) 
        (b= (b* (numerator x) (denominator y)) (b* (denominator x) (numerator y)))
         
    (eq? x y)
    )
  )
)



(define (equal? x y)
  (cond
    ((eqv? x y) #t)
    ((pair? x)
     (if (pair? y)
        (if (equal? (car x) (car y))
          (equal? (cdr x) (cdr y))
             #f)
         #f))
    (else #f))
  )



(define (int-abs n)
  (if (b< n 0) (b- 0 n) n))


(define (abs num)
  (make-rational (int-abs (numerator num))
                 (int-abs (denominator num)))
)

(define (repeated-subtraction a b num)
  (cond 
  ((b< a b) num)
  (else (repeated-subtraction (b- a b) b (b+ num 1)))
  )
)


(define (quotient a b)
  (define q
  (cond
  ((= b 0)  (b/ a b))
  ((= a 0)  0)
  (else 
    (repeated-subtraction  (int-abs a)  (int-abs b) 0))
  ))
  (if (eq? (b< a 0) (b< b 0)) q
    (b- 0 q))
)


(define (remainder a b)
  (define q (quotient  a b))
  (b- a (b* q b)) 
)



(define (integer? x) 
  (cond
  ((primitive-int? x) #t)
  ((rational? x) (= (remainder (numerator x) (denominator x)) 0))
  (else #f)
  ) 
)


; gcd(a, b) = gcd(b, a mod b)
; source: Khan Academy, https://www.khanacademy.org/computing/computer-science/cryptography/modarithmetic/a/the-euclidean-algorithm
(define (bin-gcd a b)
  (if (b= b 0)
      (int-abs a)
      (bin-gcd (int-abs b) (remainder (int-abs a) (int-abs b)))))

(define (gcd . l)
  (if (null? l) 0
  (bin-gcd (car l) (apply gcd (cdr l)))
)
)

(define (bin-lcm x y)
  (if (or (b= x 0) (b= y 0)) 0
      (int-abs (b* (b/ x (gcd x y)) y))))

(define (lcm . l)
  (if (null? l) 1
      (bin-lcm (car l) (apply lcm (cdr l)))))


(define (zero? n)  
  (cond
    ((primitive-int? n) (bzero? n))
    ((rational? n) (= (numerator n) 0))
  )
)

(define (positive? n)  
  (cond
    ((primitive-int? n) (bpositive? n))
    ((rational? n) ( or
      (and (< (numerator n) 0) (< (denominator n) 0))
      (and (> (numerator n) 0) (> (denominator n) 0))
      )
    )
  )
)

(define (negative? n)  
  (cond
    ((primitive-int? n) (bnegative? n))
    ((rational? n) 
      (and (not (b= (numerator n) 0))
      (xor (bnegative? (numerator n)) (bnegative? (denominator n) )))
    )
  )
)

(define (make-rational a b) 

  
  (define rat-gcd (gcd (int-abs a) (int-abs b)))
  (define new-a (if (b< b 0) (b- 0 (b/ a rat-gcd)) (b/ a rat-gcd)))
  (define new-b (b/ (int-abs b) rat-gcd))

  (if (= 1 new-b) new-a ; jus return the integer if b is 1
    (list 'rational new-a new-b)
  )

)

(define (rational-comparison x y op)
  (define numx (numerator x))
  (define numy (numerator y))

  (define denx (denominator x))
  (define deny (denominator y))

  ; (if (b= denx deny)
   ; (op numx numy))
    
  
    ; otherwise compute lcm
  (define lcd (lcm denx deny) )
  (define scalex (b/ lcd (denominator x)))
  (define scaley (b/ lcd (denominator y)))
  (op (b* scalex numx) (b* scaley numy))

)


(define (b> x y) (b< y x))
(define (b<= x y) (or (b= x y) (b< x y)))
(define (b>= x y) (or (b= x y) (b> x y)))

(define (= x y . l)
  (if (null? l) (eqv? x y)
      (and (eqv? x y) (apply = (cons y l)))))

(define (< x y . l)
  (if (null? l) (rational-comparison x y b<)
      (and (rational-comparison x y b<) (apply < (cons y l)))))

(define (> x y . l)
  (if (null? l) (rational-comparison x y b>)
      (and (rational-comparison x y b>) (apply > (cons y l)))))

(define (<= x y . l)
  (if (null? l) (rational-comparison x y b<=)
      (and (rational-comparison x y b<=) (apply <= (cons y l)))))

(define (>= x y . l)
  (if (null? l) (rational-comparison x y b>=)
      (and (rational-comparison x y b>=) (apply >= (cons y l)))))

(define (bzero? x) (b= x 0))
(define (bpositive? x) (b< 0 x))
(define (bnegative? x) (b< x 0))

(define (binmin x y) 
  (if (<= x y) x
    y
  )
)

(define (binmax x y) 
  (if (>= x y) x
    y
  )
)

(define (min x . l)
  (if (null? l) x
    (apply min (cons (binmin x (car l)) (cdr l)))
  )

)

(define (max x . l)
  (if (null? l) x
    (apply max (cons (binmax x (car l)) (cdr l)))
  )
)

(define (rational-add-sub x y op)
  
  (define denx (denominator x))
  (define deny (denominator y))
    ; otherwise compute lcm
  (define lcd (lcm denx deny) )
  (define scalex (b/ lcd denx ))
  (define scaley (b/ lcd deny))
  (make-rational (op (b* scalex (numerator x)) (b* scaley (numerator y))) lcd)
)

(define (rational-mult x y)
  
  (define denx (denominator x))
  (define deny (denominator y))

  (make-rational (b* (numerator x) (numerator y)) (b* denx deny))
  
)


(define (rational-div x y)
  (define denx (denominator x))
  (define deny (denominator y))

    (make-rational (b* (numerator x) deny) (b* (numerator y) denx))
    
)

(define (+ . l)
  (if (null? l) 0
      (rational-add-sub (car l) (apply + (cdr l)) b+)))
  

(define (accumulate-left op accumulated remaining)
  (if (null? remaining) 
    accumulated
    (accumulate-left op
                (op accumulated (car remaining))
                (cdr remaining))
  )
)

(define (subtract-two x y)
  (rational-add-sub x y b-)
)


(define (- x . l)
  (if (null? l) (subtract-two 0 x)
      (accumulate-left subtract-two x l)
  )
)


(define (* . l)
  (if (null? l) 1
      (rational-mult (car l) (apply * (cdr l)))))


(define (/ x . l)
  (if (null? l) (rational-div 1 x)
      (accumulate-left rational-div x l))
)


(define (assq key alist)
  (cond
    ((null? alist)  #f)
    ((eq? key (car (car alist))) (car alist))
     (else (assq key (cdr alist)))
    )
)

(define (assv key alist)
  (cond
    ((null? alist)  #f)
    ((eqv? key (car (car alist))) (car alist))
    (else (assv key (cdr alist)))
    )
)

(define (assoc key alist)
  (cond
    ((null? alist) #f)
    ((equal? key (car (car alist))) (car alist))
    (else (assoc key (cdr alist)))
    )
  )



(define (not b) (if b #f #t))
(define (and x y) (if x y #f))
(define (or x y) (if x #t y))
(define (xor x y) (and (or x y) (not (and x y))))

(define (caar x) (car (car x)))
(define (cadr x) (car (cdr x)))
(define (cdar x) (cdr (car x)))
(define (cddr x) (cdr (cdr x)))
(define (caaar x) (car (car (car x))))
(define (caadr x) (car (car (cdr x))))
(define (cadar x) (car (cdr (car x))))
(define (caddr x) (car (cdr (cdr x))))
(define (cdaar x) (cdr (car (car x))))
(define (cdadr x) (cdr (car (cdr x))))
(define (cddar x) (cdr (cdr (car x))))
(define (cdddr x) (cdr (cdr (cdr x))))
(define (caaaar x) (car (car (car (car x)))))
(define (caaadr x) (car (car (car (cdr x)))))
(define (caadar x) (car (car (cdr (car x)))))
(define (caaddr x) (car (car (cdr (cdr x)))))
(define (cadaar x) (car (cdr (car (car x)))))
(define (cadadr x) (car (cdr (car (cdr x)))))
(define (caddar x) (car (cdr (cdr (car x)))))
(define (cadddr x) (car (cdr (cdr (cdr x)))))
(define (cdaaar x) (cdr (car (car (car x)))))
(define (cdaadr x) (cdr (car (car (cdr x)))))
(define (cdadar x) (cdr (car (cdr (car x)))))
(define (cdaddr x) (cdr (car (cdr (cdr x)))))
(define (cddaar x) (cdr (cdr (car (car x)))))
(define (cddadr x) (cdr (cdr (car (cdr x)))))
(define (cdddar x) (cdr (cdr (cdr (car x)))))
(define (cddddr x) (cdr (cdr (cdr (cdr x)))))

(define (list . l) l)

(define (length l)
  (if (null? l) 0
      (b+ 1 (length (cdr l)))))

; n-ary map not yet implemented
(define (map f l)
  (if (null? l) '()
      (cons (f (car l)) (map f (cdr l)))))

; n-ary for-each not yet implemented
(define (for-each f l)
  (if (null? l) '()
      (begin (f (car l)) (for-each f (cdr l)))))

(define (eof-object? x)
  (eq? x 'end-of-file))

(define (w x)
  (cond
    ((primitive-int? x)
     (write x))

    ((rational? x)
     (write (numerator x))
     (if (b= (denominator x) 1) #t
      (begin (display "/") (write (denominator x)))))


    ((null? x)
     (display "()"))

    ((pair? x)
     (display "(")
     (w (car x))
     (w-tail (cdr x)))

    (else
     (write x))))

(define (w-tail tail)
  (cond
    ((null? tail)
     (display ")"))

    ((pair? tail)
     (display " ")
     (w (car tail))
     (w-tail (cdr tail)))

    (else
     (display " . ")
     (w tail)
     (display ")"))))
