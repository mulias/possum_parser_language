  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/array_value.possum -i '' --no-stdlib
  
  =============1:Array.First==============
  Array.First(A) = A -> [F, ..._] & F
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | GetLocalMove l0
  0005    | JumpIfFailure 5 -> 36
  0008    | MatchScrutinee r2
  0010    | MatchType r2 array fail->32
  0015    | MatchCount r2 >=1 fail->32
  0021    | MatchElem r3 r2[0]
  0026    | MatchBind l1 r3
  0029    | Jump 29 -> 33
  0032    | MatchFail
  0033    | MatchRelease r2 2
  0036    | TakeRight 36 -> 41
  0039    | GetLocalMove l1
  0041    | End
  ========================================
  
  ==============1:Array.Rest==============
  Array.Rest(A) = A -> [_, ...R] & R
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | GetLocalMove l0
  0005    | JumpIfFailure 5 -> 36
  0008    | MatchScrutinee r2
  0010    | MatchType r2 array fail->32
  0015    | MatchCount r2 >=1 fail->32
  0021    | MatchSlice r3 r2[1..^0]
  0026    | MatchBind l1 r3
  0029    | Jump 29 -> 33
  0032    | MatchFail
  0033    | MatchRelease r2 2
  0036    | TakeRight 36 -> 41
  0039    | GetLocalMove l1
  0041    | End
  ========================================
  
  =============1:Array.Length=============
  Array.Length(A) = A -> ([_] * L) & L
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | GetLocalMove l0
  0005    | JumpIfFailure 5 -> 32
  0008    | MatchScrutinee r2
  0010    | MatchType r2 array fail->28
  0015    | MatchRepeatInit r2 /1 n=r3 base=r4 fail->28
  0022    | MatchBind l1 r3
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchRelease r2 3
  0032    | TakeRight 32 -> 37
  0035    | GetLocalMove l1
  0037    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 3
  0004    | SetInputMark
  0005    | GetLocalMove l0
  0007    | JumpIfFailure 7 -> 46
  0010    | MatchScrutinee r4
  0012    | MatchType r4 array fail->42
  0017    | MatchCount r4 >=1 fail->42
  0023    | MatchElem r5 r4[0]
  0028    | MatchBind l2 r5
  0031    | MatchSlice r6 r4[1..^0]
  0036    | MatchBind l3 r6
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchRelease r4 3
  0046    | ConditionalThen 46 -> 70
  0049    | GetConstant 0: _Array.Reverse
  0051    | GetLocalMove l3
  0053    | GetConstantMutable 1: [_]
  0055    | GetLocalMove l2
  0057    | InsertAtIndex 0
  0059    | JumpIfFailure 59 -> 65
  0062    | GetLocalMove l1
  0064    | Merge
  0065    | CallTailFunction 2
  0067    | Jump 67 -> 72
  0070    | GetLocalMove l1
  0072    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 3
  0004    | SetInputMark
  0005    | GetLocalMove l0
  0007    | JumpIfFailure 7 -> 46
  0010    | MatchScrutinee r5
  0012    | MatchType r5 array fail->42
  0017    | MatchCount r5 >=1 fail->42
  0023    | MatchElem r6 r5[0]
  0028    | MatchBind l3 r6
  0031    | MatchSlice r7 r5[1..^0]
  0036    | MatchBind l4 r7
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchRelease r5 3
  0046    | ConditionalThen 46 -> 81
  0049    | GetConstant 2: _Array.Map
  0051    | GetLocalMove l4
  0053    | GetLocal l1
  0055    | PushEmptyArray
  0056    | JumpIfFailure 56 -> 62
  0059    | GetLocalMove l2
  0061    | Merge
  0062    | JumpIfFailure 62 -> 76
  0065    | GetConstantMutable 3: [_]
  0067    | GetLocalMove l1
  0069    | GetLocalMove l3
  0071    | CallFunction 1
  0073    | InsertAtIndex 0
  0075    | Merge
  0076    | CallTailFunction 3
  0078    | Jump 78 -> 83
  0081    | GetLocalMove l2
  0083    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 3
  0004    | SetInputMark
  0005    | GetLocalMove l0
  0007    | JumpIfFailure 7 -> 46
  0010    | MatchScrutinee r5
  0012    | MatchType r5 array fail->42
  0017    | MatchCount r5 >=1 fail->42
  0023    | MatchElem r6 r5[0]
  0028    | MatchBind l3 r6
  0031    | MatchSlice r7 r5[1..^0]
  0036    | MatchBind l4 r7
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchRelease r5 3
  0046    | ConditionalThen 46 -> 92
  0049    | GetConstant 4: _Array.Filter
  0051    | GetLocalMove l4
  0053    | GetLocal l1
  0055    | SetInputMark
  0056    | GetLocalMove l1
  0058    | GetLocal l3
  0060    | CallFunction 1
  0062    | ConditionalThen 62 -> 85
  0065    | PushEmptyArray
  0066    | JumpIfFailure 66 -> 72
  0069    | GetLocalMove l2
  0071    | Merge
  0072    | JumpIfFailure 72 -> 82
  0075    | GetConstantMutable 5: [_]
  0077    | GetLocalMove l3
  0079    | InsertAtIndex 0
  0081    | Merge
  0082    | Jump 82 -> 87
  0085    | GetLocalMove l2
  0087    | CallTailFunction 3
  0089    | Jump 89 -> 94
  0092    | GetLocalMove l2
  0094    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 3
  0004    | SetInputMark
  0005    | GetLocalMove l0
  0007    | JumpIfFailure 7 -> 46
  0010    | MatchScrutinee r5
  0012    | MatchType r5 array fail->42
  0017    | MatchCount r5 >=1 fail->42
  0023    | MatchElem r6 r5[0]
  0028    | MatchBind l3 r6
  0031    | MatchSlice r7 r5[1..^0]
  0036    | MatchBind l4 r7
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchRelease r5 3
  0046    | ConditionalThen 46 -> 92
  0049    | GetConstant 6: _Array.Reject
  0051    | GetLocalMove l4
  0053    | GetLocal l1
  0055    | SetInputMark
  0056    | GetLocalMove l1
  0058    | GetLocal l3
  0060    | CallFunction 1
  0062    | ConditionalThen 62 -> 70
  0065    | GetLocalMove l2
  0067    | Jump 67 -> 87
  0070    | PushEmptyArray
  0071    | JumpIfFailure 71 -> 77
  0074    | GetLocalMove l2
  0076    | Merge
  0077    | JumpIfFailure 77 -> 87
  0080    | GetConstantMutable 7: [_]
  0082    | GetLocalMove l3
  0084    | InsertAtIndex 0
  0086    | Merge
  0087    | CallTailFunction 3
  0089    | Jump 89 -> 94
  0092    | GetLocalMove l2
  0094    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 3
  0004    | SetInputMark
  0005    | GetLocalMove l0
  0007    | JumpIfFailure 7 -> 46
  0010    | MatchScrutinee r4
  0012    | MatchType r4 array fail->42
  0017    | MatchCount r4 >=1 fail->42
  0023    | MatchElem r5 r4[0]
  0028    | MatchBind l2 r5
  0031    | MatchSlice r6 r4[1..^0]
  0036    | MatchBind l3 r6
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchRelease r4 3
  0046    | ConditionalThen 46 -> 66
  0049    | GetConstant 8: _Array.Merge
  0051    | GetLocalMove l3
  0053    | GetLocalMove l1
  0055    | JumpIfFailure 55 -> 61
  0058    | GetLocalMove l2
  0060    | Merge
  0061    | CallTailFunction 2
  0063    | Jump 63 -> 68
  0066    | GetLocalMove l1
  0068    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 3
  0004    | SetInputMark
  0005    | GetLocalMove l0
  0007    | JumpIfFailure 7 -> 46
  0010    | MatchScrutinee r5
  0012    | MatchType r5 array fail->42
  0017    | MatchCount r5 >=1 fail->42
  0023    | MatchElem r6 r5[0]
  0028    | MatchBind l3 r6
  0031    | MatchSlice r7 r5[1..^0]
  0036    | MatchBind l4 r7
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchRelease r5 3
  0046    | ConditionalThen 46 -> 72
  0049    | GetConstant 9: _Array.MapMerge
  0051    | GetLocalMove l4
  0053    | GetLocal l1
  0055    | GetLocalMove l2
  0057    | JumpIfFailure 57 -> 67
  0060    | GetLocalMove l1
  0062    | GetLocalMove l3
  0064    | CallFunction 1
  0066    | Merge
  0067    | CallTailFunction 3
  0069    | Jump 69 -> 74
  0072    | GetLocalMove l2
  0074    | End
  ========================================
  
  =============1:Array.Reduce=============
  Array.Reduce(A, Fn, Acc) =
    A -> [First, ...Rest] ? Array.Reduce(Rest, Fn, Fn(Acc, First)) : Acc
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 3
  0004    | SetInputMark
  0005    | GetLocalMove l0
  0007    | JumpIfFailure 7 -> 46
  0010    | MatchScrutinee r5
  0012    | MatchType r5 array fail->42
  0017    | MatchCount r5 >=1 fail->42
  0023    | MatchElem r6 r5[0]
  0028    | MatchBind l3 r6
  0031    | MatchSlice r7 r5[1..^0]
  0036    | MatchBind l4 r7
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchRelease r5 3
  0046    | ConditionalThen 46 -> 68
  0049    | GetConstant 10: Array.Reduce
  0051    | GetLocalMove l4
  0053    | GetLocal l1
  0055    | GetLocalMove l1
  0057    | GetLocalMove l2
  0059    | GetLocalMove l3
  0061    | CallFunction 2
  0063    | CallTailFunction 3
  0065    | Jump 65 -> 70
  0068    | GetLocalMove l2
  0070    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | PushUnderscoreVar
  0004    | MatchReserve 3
  0006    | SetInputMark
  0007    | GetLocalMove l0
  0009    | JumpIfFailure 9 -> 48
  0012    | MatchScrutinee r7
  0014    | MatchType r7 array fail->44
  0019    | MatchCount r7 >=1 fail->44
  0025    | MatchElem r8 r7[0]
  0030    | MatchBind l3 r8
  0033    | MatchSlice r9 r7[1..^0]
  0038    | MatchBind l4 r9
  0041    | Jump 41 -> 45
  0044    | MatchFail
  0045    | MatchRelease r7 3
  0048    | TakeRight 48 -> 92
  0051    | GetLocalMove l1
  0053    | JumpIfFailure 53 -> 92
  0056    | MatchScrutinee r7
  0058    | MatchType r7 array fail->88
  0063    | MatchCount r7 >=1 fail->88
  0069    | MatchElem r8 r7[0]
  0074    | MatchBind l5 r8
  0077    | MatchSlice r9 r7[1..^0]
  0082    | MatchBind l6 r9
  0085    | Jump 85 -> 89
  0088    | MatchFail
  0089    | MatchRelease r7 3
  0092    | ConditionalThen 92 -> 125
  0095    | GetConstant 11: _Array.ZipObject
  0097    | GetLocalMove l4
  0099    | GetLocalMove l6
  0101    | PushEmptyObject
  0102    | JumpIfFailure 102 -> 108
  0105    | GetLocalMove l2
  0107    | Merge
  0108    | JumpIfFailure 108 -> 120
  0111    | GetConstantMutable 12: {_0_}
  0113    | GetLocalMove l3
  0115    | GetLocalMove l5
  0117    | InsertKeyVal 0
  0119    | Merge
  0120    | CallTailFunction 3
  0122    | Jump 122 -> 127
  0125    | GetLocalMove l2
  0127    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | PushUnderscoreVar
  0004    | MatchReserve 3
  0006    | SetInputMark
  0007    | GetLocalMove l0
  0009    | JumpIfFailure 9 -> 48
  0012    | MatchScrutinee r7
  0014    | MatchType r7 array fail->44
  0019    | MatchCount r7 >=1 fail->44
  0025    | MatchElem r8 r7[0]
  0030    | MatchBind l3 r8
  0033    | MatchSlice r9 r7[1..^0]
  0038    | MatchBind l4 r9
  0041    | Jump 41 -> 45
  0044    | MatchFail
  0045    | MatchRelease r7 3
  0048    | TakeRight 48 -> 92
  0051    | GetLocalMove l1
  0053    | JumpIfFailure 53 -> 92
  0056    | MatchScrutinee r7
  0058    | MatchType r7 array fail->88
  0063    | MatchCount r7 >=1 fail->88
  0069    | MatchElem r8 r7[0]
  0074    | MatchBind l5 r8
  0077    | MatchSlice r9 r7[1..^0]
  0082    | MatchBind l6 r9
  0085    | Jump 85 -> 89
  0088    | MatchFail
  0089    | MatchRelease r7 3
  0092    | ConditionalThen 92 -> 131
  0095    | GetConstant 13: _Array.ZipPairs
  0097    | GetLocalMove l4
  0099    | GetLocalMove l6
  0101    | PushEmptyArray
  0102    | JumpIfFailure 102 -> 108
  0105    | GetLocalMove l2
  0107    | Merge
  0108    | JumpIfFailure 108 -> 126
  0111    | GetConstantMutable 14: [_]
  0113    | GetConstantMutable 15: [_, _]
  0115    | GetLocalMove l3
  0117    | InsertAtIndex 0
  0119    | GetLocalMove l5
  0121    | InsertAtIndex 1
  0123    | InsertAtIndex 0
  0125    | Merge
  0126    | CallTailFunction 3
  0128    | Jump 128 -> 133
  0131    | GetLocalMove l2
  0133    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | SetInputMark
  0003    | GetConstant 18: _Table.FirstPerRow
  0005    | GetLocal l0
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 14
  0012    | BindLocal l2
  0014    | TakeRight 14 -> 28
  0017    | GetConstant 19: _Table.RestPerRow
  0019    | GetLocalMove l0
  0021    | CallFunction 1
  0023    | JumpIfFailure 23 -> 28
  0026    | BindLocal l3
  0028    | ConditionalThen 28 -> 57
  0031    | GetConstant 17: _Table.Transpose
  0033    | GetLocalMove l3
  0035    | PushEmptyArray
  0036    | JumpIfFailure 36 -> 42
  0039    | GetLocalMove l1
  0041    | Merge
  0042    | JumpIfFailure 42 -> 52
  0045    | GetConstantMutable 20: [_]
  0047    | GetLocalMove l2
  0049    | InsertAtIndex 0
  0051    | Merge
  0052    | CallTailFunction 2
  0054    | Jump 54 -> 59
  0057    | GetLocalMove l1
  0059    | End
  ========================================
  
  ==========1:_Table.FirstPerRow==========
  _Table.FirstPerRow(T) =
    T -> [Row, ...Rest] & Row -> [VeryFirst, ..._] &
    __Table.FirstPerRow(Rest, [VeryFirst])
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | MatchReserve 3
  0005    | GetLocalMove l0
  0007    | JumpIfFailure 7 -> 46
  0010    | MatchScrutinee r4
  0012    | MatchType r4 array fail->42
  0017    | MatchCount r4 >=1 fail->42
  0023    | MatchElem r5 r4[0]
  0028    | MatchBind l1 r5
  0031    | MatchSlice r6 r4[1..^0]
  0036    | MatchBind l2 r6
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchRelease r4 3
  0046    | TakeRight 46 -> 82
  0049    | GetLocalMove l1
  0051    | JumpIfFailure 51 -> 82
  0054    | MatchScrutinee r4
  0056    | MatchType r4 array fail->78
  0061    | MatchCount r4 >=1 fail->78
  0067    | MatchElem r5 r4[0]
  0072    | MatchBind l3 r5
  0075    | Jump 75 -> 79
  0078    | MatchFail
  0079    | MatchRelease r4 2
  0082    | TakeRight 82 -> 97
  0085    | GetConstant 21: __Table.FirstPerRow
  0087    | GetLocalMove l2
  0089    | GetConstantMutable 22: [_]
  0091    | GetLocalMove l3
  0093    | InsertAtIndex 0
  0095    | CallTailFunction 2
  0097    | End
  ========================================
  
  =========1:__Table.FirstPerRow==========
  __Table.FirstPerRow(T, Acc) =
    T -> [Row, ...Rest] & Row -> [First, ..._] ?
    __Table.FirstPerRow(Rest, [...Acc, First]) :
    Acc
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | MatchReserve 3
  0005    | SetInputMark
  0006    | GetLocalMove l0
  0008    | JumpIfFailure 8 -> 47
  0011    | MatchScrutinee r5
  0013    | MatchType r5 array fail->43
  0018    | MatchCount r5 >=1 fail->43
  0024    | MatchElem r6 r5[0]
  0029    | MatchBind l2 r6
  0032    | MatchSlice r7 r5[1..^0]
  0037    | MatchBind l3 r7
  0040    | Jump 40 -> 44
  0043    | MatchFail
  0044    | MatchRelease r5 3
  0047    | TakeRight 47 -> 83
  0050    | GetLocalMove l2
  0052    | JumpIfFailure 52 -> 83
  0055    | MatchScrutinee r5
  0057    | MatchType r5 array fail->79
  0062    | MatchCount r5 >=1 fail->79
  0068    | MatchElem r6 r5[0]
  0073    | MatchBind l4 r6
  0076    | Jump 76 -> 80
  0079    | MatchFail
  0080    | MatchRelease r5 2
  0083    | ConditionalThen 83 -> 112
  0086    | GetConstant 21: __Table.FirstPerRow
  0088    | GetLocalMove l3
  0090    | PushEmptyArray
  0091    | JumpIfFailure 91 -> 97
  0094    | GetLocalMove l1
  0096    | Merge
  0097    | JumpIfFailure 97 -> 107
  0100    | GetConstantMutable 23: [_]
  0102    | GetLocalMove l4
  0104    | InsertAtIndex 0
  0106    | Merge
  0107    | CallTailFunction 2
  0109    | Jump 109 -> 114
  0112    | GetLocalMove l1
  0114    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | MatchReserve 3
  0005    | SetInputMark
  0006    | GetLocalMove l0
  0008    | JumpIfFailure 8 -> 47
  0011    | MatchScrutinee r5
  0013    | MatchType r5 array fail->43
  0018    | MatchCount r5 >=1 fail->43
  0024    | MatchElem r6 r5[0]
  0029    | MatchBind l2 r6
  0032    | MatchSlice r7 r5[1..^0]
  0037    | MatchBind l3 r7
  0040    | Jump 40 -> 44
  0043    | MatchFail
  0044    | MatchRelease r5 3
  0047    | ConditionalThen 47 -> 135
  0050    | SetInputMark
  0051    | GetLocalMove l2
  0053    | JumpIfFailure 53 -> 84
  0056    | MatchScrutinee r5
  0058    | MatchType r5 array fail->80
  0063    | MatchCount r5 >=1 fail->80
  0069    | MatchSlice r6 r5[1..^0]
  0074    | MatchBind l4 r6
  0077    | Jump 77 -> 81
  0080    | MatchFail
  0081    | MatchRelease r5 2
  0084    | ConditionalThen 84 -> 113
  0087    | GetConstant 24: __Table.RestPerRow
  0089    | GetLocalMove l3
  0091    | PushEmptyArray
  0092    | JumpIfFailure 92 -> 98
  0095    | GetLocalMove l1
  0097    | Merge
  0098    | JumpIfFailure 98 -> 108
  0101    | GetConstantMutable 25: [_]
  0103    | GetLocalMove l4
  0105    | InsertAtIndex 0
  0107    | Merge
  0108    | CallTailFunction 2
  0110    | Jump 110 -> 132
  0113    | GetConstant 24: __Table.RestPerRow
  0115    | GetLocalMove l3
  0117    | PushEmptyArray
  0118    | JumpIfFailure 118 -> 124
  0121    | GetLocalMove l1
  0123    | Merge
  0124    | JumpIfFailure 124 -> 130
  0127    | GetConstant 26: [[]]
  0129    | Merge
  0130    | CallTailFunction 2
  0132    | Jump 132 -> 137
  0135    | GetLocalMove l1
  0137    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 3
  0004    | SetInputMark
  0005    | GetLocalMove l1
  0007    | JumpIfFailure 7 -> 46
  0010    | MatchScrutinee r5
  0012    | MatchType r5 array fail->42
  0017    | MatchCount r5 >=1 fail->42
  0023    | MatchElem r6 r5[0]
  0028    | MatchBind l3 r6
  0031    | MatchSlice r7 r5[1..^0]
  0036    | MatchBind l4 r7
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchRelease r5 3
  0046    | ConditionalThen 46 -> 83
  0049    | GetConstant 30: _Table.ZipObjects
  0051    | GetLocal l0
  0053    | GetLocalMove l4
  0055    | PushEmptyArray
  0056    | JumpIfFailure 56 -> 62
  0059    | GetLocalMove l2
  0061    | Merge
  0062    | JumpIfFailure 62 -> 78
  0065    | GetConstantMutable 31: [_]
  0067    | GetConstant 32: Array.ZipObject
  0069    | GetLocalMove l0
  0071    | GetLocalMove l3
  0073    | CallFunction 2
  0075    | InsertAtIndex 0
  0077    | Merge
  0078    | CallTailFunction 3
  0080    | Jump 80 -> 85
  0083    | GetLocalMove l2
  0085    | End
  ========================================
