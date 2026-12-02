  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/string_value.possum -i '' --no-stdlib
  
  ==============1:Str.Length==============
  Str.Length(S) = S -> ("\u000000".. * L) $ L
  ========================================
  0000    | PushVar L
  0002    | MatchReserve 2
  0004    | GetLocalMove l0
  0006    | JumpIfFailure 6 -> 32
  0009    | MatchScrutinee r2
  0011    | MatchRepeatRange r2 r3 _0_.. fail->28
  0022    | MatchBind l1 r3
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchRelease r2 2
  0032    | TakeRight 32 -> 37
  0035    | GetLocalMove l1
  0037    | End
  ========================================
