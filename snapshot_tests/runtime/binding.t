Bindings made inside a failed alternative are out of scope: when the rhs
of `|` binds the same variable, it binds fresh instead of equality-checking
against the failed branch's value.

  $ possum -p '(1 -> A & 2) | (1 & (3 -> A))' -i '13'
  3

A variable bound in every branch of an alternation is visible afterward.

  $ possum -p '((1 -> A) | (2 -> A)) & const(A)' -i '2'
  2

Repeat bodies bind fresh each iteration: the second iteration rebinds A
rather than equality-checking against the first iteration's value.

  $ possum -p '((("a" -> A) | ("b" -> A)) & const(A)) * 2' -i 'ab'
  "ab"

A conditional's condition binds into the then branch; when the condition
fails partway its bindings are out of scope in the else branch, which can
bind the variable fresh.

  $ possum -p '(1 -> A & 9) ? const(A) : ((2 -> A) & const(A))' -i '2'
  2

A repeat with an unbound count still binds the count to the number of
completed iterations.

  $ possum -p '("ab" * N) & const(N)' -i 'ababab'
  3

A merge solves for at most one unbound part, but nested merges are
independent: array and object parts are matched by length or by member,
so their contents don't consume the enclosing merge's solvable slot.

  $ possum -p 'json -> {A: [B, C + 1, D] + E} $ [A, B, C, D, E]' -i '{"x": [1, 2, 3, 4, 5]}'
  [
    "x",
    1,
    1,
    3,
    [4, 5]
  ]

A merge part whose variables are already bound evaluates to a value, so a
different part may be unbound.

  $ possum -p 'number -> A & "," & number -> (A + B) $ B' -i '3,5'
  2

An object repeat with a bound count is matched by member count, leaving
the merge's solvable slot for the rest part.

  $ possum -p 'json -> ({A: B} * 1 + C) $ [A, B, C]' -i '{"a":1,"b":2}'
  [
    "a",
    1,
    {"b": 2}
  ]

A string merge solves for one unbound rest part between bound parts.

  $ possum -p '"abbc" -> ("a" + R + "c") $ R' -i 'abbc'
  "bb"

A function argument bound by an earlier occurrence in the same pattern is
evaluated with the bound value.

  $ possum -p 'const([1, 2]) -> [A, Num.Add(A, 1)]' -i ''
  [1, 2]

An argument whose binding occurrence comes later in the pattern is
scheduled first, so the call still sees the bound value.

  $ possum -p 'const([1, 2]) -> [Num.Sub(A, 1), A]' -i ''
  [1, 2]

Every variable in a pattern function call is a read, at any depth of the
call's arguments, so the call is scheduled after its binding occurrence.

  $ possum -p 'K(X) = 5 ; const([5, 1]) -> [K(A | 9), A] $ A' -i ''
  1

  $ possum -p 'K(X) = 5 ; const([5, 1]) -> [K(A & 9), A] $ A' -i ''
  1

  $ possum -p 'K(X) = X ; const([2, 1]) -> [K(A ? 2 : 3), A] $ A' -i ''
  1

  $ possum -p 'K(X) = X ; const([9, 1]) -> [K(A $ 9), A] $ A' -i ''
  1

  $ possum -p 'const([[1, 1], 2]) -> [[1] * Num.Inc(N & 1), N] $ N' -i ''
  2

  $ possum -p 'const(["a2", 1]) -> ["a%(Num.Inc(N | 0))", N] $ N' -i ''
  1

A destructure in a value call outside a pattern is allowed, and its
failure is passed to the callee, including when the call is the
scrutinee of a pattern.

  $ possum -p 'K(X) = 5 ; "" $ K([1] -> [2])' -i ''
  5

  $ possum -p 'K(X) = 5 ; "" $ (K([1] -> [B]) -> 5)' -i ''
  5

Binds flow left to right through array elements, object keys and
members, and the operands of `*`. Evaluation stops at the first failed
operand, so a later operand never reads a variable its failed
destructure left unbound.

  $ possum -p '"" $ [([2] -> [B, C]), B]' -i ''
  
  Parse Failure: value [2] did not match pattern [B, C]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  expected one of:
    [B, C] (parser `@main`, program:1:14)
    ([2] -> [B, C]) (parser `@main`, program:1:6)
  [ParserFailure]
  [1]

  $ possum -p '"" $ [[([2] -> [B, C])], B]' -i ''
  
  Parse Failure: value [2] did not match pattern [B, C]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  expected one of:
    [B, C] (parser `@main`, program:1:15)
    ([2] -> [B, C]) (parser `@main`, program:1:7)
    [([2] -> [B, C])] (parser `@main`, program:1:6)
  [ParserFailure]
  [1]

  $ possum -p '"" $ {"a": ([2] -> [B, C]), "b": B}' -i ''
  
  Parse Failure: value [2] did not match pattern [B, C]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  expected one of:
    [B, C] (parser `@main`, program:1:19)
    "a" (parser `@main`, program:1:6)
  [ParserFailure]
  [1]

  $ possum -p '"" $ {(["k"] -> [K, Z]): K}' -i ''
  
  Parse Failure: value ["k"] did not match pattern [K, Z]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  expected one of:
    [K, Z] (parser `@main`, program:1:16)
    (["k"] -> [K, Z]) (parser `@main`, program:1:6)
  [ParserFailure]
  [1]

  $ possum -p '"" $ (([1] -> [N, M]) * N)' -i ''
  
  Parse Failure: value [1] did not match pattern [N, M]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:14-20:
  
  1 \xe2\x96\x8f "" $ (([1] -> [N, M]) * N) (esc)
    \xe2\x96\x8f               ^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p '"" $ [([2] -> [B]), B]' -i ''
  [
    [2],
    2
  ]

  $ possum -p '"" $ {((["k"] -> [K]) $ K): K}' -i ''
  {"k": "k"}

  $ possum -p '"" $ (([1] -> [N]) * N)' -i ''
  [1]

  $ possum -p '"" $ (([2] -> [B]) + [B])' -i ''
  [2, 2]

  $ possum -p '"" $ "%([2] -> [B])%(B)"' -i ''
  "[2]2"

  $ possum -p '"" $ [([1] -> [B]) $ B, ([2] -> [B]) $ B]' -i ''
  
  Parse Failure: value [2] did not match pattern [B]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  expected one of:
    [B] (parser `@main`, program:1:32)
    ([2] -> [B]) $ B (parser `@main`, program:1:24)
  [ParserFailure]
  [1]

  $ possum -p '"" $ [1, ...([2] -> [B, C]), B]' -i ''
  
  Parse Failure: value [2] did not match pattern [B, C]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:20-26:
  
  1 \xe2\x96\x8f "" $ [1, ...([2] -> [B, C]), B] (esc)
    \xe2\x96\x8f                     ^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p '("a" -> A) + ("b" $ A)' -i 'ab'
  "aa"

A call argument is a scope. A bind used inside its own argument works,
and a later destructure of the same name binds again.

  $ possum -p 'K(X) = X ; "" $ K((([2] -> [B]) $ B))' -i ''
  2

  $ possum -p 'K(X) = X ; "" $ (K([2] -> [B]) & ([3] -> [B]) $ B)' -i ''
  3

  $ possum -p '"" $ (([1, 2] -> [A, B]) $ [B, A])' -i ''
  [2, 1]

  $ possum -p '"" $ (([1] -> [A]) ? A : 0)' -i ''
  1

  $ possum -p '"" $ ((([1] -> [A]) -> [B]) $ [A, B])' -i ''
  [1, 1]

  $ possum -p '"" $ {...({"x": 1} -> {"x": X} ? {"y": X} : {})}' -i ''
  {"y": 1}

  $ possum -p '("a" -> A) | ("b" -> A) $ A' -i 'b'
  "b"
