  $ possum -p 'const({"a" + "b": 1})' -i ''
  {"ab": 1}

  $ possum -p 'const({"ab":2, "a" + "b": 1})' -i ''
  {"ab": 1}

  $ possum -p 'const({"a" + "b": 1, "ab":2})' -i ''
  {"ab": 2}

  $ possum -p 'const({"a": 1 + 3, "ab": 2})' -i ''
  {"a": 4, "ab": 2}

  $ possum -p 'Foo(K) = {K: 1, "b": 2, "a": 3} ; "" $ Foo("a")' -i ''
  {"b": 2, "a": 3}


A null argument to a numeric builtin is the identity where one exists:
the other argument passes through unchanged, and all-null arguments
return null.

  $ possum -p '"x" $ @Add(5, null)' -i 'x'
  5

  $ possum -p '"x" $ @Add(null, 5)' -i 'x'
  5

  $ possum -p '"x" $ @Add(null, null)' -i 'x'
  null

  $ possum -p '"x" $ @Multiply(null, 5)' -i 'x'
  5

  $ possum -p '"x" $ @Subtract(5, null)' -i 'x'
  5

  $ possum -p '"x" $ @Subtract(null, null)' -i 'x'
  null

  $ possum -p '"x" $ @Divide(5, null)' -i 'x'
  5

  $ possum -p '"x" $ @Power(2, null)' -i 'x'
  2

  $ possum -p '"x" $ @Floor(null)' -i 'x'
  null

  $ possum -p '"x" $ @Ceiling(null)' -i 'x'
  null

A failed argument makes the call fail before null handling.

  $ possum -p '"x" $ (@Add(@Fail, 5) | 99)' -i 'x'
  99

Null in a non-identity position is a runtime error.

  $ possum -p '"x" $ @Subtract(null, 5)' -i 'x'
  
  Runtime Error: @Subtract cannot subtract from null
  
  
  program:1:6-24:
  
  1 \xe2\x96\x8f "x" $ @Subtract(null, 5) (esc)
    \xe2\x96\x8f       ^^^^^^^^^^^^^^^^^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p '"x" $ @Divide(null, 4)' -i 'x'
  
  Runtime Error: @Divide cannot divide null
  
  
  program:1:6-22:
  
  1 \xe2\x96\x8f "x" $ @Divide(null, 4) (esc)
    \xe2\x96\x8f       ^^^^^^^^^^^^^^^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p '"x" $ @Power(null, 2)' -i 'x'
  
  Runtime Error: @Power cannot raise null to a power
  
  
  program:1:6-21:
  
  1 \xe2\x96\x8f "x" $ @Power(null, 2) (esc)
    \xe2\x96\x8f       ^^^^^^^^^^^^^^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p '"x" $ @Modulus(5, null)' -i 'x'
  
  Runtime Error: @Modulus arguments cannot be null
  
  
  program:1:6-23:
  
  1 \xe2\x96\x8f "x" $ @Modulus(5, null) (esc)
    \xe2\x96\x8f       ^^^^^^^^^^^^^^^^^ (esc)
  
  [RuntimeError]
  [1]


A value repeated zero times is the empty value of its type.

  $ possum -p '"" $ [[5] * 0, "ab" * 0, {"a": 1} * 0, true * 0, false * 0]' -i ''
  [
    [],
    "",
    {},
    false,
    false
  ]

  $ possum -p '"" $ [null * 0, 5 * 0]' -i ''
  [null, 0]

  $ possum -p '"" $ "x%("ab" * 0)y"' -i ''
  "xy"

  $ possum -p '"" $ (([5] * 0) + "a")' -i ''
  
  Runtime Error: Merge type mismatch
  
  
  program:1:5-22:
  
  1 \xe2\x96\x8f "" $ (([5] * 0) + "a") (esc)
    \xe2\x96\x8f      ^^^^^^^^^^^^^^^^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p '"" $ (([5] * 0) + [1])' -i ''
  [1]

  $ possum -p '"" $ [1, ...([5] * 0)]' -i ''
  [1]

  $ possum -p '"" $ {"a": 1, ...({"b": 2} * 0)}' -i ''
  {"a": 1}

  $ possum -p '"" $ Array.AppendN([1], 2, 0)' -i ''
  [1]

A negative or fractional count is an error unless both operands are numbers.

  $ possum -p '"" $ ([1] * -2)' -i ''
  
  Runtime Error: Invalid repeat count
  
  
  program:1:5-15:
  
  1 \xe2\x96\x8f "" $ ([1] * -2) (esc)
    \xe2\x96\x8f      ^^^^^^^^^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p '"" $ ("ab" * -1)' -i ''
  
  Runtime Error: Invalid repeat count
  
  
  program:1:5-16:
  
  1 \xe2\x96\x8f "" $ ("ab" * -1) (esc)
    \xe2\x96\x8f      ^^^^^^^^^^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p '"" $ ({"a": 1} * -1)' -i ''
  
  Runtime Error: Invalid repeat count
  
  
  program:1:5-20:
  
  1 \xe2\x96\x8f "" $ ({"a": 1} * -1) (esc)
    \xe2\x96\x8f      ^^^^^^^^^^^^^^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p '"" $ (true * -1)' -i ''
  
  Runtime Error: Invalid repeat count
  
  
  program:1:5-16:
  
  1 \xe2\x96\x8f "" $ (true * -1) (esc)
    \xe2\x96\x8f      ^^^^^^^^^^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p '"" $ (null * -1)' -i ''
  
  Runtime Error: Invalid repeat count
  
  
  program:1:5-16:
  
  1 \xe2\x96\x8f "" $ (null * -1) (esc)
    \xe2\x96\x8f      ^^^^^^^^^^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p '"" $ ([1] * 1.5)' -i ''
  
  Runtime Error: Invalid repeat count
  
  
  program:1:5-16:
  
  1 \xe2\x96\x8f "" $ ([1] * 1.5) (esc)
    \xe2\x96\x8f      ^^^^^^^^^^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p '"" $ Array.AppendN([1], 2, -1)' -i ''
  
  Runtime Error: Invalid repeat count
  
  
  stdlib/array_value.possum:58:31-42:
  
  56 \xe2\x96\x8f   Acc (esc)
  57 \xe2\x96\x8f (esc)
  58 \xe2\x96\x8f Array.AppendN(A, Val, N) = A + ([Val] * N) (esc)
     \xe2\x96\x8f                                ^^^^^^^^^^^ (esc)
  59 \xe2\x96\x8f (esc)
  60 \xe2\x96\x8f Table.Transpose(T) = _Table.Transpose(T, []) (esc)
  
  [RuntimeError]
  [1]

  $ possum -p '"" $ [5 * -1, 5 * 1.5]' -i ''
  [-5, 7.5]

A number literal keeps its written form, as a number read from the input
does.

  $ possum -p '"" $ "%(5.0)"' -i ''
  "5.0"

  $ possum -p '5.0 -> N $ "%(N)"' -i '5.0'
  "5.0"
