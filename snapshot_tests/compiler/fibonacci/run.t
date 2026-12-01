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
  0009    | JumpIfFailure 9 -> 36
  0012    | MatchWindowEnter 1 fail->34
  0016    | MatchScrutinee r0
  0018    | MatchType r0 num_or_codepoint fail->34
  0023    | MatchBound r0 hi 1 fail->34
  0031    | Jump 31 -> 35
  0034    | MatchFail
  0035    | MatchWindowExit
  0036    | CallFunction 1
  0038    | ConditionalThen 38 -> 50
  0041    | GetConstant 0: const
  0043    | GetLocalMove l0
  0045    | CallTailFunction 1
  0047    | Jump 47 -> 98
  0050    | GetConstant 2: fib
  0052    | GetLocal l0
  0054    | JumpIfFailure 54 -> 60
  0057    | PushNegInteger -1
  0059    | Merge
  0060    | CallFunction 1
  0062    | JumpIfFailure 62 -> 67
  0065    | BindLocal l1
  0067    | TakeRight 67 -> 98
  0070    | GetConstant 2: fib
  0072    | GetLocalMove l0
  0074    | JumpIfFailure 74 -> 80
  0077    | PushNegInteger -2
  0079    | Merge
  0080    | CallFunction 1
  0082    | JumpIfFailure 82 -> 87
  0085    | BindLocal l2
  0087    | TakeRight 87 -> 98
  0090    | GetLocalMove l1
  0092    | JumpIfFailure 92 -> 98
  0095    | GetLocalMove l2
  0097    | Merge
  0098    | End
  ========================================
  
  =================2:Fib==================
  Fib(N) = N -> ..1 | (Fib(N - 1) + Fib(N - 2))
  ========================================
  0000    | SetInputMark
  0001    | GetLocal l0
  0003    | JumpIfFailure 3 -> 30
  0006    | MatchWindowEnter 1 fail->28
  0010    | MatchScrutinee r0
  0012    | MatchType r0 num_or_codepoint fail->28
  0017    | MatchBound r0 hi 1 fail->28
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchWindowExit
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
  0000    | PushVar N
  0002    | PushInteger 0
  0004    | ParseLowerBoundedRange
  0005    | JumpIfFailure 5 -> 10
  0008    | BindLocal l0
  0010    | TakeRight 10 -> 43
  0013    | GetConstant 2: fib
  0015    | GetLocal l0
  0017    | CallFunction 1
  0019    | JumpIfFailure 19 -> 43
  0022    | MatchWindowEnter 1 fail->41
  0026    | MatchScrutinee r0
  0028    | GetConstant 3: Fib
  0030    | GetLocalMove l0
  0032    | CallFunction 1
  0034    | MatchEval r0 fail->41
  0038    | Jump 38 -> 42
  0041    | MatchFail
  0042    | MatchWindowExit
  0043    | End
  ========================================
