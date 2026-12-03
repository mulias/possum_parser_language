  $ export PRINT_VM=true

  $ possum $TESTDIR/fibonacci.possum -i '4'
  
  input   | 4 @ Line 1 byte 0
  Frames  | @main
  Stack   | @main
  0000    | PushUnderscoreVar
  
  input   | 4 @ Line 1 byte 0
  Frames  | @main
  Stack   | @main, _
  0001    | PushInteger 0
  
  input   | 4 @ Line 1 byte 0
  Frames  | @main
  Stack   | @main, _, 0
  0003    | ParseLowerBoundedRange
  
  input   | 4 @ Line 1 byte 1
  Frames  | @main
  Stack   | @main, _, 4
  0004    | JumpIfFailure 4 -> 9
  
  input   | 4 @ Line 1 byte 1
  Frames  | @main
  Stack   | @main, _, 4
  0007    | BindLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | @main
  Stack   | @main, 4, 4
  0009    | TakeRight 9 -> 18
  
  input   | 4 @ Line 1 byte 1
  Frames  | @main
  Stack   | @main, 4
  0012    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | @main
  Stack   | @main, 4, Fib
  0014    | GetLocalMove l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | @main
  Stack   | @main, _, Fib, 4
  0016    | CallTailFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, 4
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, 4
  0008    | MatchScrutinee r1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, 4, 4
  0010    | MatchType r1 num_or_codepoint fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, 4, 4
  0015    | MatchBound r1 hi 1 fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, 4, 4
  0026    | MatchFail
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, 4, @Failure
  0027    | MatchRelease r1 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, @Failure
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _
  0033    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, Fib
  0035    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, Fib, 4
  0037    | JumpIfFailure 37 -> 43
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, Fib, 4
  0040    | PushNegInteger -1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, Fib, 4, -1
  0042    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, Fib, 3
  0043    | CallFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, 3
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, 3
  0008    | MatchScrutinee r1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, 3, 3
  0010    | MatchType r1 num_or_codepoint fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, 3, 3
  0015    | MatchBound r1 hi 1 fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, 3, 3
  0026    | MatchFail
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, 3, @Failure
  0027    | MatchRelease r1 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, @Failure
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _
  0033    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib
  0035    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 3
  0037    | JumpIfFailure 37 -> 43
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 3
  0040    | PushNegInteger -1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 3, -1
  0042    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2
  0043    | CallFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, 2
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, 2
  0008    | MatchScrutinee r1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, 2, 2
  0010    | MatchType r1 num_or_codepoint fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, 2, 2
  0015    | MatchBound r1 hi 1 fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, 2, 2
  0026    | MatchFail
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, 2, @Failure
  0027    | MatchRelease r1 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, @Failure
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _
  0033    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib
  0035    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 2
  0037    | JumpIfFailure 37 -> 43
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 2
  0040    | PushNegInteger -1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 2, -1
  0042    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1
  0043    | CallFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _, 1
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _, 1
  0008    | MatchScrutinee r1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, 1, 1
  0010    | MatchType r1 num_or_codepoint fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, 1, 1
  0015    | MatchBound r1 hi 1 fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, 1, 1
  0023    | Jump 23 -> 27
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, 1, 1
  0027    | MatchRelease r1 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _, 1
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _, 1
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, 1
  0045    | JumpIfFailure 45 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, 1
  0048    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, 1, Fib
  0050    | GetLocalMove l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 2
  0052    | JumpIfFailure 52 -> 58
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 2
  0055    | PushNegInteger -2
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 2, -2
  0057    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0
  0058    | CallFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _, 0
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _, 0
  0008    | MatchScrutinee r1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, 0, 0
  0010    | MatchType r1 num_or_codepoint fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, 0, 0
  0015    | MatchBound r1 hi 1 fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, 0, 0
  0023    | Jump 23 -> 27
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, 0, 0
  0027    | MatchRelease r1 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _, 0
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _, 0
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, 0
  0060    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, 1
  0045    | JumpIfFailure 45 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, 1
  0048    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, 1, Fib
  0050    | GetLocalMove l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 3
  0052    | JumpIfFailure 52 -> 58
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 3
  0055    | PushNegInteger -2
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 3, -2
  0057    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1
  0058    | CallFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _, 1
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _, 1
  0008    | MatchScrutinee r1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, 1, 1
  0010    | MatchType r1 num_or_codepoint fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, 1, 1
  0015    | MatchBound r1 hi 1 fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, 1, 1
  0023    | Jump 23 -> 27
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, 1, 1
  0027    | MatchRelease r1 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _, 1
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _, 1
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, 1
  0060    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 2
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, 2
  0045    | JumpIfFailure 45 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, 2
  0048    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, 2, Fib
  0050    | GetLocalMove l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, _, _, 2, Fib, 4
  0052    | JumpIfFailure 52 -> 58
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, _, _, 2, Fib, 4
  0055    | PushNegInteger -2
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, _, _, 2, Fib, 4, -2
  0057    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, _, _, 2, Fib, 2
  0058    | CallFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, 2
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, 2
  0008    | MatchScrutinee r1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, 2, 2
  0010    | MatchType r1 num_or_codepoint fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, 2, 2
  0015    | MatchBound r1 hi 1 fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, 2, 2
  0026    | MatchFail
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, 2, @Failure
  0027    | MatchRelease r1 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, @Failure
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _
  0033    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib
  0035    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 2
  0037    | JumpIfFailure 37 -> 43
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 2
  0040    | PushNegInteger -1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 2, -1
  0042    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1
  0043    | CallFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _, 1
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _, 1
  0008    | MatchScrutinee r1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, 1, 1
  0010    | MatchType r1 num_or_codepoint fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, 1, 1
  0015    | MatchBound r1 hi 1 fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, 1, 1
  0023    | Jump 23 -> 27
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, 1, 1
  0027    | MatchRelease r1 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _, 1
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _, 1
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, 1
  0045    | JumpIfFailure 45 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, 1
  0048    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, 1, Fib
  0050    | GetLocalMove l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 2
  0052    | JumpIfFailure 52 -> 58
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 2
  0055    | PushNegInteger -2
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 2, -2
  0057    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0
  0058    | CallFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _, 0
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _, 0
  0008    | MatchScrutinee r1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, 0, 0
  0010    | MatchType r1 num_or_codepoint fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, 0, 0
  0015    | MatchBound r1 hi 1 fail->26
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, 0, 0
  0023    | Jump 23 -> 27
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, 0, 0
  0027    | MatchRelease r1 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _, 0
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _, 0
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, 0
  0060    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, _, _, 2, 1
  0060    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, _, _, 3
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | 
  Stack   | 3
  3
