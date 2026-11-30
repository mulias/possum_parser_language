A placeholder `_` matches anything in a pattern. Values and parsers must be
fully defined, so `_` is rejected everywhere outside of patterns.

  $ possum -p 'json -> [_, B] $ B' -i '[1, 2]'
  2

  $ possum -p '"a" $ _' -i 'a'
  
  Validation Error: '_' can only be used in patterns, not in value context
  
  program:1:6-7:
  1 \xe2\x96\x8f "a" $ _ (esc)
    \xe2\x96\x8f       ^ (esc)
  
  [PlaceholderOutsidePattern]
  [1]

  $ possum -p '"a" $ [1, {"x": _}]' -i 'a'
  
  Validation Error: '_' can only be used in patterns, not in value context
  
  program:1:16-17:
  1 \xe2\x96\x8f "a" $ [1, {"x": _}] (esc)
    \xe2\x96\x8f                 ^ (esc)
  
  [PlaceholderOutsidePattern]
  [1]

  $ possum -p '"a" $ "%(_)"' -i 'a'
  
  Validation Error: '_' can only be used in patterns, not in value context
  
  program:1:9-10:
  1 \xe2\x96\x8f "a" $ "%(_)" (esc)
    \xe2\x96\x8f          ^ (esc)
  
  [PlaceholderOutsidePattern]
  [1]

  $ possum -p '"a" > _' -i 'a'
  
  Validation Error: '_' can only be used in patterns, not in parser context
  
  program:1:6-7:
  1 \xe2\x96\x8f "a" > _ (esc)
    \xe2\x96\x8f       ^ (esc)
  
  [PlaceholderOutsidePattern]
  [1]

  $ possum -p 'foo(p) = p ; foo(_)' -i 'a'
  
  Validation Error: '_' can only be used in patterns, not in value context
  
  program:1:17-18:
  1 \xe2\x96\x8f foo(p) = p ; foo(_) (esc)
    \xe2\x96\x8f                  ^ (esc)
  
  [PlaceholderOutsidePattern]
  [1]

  $ possum -p 'Id(V) = V ; "a" $ Id(_)' -i 'a'
  
  Validation Error: '_' can only be used in patterns, not in value context
  
  program:1:21-22:
  1 \xe2\x96\x8f Id(V) = V ; "a" $ Id(_) (esc)
    \xe2\x96\x8f                      ^ (esc)
  
  [PlaceholderOutsidePattern]
  [1]

  $ possum -p '_ = "a" ; "a"' -i 'a'
  
  Validation Error: '_' can only be used in patterns, not as a declaration name
  
  program:1:0-1:
  1 \xe2\x96\x8f _ = "a" ; "a" (esc)
    \xe2\x96\x8f ^ (esc)
  
  [PlaceholderOutsidePattern]
  [1]

  $ possum -p 'Const(_) = 1 ; "a" $ Const(2)' -i 'a'
  
  Validation Error: '_' can only be used in patterns, not as a function parameter
  
  program:1:6-7:
  1 \xe2\x96\x8f Const(_) = 1 ; "a" $ Const(2) (esc)
    \xe2\x96\x8f       ^ (esc)
  
  [PlaceholderOutsidePattern]
  [1]

Any run of underscores is a placeholder.

  $ possum -p '"a" -> __ $ 1' -i 'a'
  1

  $ possum -p '"a" -> __ $ __' -i 'a'
  
  Validation Error: '_' can only be used in patterns, not in value context
  
  program:1:12-14:
  1 \xe2\x96\x8f "a" -> __ $ __ (esc)
    \xe2\x96\x8f             ^^ (esc)
  
  [PlaceholderOutsidePattern]
  [1]

  $ possum -p '"a" + ___' -i 'a'
  
  Validation Error: '_' can only be used in patterns, not in parser context
  
  program:1:6-9:
  1 \xe2\x96\x8f "a" + ___ (esc)
    \xe2\x96\x8f       ^^^ (esc)
  
  [PlaceholderOutsidePattern]
  [1]

Leading underscores on a name mark it private, not a placeholder.

  $ possum -p '__p = "a" ; __P = 1 ; __p $ __P' -i 'a'
  1
