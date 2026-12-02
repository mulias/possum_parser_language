  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/array_value.possum -i '' --no-stdlib
  
  =============1:Array.First==============
  Array.First(A) = A -> [F, ..._] & F
  ========================================
  0000    | PushVar F
  0002    | MatchReserve 2
  0004    | GetLocalMove l0
  0006    | JumpIfFailure 6 -> 37
  0009    | MatchWindowEnter 2
  0011    | MatchScrutinee r0
  0013    | MatchType r0 array fail->35
  0018    | MatchCount r0 >=1 fail->35
  0024    | MatchElem r1 r0[0]
  0029    | MatchBind l1 r1
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchWindowExit
  0037    | TakeRight 37 -> 42
  0040    | GetLocalMove l1
  0042    | End
  ========================================
  
  ==============1:Array.Rest==============
  Array.Rest(A) = A -> [_, ...R] & R
  ========================================
  0000    | PushVar R
  0002    | MatchReserve 2
  0004    | GetLocalMove l0
  0006    | JumpIfFailure 6 -> 37
  0009    | MatchWindowEnter 2
  0011    | MatchScrutinee r0
  0013    | MatchType r0 array fail->35
  0018    | MatchCount r0 >=1 fail->35
  0024    | MatchSlice r1 r0[1..^0]
  0029    | MatchBind l1 r1
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchWindowExit
  0037    | TakeRight 37 -> 42
  0040    | GetLocalMove l1
  0042    | End
  ========================================
  
  =============1:Array.Length=============
  Array.Length(A) = A -> ([_] * L) & L
  ========================================
  0000    | PushVar L
  0002    | MatchReserve 3
  0004    | GetLocalMove l0
  0006    | JumpIfFailure 6 -> 33
  0009    | MatchWindowEnter 3
  0011    | MatchScrutinee r0
  0013    | MatchType r0 array fail->31
  0018    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->31
  0025    | MatchBind l1 r1
  0028    | Jump 28 -> 32
  0031    | MatchFail
  0032    | MatchWindowExit
  0033    | TakeRight 33 -> 38
  0036    | GetLocalMove l1
  0038    | End
  ========================================
  
  ============1:Array.Reverse=============
  Array.Reverse(A) = _Array.Reverse(A, [])
  ========================================
  0000    | GetConstant 0: _Array.Reverse
  0002    | GetLocalMove l0
  0004    | PushEmptyArray
  0005    | CallTailFunction 2
  0007    | End
  ========================================
  
  ============1:_Array.Reverse============
  _Array.Reverse(A, Acc) =
    A -> [First, ...Rest] ? _Array.Reverse(Rest, [First, ...Acc]) : Acc
  ========================================
  0000    | PushVar First
  0002    | PushVar Rest
  0004    | MatchReserve 3
  0006    | SetInputMark
  0007    | GetLocalMove l0
  0009    | JumpIfFailure 9 -> 48
  0012    | MatchWindowEnter 3
  0014    | MatchScrutinee r0
  0016    | MatchType r0 array fail->46
  0021    | MatchCount r0 >=1 fail->46
  0027    | MatchElem r1 r0[0]
  0032    | MatchBind l2 r1
  0035    | MatchSlice r2 r0[1..^0]
  0040    | MatchBind l3 r2
  0043    | Jump 43 -> 47
  0046    | MatchFail
  0047    | MatchWindowExit
  0048    | ConditionalThen 48 -> 72
  0051    | GetConstant 0: _Array.Reverse
  0053    | GetLocalMove l3
  0055    | GetConstantMutable 1: [_]
  0057    | GetLocalMove l2
  0059    | InsertAtIndex 0
  0061    | JumpIfFailure 61 -> 67
  0064    | GetLocalMove l1
  0066    | Merge
  0067    | CallTailFunction 2
  0069    | Jump 69 -> 74
  0072    | GetLocalMove l1
  0074    | End
  ========================================
  
  ==============1:Array.Map===============
  Array.Map(A, Fn) = _Array.Map(A, Fn, [])
  ========================================
  0000    | GetConstant 2: _Array.Map
  0002    | GetLocalMove l0
  0004    | GetLocalMove l1
  0006    | PushEmptyArray
  0007    | CallTailFunction 3
  0009    | End
  ========================================
  
  ==============1:_Array.Map==============
  _Array.Map(A, Fn, Acc) =
    A -> [First, ...Rest] ? _Array.Map(Rest, Fn, [...Acc, Fn(First)]) : Acc
  ========================================
  0000    | PushVar First
  0002    | PushVar Rest
  0004    | MatchReserve 3
  0006    | SetInputMark
  0007    | GetLocalMove l0
  0009    | JumpIfFailure 9 -> 48
  0012    | MatchWindowEnter 3
  0014    | MatchScrutinee r0
  0016    | MatchType r0 array fail->46
  0021    | MatchCount r0 >=1 fail->46
  0027    | MatchElem r1 r0[0]
  0032    | MatchBind l3 r1
  0035    | MatchSlice r2 r0[1..^0]
  0040    | MatchBind l4 r2
  0043    | Jump 43 -> 47
  0046    | MatchFail
  0047    | MatchWindowExit
  0048    | ConditionalThen 48 -> 83
  0051    | GetConstant 2: _Array.Map
  0053    | GetLocalMove l4
  0055    | GetLocal l1
  0057    | PushEmptyArray
  0058    | JumpIfFailure 58 -> 64
  0061    | GetLocalMove l2
  0063    | Merge
  0064    | JumpIfFailure 64 -> 78
  0067    | GetConstantMutable 3: [_]
  0069    | GetLocalMove l1
  0071    | GetLocalMove l3
  0073    | CallFunction 1
  0075    | InsertAtIndex 0
  0077    | Merge
  0078    | CallTailFunction 3
  0080    | Jump 80 -> 85
  0083    | GetLocalMove l2
  0085    | End
  ========================================
  
  =============1:Array.Filter=============
  Array.Filter(A, Pred) = _Array.Filter(A, Pred, [])
  ========================================
  0000    | GetConstant 4: _Array.Filter
  0002    | GetLocalMove l0
  0004    | GetLocalMove l1
  0006    | PushEmptyArray
  0007    | CallTailFunction 3
  0009    | End
  ========================================
  
  ============1:_Array.Filter=============
  _Array.Filter(A, Pred, Acc) =
    A -> [First, ...Rest] ?
    _Array.Filter(Rest, Pred, Pred(First) ? [...Acc, First] : Acc) :
    Acc
  ========================================
  0000    | PushVar First
  0002    | PushVar Rest
  0004    | MatchReserve 3
  0006    | SetInputMark
  0007    | GetLocalMove l0
  0009    | JumpIfFailure 9 -> 48
  0012    | MatchWindowEnter 3
  0014    | MatchScrutinee r0
  0016    | MatchType r0 array fail->46
  0021    | MatchCount r0 >=1 fail->46
  0027    | MatchElem r1 r0[0]
  0032    | MatchBind l3 r1
  0035    | MatchSlice r2 r0[1..^0]
  0040    | MatchBind l4 r2
  0043    | Jump 43 -> 47
  0046    | MatchFail
  0047    | MatchWindowExit
  0048    | ConditionalThen 48 -> 94
  0051    | GetConstant 4: _Array.Filter
  0053    | GetLocalMove l4
  0055    | GetLocal l1
  0057    | SetInputMark
  0058    | GetLocalMove l1
  0060    | GetLocal l3
  0062    | CallFunction 1
  0064    | ConditionalThen 64 -> 87
  0067    | PushEmptyArray
  0068    | JumpIfFailure 68 -> 74
  0071    | GetLocalMove l2
  0073    | Merge
  0074    | JumpIfFailure 74 -> 84
  0077    | GetConstantMutable 5: [_]
  0079    | GetLocalMove l3
  0081    | InsertAtIndex 0
  0083    | Merge
  0084    | Jump 84 -> 89
  0087    | GetLocalMove l2
  0089    | CallTailFunction 3
  0091    | Jump 91 -> 96
  0094    | GetLocalMove l2
  0096    | End
  ========================================
  
  =============1:Array.Reject=============
  Array.Reject(A, Pred) = _Array.Reject(A, Pred, [])
  ========================================
  0000    | GetConstant 6: _Array.Reject
  0002    | GetLocalMove l0
  0004    | GetLocalMove l1
  0006    | PushEmptyArray
  0007    | CallTailFunction 3
  0009    | End
  ========================================
  
  ============1:_Array.Reject=============
  _Array.Reject(A, Pred, Acc) =
    A -> [First, ...Rest] ?
    _Array.Reject(Rest, Pred, Pred(First) ? Acc : [...Acc, First]) :
    Acc
  ========================================
  0000    | PushVar First
  0002    | PushVar Rest
  0004    | MatchReserve 3
  0006    | SetInputMark
  0007    | GetLocalMove l0
  0009    | JumpIfFailure 9 -> 48
  0012    | MatchWindowEnter 3
  0014    | MatchScrutinee r0
  0016    | MatchType r0 array fail->46
  0021    | MatchCount r0 >=1 fail->46
  0027    | MatchElem r1 r0[0]
  0032    | MatchBind l3 r1
  0035    | MatchSlice r2 r0[1..^0]
  0040    | MatchBind l4 r2
  0043    | Jump 43 -> 47
  0046    | MatchFail
  0047    | MatchWindowExit
  0048    | ConditionalThen 48 -> 94
  0051    | GetConstant 6: _Array.Reject
  0053    | GetLocalMove l4
  0055    | GetLocal l1
  0057    | SetInputMark
  0058    | GetLocalMove l1
  0060    | GetLocal l3
  0062    | CallFunction 1
  0064    | ConditionalThen 64 -> 72
  0067    | GetLocalMove l2
  0069    | Jump 69 -> 89
  0072    | PushEmptyArray
  0073    | JumpIfFailure 73 -> 79
  0076    | GetLocalMove l2
  0078    | Merge
  0079    | JumpIfFailure 79 -> 89
  0082    | GetConstantMutable 7: [_]
  0084    | GetLocalMove l3
  0086    | InsertAtIndex 0
  0088    | Merge
  0089    | CallTailFunction 3
  0091    | Jump 91 -> 96
  0094    | GetLocalMove l2
  0096    | End
  ========================================
  
  =============1:Array.Merge==============
  Array.Merge(A) = _Array.Merge(A, null)
  ========================================
  0000    | GetConstant 8: _Array.Merge
  0002    | GetLocalMove l0
  0004    | PushNull
  0005    | CallTailFunction 2
  0007    | End
  ========================================
  
  =============1:_Array.Merge=============
  _Array.Merge(A, Acc) =
    A -> [First, ...Rest] ? _Array.Merge(Rest, Acc + First) : Acc
  ========================================
  0000    | PushVar First
  0002    | PushVar Rest
  0004    | MatchReserve 3
  0006    | SetInputMark
  0007    | GetLocalMove l0
  0009    | JumpIfFailure 9 -> 48
  0012    | MatchWindowEnter 3
  0014    | MatchScrutinee r0
  0016    | MatchType r0 array fail->46
  0021    | MatchCount r0 >=1 fail->46
  0027    | MatchElem r1 r0[0]
  0032    | MatchBind l2 r1
  0035    | MatchSlice r2 r0[1..^0]
  0040    | MatchBind l3 r2
  0043    | Jump 43 -> 47
  0046    | MatchFail
  0047    | MatchWindowExit
  0048    | ConditionalThen 48 -> 68
  0051    | GetConstant 8: _Array.Merge
  0053    | GetLocalMove l3
  0055    | GetLocalMove l1
  0057    | JumpIfFailure 57 -> 63
  0060    | GetLocalMove l2
  0062    | Merge
  0063    | CallTailFunction 2
  0065    | Jump 65 -> 70
  0068    | GetLocalMove l1
  0070    | End
  ========================================
  
  ============1:Array.MapMerge============
  Array.MapMerge(A, Fn) = _Array.MapMerge(A, Fn, null)
  ========================================
  0000    | GetConstant 9: _Array.MapMerge
  0002    | GetLocalMove l0
  0004    | GetLocalMove l1
  0006    | PushNull
  0007    | CallTailFunction 3
  0009    | End
  ========================================
  
  ===========1:_Array.MapMerge============
  _Array.MapMerge(A, Fn, Acc) =
    A -> [First, ...Rest] ? _Array.MapMerge(Rest, Fn, Acc + Fn(First)) : Acc
  ========================================
  0000    | PushVar First
  0002    | PushVar Rest
  0004    | MatchReserve 3
  0006    | SetInputMark
  0007    | GetLocalMove l0
  0009    | JumpIfFailure 9 -> 48
  0012    | MatchWindowEnter 3
  0014    | MatchScrutinee r0
  0016    | MatchType r0 array fail->46
  0021    | MatchCount r0 >=1 fail->46
  0027    | MatchElem r1 r0[0]
  0032    | MatchBind l3 r1
  0035    | MatchSlice r2 r0[1..^0]
  0040    | MatchBind l4 r2
  0043    | Jump 43 -> 47
  0046    | MatchFail
  0047    | MatchWindowExit
  0048    | ConditionalThen 48 -> 74
  0051    | GetConstant 9: _Array.MapMerge
  0053    | GetLocalMove l4
  0055    | GetLocal l1
  0057    | GetLocalMove l2
  0059    | JumpIfFailure 59 -> 69
  0062    | GetLocalMove l1
  0064    | GetLocalMove l3
  0066    | CallFunction 1
  0068    | Merge
  0069    | CallTailFunction 3
  0071    | Jump 71 -> 76
  0074    | GetLocalMove l2
  0076    | End
  ========================================
  
  =============1:Array.Reduce=============
  Array.Reduce(A, Fn, Acc) =
    A -> [First, ...Rest] ? Array.Reduce(Rest, Fn, Fn(Acc, First)) : Acc
  ========================================
  0000    | PushVar First
  0002    | PushVar Rest
  0004    | MatchReserve 3
  0006    | SetInputMark
  0007    | GetLocalMove l0
  0009    | JumpIfFailure 9 -> 48
  0012    | MatchWindowEnter 3
  0014    | MatchScrutinee r0
  0016    | MatchType r0 array fail->46
  0021    | MatchCount r0 >=1 fail->46
  0027    | MatchElem r1 r0[0]
  0032    | MatchBind l3 r1
  0035    | MatchSlice r2 r0[1..^0]
  0040    | MatchBind l4 r2
  0043    | Jump 43 -> 47
  0046    | MatchFail
  0047    | MatchWindowExit
  0048    | ConditionalThen 48 -> 70
  0051    | GetConstant 10: Array.Reduce
  0053    | GetLocalMove l4
  0055    | GetLocal l1
  0057    | GetLocalMove l1
  0059    | GetLocalMove l2
  0061    | GetLocalMove l3
  0063    | CallFunction 2
  0065    | CallTailFunction 3
  0067    | Jump 67 -> 72
  0070    | GetLocalMove l2
  0072    | End
  ========================================
  
  ===========1:Array.ZipObject============
  Array.ZipObject(Ks, Vs) = _Array.ZipObject(Ks, Vs, {})
  ========================================
  0000    | GetConstant 11: _Array.ZipObject
  0002    | GetLocalMove l0
  0004    | GetLocalMove l1
  0006    | PushEmptyObject
  0007    | CallTailFunction 3
  0009    | End
  ========================================
  
  ===========1:_Array.ZipObject===========
  _Array.ZipObject(Ks, Vs, Acc) =
    Ks -> [K, ...KsRest] & Vs -> [V, ...VsRest] ?
    _Array.ZipObject(KsRest, VsRest, {...Acc, K: V}) :
    Acc
  ========================================
  0000    | PushVar2 K
  0003    | PushVar2 KsRest
  0006    | PushVar2 V
  0009    | PushVar2 VsRest
  0012    | MatchReserve 3
  0014    | SetInputMark
  0015    | GetLocalMove l0
  0017    | JumpIfFailure 17 -> 56
  0020    | MatchWindowEnter 3
  0022    | MatchScrutinee r0
  0024    | MatchType r0 array fail->54
  0029    | MatchCount r0 >=1 fail->54
  0035    | MatchElem r1 r0[0]
  0040    | MatchBind l3 r1
  0043    | MatchSlice r2 r0[1..^0]
  0048    | MatchBind l4 r2
  0051    | Jump 51 -> 55
  0054    | MatchFail
  0055    | MatchWindowExit
  0056    | TakeRight 56 -> 100
  0059    | GetLocalMove l1
  0061    | JumpIfFailure 61 -> 100
  0064    | MatchWindowEnter 3
  0066    | MatchScrutinee r0
  0068    | MatchType r0 array fail->98
  0073    | MatchCount r0 >=1 fail->98
  0079    | MatchElem r1 r0[0]
  0084    | MatchBind l5 r1
  0087    | MatchSlice r2 r0[1..^0]
  0092    | MatchBind l6 r2
  0095    | Jump 95 -> 99
  0098    | MatchFail
  0099    | MatchWindowExit
  0100    | ConditionalThen 100 -> 133
  0103    | GetConstant 11: _Array.ZipObject
  0105    | GetLocalMove l4
  0107    | GetLocalMove l6
  0109    | PushEmptyObject
  0110    | JumpIfFailure 110 -> 116
  0113    | GetLocalMove l2
  0115    | Merge
  0116    | JumpIfFailure 116 -> 128
  0119    | GetConstantMutable 12: {_0_}
  0121    | GetLocalMove l3
  0123    | GetLocalMove l5
  0125    | InsertKeyVal 0
  0127    | Merge
  0128    | CallTailFunction 3
  0130    | Jump 130 -> 135
  0133    | GetLocalMove l2
  0135    | End
  ========================================
  
  ============1:Array.ZipPairs============
  Array.ZipPairs(A1, A2) = _Array.ZipPairs(A1, A2, [])
  ========================================
  0000    | GetConstant 13: _Array.ZipPairs
  0002    | GetLocalMove l0
  0004    | GetLocalMove l1
  0006    | PushEmptyArray
  0007    | CallTailFunction 3
  0009    | End
  ========================================
  
  ===========1:_Array.ZipPairs============
  _Array.ZipPairs(A1, A2, Acc) =
    A1 -> [First1, ...Rest1] & A2 -> [First2, ...Rest2] ?
    _Array.ZipPairs(Rest1, Rest2, [...Acc, [First1, First2]]) :
    Acc
  ========================================
  0000    | PushVar2 First1
  0003    | PushVar2 Rest1
  0006    | PushVar2 First2
  0009    | PushVar2 Rest2
  0012    | MatchReserve 3
  0014    | SetInputMark
  0015    | GetLocalMove l0
  0017    | JumpIfFailure 17 -> 56
  0020    | MatchWindowEnter 3
  0022    | MatchScrutinee r0
  0024    | MatchType r0 array fail->54
  0029    | MatchCount r0 >=1 fail->54
  0035    | MatchElem r1 r0[0]
  0040    | MatchBind l3 r1
  0043    | MatchSlice r2 r0[1..^0]
  0048    | MatchBind l4 r2
  0051    | Jump 51 -> 55
  0054    | MatchFail
  0055    | MatchWindowExit
  0056    | TakeRight 56 -> 100
  0059    | GetLocalMove l1
  0061    | JumpIfFailure 61 -> 100
  0064    | MatchWindowEnter 3
  0066    | MatchScrutinee r0
  0068    | MatchType r0 array fail->98
  0073    | MatchCount r0 >=1 fail->98
  0079    | MatchElem r1 r0[0]
  0084    | MatchBind l5 r1
  0087    | MatchSlice r2 r0[1..^0]
  0092    | MatchBind l6 r2
  0095    | Jump 95 -> 99
  0098    | MatchFail
  0099    | MatchWindowExit
  0100    | ConditionalThen 100 -> 139
  0103    | GetConstant 13: _Array.ZipPairs
  0105    | GetLocalMove l4
  0107    | GetLocalMove l6
  0109    | PushEmptyArray
  0110    | JumpIfFailure 110 -> 116
  0113    | GetLocalMove l2
  0115    | Merge
  0116    | JumpIfFailure 116 -> 134
  0119    | GetConstantMutable 14: [_]
  0121    | GetConstantMutable 15: [_, _]
  0123    | GetLocalMove l3
  0125    | InsertAtIndex 0
  0127    | GetLocalMove l5
  0129    | InsertAtIndex 1
  0131    | InsertAtIndex 0
  0133    | Merge
  0134    | CallTailFunction 3
  0136    | Jump 136 -> 141
  0139    | GetLocalMove l2
  0141    | End
  ========================================
  
  ============1:Array.AppendN=============
  Array.AppendN(A, Val, N) = A + ([Val] * N)
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 15
  0005    | GetConstantMutable 16: [_]
  0007    | GetLocalMove l1
  0009    | InsertAtIndex 0
  0011    | GetLocalMove l2
  0013    | RepeatValue
  0014    | Merge
  0015    | End
  ========================================
  
  ===========1:Table.Transpose============
  Table.Transpose(T) = _Table.Transpose(T, [])
  ========================================
  0000    | GetConstant 17: _Table.Transpose
  0002    | GetLocalMove l0
  0004    | PushEmptyArray
  0005    | CallTailFunction 2
  0007    | End
  ========================================
  
  ===========1:_Table.Transpose===========
  _Table.Transpose(T, Acc) =
    _Table.FirstPerRow(T) -> FirstPerRow &
    _Table.RestPerRow(T) -> RestPerRow ?
    _Table.Transpose(RestPerRow, [...Acc, FirstPerRow]) :
    Acc
  ========================================
  0000    | PushVar2 FirstPerRow
  0003    | PushVar2 RestPerRow
  0006    | SetInputMark
  0007    | GetConstant 18: _Table.FirstPerRow
  0009    | GetLocal l0
  0011    | CallFunction 1
  0013    | JumpIfFailure 13 -> 18
  0016    | BindLocal l2
  0018    | TakeRight 18 -> 32
  0021    | GetConstant 19: _Table.RestPerRow
  0023    | GetLocalMove l0
  0025    | CallFunction 1
  0027    | JumpIfFailure 27 -> 32
  0030    | BindLocal l3
  0032    | ConditionalThen 32 -> 61
  0035    | GetConstant 17: _Table.Transpose
  0037    | GetLocalMove l3
  0039    | PushEmptyArray
  0040    | JumpIfFailure 40 -> 46
  0043    | GetLocalMove l1
  0045    | Merge
  0046    | JumpIfFailure 46 -> 56
  0049    | GetConstantMutable 20: [_]
  0051    | GetLocalMove l2
  0053    | InsertAtIndex 0
  0055    | Merge
  0056    | CallTailFunction 2
  0058    | Jump 58 -> 63
  0061    | GetLocalMove l1
  0063    | End
  ========================================
  
  ==========1:_Table.FirstPerRow==========
  _Table.FirstPerRow(T) =
    T -> [Row, ...Rest] & Row -> [VeryFirst, ..._] &
    __Table.FirstPerRow(Rest, [VeryFirst])
  ========================================
  0000    | PushVar2 Row
  0003    | PushVar Rest
  0005    | PushVar2 VeryFirst
  0008    | MatchReserve 3
  0010    | GetLocalMove l0
  0012    | JumpIfFailure 12 -> 51
  0015    | MatchWindowEnter 3
  0017    | MatchScrutinee r0
  0019    | MatchType r0 array fail->49
  0024    | MatchCount r0 >=1 fail->49
  0030    | MatchElem r1 r0[0]
  0035    | MatchBind l1 r1
  0038    | MatchSlice r2 r0[1..^0]
  0043    | MatchBind l2 r2
  0046    | Jump 46 -> 50
  0049    | MatchFail
  0050    | MatchWindowExit
  0051    | TakeRight 51 -> 87
  0054    | GetLocalMove l1
  0056    | JumpIfFailure 56 -> 87
  0059    | MatchWindowEnter 2
  0061    | MatchScrutinee r0
  0063    | MatchType r0 array fail->85
  0068    | MatchCount r0 >=1 fail->85
  0074    | MatchElem r1 r0[0]
  0079    | MatchBind l3 r1
  0082    | Jump 82 -> 86
  0085    | MatchFail
  0086    | MatchWindowExit
  0087    | TakeRight 87 -> 102
  0090    | GetConstant 21: __Table.FirstPerRow
  0092    | GetLocalMove l2
  0094    | GetConstantMutable 22: [_]
  0096    | GetLocalMove l3
  0098    | InsertAtIndex 0
  0100    | CallTailFunction 2
  0102    | End
  ========================================
  
  =========1:__Table.FirstPerRow==========
  __Table.FirstPerRow(T, Acc) =
    T -> [Row, ...Rest] & Row -> [First, ..._] ?
    __Table.FirstPerRow(Rest, [...Acc, First]) :
    Acc
  ========================================
  0000    | PushVar2 Row
  0003    | PushVar Rest
  0005    | PushVar First
  0007    | MatchReserve 3
  0009    | SetInputMark
  0010    | GetLocalMove l0
  0012    | JumpIfFailure 12 -> 51
  0015    | MatchWindowEnter 3
  0017    | MatchScrutinee r0
  0019    | MatchType r0 array fail->49
  0024    | MatchCount r0 >=1 fail->49
  0030    | MatchElem r1 r0[0]
  0035    | MatchBind l2 r1
  0038    | MatchSlice r2 r0[1..^0]
  0043    | MatchBind l3 r2
  0046    | Jump 46 -> 50
  0049    | MatchFail
  0050    | MatchWindowExit
  0051    | TakeRight 51 -> 87
  0054    | GetLocalMove l2
  0056    | JumpIfFailure 56 -> 87
  0059    | MatchWindowEnter 2
  0061    | MatchScrutinee r0
  0063    | MatchType r0 array fail->85
  0068    | MatchCount r0 >=1 fail->85
  0074    | MatchElem r1 r0[0]
  0079    | MatchBind l4 r1
  0082    | Jump 82 -> 86
  0085    | MatchFail
  0086    | MatchWindowExit
  0087    | ConditionalThen 87 -> 116
  0090    | GetConstant 21: __Table.FirstPerRow
  0092    | GetLocalMove l3
  0094    | PushEmptyArray
  0095    | JumpIfFailure 95 -> 101
  0098    | GetLocalMove l1
  0100    | Merge
  0101    | JumpIfFailure 101 -> 111
  0104    | GetConstantMutable 23: [_]
  0106    | GetLocalMove l4
  0108    | InsertAtIndex 0
  0110    | Merge
  0111    | CallTailFunction 2
  0113    | Jump 113 -> 118
  0116    | GetLocalMove l1
  0118    | End
  ========================================
  
  ==========1:_Table.RestPerRow===========
  _Table.RestPerRow(T) = __Table.RestPerRow(T, [])
  ========================================
  0000    | GetConstant 24: __Table.RestPerRow
  0002    | GetLocalMove l0
  0004    | PushEmptyArray
  0005    | CallTailFunction 2
  0007    | End
  ========================================
  
  ==========1:__Table.RestPerRow==========
  __Table.RestPerRow(T, Acc) =
    T -> [Row, ...Rest] ? (
      Row -> [_, ...RowRest] ?
      __Table.RestPerRow(Rest, [...Acc, RowRest]) :
      __Table.RestPerRow(Rest, [...Acc, []])
    ) :
    Acc
  ========================================
  0000    | PushVar2 Row
  0003    | PushVar Rest
  0005    | PushVar2 RowRest
  0008    | MatchReserve 3
  0010    | SetInputMark
  0011    | GetLocalMove l0
  0013    | JumpIfFailure 13 -> 52
  0016    | MatchWindowEnter 3
  0018    | MatchScrutinee r0
  0020    | MatchType r0 array fail->50
  0025    | MatchCount r0 >=1 fail->50
  0031    | MatchElem r1 r0[0]
  0036    | MatchBind l2 r1
  0039    | MatchSlice r2 r0[1..^0]
  0044    | MatchBind l3 r2
  0047    | Jump 47 -> 51
  0050    | MatchFail
  0051    | MatchWindowExit
  0052    | ConditionalThen 52 -> 140
  0055    | SetInputMark
  0056    | GetLocalMove l2
  0058    | JumpIfFailure 58 -> 89
  0061    | MatchWindowEnter 2
  0063    | MatchScrutinee r0
  0065    | MatchType r0 array fail->87
  0070    | MatchCount r0 >=1 fail->87
  0076    | MatchSlice r1 r0[1..^0]
  0081    | MatchBind l4 r1
  0084    | Jump 84 -> 88
  0087    | MatchFail
  0088    | MatchWindowExit
  0089    | ConditionalThen 89 -> 118
  0092    | GetConstant 24: __Table.RestPerRow
  0094    | GetLocalMove l3
  0096    | PushEmptyArray
  0097    | JumpIfFailure 97 -> 103
  0100    | GetLocalMove l1
  0102    | Merge
  0103    | JumpIfFailure 103 -> 113
  0106    | GetConstantMutable 25: [_]
  0108    | GetLocalMove l4
  0110    | InsertAtIndex 0
  0112    | Merge
  0113    | CallTailFunction 2
  0115    | Jump 115 -> 137
  0118    | GetConstant 24: __Table.RestPerRow
  0120    | GetLocalMove l3
  0122    | PushEmptyArray
  0123    | JumpIfFailure 123 -> 129
  0126    | GetLocalMove l1
  0128    | Merge
  0129    | JumpIfFailure 129 -> 135
  0132    | GetConstant 26: [[]]
  0134    | Merge
  0135    | CallTailFunction 2
  0137    | Jump 137 -> 142
  0140    | GetLocalMove l1
  0142    | End
  ========================================
  
  ========1:Table.RotateClockwise=========
  Table.RotateClockwise(T) = Array.Map(Table.Transpose(T), Array.Reverse)
  ========================================
  0000    | GetConstant 27: Array.Map
  0002    | GetConstant 28: Table.Transpose
  0004    | GetLocalMove l0
  0006    | CallFunction 1
  0008    | GetConstant 29: Array.Reverse
  0010    | CallTailFunction 2
  0012    | End
  ========================================
  
  =====1:Table.RotateCounterClockwise=====
  Table.RotateCounterClockwise(T) = Array.Reverse(Table.Transpose(T))
  ========================================
  0000    | GetConstant 29: Array.Reverse
  0002    | GetConstant 28: Table.Transpose
  0004    | GetLocalMove l0
  0006    | CallFunction 1
  0008    | CallTailFunction 1
  0010    | End
  ========================================
  
  ===========1:Table.ZipObjects===========
  Table.ZipObjects(Ks, Rows) = _Table.ZipObjects(Ks, Rows, [])
  ========================================
  0000    | GetConstant 30: _Table.ZipObjects
  0002    | GetLocalMove l0
  0004    | GetLocalMove l1
  0006    | PushEmptyArray
  0007    | CallTailFunction 3
  0009    | End
  ========================================
  
  ==========1:_Table.ZipObjects===========
  _Table.ZipObjects(Ks, Rows, Acc) =
    Rows -> [Row, ...Rest] ?
    _Table.ZipObjects(Ks, Rest, [...Acc, Array.ZipObject(Ks, Row)]) :
    Acc
  ========================================
  0000    | PushVar2 Row
  0003    | PushVar Rest
  0005    | MatchReserve 3
  0007    | SetInputMark
  0008    | GetLocalMove l1
  0010    | JumpIfFailure 10 -> 49
  0013    | MatchWindowEnter 3
  0015    | MatchScrutinee r0
  0017    | MatchType r0 array fail->47
  0022    | MatchCount r0 >=1 fail->47
  0028    | MatchElem r1 r0[0]
  0033    | MatchBind l3 r1
  0036    | MatchSlice r2 r0[1..^0]
  0041    | MatchBind l4 r2
  0044    | Jump 44 -> 48
  0047    | MatchFail
  0048    | MatchWindowExit
  0049    | ConditionalThen 49 -> 86
  0052    | GetConstant 30: _Table.ZipObjects
  0054    | GetLocal l0
  0056    | GetLocalMove l4
  0058    | PushEmptyArray
  0059    | JumpIfFailure 59 -> 65
  0062    | GetLocalMove l2
  0064    | Merge
  0065    | JumpIfFailure 65 -> 81
  0068    | GetConstantMutable 31: [_]
  0070    | GetConstant 32: Array.ZipObject
  0072    | GetLocalMove l0
  0074    | GetLocalMove l3
  0076    | CallFunction 2
  0078    | InsertAtIndex 0
  0080    | Merge
  0081    | CallTailFunction 3
  0083    | Jump 83 -> 88
  0086    | GetLocalMove l2
  0088    | End
  ========================================
