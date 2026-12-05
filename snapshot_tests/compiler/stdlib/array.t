  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/array.possum -i '' --no-stdlib
  
  ================0:@fail=================
  0000    | PushFail
  0001    | End
  ========================================
  
  =================0:@Add=================
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 6: addNative
  0006    | End
  ========================================
  
  ============0:@input.offset=============
  0000    | NativeCode 2: inputOffsetNative
  0002    | End
  ========================================
  
  =================0:@at==================
  0000    | SetInputMark
  0001    | GetLocal l0
  0003    | NativeCode 4: setInputPositionNative
  0005    | JumpIfFailure 5 -> 13
  0008    | GetLocal l1
  0010    | CallFunction 0
  0012    | ResetInput
  0013    | End
  ========================================
  
  ================1:array=================
  array(elem) = tuple1(elem) * 1..
  ========================================
  0000    | PushNull
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 25
  0006    | Swap
  0007    | GetConstant 0: tuple1
  0009    | GetLocal l0
  0011    | CallFunction 1
  0013    | Merge
  0014    | JumpIfFailure 14 -> 43
  0017    | Swap
  0018    | Decrement
  0019    | JumpIfZero 19 -> 25
  0022    | JumpBack 22 -> 6
  0025    | Swap
  0026    | SetInputMark
  0027    | GetConstant 0: tuple1
  0029    | GetLocal l0
  0031    | CallFunction 1
  0033    | JumpIfFailure 33 -> 41
  0036    | PopInputMark
  0037    | Merge
  0038    | JumpBack 38 -> 26
  0041    | ResetInput
  0042    | Drop
  0043    | Swap
  0044    | Drop
  0045    | End
  ========================================
  
  ==============1:array_sep===============
  array_sep(elem, sep) = tuple1(elem) + (tuple1(sep > elem) * 0..)
  ========================================
  0000    | GetConstant 0: tuple1
  0002    | GetLocal l0
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 67
  0009    | PushNull
  0010    | PushNumberStringZero
  0011    | ValidateRepeatPattern
  0012    | JumpIfZero 12 -> 40
  0015    | Swap
  0016    | GetConstant 0: tuple1
  0018    | GetConstant 2: @fn0
  0020    | CreateClosure 2
  0022    | CaptureLocal l1
  0024    | CaptureLocal l0
  0026    | CallFunction 1
  0028    | Merge
  0029    | JumpIfFailure 29 -> 64
  0032    | Swap
  0033    | Decrement
  0034    | JumpIfZero 34 -> 40
  0037    | JumpBack 37 -> 15
  0040    | Swap
  0041    | SetInputMark
  0042    | GetConstant 0: tuple1
  0044    | GetConstant 2: @fn0
  0046    | CreateClosure 2
  0048    | CaptureLocal l1
  0050    | CaptureLocal l0
  0052    | CallFunction 1
  0054    | JumpIfFailure 54 -> 62
  0057    | PopInputMark
  0058    | Merge
  0059    | JumpBack 59 -> 41
  0062    | ResetInput
  0063    | Drop
  0064    | Swap
  0065    | Drop
  0066    | Merge
  0067    | End
  ========================================
  
  =============1:array_until==============
  array_until(elem, stop) = unless(tuple1(elem), stop) * 1.. < peek(stop)
  ========================================
  0000    | PushNull
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 31
  0006    | Swap
  0007    | GetConstant 3: unless
  0009    | GetConstant 4: @fn1
  0011    | CreateClosure 1
  0013    | CaptureLocal l0
  0015    | GetLocal l1
  0017    | CallFunction 2
  0019    | Merge
  0020    | JumpIfFailure 20 -> 55
  0023    | Swap
  0024    | Decrement
  0025    | JumpIfZero 25 -> 31
  0028    | JumpBack 28 -> 6
  0031    | Swap
  0032    | SetInputMark
  0033    | GetConstant 3: unless
  0035    | GetConstant 4: @fn1
  0037    | CreateClosure 1
  0039    | CaptureLocal l0
  0041    | GetLocal l1
  0043    | CallFunction 2
  0045    | JumpIfFailure 45 -> 53
  0048    | PopInputMark
  0049    | Merge
  0050    | JumpBack 50 -> 32
  0053    | ResetInput
  0054    | Drop
  0055    | Swap
  0056    | Drop
  0057    | JumpIfFailure 57 -> 67
  0060    | GetConstant 5: peek
  0062    | GetLocalMove l1
  0064    | CallFunction 1
  0066    | TakeLeft
  0067    | End
  ========================================
  
  =============1:maybe_array==============
  maybe_array(elem) = default(array(elem), [])
  ========================================
  0000    | GetConstant 6: default
  0002    | GetConstant 7: @fn2
  0004    | CreateClosure 1
  0006    | CaptureLocal l0
  0008    | PushEmptyArray
  0009    | CallTailFunction 2
  0011    | End
  ========================================
  
  ===========1:maybe_array_sep============
  maybe_array_sep(elem, sep) = default(array_sep(elem, sep), [])
  ========================================
  0000    | GetConstant 6: default
  0002    | GetConstant 9: @fn3
  0004    | CreateClosure 2
  0006    | CaptureLocal l0
  0008    | CaptureLocal l1
  0010    | PushEmptyArray
  0011    | CallTailFunction 2
  0013    | End
  ========================================
  
  ================1:tuple1================
  tuple1(elem) =  elem -> Elem $ [Elem]
  ========================================
  0000    | PushUnderscoreVar
  0001    | CallFunctionLocal l0
  0003    | JumpIfFailure 3 -> 8
  0006    | BindLocal l1
  0008    | TakeRight 8 -> 17
  0011    | GetConstantMutable 1: [_]
  0013    | GetLocalMove l1
  0015    | InsertAtIndex 0
  0017    | End
  ========================================
  
  ================1:tuple2================
  tuple2(elem1, elem2) = elem1 -> E1 & elem2 -> E2 $ [E1, E2]
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | CallFunctionLocal l0
  0004    | JumpIfFailure 4 -> 9
  0007    | BindLocal l2
  0009    | TakeRight 9 -> 32
  0012    | CallFunctionLocal l1
  0014    | JumpIfFailure 14 -> 19
  0017    | BindLocal l3
  0019    | TakeRight 19 -> 32
  0022    | GetConstantMutable 11: [_, _]
  0024    | GetLocalMove l2
  0026    | InsertAtIndex 0
  0028    | GetLocalMove l3
  0030    | InsertAtIndex 1
  0032    | End
  ========================================
  
  ==============1:tuple2_sep==============
  tuple2_sep(elem1, sep, elem2) = elem1 -> E1 & sep & elem2 -> E2 $ [E1, E2]
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | CallFunctionLocal l0
  0004    | JumpIfFailure 4 -> 9
  0007    | BindLocal l3
  0009    | TakeRight 9 -> 14
  0012    | CallFunctionLocal l1
  0014    | TakeRight 14 -> 37
  0017    | CallFunctionLocal l2
  0019    | JumpIfFailure 19 -> 24
  0022    | BindLocal l4
  0024    | TakeRight 24 -> 37
  0027    | GetConstantMutable 12: [_, _]
  0029    | GetLocalMove l3
  0031    | InsertAtIndex 0
  0033    | GetLocalMove l4
  0035    | InsertAtIndex 1
  0037    | End
  ========================================
  
  ================1:tuple3================
  tuple3(elem1, elem2, elem3) =
    elem1 -> E1 &
    elem2 -> E2 &
    elem3 -> E3 $
    [E1, E2, E3]
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | CallFunctionLocal l0
  0005    | JumpIfFailure 5 -> 10
  0008    | BindLocal l3
  0010    | TakeRight 10 -> 20
  0013    | CallFunctionLocal l1
  0015    | JumpIfFailure 15 -> 20
  0018    | BindLocal l4
  0020    | TakeRight 20 -> 47
  0023    | CallFunctionLocal l2
  0025    | JumpIfFailure 25 -> 30
  0028    | BindLocal l5
  0030    | TakeRight 30 -> 47
  0033    | GetConstantMutable 13: [_, _, _]
  0035    | GetLocalMove l3
  0037    | InsertAtIndex 0
  0039    | GetLocalMove l4
  0041    | InsertAtIndex 1
  0043    | GetLocalMove l5
  0045    | InsertAtIndex 2
  0047    | End
  ========================================
  
  ==============1:tuple3_sep==============
  tuple3_sep(elem1, sep1, elem2, sep2, elem3) =
    elem1 -> E1 & sep1 &
    elem2 -> E2 & sep2 &
    elem3 -> E3 $
    [E1, E2, E3]
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | CallFunctionLocal l0
  0005    | JumpIfFailure 5 -> 10
  0008    | BindLocal l5
  0010    | TakeRight 10 -> 15
  0013    | CallFunctionLocal l1
  0015    | TakeRight 15 -> 25
  0018    | CallFunctionLocal l2
  0020    | JumpIfFailure 20 -> 25
  0023    | BindLocal l6
  0025    | TakeRight 25 -> 30
  0028    | CallFunctionLocal l3
  0030    | TakeRight 30 -> 57
  0033    | CallFunctionLocal l4
  0035    | JumpIfFailure 35 -> 40
  0038    | BindLocal l7
  0040    | TakeRight 40 -> 57
  0043    | GetConstantMutable 14: [_, _, _]
  0045    | GetLocalMove l5
  0047    | InsertAtIndex 0
  0049    | GetLocalMove l6
  0051    | InsertAtIndex 1
  0053    | GetLocalMove l7
  0055    | InsertAtIndex 2
  0057    | End
  ========================================
  
  ================1:tuple=================
  tuple(elem, N) = tuple1(elem) * N
  ========================================
  0000    | PushNull
  0001    | GetLocalMove l1
  0003    | ValidateRepeatPattern
  0004    | JumpIfZero 4 -> 27
  0007    | Swap
  0008    | GetConstant 0: tuple1
  0010    | GetLocal l0
  0012    | CallFunction 1
  0014    | Merge
  0015    | JumpIfFailure 15 -> 26
  0018    | Swap
  0019    | Decrement
  0020    | JumpIfZero 20 -> 27
  0023    | JumpBack 23 -> 7
  0026    | Swap
  0027    | Drop
  0028    | End
  ========================================
  
  ==============1:tuple_sep===============
  tuple_sep(elem, sep, N) = tuple1(elem) + (tuple1(sep > elem) * (N - 1))
  ========================================
  0000    | MatchReserve 2
  0002    | GetConstant 0: tuple1
  0004    | GetLocal l0
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 91
  0011    | PushNull
  0012    | GetLocal l2
  0014    | JumpIfFailure 14 -> 19
  0017    | PushNumberStringNegOne
  0018    | Merge
  0019    | ValidateRepeatPattern
  0020    | JumpIfZero 20 -> 53
  0023    | Swap
  0024    | SetInputMark
  0025    | GetConstant 0: tuple1
  0027    | GetConstant 15: @fn4
  0029    | CreateClosure 2
  0031    | CaptureLocal l1
  0033    | CaptureLocal l0
  0035    | CallFunction 1
  0037    | JumpIfFailure 37 -> 50
  0040    | PopInputMark
  0041    | Merge
  0042    | Swap
  0043    | Decrement
  0044    | JumpIfZero 44 -> 53
  0047    | JumpBack 47 -> 23
  0050    | ResetInput
  0051    | Drop
  0052    | Swap
  0053    | NegateNumber
  0054    | GetLocal l2
  0056    | JumpIfFailure 56 -> 61
  0059    | PushNumberStringNegOne
  0060    | Merge
  0061    | Merge
  0062    | JumpIfFailure 62 -> 89
  0065    | MatchScrutinee r3
  0067    | MatchMergeNum r4 r3 - -1 fail->85
  0075    | MatchCmp r4 == l2 fail->85
  0082    | Jump 82 -> 86
  0085    | MatchFail
  0086    | MatchRelease r3 2
  0089    | Drop
  0090    | Merge
  0091    | End
  ========================================
  
  =================1:rows=================
  rows(elem, col_sep, row_sep) =
    tuple1(array_sep(elem, col_sep)) +
    (tuple1(row_sep > array_sep(elem, col_sep)) * 0..)
  ========================================
  0000    | GetConstant 0: tuple1
  0002    | GetConstant 17: @fn5
  0004    | CreateClosure 2
  0006    | CaptureLocal l0
  0008    | CaptureLocal l1
  0010    | CallFunction 1
  0012    | JumpIfFailure 12 -> 77
  0015    | PushNull
  0016    | PushNumberStringZero
  0017    | ValidateRepeatPattern
  0018    | JumpIfZero 18 -> 48
  0021    | Swap
  0022    | GetConstant 0: tuple1
  0024    | GetConstant 18: @fn6
  0026    | CreateClosure 3
  0028    | CaptureLocal l2
  0030    | CaptureLocal l0
  0032    | CaptureLocal l1
  0034    | CallFunction 1
  0036    | Merge
  0037    | JumpIfFailure 37 -> 74
  0040    | Swap
  0041    | Decrement
  0042    | JumpIfZero 42 -> 48
  0045    | JumpBack 45 -> 21
  0048    | Swap
  0049    | SetInputMark
  0050    | GetConstant 0: tuple1
  0052    | GetConstant 18: @fn6
  0054    | CreateClosure 3
  0056    | CaptureLocal l2
  0058    | CaptureLocal l0
  0060    | CaptureLocal l1
  0062    | CallFunction 1
  0064    | JumpIfFailure 64 -> 72
  0067    | PopInputMark
  0068    | Merge
  0069    | JumpBack 69 -> 49
  0072    | ResetInput
  0073    | Drop
  0074    | Swap
  0075    | Drop
  0076    | Merge
  0077    | End
  ========================================
  
  =============1:rows_padded==============
  rows_padded(elem, col_sep, row_sep, Pad) =
    peek(_dimensions(elem, col_sep, row_sep)) -> [MaxRowLen, _] &
    elem -> First & _rows_padded(elem, col_sep, row_sep, Pad, $1, MaxRowLen, [First], [])
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 2
  0004    | GetConstant 5: peek
  0006    | GetConstant 19: @fn7
  0008    | CreateClosure 3
  0010    | CaptureLocal l0
  0012    | CaptureLocal l1
  0014    | CaptureLocal l2
  0016    | CallFunction 1
  0018    | JumpIfFailure 18 -> 49
  0021    | MatchScrutinee r6
  0023    | MatchType r6 array fail->45
  0028    | MatchCount r6 ==2 fail->45
  0034    | MatchElem r7 r6[0]
  0039    | MatchBind l4 r7
  0042    | Jump 42 -> 46
  0045    | MatchFail
  0046    | MatchRelease r6 2
  0049    | TakeRight 49 -> 59
  0052    | CallFunctionLocal l0
  0054    | JumpIfFailure 54 -> 59
  0057    | BindLocal l5
  0059    | TakeRight 59 -> 84
  0062    | GetConstant 20: _rows_padded
  0064    | GetLocalMove l0
  0066    | GetLocalMove l1
  0068    | GetLocalMove l2
  0070    | GetLocalMove l3
  0072    | PushNumberStringOne
  0073    | GetLocalMove l4
  0075    | GetConstantMutable 21: [_]
  0077    | GetLocalMove l5
  0079    | InsertAtIndex 0
  0081    | PushEmptyArray
  0082    | CallTailFunction 8
  0084    | End
  ========================================
  
  =============1:_rows_padded=============
  _rows_padded(elem, col_sep, row_sep, Pad, RowLen, MaxRowLen, AccRow, AccRows) =
    col_sep > elem -> Elem ?
    _rows_padded(elem, col_sep, row_sep, Pad, Num.Inc(RowLen), MaxRowLen, [...AccRow, Elem], AccRows) :
    row_sep > elem -> NextRow ?
    _rows_padded(elem, col_sep, row_sep, Pad, $1, MaxRowLen, [NextRow], [...AccRows, Array.AppendN(AccRow, Pad, MaxRowLen - RowLen)]) :
    const([...AccRows, Array.AppendN(AccRow, Pad, MaxRowLen - RowLen)])
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | SetInputMark
  0003    | CallFunctionLocal l1
  0005    | TakeRight 5 -> 10
  0008    | CallFunctionLocal l0
  0010    | JumpIfFailure 10 -> 15
  0013    | BindLocal l8
  0015    | ConditionalThen 15 -> 60
  0018    | GetConstant 20: _rows_padded
  0020    | GetLocalMove l0
  0022    | GetLocalMove l1
  0024    | GetLocalMove l2
  0026    | GetLocalMove l3
  0028    | GetConstant 24: Num.Inc
  0030    | GetLocalMove l4
  0032    | CallFunction 1
  0034    | GetLocalMove l5
  0036    | PushEmptyArray
  0037    | JumpIfFailure 37 -> 43
  0040    | GetLocalMove l6
  0042    | Merge
  0043    | JumpIfFailure 43 -> 53
  0046    | GetConstantMutable 28: [_]
  0048    | GetLocalMove l8
  0050    | InsertAtIndex 0
  0052    | Merge
  0053    | GetLocalMove l7
  0055    | CallTailFunction 8
  0057    | Jump 57 -> 168
  0060    | SetInputMark
  0061    | CallFunctionLocal l2
  0063    | TakeRight 63 -> 68
  0066    | CallFunctionLocal l0
  0068    | JumpIfFailure 68 -> 73
  0071    | BindLocal l9
  0073    | ConditionalThen 73 -> 132
  0076    | GetConstant 20: _rows_padded
  0078    | GetLocalMove l0
  0080    | GetLocalMove l1
  0082    | GetLocalMove l2
  0084    | GetLocal l3
  0086    | PushNumberStringOne
  0087    | GetLocal l5
  0089    | GetConstantMutable 29: [_]
  0091    | GetLocalMove l9
  0093    | InsertAtIndex 0
  0095    | PushEmptyArray
  0096    | JumpIfFailure 96 -> 102
  0099    | GetLocalMove l7
  0101    | Merge
  0102    | JumpIfFailure 102 -> 127
  0105    | GetConstantMutable 30: [_]
  0107    | GetConstant 31: Array.AppendN
  0109    | GetLocalMove l6
  0111    | GetLocalMove l3
  0113    | GetLocalMove l5
  0115    | JumpIfFailure 115 -> 122
  0118    | GetLocalMove l4
  0120    | NegateNumber
  0121    | Merge
  0122    | CallFunction 3
  0124    | InsertAtIndex 0
  0126    | Merge
  0127    | CallTailFunction 8
  0129    | Jump 129 -> 168
  0132    | GetConstant 26: const
  0134    | PushEmptyArray
  0135    | JumpIfFailure 135 -> 141
  0138    | GetLocalMove l7
  0140    | Merge
  0141    | JumpIfFailure 141 -> 166
  0144    | GetConstantMutable 32: [_]
  0146    | GetConstant 31: Array.AppendN
  0148    | GetLocalMove l6
  0150    | GetLocalMove l3
  0152    | GetLocalMove l5
  0154    | JumpIfFailure 154 -> 161
  0157    | GetLocalMove l4
  0159    | NegateNumber
  0160    | Merge
  0161    | CallFunction 3
  0163    | InsertAtIndex 0
  0165    | Merge
  0166    | CallTailFunction 1
  0168    | End
  ========================================
  
  =============1:_dimensions==============
  _dimensions(elem, col_sep, row_sep) =
    elem > __dimensions(elem, col_sep, row_sep, $1, $1, $0)
  ========================================
  0000    | CallFunctionLocal l0
  0002    | TakeRight 2 -> 18
  0005    | GetConstant 23: __dimensions
  0007    | GetLocalMove l0
  0009    | GetLocalMove l1
  0011    | GetLocalMove l2
  0013    | PushNumberStringOne
  0014    | PushNumberStringOne
  0015    | PushNumberStringZero
  0016    | CallTailFunction 6
  0018    | End
  ========================================
  
  =============1:__dimensions=============
  __dimensions(elem, col_sep, row_sep, RowLen, ColLen, MaxRowLen) =
    col_sep > elem ?
    __dimensions(elem, col_sep, row_sep, Num.Inc(RowLen), ColLen, MaxRowLen) :
    row_sep > elem ?
    __dimensions(elem, col_sep, row_sep, $1, Num.Inc(ColLen), Num.Max(RowLen, MaxRowLen)) :
    const([Num.Max(RowLen, MaxRowLen), ColLen])
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionLocal l1
  0003    | TakeRight 3 -> 8
  0006    | CallFunctionLocal l0
  0008    | ConditionalThen 8 -> 34
  0011    | GetConstant 23: __dimensions
  0013    | GetLocalMove l0
  0015    | GetLocalMove l1
  0017    | GetLocalMove l2
  0019    | GetConstant 24: Num.Inc
  0021    | GetLocalMove l3
  0023    | CallFunction 1
  0025    | GetLocalMove l4
  0027    | GetLocalMove l5
  0029    | CallTailFunction 6
  0031    | Jump 31 -> 93
  0034    | SetInputMark
  0035    | CallFunctionLocal l2
  0037    | TakeRight 37 -> 42
  0040    | CallFunctionLocal l0
  0042    | ConditionalThen 42 -> 73
  0045    | GetConstant 23: __dimensions
  0047    | GetLocalMove l0
  0049    | GetLocalMove l1
  0051    | GetLocalMove l2
  0053    | PushNumberStringOne
  0054    | GetConstant 24: Num.Inc
  0056    | GetLocalMove l4
  0058    | CallFunction 1
  0060    | GetConstant 25: Num.Max
  0062    | GetLocalMove l3
  0064    | GetLocalMove l5
  0066    | CallFunction 2
  0068    | CallTailFunction 6
  0070    | Jump 70 -> 93
  0073    | GetConstant 26: const
  0075    | GetConstantMutable 27: [_, _]
  0077    | GetConstant 25: Num.Max
  0079    | GetLocalMove l3
  0081    | GetLocalMove l5
  0083    | CallFunction 2
  0085    | InsertAtIndex 0
  0087    | GetLocalMove l4
  0089    | InsertAtIndex 1
  0091    | CallTailFunction 1
  0093    | End
  ========================================
  
  ===============1:columns================
  columns(elem, col_sep, row_sep) =
    rows(elem, col_sep, row_sep) -> Rows $
    Table.Transpose(Rows)
  ========================================
  0000    | PushUnderscoreVar
  0001    | GetConstant 33: rows
  0003    | GetLocalMove l0
  0005    | GetLocalMove l1
  0007    | GetLocalMove l2
  0009    | CallFunction 3
  0011    | JumpIfFailure 11 -> 16
  0014    | BindLocal l3
  0016    | TakeRight 16 -> 25
  0019    | GetConstant 34: Table.Transpose
  0021    | GetLocalMove l3
  0023    | CallTailFunction 1
  0025    | End
  ========================================
  
  ===============1:columns================
  columns(elem, col_sep, row_sep) =
    rows(elem, col_sep, row_sep) -> Rows $
    Table.Transpose(Rows)
  ========================================
  0000    | PushUnderscoreVar
  0001    | GetConstant 33: rows
  0003    | GetLocalMove l0
  0005    | GetLocalMove l1
  0007    | GetLocalMove l2
  0009    | CallFunction 3
  0011    | JumpIfFailure 11 -> 16
  0014    | BindLocal l3
  0016    | TakeRight 16 -> 25
  0019    | GetConstant 34: Table.Transpose
  0021    | GetLocalMove l3
  0023    | CallTailFunction 1
  0025    | End
  ========================================
  
  ============1:columns_padded============
  columns_padded(elem, col_sep, row_sep, Pad) =
    rows_padded(elem, col_sep, row_sep, Pad) -> Rows $
    Table.Transpose(Rows)
  ========================================
  0000    | PushUnderscoreVar
  0001    | GetConstant 35: rows_padded
  0003    | GetLocalMove l0
  0005    | GetLocalMove l1
  0007    | GetLocalMove l2
  0009    | GetLocalMove l3
  0011    | CallFunction 4
  0013    | JumpIfFailure 13 -> 18
  0016    | BindLocal l4
  0018    | TakeRight 18 -> 27
  0021    | GetConstant 34: Table.Transpose
  0023    | GetLocalMove l4
  0025    | CallTailFunction 1
  0027    | End
  ========================================
  
  ============1:columns_padded============
  columns_padded(elem, col_sep, row_sep, Pad) =
    rows_padded(elem, col_sep, row_sep, Pad) -> Rows $
    Table.Transpose(Rows)
  ========================================
  0000    | PushUnderscoreVar
  0001    | GetConstant 35: rows_padded
  0003    | GetLocalMove l0
  0005    | GetLocalMove l1
  0007    | GetLocalMove l2
  0009    | GetLocalMove l3
  0011    | CallFunction 4
  0013    | JumpIfFailure 13 -> 18
  0016    | BindLocal l4
  0018    | TakeRight 18 -> 27
  0021    | GetConstant 34: Table.Transpose
  0023    | GetLocalMove l4
  0025    | CallTailFunction 1
  0027    | End
  ========================================
  
  =================1:@fn0=================
  sep > elem
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | SetClosureCaptures
  0003    | CallFunctionLocal l0
  0005    | TakeRight 5 -> 10
  0008    | CallTailFunctionLocal l1
  0010    | End
  ========================================
  
  =================1:@fn1=================
  tuple1(elem)
  ========================================
  0000    | PushUnderscoreVar
  0001    | SetClosureCaptures
  0002    | GetConstant 0: tuple1
  0004    | GetLocalMove l0
  0006    | CallTailFunction 1
  0008    | End
  ========================================
  
  =================1:@fn2=================
  array(elem)
  ========================================
  0000    | PushUnderscoreVar
  0001    | SetClosureCaptures
  0002    | GetConstant 8: array
  0004    | GetLocalMove l0
  0006    | CallTailFunction 1
  0008    | End
  ========================================
  
  =================1:@fn3=================
  array_sep(elem, sep)
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | SetClosureCaptures
  0003    | GetConstant 10: array_sep
  0005    | GetLocalMove l0
  0007    | GetLocalMove l1
  0009    | CallTailFunction 2
  0011    | End
  ========================================
  
  =================1:@fn4=================
  sep > elem
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | SetClosureCaptures
  0003    | CallFunctionLocal l0
  0005    | TakeRight 5 -> 10
  0008    | CallTailFunctionLocal l1
  0010    | End
  ========================================
  
  =================1:@fn5=================
  array_sep(elem, col_sep)
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | SetClosureCaptures
  0003    | GetConstant 10: array_sep
  0005    | GetLocalMove l0
  0007    | GetLocalMove l1
  0009    | CallTailFunction 2
  0011    | End
  ========================================
  
  =================1:@fn6=================
  row_sep > array_sep(elem, col_sep)
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | SetClosureCaptures
  0004    | CallFunctionLocal l0
  0006    | TakeRight 6 -> 17
  0009    | GetConstant 10: array_sep
  0011    | GetLocalMove l1
  0013    | GetLocalMove l2
  0015    | CallTailFunction 2
  0017    | End
  ========================================
  
  =================1:@fn7=================
  _dimensions(elem, col_sep, row_sep)
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | SetClosureCaptures
  0004    | GetConstant 22: _dimensions
  0006    | GetLocalMove l0
  0008    | GetLocalMove l1
  0010    | GetLocalMove l2
  0012    | CallTailFunction 3
  0014    | End
  ========================================
  
  =================2:peek=================
  peek(p) = @input.offset -> Pos & @at(Pos, p)
  ========================================
  0000    | PushUnderscoreVar
  0001    | CallFunctionConstant 1: @input.offset
  0003    | JumpIfFailure 3 -> 8
  0006    | BindLocal l1
  0008    | TakeRight 8 -> 19
  0011    | GetConstant 2: @at
  0013    | GetLocalMove l1
  0015    | GetLocalMove l0
  0017    | CallTailFunction 2
  0019    | End
  ========================================
  
  ================2:unless================
  unless(p, excluded) = excluded ? @fail : p
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionLocal l1
  0003    | ConditionalThen 3 -> 11
  0006    | CallTailFunctionConstant 0: @fail
  0008    | Jump 8 -> 13
  0011    | CallTailFunctionLocal l0
  0013    | End
  ========================================
  
  ===============2:default================
  default(p, D) = p | const(D)
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionLocal l0
  0003    | Or 3 -> 12
  0006    | GetConstant 3: const
  0008    | GetLocalMove l1
  0010    | CallTailFunction 1
  0012    | End
  ========================================
  
  ================2:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ============8:Array.AppendN=============
  Array.AppendN(A, Val, N) = A + ([Val] * N)
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 15
  0005    | GetConstantMutable 0: [_]
  0007    | GetLocalMove l1
  0009    | InsertAtIndex 0
  0011    | GetLocalMove l2
  0013    | RepeatValue
  0014    | Merge
  0015    | End
  ========================================
  
  ===========8:Table.Transpose============
  Table.Transpose(T) = _Table.Transpose(T, [])
  ========================================
  0000    | GetConstant 1: _Table.Transpose
  0002    | GetLocalMove l0
  0004    | PushEmptyArray
  0005    | CallTailFunction 2
  0007    | End
  ========================================
  
  ===========8:_Table.Transpose===========
  _Table.Transpose(T, Acc) =
    _Table.FirstPerRow(T) -> FirstPerRow &
    _Table.RestPerRow(T) -> RestPerRow ?
    _Table.Transpose(RestPerRow, [...Acc, FirstPerRow]) :
    Acc
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | SetInputMark
  0003    | GetConstant 2: _Table.FirstPerRow
  0005    | GetLocal l0
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 14
  0012    | BindLocal l2
  0014    | TakeRight 14 -> 28
  0017    | GetConstant 3: _Table.RestPerRow
  0019    | GetLocalMove l0
  0021    | CallFunction 1
  0023    | JumpIfFailure 23 -> 28
  0026    | BindLocal l3
  0028    | ConditionalThen 28 -> 57
  0031    | GetConstant 1: _Table.Transpose
  0033    | GetLocalMove l3
  0035    | PushEmptyArray
  0036    | JumpIfFailure 36 -> 42
  0039    | GetLocalMove l1
  0041    | Merge
  0042    | JumpIfFailure 42 -> 52
  0045    | GetConstantMutable 4: [_]
  0047    | GetLocalMove l2
  0049    | InsertAtIndex 0
  0051    | Merge
  0052    | CallTailFunction 2
  0054    | Jump 54 -> 59
  0057    | GetLocalMove l1
  0059    | End
  ========================================
  
  ==========8:_Table.FirstPerRow==========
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
  0085    | GetConstant 5: __Table.FirstPerRow
  0087    | GetLocalMove l2
  0089    | GetConstantMutable 6: [_]
  0091    | GetLocalMove l3
  0093    | InsertAtIndex 0
  0095    | CallTailFunction 2
  0097    | End
  ========================================
  
  =========8:__Table.FirstPerRow==========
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
  0086    | GetConstant 5: __Table.FirstPerRow
  0088    | GetLocalMove l3
  0090    | PushEmptyArray
  0091    | JumpIfFailure 91 -> 97
  0094    | GetLocalMove l1
  0096    | Merge
  0097    | JumpIfFailure 97 -> 107
  0100    | GetConstantMutable 7: [_]
  0102    | GetLocalMove l4
  0104    | InsertAtIndex 0
  0106    | Merge
  0107    | CallTailFunction 2
  0109    | Jump 109 -> 114
  0112    | GetLocalMove l1
  0114    | End
  ========================================
  
  ==========8:_Table.RestPerRow===========
  _Table.RestPerRow(T) = __Table.RestPerRow(T, [])
  ========================================
  0000    | GetConstant 8: __Table.RestPerRow
  0002    | GetLocalMove l0
  0004    | PushEmptyArray
  0005    | CallTailFunction 2
  0007    | End
  ========================================
  
  ==========8:__Table.RestPerRow==========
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
  0087    | GetConstant 8: __Table.RestPerRow
  0089    | GetLocalMove l3
  0091    | PushEmptyArray
  0092    | JumpIfFailure 92 -> 98
  0095    | GetLocalMove l1
  0097    | Merge
  0098    | JumpIfFailure 98 -> 108
  0101    | GetConstantMutable 9: [_]
  0103    | GetLocalMove l4
  0105    | InsertAtIndex 0
  0107    | Merge
  0108    | CallTailFunction 2
  0110    | Jump 110 -> 132
  0113    | GetConstant 8: __Table.RestPerRow
  0115    | GetLocalMove l3
  0117    | PushEmptyArray
  0118    | JumpIfFailure 118 -> 124
  0121    | GetLocalMove l1
  0123    | Merge
  0124    | JumpIfFailure 124 -> 130
  0127    | GetConstant 10: [[]]
  0129    | Merge
  0130    | CallTailFunction 2
  0132    | Jump 132 -> 137
  0135    | GetLocalMove l1
  0137    | End
  ========================================
  
  ===============9:Num.Inc================
  Num.Inc(N) = @Add(N, 1)
  ========================================
  0000    | GetConstant 0: @Add
  0002    | GetLocalMove l0
  0004    | PushNumberStringOne
  0005    | CallTailFunction 2
  0007    | End
  ========================================
  
  ===============9:Num.Max================
  Num.Max(A, B) = A -> B.. ? A : B
  ========================================
  0000    | MatchReserve 1
  0002    | SetInputMark
  0003    | GetLocal l0
  0005    | JumpIfFailure 5 -> 30
  0008    | MatchScrutinee r2
  0010    | MatchType r2 num_or_codepoint fail->26
  0015    | MatchBound r2 lo s1 fail->26
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchRelease r2 1
  0030    | ConditionalThen 30 -> 38
  0033    | GetLocalMove l0
  0035    | Jump 35 -> 40
  0038    | GetLocalMove l1
  0040    | End
  ========================================
