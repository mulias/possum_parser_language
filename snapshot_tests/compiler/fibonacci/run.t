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
  0000    | PushVar N1
  0002    | PushVar N2
  0004    | SetInputMark
  0005    | GetConstant 0: const
  0007    | GetLocal l0
  0009    | JumpIfFailure 9 -> 32
  0012    | MatchWindowEnter 2 fail->30
  0016    | MatchScrutinee r0
  0018    | MatchType r0 num_or_codepoint
  0021    | MatchBound r0 hi 1
  0027    | Jump 27 -> 31
  0030    | MatchFail
  0031    | MatchWindowExit
  0032    | CallFunction 1
  0034    | ConditionalThen 34 -> 46
  0037    | GetConstant 0: const
  0039    | GetLocalMove l0
  0041    | CallTailFunction 1
  0043    | Jump 43 -> 94
  0046    | GetConstant 2: fib
  0048    | GetLocal l0
  0050    | JumpIfFailure 50 -> 56
  0053    | PushNegInteger -1
  0055    | Merge
  0056    | CallFunction 1
  0058    | JumpIfFailure 58 -> 63
  0061    | BindLocal l1
  0063    | TakeRight 63 -> 94
  0066    | GetConstant 2: fib
  0068    | GetLocalMove l0
  0070    | JumpIfFailure 70 -> 76
  0073    | PushNegInteger -2
  0075    | Merge
  0076    | CallFunction 1
  0078    | JumpIfFailure 78 -> 83
  0081    | BindLocal l2
  0083    | TakeRight 83 -> 94
  0086    | GetLocalMove l1
  0088    | JumpIfFailure 88 -> 94
  0091    | GetLocalMove l2
  0093    | Merge
  0094    | End
  ========================================
  
  =================2:Fib==================
  Fib(N) = N -> ..1 | (Fib(N - 1) + Fib(N - 2))
  ========================================
  0000    | SetInputMark
  0001    | GetLocal l0
  0003    | JumpIfFailure 3 -> 26
  0006    | MatchWindowEnter 2 fail->24
  0010    | MatchScrutinee r0
  0012    | MatchType r0 num_or_codepoint
  0015    | MatchBound r0 hi 1
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchWindowExit
  0026    | Or 26 -> 57
  0029    | GetConstant 3: Fib
  0031    | GetLocal l0
  0033    | JumpIfFailure 33 -> 39
  0036    | PushNegInteger -1
  0038    | Merge
  0039    | CallFunction 1
  0041    | JumpIfFailure 41 -> 57
  0044    | GetConstant 3: Fib
  0046    | GetLocalMove l0
  0048    | JumpIfFailure 48 -> 54
  0051    | PushNegInteger -2
  0053    | Merge
  0054    | CallFunction 1
  0056    | Merge
  0057    | End
  ========================================
  
  ================2:@main=================
  0.. -> N & fib(N) -> Fib(N)
  ========================================
  0000    | PushVar N
  0002    | PushInteger 0
  0004    | ParseLowerBoundedRange
  0005    | JumpIfFailure 5 -> 10
  0008    | BindLocal l0
  0010    | TakeRight 10 -> 41
  0013    | GetConstant 2: fib
  0015    | GetLocal l0
  0017    | CallFunction 1
  0019    | JumpIfFailure 19 -> 41
  0022    | MatchWindowEnter 2 fail->39
  0026    | MatchScrutinee r0
  0028    | GetConstant 3: Fib
  0030    | GetLocalMove l0
  0032    | CallFunction 1
  0034    | MatchEval r0
  0036    | Jump 36 -> 40
  0039    | MatchFail
  0040    | MatchWindowExit
  0041    | End
  ========================================
