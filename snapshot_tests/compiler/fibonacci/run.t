  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/fibonacci.possum -i '0'
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  =================2:fib==================
  fib(N) =
    const(N -> ..1) ? const(N) :
    fib(N - $1) -> N1 & fib(N - $2) -> N2 $
    (N1 + N2)
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 1
  0004    | SetInputMark
  0005    | GetConstant 0: const
  0007    | GetLocal l0
  0009    | JumpIfFailure 9 -> 34
  0012    | MatchScrutinee r3
  0014    | MatchType r3 num_or_codepoint fail->30
  0019    | MatchBound r3 hi 1 fail->30
  0027    | Jump 27 -> 31
  0030    | MatchFail
  0031    | MatchRelease r3 1
  0034    | CallFunction 1
  0036    | ConditionalThen 36 -> 48
  0039    | GetConstant 0: const
  0041    | GetLocalMove l0
  0043    | CallTailFunction 1
  0045    | Jump 45 -> 95
  0048    | GetConstant 2: fib
  0050    | GetLocal l0
  0052    | JumpIfFailure 52 -> 57
  0055    | PushNumberStringNegOne
  0056    | Merge
  0057    | CallFunction 1
  0059    | JumpIfFailure 59 -> 64
  0062    | BindLocal l1
  0064    | TakeRight 64 -> 95
  0067    | GetConstant 2: fib
  0069    | GetLocalMove l0
  0071    | JumpIfFailure 71 -> 77
  0074    | GetConstant 3: -2
  0076    | Merge
  0077    | CallFunction 1
  0079    | JumpIfFailure 79 -> 84
  0082    | BindLocal l2
  0084    | TakeRight 84 -> 95
  0087    | GetLocalMove l1
  0089    | JumpIfFailure 89 -> 95
  0092    | GetLocalMove l2
  0094    | Merge
  0095    | End
  ========================================
  
  =================2:Fib==================
  Fib(N) = N -> ..1 | (Fib(N - 1) + Fib(N - 2))
  ========================================
  0000    | MatchReserve 1
  0002    | SetInputMark
  0003    | GetLocal l0
  0005    | JumpIfFailure 5 -> 30
  0008    | MatchScrutinee r1
  0010    | MatchType r1 num_or_codepoint fail->26
  0015    | MatchBound r1 hi 1 fail->26
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchRelease r1 1
  0030    | Or 30 -> 60
  0033    | GetConstant 4: Fib
  0035    | GetLocal l0
  0037    | JumpIfFailure 37 -> 42
  0040    | PushNumberStringNegOne
  0041    | Merge
  0042    | CallFunction 1
  0044    | JumpIfFailure 44 -> 60
  0047    | GetConstant 4: Fib
  0049    | GetLocalMove l0
  0051    | JumpIfFailure 51 -> 57
  0054    | GetConstant 3: -2
  0056    | Merge
  0057    | CallFunction 1
  0059    | Merge
  0060    | End
  ========================================
  
  ================2:@main=================
  0.. -> N & fib(N) -> Fib(N)
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 1
  0003    | PushInteger 0
  0005    | ParseLowerBoundedRange
  0006    | JumpIfFailure 6 -> 11
  0009    | BindLocal l0
  0011    | TakeRight 11 -> 42
  0014    | GetConstant 2: fib
  0016    | GetLocal l0
  0018    | CallFunction 1
  0020    | JumpIfFailure 20 -> 42
  0023    | MatchScrutinee r1
  0025    | GetConstant 4: Fib
  0027    | GetLocalMove l0
  0029    | CallFunction 1
  0031    | MatchEval r1 fail->38
  0035    | Jump 35 -> 39
  0038    | MatchFail
  0039    | MatchRelease r1 1
  0042    | End
  ========================================
