  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/cast_value.possum -i '' --no-stdlib
  
  ==============1:As.Number===============
  As.Number(V) = Is.Number(V) | (V -> "%(0 + N)" $ N)
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 2
  0004    | SetInputMark
  0005    | GetConstant 0: Is.Number
  0007    | GetLocal l0
  0009    | CallFunction 1
  0011    | Or 11 -> 47
  0014    | GetLocalMove l0
  0016    | JumpIfFailure 16 -> 42
  0019    | MatchWindowEnter 2
  0021    | MatchScrutinee r0
  0023    | MatchType r0 string fail->40
  0028    | MatchCast r1 <- num r0 fail->40
  0034    | MatchBind l1 r1
  0037    | Jump 37 -> 41
  0040    | MatchFail
  0041    | MatchWindowExit
  0042    | TakeRight 42 -> 47
  0045    | GetLocalMove l1
  0047    | End
  ========================================
  
  ==============1:As.String===============
  As.String(V) = "%(V)"
  ========================================
  0000    | PushEmptyString
  0001    | GetLocalMove l0
  0003    | MergeAsString
  0004    | End
  ========================================
  
  ==============2:Is.Number===============
  Is.Number(V) = V -> (0 + _)
  ========================================
  0000    | MatchReserve 2
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 24
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | MatchMergeNum r1 r0 - 0 fail->22
  0019    | Jump 19 -> 23
  0022    | MatchFail
  0023    | MatchWindowExit
  0024    | End
  ========================================
