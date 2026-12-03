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
  0045    | Jump 45 -> 96
  0048    | GetConstant 2: fib
  0050    | GetLocal l0
  0052    | JumpIfFailure 52 -> 58
  0055    | PushNegInteger -1
  0057    | Merge
  0058    | CallFunction 1
  0060    | JumpIfFailure 60 -> 65
  0063    | BindLocal l1
  0065    | TakeRight 65 -> 96
  0068    | GetConstant 2: fib
  0070    | GetLocalMove l0
  0072    | JumpIfFailure 72 -> 78
  0075    | PushNegInteger -2
  0077    | Merge
  0078    | CallFunction 1
  0080    | JumpIfFailure 80 -> 85
  0083    | BindLocal l2
  0085    | TakeRight 85 -> 96
  0088    | GetLocalMove l1
  0090    | JumpIfFailure 90 -> 96
  0093    | GetLocalMove l2
  0095    | Merge
  0096    | End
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
  0030    | Or 30 -> 61
  0033    | GetConstant 3: Fib
  0035    | GetLocal l0
  0037    | JumpIfFailure 37 -> 43
  0040    | PushNegInteger -1
  0042    | Merge
  0043    | CallFunction 1
  0045    | JumpIfFailure 45 -> 61
  0048    | GetConstant 3: Fib
  0050    | GetLocalMove l0
  0052    | JumpIfFailure 52 -> 58
  0055    | PushNegInteger -2
  0057    | Merge
  0058    | CallFunction 1
  0060    | Merge
  0061    | End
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
  0025    | GetConstant 3: Fib
  0027    | GetLocalMove l0
  0029    | CallFunction 1
  0031    | MatchEval r1 fail->38
  0035    | Jump 35 -> 39
  0038    | MatchFail
  0039    | MatchRelease r1 1
  0042    | End
  ========================================
