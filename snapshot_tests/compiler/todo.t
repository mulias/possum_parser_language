  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum -p '1..(..90)' -i '1111'
  
  Program Error: Range bound must be an integer or codepoint
  
  program:1:3-9:
  1 \xe2\x96\x8f 1..(..90) (esc)
    \xe2\x96\x8f    ^^^^^^ (esc)
  
  [InvalidAst]
  [1]

Pattern lowering rejects some shapes as [UnsupportedPattern]. The cases below
document the current behavior next to the intended behavior.

  $ export PRINT_COMPILED_BYTECODE=false RUN_VM=true

Calling through an underscored local should behave like the non-underscored
equivalent, which checks function-ness at match time. A value-cased local
callee keeps the plan path, so both still report at match time rather than
lowering to inline steps. Expected: the [RuntimeError] the second case
reports for the underscored case too.

$ possum -p 'json -> [_F, _F(1)]' -i '[1, 2]'

$ possum -p 'json -> [F, F(1)]' -i '[1, 2]'

  $ possum -p 'json -> ("a" * -(1..2))' -i '"aa"'
  
  Parse Failure: value "aa" did not match pattern ("a" * -(1..2))
  
  input:1:4:
  
  1 \xe2\x96\x8f "aa" (esc)
    \xe2\x96\x8f     ^ (esc)
  
  expected one of:
    @fail (parser `unless`, stdlib/combinator.possum:18:33)
    ("a" * -(1..2)) (parser `@main`, program:1:8)
  [ParserFailure]
  [1]

A negated range count inside a merge part lowers, solving 6 = 2 * -2 + 10
with -2 in -(1..5).

  $ possum -p 'number -> (2 * -(1..5) + 10)' -i '6'
  6

A bound repeat count in a merge part only lowers constants, bound locals,
and calls, not compound expressions of bound values. Expected: "x".

  $ possum -p 'json -> [N, ("a" * (N + 1) + R)] $ R' -i '[1, "aax"]'
  [UnsupportedPattern]
  [1]

A counted-structural repeat merge part is only supported for object
patterns, not strings or arrays. Expected: "x".

  $ possum -p 'Two = 2 ; json -> ("a" * Two + R) $ R' -i '"aax"'
  [UnsupportedPattern]
  [1]

A solvable repeat's count must be a bare unbound local; a compound count
would need inverse solving. Expected: 1, solving [1] * (C + 1) = [1, 1].

  $ possum -p 'json -> ([1] * (C + 1) + [9]) $ C' -i '[1,1,9]'
  [UnsupportedPattern]
  [1]

An unbound compound range limit would also need inverse solving.
Expected: 2, solving (A + 1) <= 3.

  $ possum -p 'number -> ((A + 1)..5) $ A' -i '3'
  [UnsupportedPattern]
  [1]

A range with such a limit is rejected before its other bound is checked, so
an invalid bound is reported as unsupported. Expected: the [InvalidAst] range
bound error, reported whichever side the invalid bound is on.

  $ possum -p 'json -> ("ab"..(A + 1)) $ A' -i '3'
  [UnsupportedPattern]
  [1]

  $ possum -p 'json -> ((A + 1).."ab") $ A' -i '3'
  [UnsupportedPattern]
  [1]

An unresolvable definition cycle through import expressions leaks the
synthesized alias name. Expected: a message naming 'foo' and the files
in the cycle, not '_@import0'.

  $ cat > cyc_a.possum <<'CYCA'
  > foo = !"cyc_b.possum".foo
  > CYCA
  $ cat > cyc_b.possum <<'CYCB'
  > foo = !"cyc_a.possum".foo
  > CYCB

  $ possum -p '!"cyc_a.possum".foo' -i ''
  
  Program Error: '_@import0' is not exported by the module imported as '_@import0'
  
  program:1:0-19:
  1 \xe2\x96\x8f !"cyc_a.possum".foo (esc)
    \xe2\x96\x8f ^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ImportResolution]
  [1]

Selecting a private member inline leaks the synthesized alias name the
same way. Expected: a message naming '_secret' and the module.

  $ cat > priv.possum <<'PRIV'
  > _secret = "s"
  > PRIV

  $ possum -p '!"priv.possum"._secret' -i 's'
  
  Program Error: '_@import0' is private to the module imported as '_@import0'
  
  program:1:0-22:
  1 \xe2\x96\x8f !"priv.possum"._secret (esc)
    \xe2\x96\x8f ^^^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ImportResolution]
  [1]

An object merge with a repeat part and a rest, where the repeat count is
solvable, is underdetermined: the count could be anything from 0 to the member
count, with the rest absorbing the difference. Only the exact (no-rest) shape
solves for the count. Expected: a diagnostic, or a restriction to bound counts.

  $ possum -p 'const({"a": 1, "b": 2, "c": 3}) -> {...({_: _} * N), ...Rest} $ [N, Rest]' -i ''
  [UnsupportedPattern]
  [1]

Negating a non-number constant in a pattern can never match, and the operand's
type is known at compile time. The results differ by operand. Expected: a
compile-time error that the operand can't be negated, for all four cases.

  $ possum -p 'json -> -"a"' -i '"a"'
  
  Runtime Error: Negation and subtraction is only supported for numbers.
  
  
  program:1:8-12:
  
  1 \xe2\x96\x8f json -> -"a" (esc)
    \xe2\x96\x8f         ^^^^ (esc)
  
  [RuntimeError]
  [1]

  $ possum -p 'json -> -[1]' -i '[1]'
  
  Parse Failure: value [1] did not match pattern -[1]
  
  input:1:3:
  
  1 \xe2\x96\x8f [1] (esc)
    \xe2\x96\x8f    ^ (esc)
  
  while matching parser `@main`
  
  program:1:8-12:
  
  1 \xe2\x96\x8f json -> -[1] (esc)
    \xe2\x96\x8f         ^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'json -> (1 + -"a")' -i '1'
  [UnsupportedPattern]
  [1]

  $ possum -p 'json -> ("a" + -"b")' -i '"ab"'
  
  Validation Error: cannot merge a number into a string merge
  
  program:1:15-19:
  1 \xe2\x96\x8f json -> ("a" + -"b") (esc)
    \xe2\x96\x8f                ^^^^ (esc)
  
  [MergeTypeConflict]
  [1]


Solving the left operand of a number repeat fails for a negative or
fractional count. Expected: 3 and 6.

  $ possum -p 'const($-6) -> (A * -2) $ A' -i ''
  
  Parse Failure: value -6 did not match pattern (A * -2)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:14-22:
  
  1 \xe2\x96\x8f const($-6) -> (A * -2) $ A (esc)
    \xe2\x96\x8f               ^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

  $ possum -p 'const($0.5) -> N & const($3) -> (A * N) $ A' -i ''
  
  Parse Failure: value 3 did not match pattern (A * N)
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:32-39:
  
  1 \xe2\x96\x8f const($0.5) -> N & const($3) -> (A * N) $ A (esc)
    \xe2\x96\x8f                                 ^^^^^^^ (esc)
  
  [ParserFailure]
  [1]


A merge, template, count, or range limit that could bind a variable an empty
repeat left unbound runs after the repeat and reads `null`. Expected: `A` = 5.

  $ possum -p 'const($[[], 5]) -> [([A] * N), (N + A)] $ A' -i ''
  
  Parse Failure: value [[], 5] did not match pattern [([A] * N), (N + A)]
  
  input:1:0:
  
  1 \xe2\x96\x8f (esc)
    \xe2\x96\x8f^ (esc)
  
  while matching parser `@main`
  
  program:1:19-39:
  
  1 \xe2\x96\x8f const($[[], 5]) -> [([A] * N), (N + A)] $ A (esc)
    \xe2\x96\x8f                    ^^^^^^^^^^^^^^^^^^^^ (esc)
  
  [ParserFailure]
  [1]

Two repeats that share a key variable have no lowering. Expected: `"a"`.

  $ possum -p 'const($[{}, {"a": 7}]) -> [({K: _} * N), ({K: _} * M)] $ K' -i ''
  [UnsupportedPattern]
  [1]
