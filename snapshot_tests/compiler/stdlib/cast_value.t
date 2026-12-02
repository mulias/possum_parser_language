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
  0019    | MatchScrutinee r2
  0021    | MatchType r2 string fail->38
  0026    | MatchCast r3 <- num r2 fail->38
  0032    | MatchBind l1 r3
  0035    | Jump 35 -> 39
  0038    | MatchFail
  0039    | MatchRelease r2 2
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
  0007    | MatchScrutinee r1
  0009    | MatchMergeNum r2 r1 - 0 fail->20
  0017    | Jump 17 -> 21
  0020    | MatchFail
  0021    | MatchRelease r1 2
  0024    | End
  ========================================
