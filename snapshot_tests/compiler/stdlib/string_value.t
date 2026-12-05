  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/string_value.possum -i '' --no-stdlib
  
  ==============1:Str.Length==============
  Str.Length(S) = S -> ("\u000000".. * L) $ L
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | GetLocalMove l0
  0005    | JumpIfFailure 5 -> 31
  0008    | MatchScrutinee r2
  0010    | MatchRepeatRange r2 r3 _0_.. fail->27
  0021    | MatchBind l1 r3
  0024    | Jump 24 -> 28
  0027    | MatchFail
  0028    | MatchRelease r2 2
  0031    | TakeRight 31 -> 36
  0034    | GetLocalMove l1
  0036    | End
  ========================================
