  $ possum -p '"a" * 3' -i 'aaaaaa'
  "aaa"

  $ possum -p '"a" * 2..' -i 'a'
  
  Parse Failure: expected "a"
  
  input:1:1:
  
  1 \xe2\x96\x8f a (esc)
    \xe2\x96\x8f  ^ (esc)
  
  while matching parser `@main`
  
  program:1:0-3:
  
  1 \xe2\x96\x8f "a" * 2.. (esc)
    \xe2\x96\x8f ^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p '"a" * 2..' -i 'aaaaaaaa'
  "aaaaaaaa"

  $ possum -p '"a" * 4..6' -i 'aaaaaaaaaaa'
  "aaaaaa"

  $ possum -p '"a" * 4..6' -i 'aa'
  
  Parse Failure: expected "a"
  
  input:1:2:
  
  1 \xe2\x96\x8f aa (esc)
    \xe2\x96\x8f   ^ (esc)
  
  while matching parser `@main`
  
  program:1:0-3:
  
  1 \xe2\x96\x8f "a" * 4..6 (esc)
    \xe2\x96\x8f ^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p '"a" * 4..6' -i 'aaaa'
  "aaaa"

  $ possum -p '"a" * N' -i 'aaaaa'
  "aaaaa"

  $ possum -p 'N = 3 ; "a" * N' -i 'aaaaa'
  "aaa"

  $ possum -p 'N = 3 ; "a" * (N + 1)' -i 'aaaaa'
  "aaaa"

  $ possum -p '"a" * (N + 1) $ N' -i 'aaaaa'
  4

  $ possum -p '"a" * (0..1 + 1)' -i 'aaaaa'
  "aa"

A parser repeated zero times returns `null`, unlike a value.

  $ possum -p 'digit * 0' -i '5'
  null

  $ possum -p 'tuple(digit, $0)' -i ''
  null

  $ possum -p 'digit * -1' -i '5'
  
  Runtime Error: Invalid repeat count
  
  
  program:1:8-10:
  
  1 \xe2\x96\x8f digit * -1 (esc)
    \xe2\x96\x8f         ^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p 'digit * 1.5' -i '5'
  
  Runtime Error: Invalid repeat count
  
  
  program:1:8-11:
  
  1 \xe2\x96\x8f digit * 1.5 (esc)
    \xe2\x96\x8f         ^^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p 'const($-1) -> N & (digit * N)' -i '5'
  
  Runtime Error: Invalid repeat count
  
  
  program:1:27-28:
  
  1 \xe2\x96\x8f const($-1) -> N & (digit * N) (esc)
    \xe2\x96\x8f                            ^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p 'digit * (-1..2)' -i '5'
  
  Runtime Error: Invalid repeat count
  
  
  program:1:0-15:
  
  1 \xe2\x96\x8f digit * (-1..2) (esc)
    \xe2\x96\x8f ^^^^^^^^^^^^^^^ (esc)
  
  [RuntimeError]
  [1]
