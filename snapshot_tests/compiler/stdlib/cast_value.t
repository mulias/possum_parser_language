  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/cast_value.possum -i '' --no-stdlib
  
  ==============1:As.Number===============
  As.Number(V) = Is.Number(V) | (V -> "%(0 + N)" $ N)
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | SetInputMark
  0004    | GetConstant 0: Is.Number
  0006    | GetLocal l0
  0008    | CallFunction 1
  0010    | Or 10 -> 46
  0013    | GetLocalMove l0
  0015    | JumpIfFailure 15 -> 41
  0018    | MatchScrutinee r2
  0020    | MatchType r2 string fail->37
  0025    | MatchCast r3 <- num r2 fail->37
  0031    | MatchBind l1 r3
  0034    | Jump 34 -> 38
  0037    | MatchFail
  0038    | MatchRelease r2 2
  0041    | TakeRight 41 -> 46
  0044    | GetLocalMove l1
  0046    | End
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
  0007    | MatchScrutinee r1
  0009    | MatchMergeNum r2 r1 - 0 fail->20
  0017    | Jump 17 -> 21
  0020    | MatchFail
  0021    | MatchRelease r1 2
  0024    | End
  ========================================
