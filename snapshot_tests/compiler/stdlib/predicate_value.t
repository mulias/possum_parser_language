  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/predicate_value.possum -i '' --no-stdlib
  
  ================0:@Fail=================
  0000    | PushFail
  0001    | End
  ========================================
  
  ==============1:Is.String===============
  Is.String(V) = V -> ("" + _)
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 27
  0005    | MatchWindowEnter 1 fail->25
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->25
  0016    | MatchCount r0 >=0 fail->25
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchWindowExit
  0027    | End
  ========================================
  
  ==============1:Is.Number===============
  Is.Number(V) = V -> (0 + _)
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 24
  0005    | MatchWindowEnter 2 fail->22
  0009    | MatchScrutinee r0
  0011    | MatchMergeNum r1 r0 - 0 fail->22
  0019    | Jump 19 -> 23
  0022    | MatchFail
  0023    | MatchWindowExit
  0024    | End
  ========================================
  
  ===============1:Is.Bool================
  Is.Bool(V) = V -> (false + _)
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 23
  0005    | MatchWindowEnter 2 fail->21
  0009    | MatchScrutinee r0
  0011    | MatchMergeBool r1 r0 claim false fail->21
  0018    | Jump 18 -> 22
  0021    | MatchFail
  0022    | MatchWindowExit
  0023    | End
  ========================================
  
  ===============1:Is.Null================
  Is.Null(V) = V -> null
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 23
  0005    | MatchWindowEnter 1 fail->21
  0009    | MatchScrutinee r0
  0011    | MatchCmp r0 == null fail->21
  0018    | Jump 18 -> 22
  0021    | MatchFail
  0022    | MatchWindowExit
  0023    | End
  ========================================
  
  ===============1:Is.Array===============
  Is.Array(V) = V -> [..._]
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 27
  0005    | MatchWindowEnter 1 fail->25
  0009    | MatchScrutinee r0
  0011    | MatchType r0 array fail->25
  0016    | MatchCount r0 >=0 fail->25
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchWindowExit
  0027    | End
  ========================================
  
  ==============1:Is.Object===============
  Is.Object(V) = V -> {..._}
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 21
  0005    | MatchWindowEnter 1 fail->19
  0009    | MatchScrutinee r0
  0011    | MatchType r0 object fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchWindowExit
  0021    | End
  ========================================
  
  ===============1:Is.Equal===============
  Is.Equal(A, B) = A -> B
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 23
  0005    | MatchWindowEnter 1 fail->21
  0009    | MatchScrutinee r0
  0011    | MatchCmp r0 == l1 fail->21
  0018    | Jump 18 -> 22
  0021    | MatchFail
  0022    | MatchWindowExit
  0023    | End
  ========================================
  
  =============1:Is.LessThan==============
  Is.LessThan(A, B) = A -> B ? @Fail : A -> ..B
  ========================================
  0000    | SetInputMark
  0001    | GetLocal l0
  0003    | JumpIfFailure 3 -> 24
  0006    | MatchWindowEnter 1 fail->22
  0010    | MatchScrutinee r0
  0012    | MatchCmp r0 == l1 fail->22
  0019    | Jump 19 -> 23
  0022    | MatchFail
  0023    | MatchWindowExit
  0024    | ConditionalThen 24 -> 32
  0027    | CallTailFunctionConstant 3: @Fail
  0029    | Jump 29 -> 61
  0032    | GetLocalMove l0
  0034    | JumpIfFailure 34 -> 61
  0037    | MatchWindowEnter 1 fail->59
  0041    | MatchScrutinee r0
  0043    | MatchType r0 num_or_codepoint fail->59
  0048    | MatchBound r0 hi s1 fail->59
  0056    | Jump 56 -> 60
  0059    | MatchFail
  0060    | MatchWindowExit
  0061    | End
  ========================================
  
  ==========1:Is.LessThanOrEqual==========
  Is.LessThanOrEqual(A, B) = A -> ..B
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 29
  0005    | MatchWindowEnter 1 fail->27
  0009    | MatchScrutinee r0
  0011    | MatchType r0 num_or_codepoint fail->27
  0016    | MatchBound r0 hi s1 fail->27
  0024    | Jump 24 -> 28
  0027    | MatchFail
  0028    | MatchWindowExit
  0029    | End
  ========================================
  
  ============1:Is.GreaterThan============
  Is.GreaterThan(A, B) = A -> B ? @Fail : A -> B..
  ========================================
  0000    | SetInputMark
  0001    | GetLocal l0
  0003    | JumpIfFailure 3 -> 24
  0006    | MatchWindowEnter 1 fail->22
  0010    | MatchScrutinee r0
  0012    | MatchCmp r0 == l1 fail->22
  0019    | Jump 19 -> 23
  0022    | MatchFail
  0023    | MatchWindowExit
  0024    | ConditionalThen 24 -> 32
  0027    | CallTailFunctionConstant 3: @Fail
  0029    | Jump 29 -> 61
  0032    | GetLocalMove l0
  0034    | JumpIfFailure 34 -> 61
  0037    | MatchWindowEnter 1 fail->59
  0041    | MatchScrutinee r0
  0043    | MatchType r0 num_or_codepoint fail->59
  0048    | MatchBound r0 lo s1 fail->59
  0056    | Jump 56 -> 60
  0059    | MatchFail
  0060    | MatchWindowExit
  0061    | End
  ========================================
  
  ========1:Is.GreaterThanOrEqual=========
  Is.GreaterThanOrEqual(A, B) = A -> B..
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 29
  0005    | MatchWindowEnter 1 fail->27
  0009    | MatchScrutinee r0
  0011    | MatchType r0 num_or_codepoint fail->27
  0016    | MatchBound r0 lo s1 fail->27
  0024    | Jump 24 -> 28
  0027    | MatchFail
  0028    | MatchWindowExit
  0029    | End
  ========================================
