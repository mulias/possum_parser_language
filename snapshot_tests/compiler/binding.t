Local value variables are scoped at compile time: a binding made inside a
parser that fails is out of scope afterward, and every read must be of a
variable that is bound on all paths.

Reading a variable whose only binding is inside a failed alternative is a
compile error; the named-parser form `p = foo -> A & bar ; p | const(A)`
and the inline form behave the same.

  $ possum -p 'foo = 1 ; bar = 2 ; (foo -> A & bar) | const(A)' -i '11'
  
  Program Error: variable 'A' is unbound here: its binding is out of scope
  
  program:1:45-46:
  1 \xe2\x96\x8f foo = 1 ; bar = 2 ; (foo -> A & bar) | const(A) (esc)
    \xe2\x96\x8f                                              ^ (esc)
  
  [UnboundVariable]
  [1]

A pattern occurrence of a variable bound on only some paths is a compile
error: it would be a fresh binding on one path and an equality check on
the other.

  $ possum -p '((1 -> A) | 2) & (3 -> A)' -i '23'
  
  Program Error: variable 'A' may be unbound here: it is not bound on every path
  
  program:1:23-24:
  1 \xe2\x96\x8f ((1 -> A) | 2) & (3 -> A) (esc)
    \xe2\x96\x8f                        ^ (esc)
  
  [UnboundVariable]
  [1]

The same applies to reads.

  $ possum -p '((1 -> A) | 2) & const(A)' -i '2'
  
  Program Error: variable 'A' may be unbound here: it is not bound on every path
  
  program:1:23-24:
  1 \xe2\x96\x8f ((1 -> A) | 2) & const(A) (esc)
    \xe2\x96\x8f                        ^ (esc)
  
  [UnboundVariable]
  [1]

A binding that only becomes visible later in the parser can't be read
before it happens.

  $ possum -p 'const(A) & 1 -> A' -i '1'
  
  Program Error: variable 'A' is unbound here
  
  program:1:6-7:
  1 \xe2\x96\x8f const(A) & 1 -> A (esc)
    \xe2\x96\x8f       ^ (esc)
  
  [UnboundVariable]
  [1]

Closures capture variables by value, so capturing a variable before it is
bound is a compile error.

  $ possum -p 'many(const(A)) & 1 -> A' -i '1'
  
  Program Error: variable 'A' is unbound here
  
  program:1:5-13:
  1 \xe2\x96\x8f many(const(A)) & 1 -> A (esc)
    \xe2\x96\x8f      ^^^^^^^^ (esc)
  
  [UnboundVariable]
  [1]

Repeat bodies bind fresh each iteration and the final iteration may fail
after binding, so body bindings are out of scope after the loop.

  $ possum -p '("a" -> A) * 2 & const(A)' -i 'aa'
  
  Program Error: variable 'A' is unbound here: its binding is out of scope
  
  program:1:23-24:
  1 \xe2\x96\x8f ("a" -> A) * 2 & const(A) (esc)
    \xe2\x96\x8f                        ^ (esc)
  
  [UnboundVariable]
  [1]

Unbound variables can't be passed to functions as value arguments. Every
unbound use in the function is reported.

  $ possum -p 'f(V) = 1 -> V ; f(A) & const(A)' -i '1'
  
  Program Error: variable 'A' is unbound here
  
  program:1:18-19:
  1 \xe2\x96\x8f f(V) = 1 -> V ; f(A) & const(A) (esc)
    \xe2\x96\x8f                   ^ (esc)
  
  
  Program Error: variable 'A' is unbound here
  
  program:1:29-30:
  1 \xe2\x96\x8f f(V) = 1 -> V ; f(A) & const(A) (esc)
    \xe2\x96\x8f                              ^ (esc)
  
  [UnboundVariable]
  [1]

Binds flow left to right through array elements, so an element can't
read a variable bound by a later element.

  $ possum -p '"" $ [B, ([2] -> [B])]' -i ''
  
  Program Error: variable 'B' is unbound here
  
  program:1:6-7:
  1 \xe2\x96\x8f "" $ [B, ([2] -> [B])] (esc)
    \xe2\x96\x8f       ^ (esc)
  
  [UnboundVariable]
  [1]




A call argument and a range bound are scopes: a failed argument is still
passed to the callee, so a variable bound inside an argument is out of
scope in later arguments and after the call.

  $ possum -p 'K(X) = 5 ; "" $ (K([2] -> [B, C]) $ B)' -i ''
  
  Program Error: variable 'B' is unbound here: its binding is out of scope
  
  program:1:36-37:
  1 \xe2\x96\x8f K(X) = 5 ; "" $ (K([2] -> [B, C]) $ B) (esc)
    \xe2\x96\x8f                                     ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'K(X) = 5 ; "" $ (K([2] -> [B]) $ B)' -i ''
  
  Program Error: variable 'B' is unbound here: its binding is out of scope
  
  program:1:33-34:
  1 \xe2\x96\x8f K(X) = 5 ; "" $ (K([2] -> [B]) $ B) (esc)
    \xe2\x96\x8f                                  ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'K(X, Y) = 5 ; "" $ K([2] -> [B, C], B)' -i ''
  
  Program Error: variable 'B' is unbound here: its binding is out of scope
  
  program:1:36-37:
  1 \xe2\x96\x8f K(X, Y) = 5 ; "" $ K([2] -> [B, C], B) (esc)
    \xe2\x96\x8f                                     ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'K(X) = 5 ; "" $ [K([2] -> [B, C]), B]' -i ''
  
  Program Error: variable 'B' is unbound here: its binding is out of scope
  
  program:1:35-36:
  1 \xe2\x96\x8f K(X) = 5 ; "" $ [K([2] -> [B, C]), B] (esc)
    \xe2\x96\x8f                                    ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'k(V) = "" $ 5 ; k([2] -> [B]) $ B' -i ''
  
  Program Error: variable 'B' is unbound here: its binding is out of scope
  
  program:1:32-33:
  1 \xe2\x96\x8f k(V) = "" $ 5 ; k([2] -> [B]) $ B (esc)
    \xe2\x96\x8f                                 ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'L = "a" ; (("a" -> A) $ L).."z" $ A' -i 'b'
  
  Program Error: variable 'A' is unbound here: its binding is out of scope
  
  program:1:34-35:
  1 \xe2\x96\x8f L = "a" ; (("a" -> A) $ L).."z" $ A (esc)
    \xe2\x96\x8f                                   ^ (esc)
  
  [UnboundVariable]
  [1]

The pattern solver can solve for at most one unbound part per merge, so a
merge with a second unbound part is a compile error.

  $ possum -p 'number -> (A + B) $ [A, B]' -i '5'
  
  Program Error: variable 'B' is unbound here: a pattern can solve at most one unbound part
  
  program:1:10-17:
  1 \xe2\x96\x8f number -> (A + B) $ [A, B] (esc)
    \xe2\x96\x8f           ^^^^^^^ (esc)
  
  [UnboundVariable]
  [1]

String templates are matched like string merges: at most one unbound
variable-length segment.

  $ possum -p 'json -> "%(A)-%(B)" $ [A, B]' -i '"x-y"'
  
  Program Error: variable 'B' is unbound here: a pattern can solve at most one unbound part
  
  program:1:8-19:
  1 \xe2\x96\x8f json -> "%(A)-%(B)" $ [A, B] (esc)
    \xe2\x96\x8f         ^^^^^^^^^^^ (esc)
  
  [UnboundVariable]
  [1]

An object repeat inside a merge whose count is unbound is not something
the compiler can lower: goal binding accepts it (a sub-part is never a
merge-level solvable part, so only C counts), but pattern lowering
rejects it as unsupported.

  $ possum -p 'json -> ({A: B} * N + C) $ [N, C]' -i '{"a":1,"b":2}'
  [UnsupportedPattern]
  [1]

Two adjacent placeholders collapse — `_ + _` folds to `_` — so the merge
is solvable and matches anything.

  $ possum -p 'json -> (_ + _)' -i '[1,2]'
  [1, 2]

Repeat counts are destructured like any pattern, so a count merge with
two unbound variables is rejected.

  $ possum -p '("a" -> V) * (N + M) $ [N, M]' -i 'aaa'
  
  Program Error: variable 'M' is unbound here: a pattern can solve at most one unbound part
  
  program:1:13-20:
  1 \xe2\x96\x8f ("a" -> V) * (N + M) $ [N, M] (esc)
    \xe2\x96\x8f              ^^^^^^^ (esc)
  
  [UnboundVariable]
  [1]

Every extra unbound part is reported.

  $ possum -p 'number -> (A + B + C) $ [A, B, C]' -i '5'
  
  Program Error: variable 'B' is unbound here: a pattern can solve at most one unbound part
  
  program:1:10-21:
  1 \xe2\x96\x8f number -> (A + B + C) $ [A, B, C] (esc)
    \xe2\x96\x8f           ^^^^^^^^^^^ (esc)
  
  
  Program Error: variable 'C' is unbound here: a pattern can solve at most one unbound part
  
  program:1:10-21:
  1 \xe2\x96\x8f number -> (A + B + C) $ [A, B, C] (esc)
    \xe2\x96\x8f           ^^^^^^^^^^^ (esc)
  
  [UnboundVariable]
  [1]

Function calls in patterns are evaluated, not solved: an argument
variable with no binding occurrence anywhere in the pattern is a compile
error.

  $ possum -p '1 -> Num.Add(A, 1)' -i '1'
  
  Program Error: variable 'A' is unbound here: variables in pattern function calls must be bound
  
  program:1:13-14:
  1 \xe2\x96\x8f 1 -> Num.Add(A, 1) (esc)
    \xe2\x96\x8f              ^ (esc)
  
  [UnboundVariable]
  [1]

The same applies to the callee, which also catches misspelled function
names since an unknown UpperCamelCase name is an unbound local.

  $ possum -p '1 -> F(2)' -i '1'
  
  Program Error: variable 'F' is unbound here: variables in pattern function calls must be bound
  
  program:1:5-6:
  1 \xe2\x96\x8f 1 -> F(2) (esc)
    \xe2\x96\x8f      ^ (esc)
  
  [UnboundVariable]
  [1]

A pattern function call argument is a value, so a placeholder argument is
rejected.

  $ possum -p '2 -> Num.Add(_, 1)' -i '2'
  
  Validation Error: Placeholder underscores can only be used in patterns
  
  program:1:13-14:
  1 \xe2\x96\x8f 2 -> Num.Add(_, 1) (esc)
    \xe2\x96\x8f              ^ (esc)
  
  [PlaceholderOutsidePattern]
  [1]

An argument bound on only some paths with no binding occurrence in the
pattern is rejected too.

  $ possum -p '((1 -> A) | 2) & 3 -> Num.Add(A, 1)' -i '13'
  
  Program Error: variable 'A' is unbound here: variables in pattern function calls must be bound
  
  program:1:30-31:
  1 \xe2\x96\x8f ((1 -> A) | 2) & 3 -> Num.Add(A, 1) (esc)
    \xe2\x96\x8f                               ^ (esc)
  
  [UnboundVariable]
  [1]


A read at any depth of a pattern function call's arguments needs a
binding occurrence, even in a branch that would not run.

  $ possum -p 'K(X) = 5 ; const([5]) -> [K(A | 9)] $ 1' -i ''
  
  Program Error: variable 'A' is unbound here: variables in pattern function calls must be bound
  
  program:1:28-29:
  1 \xe2\x96\x8f K(X) = 5 ; const([5]) -> [K(A | 9)] $ 1 (esc)
    \xe2\x96\x8f                             ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'K(X) = X ; const([1]) -> [K(true ? 1 : A)] $ 1' -i ''
  
  Program Error: variable 'A' is unbound here: variables in pattern function calls must be bound
  
  program:1:39-40:
  1 \xe2\x96\x8f K(X) = X ; const([1]) -> [K(true ? 1 : A)] $ 1 (esc)
    \xe2\x96\x8f                                        ^ (esc)
  
  [UnboundVariable]
  [1]

A destructure anywhere inside a pattern function call is rejected: in an
argument, nested in an argument's array or condition, and in every
evaluated position of a pattern.

  $ possum -p 'const([1, 2]) -> [A, Array.First([2] -> [B])] $ [A, B]' -i ''
  
  Validation Error: Destructure is not valid inside a pattern function call
  
  program:1:33-43:
  1 \xe2\x96\x8f const([1, 2]) -> [A, Array.First([2] -> [B])] $ [A, B] (esc)
    \xe2\x96\x8f                                  ^^^^^^^^^^ (esc)
  
  [InvalidPatternNode]
  [1]

  $ possum -p 'K(X) = 5 ; const([5]) -> [K([1, ([2] -> [B])])] $ 1' -i ''
  
  Validation Error: Destructure is not valid inside a pattern function call
  
  program:1:32-44:
  1 \xe2\x96\x8f K(X) = 5 ; const([5]) -> [K([1, ([2] -> [B])])] $ 1 (esc)
    \xe2\x96\x8f                                 ^^^^^^^^^^^^ (esc)
  
  [InvalidPatternNode]
  [1]

  $ possum -p 'K(X) = X ; const([1]) -> [K(([1] -> [B]) ? B : 0)] $ 1' -i ''
  
  Validation Error: Destructure is not valid inside a pattern function call
  
  program:1:28-40:
  1 \xe2\x96\x8f K(X) = X ; const([1]) -> [K(([1] -> [B]) ? B : 0)] $ 1 (esc)
    \xe2\x96\x8f                             ^^^^^^^^^^^^ (esc)
  
  [InvalidPatternNode]
  [1]

  $ possum -p 'const({"a": 1}) -> {Array.First(["a"] -> [K]): V} $ V' -i ''
  
  Validation Error: Destructure is not valid inside a pattern function call
  
  program:1:32-44:
  1 \xe2\x96\x8f const({"a": 1}) -> {Array.First(["a"] -> [K]): V} $ V (esc)
    \xe2\x96\x8f                                 ^^^^^^^^^^^^ (esc)
  
  [InvalidPatternNode]
  [1]

  $ possum -p 'const($5) -> 1..Array.First([9] -> [N]) $ 1' -i ''
  
  Validation Error: Destructure is not valid inside a pattern function call
  
  program:1:28-38:
  1 \xe2\x96\x8f const($5) -> 1..Array.First([9] -> [N]) $ 1 (esc)
    \xe2\x96\x8f                             ^^^^^^^^^^ (esc)
  
  [InvalidPatternNode]
  [1]

  $ possum -p 'const($"a1") -> "a%(Array.First([1] -> [B]))" $ 1' -i ''
  
  Validation Error: Destructure is not valid inside a pattern function call
  
  program:1:32-42:
  1 \xe2\x96\x8f const($"a1") -> "a%(Array.First([1] -> [B]))" $ 1 (esc)
    \xe2\x96\x8f                                 ^^^^^^^^^^ (esc)
  
  [InvalidPatternNode]
  [1]

  $ possum -p 'const([1, 1]) -> ([1] * Array.First([2] -> [N])) $ 1' -i ''
  
  Validation Error: Destructure is not valid inside a pattern function call
  
  program:1:36-46:
  1 \xe2\x96\x8f const([1, 1]) -> ([1] * Array.First([2] -> [N])) $ 1 (esc)
    \xe2\x96\x8f                                     ^^^^^^^^^^ (esc)
  
  [InvalidPatternNode]
  [1]

A variable bound before an alternation stays visible on both sides and
afterward, and a variable bound in every branch is visible afterward;
neither is an error.

  $ export RUN_VM=false

  $ possum -p '1 -> A & ((2 & const(A)) | const(A)) & const(A)' -i ''

  $ possum -p '((1 -> A) | (2 -> A)) & const(A)' -i ''
