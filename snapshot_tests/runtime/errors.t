  $ possum -p '1 * @Add' -i '11111'
  
  Runtime Error: Invalid repeat pattern
  
  
  program:1:4-8:
  
  1 \xe2\x96\x8f 1 * @Add (esc)
    \xe2\x96\x8f     ^^^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p 'foo(p) = p(1, 2) ; bar(a, B) = a $ B ; foo(bar)' -i ''
  
  Runtime Error: Function parameter types do not match expected types.
  
  
  program:1:9-16:
  
  1 \xe2\x96\x8f foo(p) = p(1, 2) ; bar(a, B) = a $ B ; foo(bar) (esc)
    \xe2\x96\x8f          ^^^^^^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p 'foo(p) = p($1, []) ; bar(a, B) = a $ B ; foo(bar)' -i ''
  
  Runtime Error: Function parameter types do not match expected types.
  
  
  program:1:9-18:
  
  1 \xe2\x96\x8f foo(p) = p($1, []) ; bar(a, B) = a $ B ; foo(bar) (esc)
    \xe2\x96\x8f          ^^^^^^^^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p 'foo(A1, A2, A3, A4, A5, A6, A7, A8, A9, A10, A11, A12, A13, A14, A15, A16, A17, A18, A19, A20, A21, A22, A23, A24, A25, A26, A27, A28, A29, A30, A31, A32) = "cool" ; 0' -i '0'
  
  Program Error: Can't have more than 31 parameters.
  
  program:1:0-3:
  1 \xe2\x96\x8f foo(A1, A2, A3, A4, A5, A6, A7, A8, A9, A10, A11, A12, A13, A14, A15, A16, A17, A18, A19, A20, A21, A22, A23, A24, A25, A26, A27, A28, A29, A30, A31, A32) = "cool" ; 0 (esc)
    \xe2\x96\x8f ^^^ (esc)
  
  [MaxFunctionLocals]
  [1]

A pattern whose match registers don't fit in a byte is too large. The
frontend rejects an unsupported constraint first, so a large pattern with
one reports UnsupportedPattern.

  $ ZEROS=$(printf '0, %.0s' $(seq 1 149))

  $ possum -p "json -> [[${ZEROS}1], [${ZEROS}1]]" -i '[]'
  
  Program Error: Pattern too large to compile.
  
  program:1:8-912:
  1 \xe2\x96\x8f json -> [[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1]] (esc)
    \xe2\x96\x8f         ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [MaxFunctionLocals]
  [1]

  $ possum -p "Two = 2 ; json -> [[${ZEROS}1], [${ZEROS}(\"a\" * Two + R)]]" -i '[]'
  [UnsupportedPattern]
  [1]

  $ possum -p 'p = 1 + 1 ; -p' -i '-11'
  
  Validation Error: Negation is only valid on a number in parser context
  
  program:1:13-14:
  1 \xe2\x96\x8f p = 1 + 1 ; -p (esc)
    \xe2\x96\x8f              ^ (esc)
  
  [InvalidAst]
  [1]

