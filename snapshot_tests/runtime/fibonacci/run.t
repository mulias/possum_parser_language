  $ export PRINT_VM=true

  $ possum $TESTDIR/fibonacci.possum -i '4'
  
  input   | 4 @ Line 1 byte 0
  Frames  | @main
  Stack   | @main
  Pattern | 
  0000    | PushVar N
  
  input   | 4 @ Line 1 byte 0
  Frames  | @main
  Stack   | @main, N
  Pattern | 
  0002    | PushInteger 0
  
  input   | 4 @ Line 1 byte 0
  Frames  | @main
  Stack   | @main, N, 0
  Pattern | 
  0004    | ParseLowerBoundedRange
  
  input   | 4 @ Line 1 byte 1
  Frames  | @main
  Stack   | @main, N, 4
  Pattern | 
  0005    | JumpIfFailure 5 -> 10
  
  input   | 4 @ Line 1 byte 1
  Frames  | @main
  Stack   | @main, N, 4
  Pattern | 
  0008    | BindLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | @main
  Stack   | @main, 4, 4
  Pattern | 
  0010    | TakeRight 10 -> 19
  
  input   | 4 @ Line 1 byte 1
  Frames  | @main
  Stack   | @main, 4
  Pattern | 
  0013    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | @main
  Stack   | @main, 4, Fib
  Pattern | 
  0015    | GetLocalMove l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | @main
  Stack   | @main, _, Fib, 4
  Pattern | 
  0017    | CallTailFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4
  Pattern | 
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _
  Pattern | 
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _
  Pattern | 
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, 4
  Pattern | 
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, 4
  Pattern | 
  0008    | MatchWindowEnter 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, 4
  Pattern | _
  0010    | MatchScrutinee r0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, 4
  Pattern | 4
  0012    | MatchType r0 num_or_codepoint fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, 4
  Pattern | 4
  0017    | MatchBound r0 hi 1 fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, 4
  Pattern | 4
  0028    | MatchFail
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, @Failure
  Pattern | 4
  0029    | MatchWindowExit
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, @Failure
  Pattern | 
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _
  Pattern | 
  0033    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, Fib
  Pattern | 
  0035    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, Fib, 4
  Pattern | 
  0037    | JumpIfFailure 37 -> 43
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, Fib, 4
  Pattern | 
  0040    | PushNegInteger -1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, Fib, 4, -1
  Pattern | 
  0042    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, Fib, 3
  Pattern | 
  0043    | CallFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3
  Pattern | 
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _
  Pattern | 
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _
  Pattern | 
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, 3
  Pattern | 
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, 3
  Pattern | 
  0008    | MatchWindowEnter 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, 3
  Pattern | _
  0010    | MatchScrutinee r0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, 3
  Pattern | 3
  0012    | MatchType r0 num_or_codepoint fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, 3
  Pattern | 3
  0017    | MatchBound r0 hi 1 fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, 3
  Pattern | 3
  0028    | MatchFail
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, @Failure
  Pattern | 3
  0029    | MatchWindowExit
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, @Failure
  Pattern | 
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _
  Pattern | 
  0033    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib
  Pattern | 
  0035    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 3
  Pattern | 
  0037    | JumpIfFailure 37 -> 43
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 3
  Pattern | 
  0040    | PushNegInteger -1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 3, -1
  Pattern | 
  0042    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2
  Pattern | 
  0043    | CallFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2
  Pattern | 
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _
  Pattern | 
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _
  Pattern | 
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, 2
  Pattern | 
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, 2
  Pattern | 
  0008    | MatchWindowEnter 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, 2
  Pattern | _
  0010    | MatchScrutinee r0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, 2
  Pattern | 2
  0012    | MatchType r0 num_or_codepoint fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, 2
  Pattern | 2
  0017    | MatchBound r0 hi 1 fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, 2
  Pattern | 2
  0028    | MatchFail
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, @Failure
  Pattern | 2
  0029    | MatchWindowExit
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, @Failure
  Pattern | 
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _
  Pattern | 
  0033    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib
  Pattern | 
  0035    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 2
  Pattern | 
  0037    | JumpIfFailure 37 -> 43
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 2
  Pattern | 
  0040    | PushNegInteger -1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 2, -1
  Pattern | 
  0042    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1
  Pattern | 
  0043    | CallFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1
  Pattern | 
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _
  Pattern | 
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _
  Pattern | 
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _, 1
  Pattern | 
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _, 1
  Pattern | 
  0008    | MatchWindowEnter 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _, 1
  Pattern | _
  0010    | MatchScrutinee r0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _, 1
  Pattern | 1
  0012    | MatchType r0 num_or_codepoint fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _, 1
  Pattern | 1
  0017    | MatchBound r0 hi 1 fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _, 1
  Pattern | 1
  0025    | Jump 25 -> 29
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _, 1
  Pattern | 1
  0029    | MatchWindowExit
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _, 1
  Pattern | 
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, Fib, 1, _, 1
  Pattern | 
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, 1
  Pattern | 
  0045    | JumpIfFailure 45 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, 1
  Pattern | 
  0048    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, 2, _, 1, Fib
  Pattern | 
  0050    | GetLocalMove l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 2
  Pattern | 
  0052    | JumpIfFailure 52 -> 58
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 2
  Pattern | 
  0055    | PushNegInteger -2
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 2, -2
  Pattern | 
  0057    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0
  Pattern | 
  0058    | CallFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0
  Pattern | 
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _
  Pattern | 
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _
  Pattern | 
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | 
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | 
  0008    | MatchWindowEnter 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | _
  0010    | MatchScrutinee r0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | 0
  0012    | MatchType r0 num_or_codepoint fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | 0
  0017    | MatchBound r0 hi 1 fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | 0
  0025    | Jump 25 -> 29
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | 0
  0029    | MatchWindowExit
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | 
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | 
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1, 0
  Pattern | 
  0060    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, Fib, _, _, 1
  Pattern | 
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, 1
  Pattern | 
  0045    | JumpIfFailure 45 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, 1
  Pattern | 
  0048    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, 3, _, 1, Fib
  Pattern | 
  0050    | GetLocalMove l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 3
  Pattern | 
  0052    | JumpIfFailure 52 -> 58
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 3
  Pattern | 
  0055    | PushNegInteger -2
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 3, -2
  Pattern | 
  0057    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1
  Pattern | 
  0058    | CallFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1
  Pattern | 
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _
  Pattern | 
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _
  Pattern | 
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _, 1
  Pattern | 
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _, 1
  Pattern | 
  0008    | MatchWindowEnter 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _, 1
  Pattern | _
  0010    | MatchScrutinee r0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _, 1
  Pattern | 1
  0012    | MatchType r0 num_or_codepoint fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _, 1
  Pattern | 1
  0017    | MatchBound r0 hi 1 fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _, 1
  Pattern | 1
  0025    | Jump 25 -> 29
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _, 1
  Pattern | 1
  0029    | MatchWindowExit
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _, 1
  Pattern | 
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, Fib, 1, _, 1
  Pattern | 
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 1, 1
  Pattern | 
  0060    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, 4, _, Fib, _, _, 2
  Pattern | 
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, 2
  Pattern | 
  0045    | JumpIfFailure 45 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, 2
  Pattern | 
  0048    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, 4, _, 2, Fib
  Pattern | 
  0050    | GetLocalMove l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, _, _, 2, Fib, 4
  Pattern | 
  0052    | JumpIfFailure 52 -> 58
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, _, _, 2, Fib, 4
  Pattern | 
  0055    | PushNegInteger -2
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, _, _, 2, Fib, 4, -2
  Pattern | 
  0057    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, _, _, 2, Fib, 2
  Pattern | 
  0058    | CallFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2
  Pattern | 
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _
  Pattern | 
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _
  Pattern | 
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, 2
  Pattern | 
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, 2
  Pattern | 
  0008    | MatchWindowEnter 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, 2
  Pattern | _
  0010    | MatchScrutinee r0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, 2
  Pattern | 2
  0012    | MatchType r0 num_or_codepoint fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, 2
  Pattern | 2
  0017    | MatchBound r0 hi 1 fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, 2
  Pattern | 2
  0028    | MatchFail
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, @Failure
  Pattern | 2
  0029    | MatchWindowExit
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, @Failure
  Pattern | 
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _
  Pattern | 
  0033    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib
  Pattern | 
  0035    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 2
  Pattern | 
  0037    | JumpIfFailure 37 -> 43
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 2
  Pattern | 
  0040    | PushNegInteger -1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 2, -1
  Pattern | 
  0042    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1
  Pattern | 
  0043    | CallFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1
  Pattern | 
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _
  Pattern | 
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _
  Pattern | 
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _, 1
  Pattern | 
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _, 1
  Pattern | 
  0008    | MatchWindowEnter 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _, 1
  Pattern | _
  0010    | MatchScrutinee r0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _, 1
  Pattern | 1
  0012    | MatchType r0 num_or_codepoint fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _, 1
  Pattern | 1
  0017    | MatchBound r0 hi 1 fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _, 1
  Pattern | 1
  0025    | Jump 25 -> 29
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _, 1
  Pattern | 1
  0029    | MatchWindowExit
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _, 1
  Pattern | 
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, Fib, 1, _, 1
  Pattern | 
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, 1
  Pattern | 
  0045    | JumpIfFailure 45 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, 1
  Pattern | 
  0048    | GetConstant 1: Fib
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, 2, _, 1, Fib
  Pattern | 
  0050    | GetLocalMove l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 2
  Pattern | 
  0052    | JumpIfFailure 52 -> 58
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 2
  Pattern | 
  0055    | PushNegInteger -2
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 2, -2
  Pattern | 
  0057    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0
  Pattern | 
  0058    | CallFunction 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0
  Pattern | 
  0000    | MatchReserve 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _
  Pattern | 
  0002    | SetInputMark
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _
  Pattern | 
  0003    | GetLocal l0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | 
  0005    | JumpIfFailure 5 -> 30
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | 
  0008    | MatchWindowEnter 1
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | _
  0010    | MatchScrutinee r0
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | 0
  0012    | MatchType r0 num_or_codepoint fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | 0
  0017    | MatchBound r0 hi 1 fail->28
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | 0
  0025    | Jump 25 -> 29
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | 0
  0029    | MatchWindowExit
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | 
  0030    | Or 30 -> 61
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, Fib, 0, _, 0
  Pattern | 
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1, 0
  Pattern | 
  0060    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib, Fib
  Stack   | Fib, _, _, 2, Fib, _, _, 1
  Pattern | 
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, _, _, 2, 1
  Pattern | 
  0060    | Merge
  
  input   | 4 @ Line 1 byte 1
  Frames  | Fib
  Stack   | Fib, _, _, 3
  Pattern | 
  0061    | End
  
  input   | 4 @ Line 1 byte 1
  Frames  | 
  Stack   | 3
  Pattern | 
  3
