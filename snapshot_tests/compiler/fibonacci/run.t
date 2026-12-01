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
  0009    | JumpIfFailure 9 -> 34
  0012    | MatchWindowEnter 1
  0014    | MatchScrutinee r0
  0016    | MatchType r0 num_or_codepoint fail->32
  0021    | MatchBound r0 hi 1 fail->32
  0029    | Jump 29 -> 33
  0032    | MatchFail
  0033    | MatchWindowExit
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
  0000    | SetInputMark
  0001    | GetLocal l0
  0003    | JumpIfFailure 3 -> 28
  0006    | MatchWindowEnter 1
  0008    | MatchScrutinee r0
  0010    | MatchType r0 num_or_codepoint fail->26
  0015    | MatchBound r0 hi 1 fail->26
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchWindowExit
  0028    | Or 28 -> 59
  0031    | GetConstant 3: Fib
  0033    | GetLocal l0
  0035    | JumpIfFailure 35 -> 41
  0038    | PushNegInteger -1
  0040    | Merge
  0041    | CallFunction 1
  0043    | JumpIfFailure 43 -> 59
  0046    | GetConstant 3: Fib
  0048    | GetLocalMove l0
  0050    | JumpIfFailure 50 -> 56
  0053    | PushNegInteger -2
  0055    | Merge
  0056    | CallFunction 1
  0058    | Merge
  0059    | End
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
  0022    | MatchWindowEnter 1
  0024    | MatchScrutinee r0
  0026    | GetConstant 3: Fib
  0028    | GetLocalMove l0
  0030    | CallFunction 1
  0032    | MatchEval r0 fail->39
  0036    | Jump 36 -> 40
  0039    | MatchFail
  0040    | MatchWindowExit
  0041    | End
  ========================================
