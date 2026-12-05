  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/predicate_value.possum -i '' --no-stdlib
  
  ================0:@Fail=================
  0000    | PushFail
  0001    | End
  ========================================
  
  ==============1:Is.String===============
  Is.String(V) = V -> ("" + _)
  ========================================
  0000    | MatchReserve 1
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 27
  0007    | MatchScrutinee r1
  0009    | MatchType r1 string fail->23
  0014    | MatchCount r1 >=0 fail->23
  0020    | Jump 20 -> 24
  0023    | MatchFail
  0024    | MatchRelease r1 1
  0027    | End
  ========================================
  
  ==============1:Is.Number===============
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
  
  ===============1:Is.Bool================
  Is.Bool(V) = V -> (false + _)
  ========================================
  0000    | MatchReserve 2
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 23
  0007    | MatchScrutinee r1
  0009    | MatchMergeBool r2 r1 claim false fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchRelease r1 2
  0023    | End
  ========================================
  
  ===============1:Is.Null================
  Is.Null(V) = V -> null
  ========================================
  0000    | MatchReserve 1
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 23
  0007    | MatchScrutinee r1
  0009    | MatchCmp r1 == null fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchRelease r1 1
  0023    | End
  ========================================
  
  ===============1:Is.Array===============
  Is.Array(V) = V -> [..._]
  ========================================
  0000    | MatchReserve 1
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 27
  0007    | MatchScrutinee r1
  0009    | MatchType r1 array fail->23
  0014    | MatchCount r1 >=0 fail->23
  0020    | Jump 20 -> 24
  0023    | MatchFail
  0024    | MatchRelease r1 1
  0027    | End
  ========================================
  
  ==============1:Is.Object===============
  Is.Object(V) = V -> {..._}
  ========================================
  0000    | MatchReserve 1
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 21
  0007    | MatchScrutinee r1
  0009    | MatchType r1 object fail->17
  0014    | Jump 14 -> 18
  0017    | MatchFail
  0018    | MatchRelease r1 1
  0021    | End
  ========================================
  
  ===============1:Is.Equal===============
  Is.Equal(A, B) = A -> B
  ========================================
  0000    | MatchReserve 1
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 23
  0007    | MatchScrutinee r2
  0009    | MatchCmp r2 == l1 fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchRelease r2 1
  0023    | End
  ========================================
  
  =============1:Is.LessThan==============
  Is.LessThan(A, B) = A -> B ? @Fail : A -> ..B
  ========================================
  0000    | MatchReserve 1
  0002    | SetInputMark
  0003    | GetLocal l0
  0005    | JumpIfFailure 5 -> 24
  0008    | MatchScrutinee r2
  0010    | MatchCmp r2 == l1 fail->20
  0017    | Jump 17 -> 21
  0020    | MatchFail
  0021    | MatchRelease r2 1
  0024    | ConditionalThen 24 -> 32
  0027    | CallTailFunctionConstant 3: @Fail
  0029    | Jump 29 -> 59
  0032    | GetLocalMove l0
  0034    | JumpIfFailure 34 -> 59
  0037    | MatchScrutinee r2
  0039    | MatchType r2 num_or_codepoint fail->55
  0044    | MatchBound r2 hi s1 fail->55
  0052    | Jump 52 -> 56
  0055    | MatchFail
  0056    | MatchRelease r2 1
  0059    | End
  ========================================
  
  ==========1:Is.LessThanOrEqual==========
  Is.LessThanOrEqual(A, B) = A -> ..B
  ========================================
  0000    | MatchReserve 1
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 29
  0007    | MatchScrutinee r2
  0009    | MatchType r2 num_or_codepoint fail->25
  0014    | MatchBound r2 hi s1 fail->25
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchRelease r2 1
  0029    | End
  ========================================
  
  ============1:Is.GreaterThan============
  Is.GreaterThan(A, B) = A -> B ? @Fail : A -> B..
  ========================================
  0000    | MatchReserve 1
  0002    | SetInputMark
  0003    | GetLocal l0
  0005    | JumpIfFailure 5 -> 24
  0008    | MatchScrutinee r2
  0010    | MatchCmp r2 == l1 fail->20
  0017    | Jump 17 -> 21
  0020    | MatchFail
  0021    | MatchRelease r2 1
  0024    | ConditionalThen 24 -> 32
  0027    | CallTailFunctionConstant 3: @Fail
  0029    | Jump 29 -> 59
  0032    | GetLocalMove l0
  0034    | JumpIfFailure 34 -> 59
  0037    | MatchScrutinee r2
  0039    | MatchType r2 num_or_codepoint fail->55
  0044    | MatchBound r2 lo s1 fail->55
  0052    | Jump 52 -> 56
  0055    | MatchFail
  0056    | MatchRelease r2 1
  0059    | End
  ========================================
  
  ========1:Is.GreaterThanOrEqual=========
  Is.GreaterThanOrEqual(A, B) = A -> B..
  ========================================
  0000    | MatchReserve 1
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 29
  0007    | MatchScrutinee r2
  0009    | MatchType r2 num_or_codepoint fail->25
  0014    | MatchBound r2 lo s1 fail->25
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchRelease r2 1
  0029    | End
  ========================================
