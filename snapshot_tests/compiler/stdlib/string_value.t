  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/string_value.possum -i '' --no-stdlib
  
  ==============1:Str.Length==============
  Str.Length(S) = S -> ("\u000000".. * L) $ L
  ========================================
  0000    | PushVar L
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 32
  0007    | MatchWindowEnter 2 fail->30
  0011    | MatchScrutinee r0
  0013    | MatchRepeatRange r0 r1 _0_.. fail->30
  0024    | MatchBind l1 r1
  0027    | Jump 27 -> 31
  0030    | MatchFail
  0031    | MatchWindowExit
  0032    | TakeRight 32 -> 37
  0035    | GetLocalMove l1
  0037    | End
  ========================================
