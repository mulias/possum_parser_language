  $ possum -p '4 -> (1 + 1 + 2)' -i '4'
  4

  $ possum -p '0 -> (1 + 1 + 2)' -i '0'
  
  Parse Failure: value 0 did not match pattern (1 + 1 + 2)
  
  input:1:1:
  
  1 \xe2\x96\x8f 0 (esc)
    \xe2\x96\x8f  ^ (esc)
  
  while matching parser `@main`
  
  program:1:5-16:
  
  1 \xe2\x96\x8f 0 -> (1 + 1 + 2) (esc)
    \xe2\x96\x8f      ^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p '5 -> (2 + 3)' -i '5'
  5

  $ possum -p '7 -> (2 + 3)' -i '7'
  
  Parse Failure: value 7 did not match pattern (2 + 3)
  
  input:1:1:
  
  1 \xe2\x96\x8f 7 (esc)
    \xe2\x96\x8f  ^ (esc)
  
  while matching parser `@main`
  
  program:1:5-12:
  
  1 \xe2\x96\x8f 7 -> (2 + 3) (esc)
    \xe2\x96\x8f      ^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p '10 -> (3 + 2 + 5)' -i '10'
  10

  $ possum -p 'X = 3; 7 -> (X + 4)' -i '7'
  7

  $ possum -p 'X = 3; 8 -> (X + 4)' -i '8'
  
  Parse Failure: value 8 did not match pattern (X + 4)
  
  input:1:1:
  
  1 \xe2\x96\x8f 8 (esc)
    \xe2\x96\x8f  ^ (esc)
  
  while matching parser `@main`
  
  program:1:12-19:
  
  1 \xe2\x96\x8f X = 3; 8 -> (X + 4) (esc)
    \xe2\x96\x8f             ^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'X = 2; Y = 3; 5 -> (X + Y)' -i '5'
  5

  $ possum -p '6 -> (1 + X + 3) $ X' -i '6'
  2

  $ possum -p '8 -> (2 + X + 3) $ X' -i '8'
  3

  $ possum -p '5 -> (1 + 6 + 3 - (2 + 3))' -i '5'
  5

  $ possum -p '5 -> (X + 6 + 3 - (2 + 3)) $ X' -i '5'
  1

  $ possum -p '5 -> (1 + 6 + 3 - (X + 3)) $ X' -i '5'
  2

  $ possum -p 'const([1,2,3]) -> [1, -X, 3] $ X' -i ''
  -2

  $ possum -p '5 -> -X $ X' -i '5'
  -5

  $ possum -p '5 -> --X $ X' -i '5'
  5

  $ possum -p '5 -> -(X + 1) $ X' -i '5'
  -6

  $ possum -p '5 -> Num.Add(3,2)' -i '5'
  5

A pattern function call argument may use value sequences, alternatives,
and conditionals, including in a repeat count, template hole, or range
bound.

  $ possum -p 'const([2, [1, 1]]) -> [N, [1] * Num.Inc(N & 1)] $ N' -i ''
  2

  $ possum -p 'const([1, "a2"]) -> [N, "a%(Num.Inc(N | 0))"] $ N' -i ''
  1

  $ possum -p 'K(X) = X ; const(["a3"]) -> ["a%(K(Array.First([]) ? 2 : 3))"] $ 1' -i ''
  1

  $ possum -p 'const([1, 5]) -> [N, 1..Num.Inc(N $ 4)] $ N' -i ''
  1

  $ possum -p '"29" -> "%(0 + N)" $ N' -i '29'
  29

  $ possum -p 'const({"ab": 2}) -> {"a" + B: 2} $ B' -i ''
  "b"

A computed key that binds scans the members, matching each candidate key
in a child window; the rest takes the unclaimed members.

  $ possum -p 'const({"xq": 1, "ab": 2}) -> {"a" + B: 2, ...R} $ [B, R]' -i ''
  [
    "b",
    {"xq": 1}
  ]

A search value that is a single-place sub-pattern — a template or a
range — matches the found member in its own window; the scan retries
members the value rejects.

  $ possum -p 'const({"b": 5, "a": "xyz"}) -> {W: "x%(T)", ...R} $ [W, T, R]' -i ''
  [
    "a",
    "yz",
    {"b": 5}
  ]

  $ possum -p 'const({"b": 5, "a": "xay"}) -> {W: 3..9, ...R} $ [W, R]' -i ''
  [
    "b",
    {"a": "xay"}
  ]

  $ possum -p '"123" -> "%(A)"' -i '123'
  "123"

  $ possum -p '"ab" > "cdef" -> ("c" + X)' -i 'abcdef'
  "cdef"

  $ possum -p '"ab" > "cdef" -> "c%(X)"' -i 'abcdef'
  "cdef"

  $ possum -p 'A = {"x": 1} ; const({"z": true, "x": 1}) -> (B + A) $ B' -i ''
  {"z": true}

  $ possum -p 'A = {"x": 1} ; const($`{"z": true, "x": 1}`) -> "%(B + A)" $ B' -i ''
  [UnsupportedPattern]
  [1]

An untyped merge (`part + X`) whose parts are runtime values dispatches on
the parts' type at match time: number subtract, string / array prefix,
object key removal, or boolean OR.

  $ possum -p 'G = "" $ 9 ; ("" $ 14) -> (G + X) $ X' -i ''
  5

  $ possum -p 'I(V) = V ; ("" $ 14) -> (I(2) + X) $ X' -i ''
  12

  $ possum -p 'P = "" $ "abc" ; ("" $ "abcdef") -> (P + X) $ X' -i ''
  "def"

  $ possum -p 'P = "" $ [1, 2] ; const([1, 2, 3, 4]) -> (P + X) $ X' -i ''
  [3, 4]

  $ possum -p 'P = "" $ {"x": 1} ; const({"x": 1, "y": 2}) -> (P + X) $ X' -i ''
  {"y": 2}

  $ possum -p 'P = "" $ $true ; const($true) -> (P + X) $ X' -i ''
  false

The solvable can sit at either end or between the known parts. A leading
solvable strips the known parts from the end (string / array suffix); an
interior solvable carves the span between the leading prefix and trailing
suffix. Order-independent types (number, object) subtract both groups.

  $ possum -p 'P = "" $ "def" ; ("" $ "abcdef") -> (X + P) $ X' -i ''
  "abc"

  $ possum -p 'P = "" $ [3, 4] ; const([1, 2, 3, 4]) -> (X + P) $ X' -i ''
  [1, 2]

  $ possum -p 'A = "" $ "ab" ; C = "" $ "ef" ; ("" $ "abcdef") -> (A + X + C) $ X' -i ''
  "cd"

  $ possum -p 'A = "" $ [1] ; C = "" $ [4] ; const([1, 2, 3, 4]) -> (A + X + C) $ X' -i ''
  [2, 3]

  $ possum -p 'A = "" $ 2 ; C = "" $ 3 ; ("" $ 10) -> (A + X + C) $ X' -i ''
  5

  $ possum -p 'A = {"a": 1} ; C = {"c": 3} ; const({"a": 1, "b": 2, "c": 3}) -> (A + X + C) $ X' -i ''
  {"b": 2}

A string-typed merge whose non-solvable parts are calls keeps its
solve_merge shape (literal+binder shapes decompose into str_prefix/slice
steps earlier) and solves through the same runtime-typed residual.

  $ possum -p 'Sfx(N) = "s%(N)" ; json -> [A, ("x" + B + Sfx(A))] $ B' -i '[1, "xys1"]'
  "y"

  $ possum -p 'Pre(N) = "p%(N)" ; json -> [A, (Pre(A) + B)] $ B' -i '[2, "p2yz"]'
  "yz"

A merge whose parts are all known evaluates the merge and compares it
with the value. A boolean merge is "or".

  $ possum -p 'const($7) -> (5 + Num.Inc(1)) $ 1' -i ''
  1

  $ possum -p 'const($8) -> (5 + Num.Inc(1)) $ 1' -i ''
  
  Parse Failure: value 8 did not match pattern (5 + Num.Inc(1))
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:13-29:
  
  1 \xe2\x96\x8f const($8) -> (5 + Num.Inc(1)) $ 1 (esc)
    \xe2\x96\x8f              ^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'T(X) = true ; const($true) -> (false + T(0)) $ 1' -i ''
  1

  $ possum -p 'T(X) = false ; const($true) -> (false + T(0)) $ 1' -i ''
  
  Parse Failure: value true did not match pattern (false + T(0))
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:31-45:
  
  1 \xe2\x96\x8f T(X) = false ; const($true) -> (false + T(0)) $ 1 (esc)
    \xe2\x96\x8f                                ^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($7) -> (Num.Inc(1) + Num.Inc(4)) $ 1' -i ''
  1

  $ possum -p 'const($"ab") -> ("a" + Array.First(["b"])) $ 1' -i ''
  1

  $ possum -p 'const($7) -> (A + Num.Inc(1)) $ A' -i ''
  5

A negated function call in a merge is an evaluated part, like the call.

  $ possum -p 'const($7) -> (5 - Num.Inc(-3)) $ 1' -i ''
  1

  $ possum -p 'const($8) -> (5 - Num.Inc(-3)) $ 1' -i ''
  
  Parse Failure: value 8 did not match pattern (5 - Num.Inc(-3))
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:13-30:
  
  1 \xe2\x96\x8f const($8) -> (5 - Num.Inc(-3)) $ 1 (esc)
    \xe2\x96\x8f              ^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($6) -> (5 - -Num.Inc(0)) $ 1' -i ''
  1

  $ possum -p 'const($7) -> (B - Num.Inc(1)) $ B' -i ''
  9

  $ possum -p 'const($7) -> -Num.Inc(-8) $ 1' -i ''
  1

  $ possum -p 'const($7) -> (10 - A) $ A' -i ''
  3

  $ possum -p 'const([2, 5]) -> [A, 7 - A] $ A' -i ''
  2

A number merge accepts any mix of signs. Known parts other than constants
are added or subtracted at match time, by whether their sign matches the
leftover's. A non-number part fails the match.

  $ possum -p 'const([2, 5]) -> [A, B - A] $ B' -i ''
  7

  $ possum -p 'const([2, 5]) -> [A, -A + B] $ B' -i ''
  7

  $ possum -p 'const([1, 7]) -> [B, 10 - A - B] $ A' -i ''
  2

  $ possum -p 'const([2, 5]) -> [A, 7 - A - Num.Inc(-1)] $ A' -i ''
  2

  $ possum -p 'const([2, 4]) -> [A, 7 - A - Num.Inc(0)] $ A' -i ''
  2

  $ possum -p 'const([2, 9]) -> [A, 7 - A - Num.Inc(0)] $ A' -i ''
  
  Parse Failure: value [2, 9] did not match pattern [A, 7 - A - Num.Inc(0)]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:17-40:
  
  1 \xe2\x96\x8f const([2, 9]) -> [A, 7 - A - Num.Inc(0)] $ A (esc)
    \xe2\x96\x8f                  ^^^^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($7) -> (10 - A - Num.Inc(0)) $ A' -i ''
  2

  $ possum -p 'const(["x", 5]) -> [A, B - A] $ B' -i ''
  
  Parse Failure: value ["x", 5] did not match pattern [A, B - A]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:19-29:
  
  1 \xe2\x96\x8f const(["x", 5]) -> [A, B - A] $ B (esc)
    \xe2\x96\x8f                    ^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'S(X) = "a" ; const($7) -> (A - S(0)) $ A' -i ''
  
  Parse Failure: value 7 did not match pattern (A - S(0))
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:26-36:
  
  1 \xe2\x96\x8f S(X) = "a" ; const($7) -> (A - S(0)) $ A (esc)
    \xe2\x96\x8f                           ^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const([2, "x7"]) -> [A, "x%(B - A)"] $ B' -i ''
  9

  $ possum -p 'const([2, "x-1"]) -> [A, "x%(B - A - Num.Inc(0))"] $ B' -i ''
  2

  $ possum -p 'const([2, 5]) -> [A, B + A] $ B' -i ''
  3

  $ possum -p 'const(["x", 5]) -> [A, B + A] $ B' -i ''
  
  Parse Failure: value ["x", 5] did not match pattern [A, B + A]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:19-29:
  
  1 \xe2\x96\x8f const(["x", 5]) -> [A, B + A] $ B (esc)
    \xe2\x96\x8f                    ^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]


A failed value in a template hole or a computed key fails the match. A
key that is neither a string nor a failure is a runtime error.

  $ possum -p 'const($"abc") -> "ab%(Array.First([]))" $ 1' -i ''
  
  Parse Failure: value "abc" did not match pattern "ab%(Array.First([]))"
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  expected one of:
    [F, ..._] (parser `Array.First`, stdlib/array_value.possum:1:22)
    "ab%(Array.First([]))" (parser `@main`, program:1:17)
  [ParserFailure]
  [1]

  $ possum -p 'const($"abc") -> "%(A)%(Array.First([]))" $ A' -i ''
  
  Parse Failure: value "abc" did not match pattern "%(A)%(Array.First([]))"
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  expected one of:
    [F, ..._] (parser `Array.First`, stdlib/array_value.possum:1:22)
    "%(A)%(Array.First([]))" (parser `@main`, program:1:17)
  [ParserFailure]
  [1]

  $ possum -p 'const({"a": 1}) -> {Array.First([]): V} $ V' -i ''
  
  Parse Failure: value {"a": 1} did not match pattern {Array.First([]): V}
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  expected one of:
    [F, ..._] (parser `Array.First`, stdlib/array_value.possum:1:22)
    {Array.First([]): V} (parser `@main`, program:1:19)
  [ParserFailure]
  [1]

  $ possum -p 'const({"a": 1}) -> {Array.First([5]): V} $ V' -i ''
  
  Runtime Error: Object key must be a string
  
  
  program:1:20-36:
  
  1 \xe2\x96\x8f const({"a": 1}) -> {Array.First([5]): V} $ V (esc)
    \xe2\x96\x8f                     ^^^^^^^^^^^^^^^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p 'const({"a": 1}) -> {Array.First(["a"]): V} $ V' -i ''
  1

  $ possum -p 'const([1, 2]) -> [A, Array.First([])] $ A' -i ''
  
  Parse Failure: value [1, 2] did not match pattern [A, Array.First([])]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  expected one of:
    [F, ..._] (parser `Array.First`, stdlib/array_value.possum:1:22)
    [A, Array.First([])] (parser `@main`, program:1:17)
  [ParserFailure]
  [1]

A string merge whose parts match substrings in place — string constants,
template sub-patterns — takes the span-cursor path: fixed parts chomp
from both ends and the solvable binds the residual span. A template
part's holes keep template semantics (a constant hole stringifies).

  $ possum -p 'many(char) -> ("x" + B + "c%(1)") $ B' -i 'xbyc1'
  "by"

  $ possum -p 'many(char) -> ("x" + "y" + "z")' -i 'xyz'
  "xyz"

A template hole that is itself a template splices its segments inline;
concatenation is associative, so the nested hole binds the same span.

  $ possum -p '"bw" -> "%("b%(W)")" $ W' -i 'bw'
  "w"

  $ possum -p 'many(char) -> "a%("b%(C)d")e" $ C' -i 'abcde'
  "c"

A merge-level solvable alongside a solvable template hole needs two
residuals, which the single-cursor scheduler cannot split:

  $ possum -p 'many(char) -> ("a%(C)c" + R) $ [C, R]' -i 'abcde'
  [UnsupportedPattern]
  [1]

A part that evaluates to a non-string can never merge into a string, so
the match fails:

  $ possum -p 'Inc(N) = N + 1 ; json -> [A, ("x" + B + Inc(A))] $ B' -i '[1, "xy2"]'
  
  Parse Failure: value [1, "xy2"] did not match pattern [A, ("x" + B + Inc(A))]
  
  input:1:10:
  
  1 \xe2\x96\x8f [1, "xy2"] (esc)
    \xe2\x96\x8f           ^ (esc)
  
  while matching parser `@main`
  
  program:1:25-48:
  
  1 \xe2\x96\x8f Inc(N) = N + 1 ; json -> [A, ("x" + B + Inc(A))] $ B (esc)
    \xe2\x96\x8f                          ^^^^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

A part that is not a prefix of the value fails the match:

  $ possum -p 'P = "" $ "zzz" ; ("" $ "abcdef") -> (P + X) $ X' -i ''
  
  Parse Failure: value "abcdef" did not match pattern (P + X)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:36-43:
  
  1 \xe2\x96\x8f P = "" $ "zzz" ; ("" $ "abcdef") -> (P + X) $ X (esc)
    \xe2\x96\x8f                                     ^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p '123 -> V' -i '123'
  123

  $ possum -p '"abc" -> "abc"' -i 'abc'
  "abc"

  $ possum -p 'many(char) -> `\nfoo`' -i '\nfoo'
  "\\nfoo"

  $ possum -p '"a3" -> "a%(1..5)"' -i 'a3'
  "a3"

  $ possum -p '"a7" -> "a%(1..5)"' -i 'a7'
  
  Parse Failure: value "a7" did not match pattern "a%(1..5)"
  
  input:1:2:
  
  1 \xe2\x96\x8f a7 (esc)
    \xe2\x96\x8f   ^ (esc)
  
  while matching parser `@main`
  
  program:1:8-18:
  
  1 \xe2\x96\x8f "a7" -> "a%(1..5)" (esc)
    \xe2\x96\x8f         ^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p '"ax" -> "a%(1..5)"' -i 'ax'
  
  Parse Failure: value "ax" did not match pattern "a%(1..5)"
  
  input:1:2:
  
  1 \xe2\x96\x8f ax (esc)
    \xe2\x96\x8f   ^ (esc)
  
  while matching parser `@main`
  
  program:1:8-18:
  
  1 \xe2\x96\x8f "ax" -> "a%(1..5)" (esc)
    \xe2\x96\x8f         ^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'many(char) -> "%(`a`..`z`)%(_)"' -i 'abcd'
  "abcd"

  $ possum -p 'numerals -> ("3" * 10)' -i '3333333333'
  "3333333333"

  $ possum -p 'numerals -> ("3" * N) $ N' -i '3333333333'
  10

  $ possum -p '(char * 10) -> ("\u000000".. * 10)' -i '12345678901234567890'
  "1234567890"

  $ possum -p 'bool(1, 0) -> true' -i '1'
  true

  $ possum -p 'int -> 5' -i '5'
  5

  $ possum -p '5 -> 2..7' -i '5'
  5

Equal bounds are a valid single-value range.

  $ possum -p '5 -> 5..5' -i '5'
  5

A range whose bounds are both known at compile time is rejected when the
lower bound exceeds the upper bound.

  $ possum -p '10 -> 10..2' -i '10'
  
  Program Error: Range lower bound must not be greater than upper bound
  
  program:1:6-11:
  1 \xe2\x96\x8f 10 -> 10..2 (esc)
    \xe2\x96\x8f       ^^^^^ (esc)
  
  [InvalidAst]
  [1]

A codepoint range is checked the same way.

  $ possum -p '"m" -> `z`..`a`' -i 'm'
  
  Program Error: Range lower bound must not be greater than upper bound
  
  program:1:7-15:
  1 \xe2\x96\x8f "m" -> `z`..`a` (esc)
    \xe2\x96\x8f        ^^^^^^^^ (esc)
  
  [InvalidAst]
  [1]

When a bound is only known at runtime the inverted range is not a compile
error; it matches nothing and fails.

  $ possum -p '(2 -> N) & (10 -> N..2)' -i '2'
  
  Parse Failure: expected 10
  
  input:1:1:
  
  1 \xe2\x96\x8f 2 (esc)
    \xe2\x96\x8f  ^ (esc)
  
  while matching parser `@main`
  
  program:1:12-14:
  
  1 \xe2\x96\x8f (2 -> N) & (10 -> N..2) (esc)
    \xe2\x96\x8f             ^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p '8 -> (0 + N)' -i '8'
  8

  $ possum -p '8 -> (N + 100)' -i '8'
  8

  $ possum -p 'array(digit) -> [1, 2, 3]' -i '123'
  [1, 2, 3]

  $ possum -p 'array(digit) -> [A, ..._]' -i '123'
  [1, 2, 3]

  $ possum -p 'array(digit) -> ([1] * 5)' -i '11111'
  [1, 1, 1, 1, 1]

  $ possum -p 'array(digit) -> ([A] * 5)' -i '11111'
  [1, 1, 1, 1, 1]

  $ possum -p 'array(digit) -> ([1] * N) $ N' -i '11111111'
  8

A bare binder with an unbound count is under-constrained: the pattern greedily
claims the whole value and the count binds to 1, the repeat's identity.

  $ possum -p 'json -> (A * N) $ [A, N]' -i '"abcabc"'
  ["abcabc", 1]

  $ possum -p 'json -> (A * N) $ [A, N]' -i '[1, 2, 3]'
  [
    [1, 2, 3],
    1
  ]

  $ possum -p 'json -> (_ * N) $ N' -i '42'
  1

An all-placeholder object chunk counts members: the count is the object's
member count divided by the chunk's member count.

  $ possum -p 'object(alpha, digit) -> ({_: _} * S) $ S' -i 'a1b2'
  2

  $ possum -p 'object(alpha, digit) -> ({_: _, _: _} * S) $ S' -i 'a1b2c3d4'
  2

  $ possum -p 'object(alpha, digit) -> ({_: _} * 2)' -i 'a1b2'
  {"a": 1, "b": 2}

  $ possum -p 'ObjLen(O) = O -> ({_: _} * L) $ L ; const(ObjLen({"a": 1, "b": 2, "c": 3}))' -i ''
  3

The chunk's container type is enforced: an object repeat rejects an array
value and an array repeat rejects an object value.

  $ possum -p 'const([1, 2]) -> ({_: _} * S) $ S' -i ''
  
  Parse Failure: value [1, 2] did not match pattern ({_: _} * S)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:17-29:
  
  1 \xe2\x96\x8f const([1, 2]) -> ({_: _} * S) $ S (esc)
    \xe2\x96\x8f                  ^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'array(digit) -> [A, ..._, Z]' -i '12345678'
  [1, 2, 3, 4, 5, 6, 7, 8]

  $ possum -p 'array(digit) -> [1, B, _]' -i '123'
  [1, 2, 3]

  $ possum -p 'object(alpha, digit) -> {"a": 1, "b": 2}' -i 'a1b2'
  {"a": 1, "b": 2}

  $ possum -p 'object(alpha, digit) -> {"a": 1, ..._}' -i 'a1b2'
  {"a": 1, "b": 2}

  $ possum -p 'object(alpha, digit) -> {_: 1, ..._}' -i 'a1b2'
  {"a": 1, "b": 2}

  $ possum -p 'object(alpha, digit) -> {"a": A, ..._}' -i 'a1b2'
  {"a": 1, "b": 2}

  $ possum -p 'object(alpha, digit) -> {..._, "a": A}' -i 'a1b2'
  {"a": 1, "b": 2}

  $ possum -p 'object(alpha, digit) -> {"a": _, "b": B}' -i 'a1b2'
  {"a": 1, "b": 2}

  $ possum -p 'array(digit) -> [...A]' -i '123'
  [1, 2, 3]

  $ possum -p 'object(alpha, digit) -> {...O}' -i 'a1b2'
  {"a": 1, "b": 2}

  $ possum -p '"abc" -> "%(S)"' -i 'abc'
  "abc"

  $ possum -p '"null" -> "%(null)"' -i 'null'
  "null"

  $ possum -p '"null" -> "%(null + N)" $ N' -i 'null'
  "null"

  $ possum -p '"true" -> "%(true + B)" $ B' -i 'true'
  false

  $ possum -p '"123" -> "%(0 + N)"' -i '123'
  "123"

  $ possum -p '"123" -> "%(N + 1)"' -i '123'
  "123"

  $ possum -p '"[1,2,3]" -> "%([...A])"' -i '[1,2,3]'
  "[1,2,3]"

  $ possum -p '`{"a": 1, "b": 2}` -> "%({..._})"' -i '{"a": 1, "b": 2}'
  "{\"a\": 1, \"b\": 2}"

  $ possum -p '"abcabcabc" -> "%( `abc` * N)" $ N' -i 'abcabcabc'
  3

A repeat segment surrounded by literals matches the residual span the fixed
literals leave between the cursors:

  $ possum -p '"pre_ababab_end" -> "pre_%(`ab` * N)_end" $ N' -i 'pre_ababab_end'
  3

  $ possum -p '"x_aaaa" -> "x_%(`a` * N)" $ N' -i 'x_aaaa'
  4

  $ possum -p '"prefix123123suffix" -> "%(`prefix` + (`123` * N) + `suffix`)" $ N' -i 'prefix123123suffix'
  [UnsupportedPattern]
  [1]

  $ possum -p '"" -> ("" * N)' -i ''
  ""

  $ possum -p '"" -> "%(`` * N)"' -i ''
  ""

  $ possum -p '"" $ 0 -> (0 * N)' -i ''
  0

  $ possum -p 'const($true) -> (true * N)' -i ''
  true

  $ possum -p 'const($false) -> (false * N)' -i ''
  false

  $ possum -p 'const($false) -> (true * N) $ N' -i ''
  0

  $ possum -p 'const($true) -> (true * N) $ N' -i ''
  1

  $ possum -p 'const($false) -> (false * N) $ N' -i ''
  1

  $ possum -p 'const($true) -> (false * N) $ N' -i ''
  
  Parse Failure: value true did not match pattern (false * N)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:16-27:
  
  1 \xe2\x96\x8f const($true) -> (false * N) $ N (esc)
    \xe2\x96\x8f                 ^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($false) -> (true * 0)' -i ''
  false

  $ possum -p 'const($null) -> (true * 0)' -i ''
  
  Parse Failure: value null did not match pattern (true * 0)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:16-26:
  
  1 \xe2\x96\x8f const($null) -> (true * 0) (esc)
    \xe2\x96\x8f                 ^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($[]) -> ([1] * 0)' -i ''
  []

  $ possum -p 'const($null) -> ([1] * 0)' -i ''
  
  Parse Failure: value null did not match pattern ([1] * 0)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:16-25:
  
  1 \xe2\x96\x8f const($null) -> ([1] * 0) (esc)
    \xe2\x96\x8f                 ^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

A count written as a negative or fractional number is a compile error when the
chunk cannot be a number.

  $ possum -p 'const($[7]) -> ([A] * -1)' -i ''
  
  Validation Error: invalid repeat count
  
  program:1:22-24:
  1 \xe2\x96\x8f const($[7]) -> ([A] * -1) (esc)
    \xe2\x96\x8f                       ^^ (esc)
  
  [InvalidRepeatCount]
  [1]

  $ possum -p 'const($5) -> ([A] * -1)' -i ''
  
  Validation Error: invalid repeat count
  
  program:1:20-22:
  1 \xe2\x96\x8f const($5) -> ([A] * -1) (esc)
    \xe2\x96\x8f                     ^^ (esc)
  
  [InvalidRepeatCount]
  [1]

  $ possum -p 'const($[]) -> ([_] * -1)' -i ''
  
  Validation Error: invalid repeat count
  
  program:1:21-23:
  1 \xe2\x96\x8f const($[]) -> ([_] * -1) (esc)
    \xe2\x96\x8f                      ^^ (esc)
  
  [InvalidRepeatCount]
  [1]

  $ possum -p 'const($[1, 1]) -> ([_] * 1.5)' -i ''
  
  Validation Error: invalid repeat count
  
  program:1:25-28:
  1 \xe2\x96\x8f const($[1, 1]) -> ([_] * 1.5) (esc)
    \xe2\x96\x8f                          ^^^ (esc)
  
  [InvalidRepeatCount]
  [1]

  $ possum -p 'const($[1, 1]) -> ([_] * (2 * -1))' -i ''
  
  Validation Error: invalid repeat count
  
  program:1:25-33:
  1 \xe2\x96\x8f const($[1, 1]) -> ([_] * (2 * -1)) (esc)
    \xe2\x96\x8f                          ^^^^^^^^ (esc)
  
  [InvalidRepeatCount]
  [1]

  $ possum -p 'const($[1, 2, 3]) -> ([_, _] * -1)' -i ''
  
  Validation Error: invalid repeat count
  
  program:1:31-33:
  1 \xe2\x96\x8f const($[1, 2, 3]) -> ([_, _] * -1) (esc)
    \xe2\x96\x8f                                ^^ (esc)
  
  [InvalidRepeatCount]
  [1]

  $ possum -p 'const({}) -> ({K: V} * -1)' -i ''
  
  Validation Error: invalid repeat count
  
  program:1:23-25:
  1 \xe2\x96\x8f const({}) -> ({K: V} * -1) (esc)
    \xe2\x96\x8f                        ^^ (esc)
  
  [InvalidRepeatCount]
  [1]

  $ possum -p 'const({}) -> ({_: _} * -1)' -i ''
  
  Validation Error: invalid repeat count
  
  program:1:23-25:
  1 \xe2\x96\x8f const({}) -> ({_: _} * -1) (esc)
    \xe2\x96\x8f                        ^^ (esc)
  
  [InvalidRepeatCount]
  [1]

  $ possum -p 'const({"a": 1}) -> {"a": 1, ...({K: V} * -1)}' -i ''
  
  Validation Error: invalid repeat count
  
  program:1:41-43:
  1 \xe2\x96\x8f const({"a": 1}) -> {"a": 1, ...({K: V} * -1)} (esc)
    \xe2\x96\x8f                                          ^^ (esc)
  
  [InvalidRepeatCount]
  [1]

  $ possum -p 'const({"a": 1, "b": 2}) -> {...({_: _} * -1), ...Rest} $ Rest' -i ''
  
  Validation Error: invalid repeat count
  
  program:1:41-43:
  1 \xe2\x96\x8f const({"a": 1, "b": 2}) -> {...({_: _} * -1), ...Rest} $ Rest (esc)
    \xe2\x96\x8f                                          ^^ (esc)
  
  [InvalidRepeatCount]
  [1]

  $ possum -p 'const($"abab") -> ("ab" * -1)' -i ''
  
  Validation Error: invalid repeat count
  
  program:1:26-28:
  1 \xe2\x96\x8f const($"abab") -> ("ab" * -1) (esc)
    \xe2\x96\x8f                           ^^ (esc)
  
  [InvalidRepeatCount]
  [1]

  $ possum -p 'const($"") -> ("ab" * -1)' -i ''
  
  Validation Error: invalid repeat count
  
  program:1:22-24:
  1 \xe2\x96\x8f const($"") -> ("ab" * -1) (esc)
    \xe2\x96\x8f                       ^^ (esc)
  
  [InvalidRepeatCount]
  [1]

  $ possum -p 'const($true) -> (true * -1)' -i ''
  
  Validation Error: invalid repeat count
  
  program:1:24-26:
  1 \xe2\x96\x8f const($true) -> (true * -1) (esc)
    \xe2\x96\x8f                         ^^ (esc)
  
  [InvalidRepeatCount]
  [1]

  $ possum -p 'const($null) -> (null * -1)' -i ''
  
  Validation Error: invalid repeat count
  
  program:1:24-26:
  1 \xe2\x96\x8f const($null) -> (null * -1) (esc)
    \xe2\x96\x8f                         ^^ (esc)
  
  [InvalidRepeatCount]
  [1]

  $ possum -p 'const($"ab") -> (("a".."z") * -1)' -i ''
  
  Validation Error: invalid repeat count
  
  program:1:30-32:
  1 \xe2\x96\x8f const($"ab") -> (("a".."z") * -1) (esc)
    \xe2\x96\x8f                               ^^ (esc)
  
  [InvalidRepeatCount]
  [1]

Any other invalid count fails the match.

  $ possum -p 'const($-1) -> N & const($[]) -> ([_] * N)' -i ''
  
  Parse Failure: value [] did not match pattern ([_] * N)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:32-41:
  
  1 \xe2\x96\x8f const($-1) -> N & const($[]) -> ([_] * N) (esc)
    \xe2\x96\x8f                                 ^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($[-1, {"z": 9}]) -> [N, ({_: V} * N + {"z": Z})] $ Z' -i ''
  
  Parse Failure: value [-1, {"z": 9}] did not match pattern [N, ({_: V} * N + {"z": Z})]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:26-54:
  
  1 \xe2\x96\x8f const($[-1, {"z": 9}]) -> [N, ({_: V} * N + {"z": Z})] $ Z (esc)
    \xe2\x96\x8f                           ^^^^^^^^^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($"ab") -> A & const($"abab") -> (A * -1)' -i ''
  
  Parse Failure: value "abab" did not match pattern (A * -1)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:38-46:
  
  1 \xe2\x96\x8f const($"ab") -> A & const($"abab") -> (A * -1) (esc)
    \xe2\x96\x8f                                       ^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($"abab") -> (A * -1)' -i ''
  
  Parse Failure: value "abab" did not match pattern (A * -1)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:18-26:
  
  1 \xe2\x96\x8f const($"abab") -> (A * -1) (esc)
    \xe2\x96\x8f                   ^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'Id(X) = X ; const($[7]) -> ([A] * Id(-1))' -i ''
  
  Parse Failure: value [7] did not match pattern ([A] * Id(-1))
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:27-41:
  
  1 \xe2\x96\x8f Id(X) = X ; const($[7]) -> ([A] * Id(-1)) (esc)
    \xe2\x96\x8f                            ^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($"a") -> N & const($[]) -> ([_] * N)' -i ''
  
  Parse Failure: value [] did not match pattern ([_] * N)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:33-42:
  
  1 \xe2\x96\x8f const($"a") -> N & const($[]) -> ([_] * N) (esc)
    \xe2\x96\x8f                                  ^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($"x") -> N & const(${"a": 1}) -> ({_: _} * N)' -i ''
  
  Parse Failure: value {"a": 1} did not match pattern ({_: _} * N)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:39-51:
  
  1 \xe2\x96\x8f const($"x") -> N & const(${"a": 1}) -> ({_: _} * N) (esc)
    \xe2\x96\x8f                                        ^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'Id(X) = X ; const($5) -> (N * Id("x"))' -i ''
  
  Parse Failure: value 5 did not match pattern (N * Id("x"))
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:25-38:
  
  1 \xe2\x96\x8f Id(X) = X ; const($5) -> (N * Id("x")) (esc)
    \xe2\x96\x8f                          ^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($"x") -> N & const(${"a": 1}) -> {...({_: _} * N), ..._}' -i ''
  
  Parse Failure: value {"a": 1} did not match pattern {...({_: _} * N), ..._}
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:39-62:
  
  1 \xe2\x96\x8f const($"x") -> N & const(${"a": 1}) -> {...({_: _} * N), ..._} (esc)
    \xe2\x96\x8f                                        ^^^^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

A number chunk accepts a negative count.

  $ possum -p 'const($-10) -> (5 * -2)' -i ''
  -10

  $ possum -p 'const($-10) -> (5 * -3)' -i ''
  
  Parse Failure: value -10 did not match pattern (5 * -3)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:15-23:
  
  1 \xe2\x96\x8f const($-10) -> (5 * -3) (esc)
    \xe2\x96\x8f                ^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($[1, 1]) -> ([_] * (-2 * N)) $ N' -i ''
  -1

  $ possum -p 'const($[1, 1]) -> ([_] * (-1..N)) $ N' -i ''
  2

  $ possum -p 'const($2) -> N & const($[7, 7]) -> ([A] * N) $ A' -i ''
  7

  $ possum -p 'const($[7, 7]) -> ([A] * 3)' -i ''
  
  Parse Failure: value [7, 7] did not match pattern ([A] * 3)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:18-27:
  
  1 \xe2\x96\x8f const($[7, 7]) -> ([A] * 3) (esc)
    \xe2\x96\x8f                   ^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

A repeat runs after the other constraints that can bind its chunk variables.

  $ possum -p 'const(${"y": [], "x": 7}) -> {"y": ([A] * N), "x": A} $ [A, N]' -i ''
  [7, 0]

  $ possum -p 'const($[[], 7]) -> [([A] * N), A] $ [A, N]' -i ''
  [7, 0]

  $ possum -p 'const($[[], 5]) -> [([A] * N), (1 + A)] $ [A, N]' -i ''
  [4, 0]

  $ possum -p 'const($[[], [], 7]) -> [([A] * N), ([A] * M), A] $ A' -i ''
  7

  $ possum -p 'const($[[2, 2], 2]) -> [([A] * A), A] $ A' -i ''
  2

  $ possum -p 'const($["", "z"]) -> [(("a"..Z) * N), Z] $ [Z, N]' -i ''
  ["z", 0]

  $ possum -p 'const($[[4], 5]) -> [([A] * N), (1 + A)] $ [A, N]' -i ''
  [4, 1]

  $ possum -p 'const($[[8], 5]) -> [([A] * N), (1 + A)]' -i ''
  
  Parse Failure: value [[8], 5] did not match pattern [([A] * N), (1 + A)]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:20-40:
  
  1 \xe2\x96\x8f const($[[8], 5]) -> [([A] * N), (1 + A)] (esc)
    \xe2\x96\x8f                     ^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const(${"x": 7, "y": []}) -> {"x": A, "y": ([A] * N)} $ [A, N]' -i ''
  [7, 0]

  $ possum -p 'const($[7, []]) -> [A, ([A] * N)] $ [A, N]' -i ''
  [7, 0]

A repeat that matches no chunk leaves its chunk variables unbound. Another part
of the pattern may bind them; a variable still unbound when the pattern has
matched, or when another part reads it, is `null`.

  $ possum -p 'const($[]) -> ([A] * N) $ [A, N]' -i ''
  [null, 0]

  $ possum -p 'const($[]) -> ([A, B] * N) $ [A, B, N]' -i ''
  [null, null, 0]

  $ possum -p 'const($[]) -> ([[A]] * N) $ A' -i ''
  null

  $ possum -p 'const($[]) -> ([A] * 0) $ A' -i ''
  null

  $ possum -p 'const($0) -> N & const($[]) -> ([A] * N) $ A' -i ''
  null

  $ possum -p 'const($[]) -> ([1..Z] * N) $ [Z, N]' -i ''
  [null, 0]

  $ possum -p 'const($[]) -> ([A] * (0..N)) $ [A, N]' -i ''
  [null, 0]

  $ possum -p 'const(${}) -> ({K: V} * N) $ [K, V, N]' -i ''
  [null, null, 0]

  $ possum -p 'const(${}) -> ({"a": V} * N) $ [V, N]' -i ''
  [null, 0]

  $ possum -p 'const(${"a": 1}) -> {"a": 1, ...({K: V} * N)} $ [K, V, N]' -i ''
  [null, null, 0]

  $ possum -p 'const($[0, {"a": 1}]) -> [N, {...({_: V} * N), ...Rest}] $ [V, Rest]' -i ''
  [
    null,
    {"a": 1}
  ]

  $ possum -p 'const($[0, {"z": 9}]) -> [N, ({_: V} * N + {"z": Z})] $ [V, Z]' -i ''
  [null, 9]

  $ possum -p 'const($[]) -> ([A] * N) & const($7) -> A' -i ''
  
  Parse Failure: value 7 did not match pattern A
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:39-40:
  
  1 \xe2\x96\x8f const($[]) -> ([A] * N) & const($7) -> A (esc)
    \xe2\x96\x8f                                        ^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'array_sep(json -> ([A] * N) $ A, ",")' -i '[7],[]'
  [7, null]

  $ possum -p 'Count(A, X) = X -> ([A] * N) & N ; "" $ Count(7, [])' -i ''
  0

  $ possum -p 'const($[]) -> ([A] * N) $ N' -i ''
  0

  $ possum -p 'const({}) -> ({K: V} * Size) $ Size' -i ''
  0

  $ possum -p 'const($[7, 7]) -> ([A] * N) $ [A, N]' -i ''
  [7, 2]

  $ possum -p 'const($[null, null]) -> ([A] * N) $ [A, N]' -i ''
  [null, 2]

  $ possum -p 'const($[]) -> ([A] * 1..N) $ N' -i ''
  
  Parse Failure: value [] did not match pattern ([A] * 1..N)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:14-26:
  
  1 \xe2\x96\x8f const($[]) -> ([A] * 1..N) $ N (esc)
    \xe2\x96\x8f               ^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($[]) -> ([_] * N) $ N' -i ''
  0

  $ possum -p 'const(${}) -> ({_: _} * N) $ N' -i ''
  0

  $ possum -p '"" $ [Array.Length([]), Obj.Size({})]' -i ''
  [0, 0]

  $ possum -p 'const($[]) -> (A * N) $ [A, N]' -i ''
  [
    [],
    1
  ]

  $ possum -p 'const($"c") -> Z & const($"") -> (("a"..Z) * N) $ N' -i ''
  0

Repeats that share a variable: whichever matches a chunk binds it, and the
others compare.

  $ possum -p 'const($[[], [7]]) -> [([A] * N), ([A] * M)] $ [A, N, M]' -i ''
  [7, 0, 1]

  $ possum -p 'const($[[7], []]) -> [([A] * N), ([A] * M)] $ [A, N, M]' -i ''
  [7, 1, 0]

  $ possum -p 'const($[[], []]) -> [([A] * N), ([A] * M)] $ [A, N, M]' -i ''
  [null, 0, 0]

  $ possum -p 'const($[[7], [8]]) -> [([A] * N), ([A] * M)]' -i ''
  
  Parse Failure: value [[7], [8]] did not match pattern [([A] * N), ([A] * M)]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:22-44:
  
  1 \xe2\x96\x8f const($[[7], [8]]) -> [([A] * N), ([A] * M)] (esc)
    \xe2\x96\x8f                       ^^^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($[[null], [7]]) -> [([A] * N), ([A] * M)]' -i ''
  
  Parse Failure: value [[null], [7]] did not match pattern [([A] * N), ([A] * M)]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:25-47:
  
  1 \xe2\x96\x8f const($[[null], [7]]) -> [([A] * N), ([A] * M)] (esc)
    \xe2\x96\x8f                          ^^^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($[[7], [7, 7]]) -> [([A] * N), ([A] * M)] $ [A, N, M]' -i ''
  [7, 1, 2]

  $ possum -p 'const($[[], [7, 8]]) -> [([A] * N), ([A, B] * M)] $ [A, B, N, M]' -i ''
  [7, 8, 0, 1]

  $ possum -p 'const($[[7, 8], []]) -> [([A, B] * N), ([B, C] * M)] $ [A, B, C]' -i ''
  [7, 8, null]

  $ possum -p 'const($[[], [8, 9]]) -> [([A, B] * N), ([B, C] * M)] $ [A, B, C]' -i ''
  [null, 8, 9]

  $ possum -p 'const($[[], [], [7]]) -> [([A] * N), ([A] * M), ([A] * L)] $ A' -i ''
  7

  $ possum -p 'const($[[], [7], [8]]) -> [([A] * N), ([A] * M), ([A] * L)]' -i ''
  
  Parse Failure: value [[], [7], [8]] did not match pattern [([A] * N), ([A] * M), ([A] * L)]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:26-59:
  
  1 \xe2\x96\x8f const($[[], [7], [8]]) -> [([A] * N), ([A] * M), ([A] * L)] (esc)
    \xe2\x96\x8f                           ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($[{}, {"a": 7}]) -> [({_: V} * N), ({_: V} * M)] $ [V, N, M]' -i ''
  [7, 0, 1]

  $ possum -p 'const($[[], {"a": 7}]) -> [([V] * N), ({_: V} * M)] $ V' -i ''
  7

  $ possum -p 'array_sep(json -> [([A] * N), ([A] * M)] $ A, ",")' -i '[[7],[]],[[],[]]'
  [7, null]

  $ possum -p 'const($[{}, {"a": 7}]) -> [({K: _} * N), ({K: _} * M)] $ K' -i ''
  [UnsupportedPattern]
  [1]

A part that reads the variable gets `null` when no repeat bound it.

  $ possum -p 'Inc(X) = X + 1 ; const($[[], 1]) -> [([A] * N), Inc(A)] $ [A, N]' -i ''
  [null, 0]

  $ possum -p 'Inc(X) = X + 1 ; const($[[7], 8]) -> [([A] * N), Inc(A)] $ [A, N]' -i ''
  [7, 1]

  $ possum -p 'const($[[], 0]) -> [([A] * N), (N + A)] $ [A, N]' -i ''
  [null, 0]

  $ possum -p 'const($[[], 5]) -> [([A] * N), (N + A)]' -i ''
  
  Parse Failure: value [[], 5] did not match pattern [([A] * N), (N + A)]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:19-39:
  
  1 \xe2\x96\x8f const($[[], 5]) -> [([A] * N), (N + A)] (esc)
    \xe2\x96\x8f                    ^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

A constraint binds a variable before another of its own parts reads it: a
bare range limit binds to the value, a search value binds before its key is
tested, and a count binds before the chunks compare.

  $ possum -p 'Dec(X) = X - 1 ; const($5) -> (Dec(A)..A) $ A' -i ''
  5

  $ possum -p 'Inc(X) = X + 1 ; const($5) -> (Inc(A)..A) $ A' -i ''
  
  Parse Failure: value 5 did not match pattern (Inc(A)..A)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:30-41:
  
  1 \xe2\x96\x8f Inc(X) = X + 1 ; const($5) -> (Inc(A)..A) $ A (esc)
    \xe2\x96\x8f                               ^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'Inc(X) = X + 1 ; const($5) -> (A..Inc(A)) $ A' -i ''
  5

  $ possum -p 'Dec(X) = X - 1 ; const($5) -> (A..Dec(A))' -i ''
  
  Parse Failure: value 5 did not match pattern (A..Dec(A))
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:30-41:
  
  1 \xe2\x96\x8f Dec(X) = X - 1 ; const($5) -> (A..Dec(A)) (esc)
    \xe2\x96\x8f                               ^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'Id(X) = X ; const({"a": "a"}) -> {Id(V): V} $ V' -i ''
  "a"

  $ possum -p 'Id(X) = X ; const({"a": "b"}) -> {Id(V): V} $ V' -i ''
  
  Parse Failure: value {"a": "b"} did not match pattern {Id(V): V}
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:33-43:
  
  1 \xe2\x96\x8f Id(X) = X ; const({"a": "b"}) -> {Id(V): V} $ V (esc)
    \xe2\x96\x8f                                  ^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'Id(X) = X ; const({"a": "b", "c": "c"}) -> {Id(V): V, ..._} $ V' -i ''
  "c"

  $ possum -p 'const($[2, 2]) -> ([A] * A) $ A' -i ''
  2

  $ possum -p 'const($[3, 3]) -> ([A] * A)' -i ''
  
  Parse Failure: value [3, 3] did not match pattern ([A] * A)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:18-27:
  
  1 \xe2\x96\x8f const($[3, 3]) -> ([A] * A) (esc)
    \xe2\x96\x8f                   ^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($[]) -> ([A] * A) $ A' -i ''
  0

  $ possum -p 'const($[1, 1]) -> ([A] * (2 * A)) $ A' -i ''
  1

  $ possum -p 'const({"a": 1}) -> ({_: V} * V) $ V' -i ''
  1

A read that no order lets a bind run first is a compile error. Array and
object merges walk their parts in order; other merges and templates evaluate
every function call first; a count is evaluated before a bare pattern.

  $ possum -p 'Inc(X) = X + 1 ; const($5) -> (Inc(A) + A) $ A' -i ''
  
  Program Error: variable 'A' is unbound here: variables in pattern function calls must be bound
  
  program:1:35-36:
  1 \xe2\x96\x8f Inc(X) = X + 1 ; const($5) -> (Inc(A) + A) $ A (esc)
    \xe2\x96\x8f                                    ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'Inc(X) = X + 1 ; const($5) -> (A + Inc(A)) $ A' -i ''
  
  Program Error: variable 'A' is unbound here: variables in pattern function calls must be bound
  
  program:1:39-40:
  1 \xe2\x96\x8f Inc(X) = X + 1 ; const($5) -> (A + Inc(A)) $ A (esc)
    \xe2\x96\x8f                                        ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'Id(X) = X ; const($"ab") -> (Id(A) + A) $ A' -i ''
  
  Program Error: variable 'A' is unbound here: variables in pattern function calls must be bound
  
  program:1:32-33:
  1 \xe2\x96\x8f Id(X) = X ; const($"ab") -> (Id(A) + A) $ A (esc)
    \xe2\x96\x8f                                 ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'Inc(X) = X + 1 ; const($"3X2") -> "%(Inc(A))X%(A)" $ A' -i ''
  
  Program Error: variable 'A' is unbound here: variables in pattern function calls must be bound
  
  program:1:41-42:
  1 \xe2\x96\x8f Inc(X) = X + 1 ; const($"3X2") -> "%(Inc(A))X%(A)" $ A (esc)
    \xe2\x96\x8f                                          ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'Inc(X) = X + 1 ; const($"2X3") -> "%(A)X%(Inc(A))" $ A' -i ''
  
  Program Error: variable 'A' is unbound here: variables in pattern function calls must be bound
  
  program:1:46-47:
  1 \xe2\x96\x8f Inc(X) = X + 1 ; const($"2X3") -> "%(A)X%(Inc(A))" $ A (esc)
    \xe2\x96\x8f                                               ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'Inc(X) = X + 1 ; const($[1, 1]) -> ([A] * Inc(A)) $ A' -i ''
  
  Program Error: variable 'A' is unbound here: variables in pattern function calls must be bound
  
  program:1:46-47:
  1 \xe2\x96\x8f Inc(X) = X + 1 ; const($[1, 1]) -> ([A] * Inc(A)) $ A (esc)
    \xe2\x96\x8f                                               ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'Inc(X) = X + 1 ; const({"a": 1, "b": 1}) -> ({_: V} * Inc(V)) $ V' -i ''
  
  Program Error: variable 'V' is unbound here: variables in pattern function calls must be bound
  
  program:1:58-59:
  1 \xe2\x96\x8f Inc(X) = X + 1 ; const({"a": 1, "b": 1}) -> ({_: V} * Inc(V)) $ V (esc)
    \xe2\x96\x8f                                                           ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'Inc(X) = X + 1 ; const($"aa") -> (A * Inc(A)) $ A' -i ''
  
  Program Error: variable 'A' is unbound here: variables in pattern function calls must be bound
  
  program:1:42-43:
  1 \xe2\x96\x8f Inc(X) = X + 1 ; const($"aa") -> (A * Inc(A)) $ A (esc)
    \xe2\x96\x8f                                           ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'const($4) -> (A * A) $ A' -i ''
  
  Program Error: variable 'A' is unbound here: a pattern can solve at most one unbound part
  
  program:1:13-20:
  1 \xe2\x96\x8f const($4) -> (A * A) $ A (esc)
    \xe2\x96\x8f              ^^^^^^^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'Id(X) = X ; const($[1, 1]) -> (R + Id(R)) $ R' -i ''
  
  Program Error: variable 'R' is unbound here: variables in pattern function calls must be bound
  
  program:1:38-39:
  1 \xe2\x96\x8f Id(X) = X ; const($[1, 1]) -> (R + Id(R)) $ R (esc)
    \xe2\x96\x8f                                       ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'Id(X) = X ; const($[1, 2, 2]) -> ([A] + R + Id(R)) $ R' -i ''
  
  Program Error: variable 'R' is unbound here: variables in pattern function calls must be bound
  
  program:1:47-48:
  1 \xe2\x96\x8f Id(X) = X ; const($[1, 2, 2]) -> ([A] + R + Id(R)) $ R (esc)
    \xe2\x96\x8f                                                ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'Id(X) = X ; const($[1, 9, 1]) -> (Id([A]) + R + [A]) $ [A, R]' -i ''
  
  Program Error: variable 'A' is unbound here: variables in pattern function calls must be bound
  
  program:1:38-39:
  1 \xe2\x96\x8f Id(X) = X ; const($[1, 9, 1]) -> (Id([A]) + R + [A]) $ [A, R] (esc)
    \xe2\x96\x8f                                       ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'Id(X) = X ; const({"a": 1, "b": 1, "c": 3}) -> (Id({"b": A}) + R + {"a": A}) $ [A, R]' -i ''
  
  Program Error: variable 'A' is unbound here: variables in pattern function calls must be bound
  
  program:1:57-58:
  1 \xe2\x96\x8f Id(X) = X ; const({"a": 1, "b": 1, "c": 3}) -> (Id({"b": A}) + R + {"a": A}) $ [A, R] (esc)
    \xe2\x96\x8f                                                          ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'Id(X) = X ; const($"1X1") -> "%(Id(A))X%(0 + A)" $ A' -i ''
  
  Program Error: variable 'A' is unbound here: variables in pattern function calls must be bound
  
  program:1:35-36:
  1 \xe2\x96\x8f Id(X) = X ; const($"1X1") -> "%(Id(A))X%(0 + A)" $ A (esc)
    \xe2\x96\x8f                                    ^ (esc)
  
  [UnboundVariable]
  [1]

  $ possum -p 'Id(X) = X ; const($[1, 9, 1]) -> ([A] + R + Id([A])) $ [A, R]' -i ''
  [
    1,
    [9]
  ]

  $ possum -p 'Id(X) = X ; const({"a": 1, "b": 1, "c": 3}) -> ({"a": A} + R + Id({"b": A})) $ [A, R]' -i ''
  [
    1,
    {"c": 3}
  ]

  $ possum -p 'Id(X) = X ; const($[1, 1]) -> (Id([A]) + [A]) $ A' -i ''
  1

  $ possum -p 'const({"a": "a"}) -> {K: K} $ K' -i ''
  "a"

  $ possum -p 'Inc(X) = X + 1 ; const($[1, 2]) -> [A, Inc(A)] $ A' -i ''
  1

  $ possum -p 'Inc(X) = X + 1 ; const($[2, 1]) -> [Inc(A), A] $ A' -i ''
  1

  $ possum -p 'Inc(X) = X + 1 ; const($[1, 2]) -> ([A] + [Inc(A)]) $ A' -i ''
  1

  $ possum -p 'const($[2, "aa"]) -> [A, (B * A)] $ B' -i ''
  "a"

  $ possum -p 'Length(A) = A -> ([_] * L) $ L ; const(Length([1,2,3]))' -i ''
  3

  $ possum -p '"12345" -> ("0".."9" * 5)' -i "12345"
  "12345"

  $ possum -p '"12345" -> ("0".."9" * N) $ N' -i "12345"
  5

A range count factor in a product with an unbound factor solves greedily:
the largest repetition count in the range that divides the derived count
wins, and the quotient binds the unbound factor.

  $ possum -p '("" $ "aaaaaa") -> (("a" * 2..3) * N) $ N' -i ''
  2

  $ possum -p '("" $ "aaaa") -> (("a" * 2..3) * N) $ N' -i ''
  2

  $ possum -p '("" $ "aaaaaa") -> (("a" * 2..) * N) $ N' -i ''
  1

  $ possum -p 'Id(N) = N -> M & M ; json -> {A: Id(A), ..._} $ A' -i '{"x": "y", "a": "a"}'
  "a"

  $ possum -p 'Id(N) = N -> M & M ; json -> {A: Id(A), "z": 1} $ A | (json -> A $ A)' -i '{"x": "y", "a": "a"}'
  {"x": "y", "a": "a"}

  $ possum -p 'Id(N) = N -> M & M ; const([1, 2]) -> [Id(1), X] $ X' -i ''
  2

  $ possum -p 'const({"a": 5, "b": 6, "c": 7}) -> ({_: _} * Size) $ Size' -i ''
  3

  $ possum -p 'const({}) -> ({K: V} * Size) $ Size' -i ''
  0

  $ possum -p 'const({"a": 5}) -> ({K: V} * Size) $ Size' -i ''
  1

  $ possum -p 'const({"a": 1, "b": 2, "c": 1, "d": 2}) -> ({_: 1, _: 2} * N) $ N' -i ''
  2

  $ possum -p 'const({"a": 5, "b": 6}) -> ({K: V} * Size) $ Size' -i ''
  
  Parse Failure: value {"a": 5, "b": 6} did not match pattern ({K: V} * Size)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:27-42:
  
  1 \xe2\x96\x8f const({"a": 5, "b": 6}) -> ({K: V} * Size) $ Size (esc)
    \xe2\x96\x8f                            ^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const({"a": 1, "b": 1, "c": 1}) -> ({_: V} * 3) $ V' -i ''
  1

  $ possum -p 'const({"a": 1, "b": 1, "c": 1}) -> ({_: V} * N) $ N' -i ''
  3

  $ possum -p 'const({"a": 1, "b": 2, "c": 1}) -> ({_: V} * 3) $ V' -i ''
  
  Parse Failure: value {"a": 1, "b": 2, "c": 1} did not match pattern ({_: V} * 3)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:35-47:
  
  1 \xe2\x96\x8f const({"a": 1, "b": 2, "c": 1}) -> ({_: V} * 3) $ V (esc)
    \xe2\x96\x8f                                    ^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const({"a": 1, "b": 1, "c": 1}) -> ({_: 1} * 3)' -i ''
  {"a": 1, "b": 1, "c": 1}

  $ possum -p 'const({"a": 1, "b": 2, "c": 1}) -> ({_: 1} * 3)' -i ''
  
  Parse Failure: value {"a": 1, "b": 2, "c": 1} did not match pattern ({_: 1} * 3)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:35-47:
  
  1 \xe2\x96\x8f const({"a": 1, "b": 2, "c": 1}) -> ({_: 1} * 3) (esc)
    \xe2\x96\x8f                                    ^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const({"a": 1, "b": 1, "c": 1}) -> ({_: 1} * 2)' -i ''
  
  Parse Failure: value {"a": 1, "b": 1, "c": 1} did not match pattern ({_: 1} * 2)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:35-47:
  
  1 \xe2\x96\x8f const({"a": 1, "b": 1, "c": 1}) -> ({_: 1} * 2) (esc)
    \xe2\x96\x8f                                    ^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const({"q": 1}) -> ({"q": _} * 1)' -i ''
  {"q": 1}

  $ possum -p 'const({"q": 1, "r": 2}) -> ({"q": _} * 2)' -i ''
  
  Parse Failure: value {"q": 1, "r": 2} did not match pattern ({"q": _} * 2)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:27-41:
  
  1 \xe2\x96\x8f const({"q": 1, "r": 2}) -> ({"q": _} * 2) (esc)
    \xe2\x96\x8f                            ^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

An object merge with a repeat part claims count-many disjoint member groups;
the remainder feeds the rest. Known count, all-placeholder chunk: the first
three members are claimed, Rest is the fourth.

  $ possum -p 'const({"a": 1, "b": 2, "c": 3, "d": 4}) -> {...({_: _} * 3), ...Rest} $ Rest' -i ''
  {"d": 4}

Too few members for the count: the group scan exhausts and the match fails.

  $ possum -p 'const({"a": 1, "b": 2}) -> {...({_: _} * 3), ...Rest} $ Rest' -i ''
  
  Parse Failure: value {"a": 1, "b": 2} did not match pattern {...({_: _} * 3), ...Rest}
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:27-53:
  
  1 \xe2\x96\x8f const({"a": 1, "b": 2}) -> {...({_: _} * 3), ...Rest} $ Rest (esc)
    \xe2\x96\x8f                            ^^^^^^^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

Constrained pairs: each claimed member's value must match. Rest is the member
whose value the pairs did not claim.

  $ possum -p 'const({"a": 1, "b": 2, "c": 1}) -> {...({_: 1} * 2), ...Rest} $ Rest' -i ''
  {"b": 2}

Exact shape (no rest) with a solvable count: the count binds to the member
surplus over the const key.

  $ possum -p 'const({"a": 1, "b": 2, "c": 3}) -> {"a": 1, ...({_: _} * N)} $ N' -i ''
  2

A bound count read from an earlier destructure claims that many groups.

  $ possum -p 'json -> [K, {...({_: _} * K), ...Rest}] $ Rest' -i '[2, {"a": 1, "b": 2, "c": 3, "d": 4}]'
  {"c": 3, "d": 4}

A binder in the chunk value binds in the first group and compares in later
groups, so every claimed value must be equal.

  $ possum -p 'const({"a": 9, "b": 9, "z": 0}) -> {...({_: V} * 2), ...Rest} $ [V, Rest]' -i ''
  [
    9,
    {"z": 0}
  ]

  $ possum -p 'const({"a": 9, "b": 8, "z": 0}) -> {...({_: V} * 2), ...Rest} $ [V, Rest]' -i ''
  
  Parse Failure: value {"a": 9, "b": 8, "z": 0} did not match pattern {...({_: V} * 2), ...Rest}
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:35-61:
  
  1 \xe2\x96\x8f const({"a": 9, "b": 8, "z": 0}) -> {...({_: V} * 2), ...Rest} $ [V, Rest] (esc)
    \xe2\x96\x8f                                    ^^^^^^^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

A pre-bound count in the exact shape is an exact-coverage test: it holds when
the members past the const key equal the count, and fails otherwise.

  $ possum -p 'json -> [N, {"a": 1, ...({_: _} * N)}] $ "ok"' -i '[2, {"a": 1, "b": 2, "c": 3}]'
  "ok"

  $ possum -p 'json -> [N, {"a": 1, ...({_: _} * N)}] $ "ok"' -i '[5, {"a": 1, "b": 2, "c": 3}]'
  
  Parse Failure: value [5, {"a": 1, "b": 2, "c": 3}] did not match pattern [N, {"a": 1, ...({_: _} * N)}]
  
  input:1:29:
  
  1 \xe2\x96\x8f [5, {"a": 1, "b": 2, "c": 3}] (esc)
    \xe2\x96\x8f                              ^ (esc)
  
  while matching parser `@main`
  
  program:1:8-38:
  
  1 \xe2\x96\x8f json -> [N, {"a": 1, ...({_: _} * N)}] $ "ok" (esc)
    \xe2\x96\x8f         ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

Constrained pairs with a solvable count in the exact shape: the count binds to
the surplus over the const key that matches the pair value.

  $ possum -p 'const({"a": 1, "b": 1, "c": 1}) -> {"a": 1, ...({_: 1} * N)} $ N' -i ''
  2

A count of zero claims nothing; the rest is the whole object.

  $ possum -p 'const({"a": 1, "b": 2}) -> {...({_: _} * 0), ...Rest} $ Rest' -i ''
  {"a": 1, "b": 2}

Each object-merge repeat keeps its own claim array, so several can share a
pattern beside other object repeats and merges.

  $ possum -p 'json -> [{"a": 1, ...({_: _} * N)}, ({_: 2} * M)] $ [N, M]' -i '[{"a":1,"b":2},{"c":2}]'
  [1, 1]

  $ possum -p 'json -> [{"a": 1, ...({_: _} * N)}, {"b": 2, ...({_: _} * M)}] $ [N, M]' -i '[{"a":1,"b":2},{"b":2}]'
  [1, 0]

  $ possum -p 'json -> [N, ({_: 2} * N + R1), ({_: 3} * N + R2)] $ [R1, R2]' -i '[1, {"x":2,"y":9},{"z":3,"w":8}]'
  [
    {"y": 9},
    {"w": 8}
  ]

  $ possum -p 'json -> [N, ({_: 2} * N + R), ({K: 3} * 1)] $ [R, K]' -i '[1, {"x":2,"y":9},{"z":3}]'
  [
    {"y": 9},
    "z"
  ]

  $ possum -p 'json -> [N, ({_: 2} * N + R), ({"z": 3} + O)] $ [R, O]' -i '[1, {"x":2,"y":9},{"z":3,"q":1}]'
  [
    {"y": 9},
    {"q": 1}
  ]

  $ possum -p 'const({"a": 5} * 3)' -i ''
  {"a": 5}

  $ possum -p 'O = {"a": 5} ; const({"a": 5}) -> (O * N) $ N' -i ''
  1

  $ possum -p 'O = {"a": 5} ; const({}) -> (O * N) $ N' -i ''
  0

An object merge mixing structural, runtime, and solvable parts solves on
the claim array: each part claims members of the scrutinee exclusively —
a structural part probes and claims one member per pair, an evaluated
part (a bound read, global, or call) claims all of its members at once —
and the single solvable part takes the unclaimed rest.

  $ possum -p 'const({"b": 2}) -> B & json -> (B + A + {"q": Q}) $ [A, Q]' -i '{"a": 1, "b": 2, "q": 42}'
  [
    {"a": 1},
    42
  ]

  $ possum -p 'Conf = {"b": 2} ; json -> (Conf + R + {"q": Q}) $ [R, Q]' -i '{"a": 1, "b": 2, "q": 42}'
  [
    {"a": 1},
    42
  ]

  $ possum -p 'Wrap(V) = {"w": V} ; json -> (Wrap(1) + R + {"q": Q}) $ [R, Q]' -i '{"w": 1, "b": 2, "q": 42}'
  [
    {"b": 2},
    42
  ]

A placeholder solvable absorbs the unclaimed members.

  $ possum -p 'const({"b": 2}) -> B & json -> (B + _ + {"q": Q}) $ Q' -i '{"a": 1, "b": 2, "q": 42}'
  42

A binding search pair in a structural part scans the unclaimed members.

  $ possum -p 'const({"b": 2}) -> B & json -> (B + {K: 42} + R) $ [K, R]' -i '{"a": 1, "b": 2, "q": 42}'
  [
    "q",
    {"a": 1}
  ]

With no solvable part, the claims must cover every member exactly.

  $ possum -p 'const({"b": 2}) -> B & const({"a": 1}) -> A & json -> (B + A + {"q": Q}) $ Q' -i '{"a": 1, "b": 2, "q": 42}'
  42

  $ possum -p 'const({"b": 2}) -> B & json -> (B + {"q": Q}) $ Q' -i '{"a": 1, "b": 2, "q": 42}'
  
  Parse Failure: value {"a": 1, "b": 2, "q": 42} did not match pattern (B + {"q": Q})
  
  input:1:25:
  
  1 \xe2\x96\x8f {"a": 1, "b": 2, "q": 42} (esc)
    \xe2\x96\x8f                          ^ (esc)
  
  while matching parser `@main`
  
  program:1:31-45:
  
  1 \xe2\x96\x8f const({"b": 2}) -> B & json -> (B + {"q": Q}) $ Q (esc)
    \xe2\x96\x8f                                ^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]








An evaluated part whose member is missing or unequal in the scrutinee, or
whose value is not an object, fails the match.

  $ possum -p 'const({"b": 9}) -> B & json -> (B + {"q": Q} + R) $ R' -i '{"b": 2, "q": 42}'
  
  Parse Failure: value {"b": 2, "q": 42} did not match pattern (B + {"q": Q} + R)
  
  input:1:17:
  
  1 \xe2\x96\x8f {"b": 2, "q": 42} (esc)
    \xe2\x96\x8f                  ^ (esc)
  
  while matching parser `@main`
  
  program:1:31-49:
  
  1 \xe2\x96\x8f const({"b": 9}) -> B & json -> (B + {"q": Q} + R) $ R (esc)
    \xe2\x96\x8f                                ^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]








  $ possum -p 'I(V) = V ; json -> (I(5) + {"q": Q} + R) $ R' -i '{"b": 2, "q": 42}'
  
  Parse Failure: value {"b": 2, "q": 42} did not match pattern (I(5) + {"q": Q} + R)
  
  input:1:17:
  
  1 \xe2\x96\x8f {"b": 2, "q": 42} (esc)
    \xe2\x96\x8f                  ^ (esc)
  
  while matching parser `@main`
  
  program:1:19-40:
  
  1 \xe2\x96\x8f I(V) = V ; json -> (I(5) + {"q": Q} + R) $ R (esc)
    \xe2\x96\x8f                    ^^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]








Parts claim exclusively: a key one part claimed fails a later part that
probes it, unlike merge construction where duplicate keys fold.

  $ possum -p 'const({"a": 1}) -> B & json -> (B + {"a": A} + R) $ [A, R]' -i '{"a": 1, "b": 2}'
  
  Parse Failure: value {"a": 1, "b": 2} did not match pattern (B + {"a": A} + R)
  
  input:1:16:
  
  1 \xe2\x96\x8f {"a": 1, "b": 2} (esc)
    \xe2\x96\x8f                 ^ (esc)
  
  while matching parser `@main`
  
  program:1:31-49:
  
  1 \xe2\x96\x8f const({"a": 1}) -> B & json -> (B + {"a": A} + R) $ [A, R] (esc)
    \xe2\x96\x8f                                ^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]








An object merge as a repeat pair's value binds in the first group and
compares in later groups like any sub-pattern.

  $ possum -p 'const({"x": 9}) -> B & json -> ({_: (B + {"k": K})} * 2) $ K' -i '{"p": {"x": 9, "k": 1}, "q": {"x": 9, "k": 1}}'
  1

  $ possum -p 'const({"x": 9}) -> B & json -> ({_: (B + {"k": K})} * 2) $ K' -i '{"p": {"x": 9, "k": 1}, "q": {"x": 9, "k": 2}}'
  
  Parse Failure: value {"p": {"x": 9, "k": 1}, "q": {"x": 9, "k": 2}} did not match pattern ({_: (B + {"k": K})} * 2)
  
  input:1:46:
  
  1 \xe2\x96\x8f {"p": {"x": 9, "k": 1}, "q": {"x": 9, "k": 2}} (esc)
    \xe2\x96\x8f                                               ^ (esc)
  
  while matching parser `@main`
  
  program:1:31-56:
  
  1 \xe2\x96\x8f const({"x": 9}) -> B & json -> ({_: (B + {"k": K})} * 2) $ K (esc)
    \xe2\x96\x8f                                ^^^^^^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

A repeat part in the mix claims count-many groups past the claims of the
parts before it; parts after it (and the rest) take what remains. The
count must be a known product.

  $ possum -p 'json -> ({_: V} * 2 + {"z": Z} + R) $ [V, Z, R]' -i '{"a": 7, "b": 7, "z": 9, "q": 5}'
  [
    7,
    9,
    {"q": 5}
  ]

  $ possum -p 'B = {"z": 9} ; json -> (B + ({_: 1} * 2) + R) $ R' -i '{"a": 1, "b": 1, "z": 9, "q": 5}'
  {"q": 5}

  $ possum -p 'json -> ({_: 1} * 2 + {"z": 9}) $ "ok"' -i '{"a": 1, "b": 1, "z": 9}'
  "ok"

Too few members match the chunk for the count: the group scan exhausts.

  $ possum -p 'B = {"z": 9} ; json -> (B + ({_: 1} * 3) + R) $ R' -i '{"a": 1, "b": 1, "z": 9, "q": 5}'
  
  Parse Failure: value {"a": 1, "b": 1, "z": 9, "q": 5} did not match pattern (B + ({_: 1} * 3) + R)
  
  input:1:32:
  
  1 \xe2\x96\x8f {"a": 1, "b": 1, "z": 9, "q": 5} (esc)
    \xe2\x96\x8f                                 ^ (esc)
  
  while matching parser `@main`
  
  program:1:23-45:
  
  1 \xe2\x96\x8f B = {"z": 9} ; json -> (B + ({_: 1} * 3) + R) $ R (esc)
    \xe2\x96\x8f                        ^^^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]



  $ possum -p '"a" -> A & "b" -> B & "ab" -> (A + B)' -i 'abab'
  "ab"

  $ possum -p '"a" -> A & "b" -> B & "abc" -> (A + B)' -i 'ababc'
  
  Parse Failure: value "abc" did not match pattern (A + B)
  
  input:1:5:
  
  1 \xe2\x96\x8f ababc (esc)
    \xe2\x96\x8f      ^ (esc)
  
  while matching parser `@main`
  
  program:1:31-38:
  
  1 \xe2\x96\x8f "a" -> A & "b" -> B & "abc" -> (A + B) (esc)
    \xe2\x96\x8f                                ^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p '("" $ [1] -> A) & ("" $ [2] -> B) & (json -> (A + B))' -i '[1,2]'
  [1, 2]

  $ possum -p '("" $ [1] -> A) & ("" $ [2] -> B) & (json -> (A + B)) $ "ok"' -i '[1,2,3]'
  
  Parse Failure: value [1, 2, 3] did not match pattern (A + B)
  
  input:1:7:
  
  1 \xe2\x96\x8f [1,2,3] (esc)
    \xe2\x96\x8f        ^ (esc)
  
  while matching parser `@main`
  
  program:1:45-52:
  
  1 \xe2\x96\x8f ("" $ [1] -> A) & ("" $ [2] -> B) & (json -> (A + B)) $ "ok" (esc)
    \xe2\x96\x8f                                              ^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p '("" $ {"a": 1} -> A) & ("" $ {"b": 2} -> B) & (json -> (A + B))' -i '{"a": 1, "b": 2}'
  {"a": 1, "b": 2}

  $ possum -p '("" $ {"a": 1} -> A) & ("" $ {} -> B) & (json -> (A + B)) $ "ok"' -i '{"a": 1, "b": 2}'
  
  Parse Failure: value {"a": 1, "b": 2} did not match pattern (A + B)
  
  input:1:16:
  
  1 \xe2\x96\x8f {"a": 1, "b": 2} (esc)
    \xe2\x96\x8f                 ^ (esc)
  
  while matching parser `@main`
  
  program:1:49-56:
  
  1 \xe2\x96\x8f ("" $ {"a": 1} -> A) & ("" $ {} -> B) & (json -> (A + B)) $ "ok" (esc)
    \xe2\x96\x8f                                                  ^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const("b") -> A & "abc" -> "a%(A)c" $ A' -i 'abc'
  
  Program Error: Expected value but got parser
  
  program:1:6-9:
  1 \xe2\x96\x8f const("b") -> A & "abc" -> "a%(A)c" $ A (esc)
    \xe2\x96\x8f       ^^^ (esc)
  
  [FunctionCallTypeMismatch]
  [1]

  $ possum -p 'const("b") -> A & "abcd" -> "a%(A)c" $ A' -i 'abcd'
  
  Program Error: Expected value but got parser
  
  program:1:6-9:
  1 \xe2\x96\x8f const("b") -> A & "abcd" -> "a%(A)c" $ A (esc)
    \xe2\x96\x8f       ^^^ (esc)
  
  [FunctionCallTypeMismatch]
  [1]

  $ possum -p '"aéb" -> "a%("à".."ö")b" $ "ok"' -i 'aéb'
  "ok"

  $ possum -p '"aÿb" -> "a%("à".."ö")b" $ "ok"' -i 'aÿb'
  
  Parse Failure: value "a\xc3\xbfb" did not match pattern "a%("\xc3\xa0".."\xc3\xb6")b" (esc)
  
  input:1:4:
  
  1 \xe2\x96\x8f a\xc3\xbfb (esc)
    \xe2\x96\x8f     ^ (esc)
  
  while matching parser `@main`
  
  program:1:10-27:
  
  1 \xe2\x96\x8f "a\xc3\xbfb" -> "a%("\xc3\xa0".."\xc3\xb6")b" $ "ok" (esc)
    \xe2\x96\x8f           ^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p '"a😀b" -> "a%("😀".."😃")b" $ "ok"' -i 'a😀b'
  "ok"

  $ possum -p '"xyzéb" -> "%(R)%("à".."ö")b" $ R' -i 'xyzéb'
  "xyz"

  $ possum -p 'I(V)=V ; "" $ [1,1,1,1,1,1] -> (I([1]) * I(2) * I(3))' -i ''
  [1, 1, 1, 1, 1, 1]

  $ possum -p '"" $ [1,1,1,1,1,1] -> ((([1] * 2) * N) * 3) $ N' -i ''
  1

  $ possum -p '"" $ [1,1,1,1,1,1] -> ([1] * (2 * N)) $ N' -i ''
  3

  $ possum -p 'I(V)=V ; array(digit) -> (I([1]) * I(2) * N * I(3)) $ N' -i '111111111111'
  2

An array merge with a runtime-length part solves through the span cursor
scheduler: the bound rest chomps and the solvable takes the residual span.
The suffix rest B chomps backward:

  $ possum -p 'json -> [[...A, ...B], [...B]] $ [A, B]' -i '[[1, 2, 3], [3]]'
  [
    [1, 2],
    [3]
  ]

The prefix rest A chomps forward, leaving B the residual:

  $ possum -p 'json -> [[...A, ...B], [...A]] $ [A, B]' -i '[[1, 2, 3], [1]]'
  [
    [1],
    [2, 3]
  ]

An empty residual span binds an empty array:

  $ possum -p 'json -> [[...A, ...B], [...B]] $ [A, B]' -i '[[5], []]'
  [
    [5],
    []
  ]

With no solvable part, the fixed parts must cover the array exactly (the
cursors must meet); `[...B, ...B]` requires the value be B twice over:

  $ possum -p 'json -> [[...B, ...B], [...B]] $ B' -i '[[1, 1], [1]]'
  [1]

  $ possum -p 'json -> [[...B, ...B], [...B]] $ B' -i '[[1, 1, 1], [1]]'
  
  Parse Failure: value [[1, 1, 1], [1]] did not match pattern [[...B, ...B], [...B]]
  
  input:1:16:
  
  1 \xe2\x96\x8f [[1, 1, 1], [1]] (esc)
    \xe2\x96\x8f                 ^ (esc)
  
  while matching parser `@main`
  
  program:1:8-30:
  
  1 \xe2\x96\x8f json -> [[...B, ...B], [...B]] $ B (esc)
    \xe2\x96\x8f         ^^^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

A fixed-length structural part chomps a fixed-size chunk at the cursor and
matches it in a child window. A leading `[1]` base chomps forward:

  $ possum -p 'json -> [[1, ...A, ...B], [...B]] $ [A, B]' -i '[[1, 2, 3, 4], [3, 4]]'
  [
    [2],
    [3, 4]
  ]

The chunk's child window binds nested variables (the `[B, C]` element):

  $ possum -p 'json -> [[...A, [B, C]], [...A]] $ [A, B, C]' -i '[[7, 8, [1, 2]], [7, 8]]'
  [
    [7, 8],
    1,
    2
  ]
