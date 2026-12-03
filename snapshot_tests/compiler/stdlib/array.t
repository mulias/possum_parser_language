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
  0001    | PushInteger 1
  0003    | ValidateRepeatPattern
  0004    | JumpIfZero 4 -> 26
  0007    | Swap
  0008    | GetConstant 0: tuple1
  0010    | GetLocal l0
  0012    | CallFunction 1
  0014    | Merge
  0015    | JumpIfFailure 15 -> 44
  0018    | Swap
  0019    | Decrement
  0020    | JumpIfZero 20 -> 26
  0023    | JumpBack 23 -> 7
  0026    | Swap
  0027    | SetInputMark
  0028    | GetConstant 0: tuple1
  0030    | GetLocal l0
  0032    | CallFunction 1
  0034    | JumpIfFailure 34 -> 42
  0037    | PopInputMark
  0038    | Merge
  0039    | JumpBack 39 -> 27
  0042    | ResetInput
  0043    | Drop
  0044    | Swap
  0045    | Drop
  0046    | End
  ========================================
  
  ==============1:array_sep===============
  array_sep(elem, sep) = tuple1(elem) + (tuple1(sep > elem) * 0..)
  ========================================
  0000    | GetConstant 0: tuple1
  0002    | GetLocal l0
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 68
  0009    | PushNull
  0010    | PushInteger 0
  0012    | ValidateRepeatPattern
  0013    | JumpIfZero 13 -> 41
  0016    | Swap
  0017    | GetConstant 0: tuple1
  0019    | GetConstant 2: @fn0
  0021    | CreateClosure 2
  0023    | CaptureLocal l1
  0025    | CaptureLocal l0
  0027    | CallFunction 1
  0029    | Merge
  0030    | JumpIfFailure 30 -> 65
  0033    | Swap
  0034    | Decrement
  0035    | JumpIfZero 35 -> 41
  0038    | JumpBack 38 -> 16
  0041    | Swap
  0042    | SetInputMark
  0043    | GetConstant 0: tuple1
  0045    | GetConstant 2: @fn0
  0047    | CreateClosure 2
  0049    | CaptureLocal l1
  0051    | CaptureLocal l0
  0053    | CallFunction 1
  0055    | JumpIfFailure 55 -> 63
  0058    | PopInputMark
  0059    | Merge
  0060    | JumpBack 60 -> 42
  0063    | ResetInput
  0064    | Drop
  0065    | Swap
  0066    | Drop
  0067    | Merge
  0068    | End
  ========================================
  
  =============1:array_until==============
  array_until(elem, stop) = unless(tuple1(elem), stop) * 1.. < peek(stop)
  ========================================
  0000    | PushNull
  0001    | PushInteger 1
  0003    | ValidateRepeatPattern
  0004    | JumpIfZero 4 -> 32
  0007    | Swap
  0008    | GetConstant 3: unless
  0010    | GetConstant 4: @fn1
  0012    | CreateClosure 1
  0014    | CaptureLocal l0
  0016    | GetLocal l1
  0018    | CallFunction 2
  0020    | Merge
  0021    | JumpIfFailure 21 -> 56
  0024    | Swap
  0025    | Decrement
  0026    | JumpIfZero 26 -> 32
  0029    | JumpBack 29 -> 7
  0032    | Swap
  0033    | SetInputMark
  0034    | GetConstant 3: unless
  0036    | GetConstant 4: @fn1
  0038    | CreateClosure 1
  0040    | CaptureLocal l0
  0042    | GetLocal l1
  0044    | CallFunction 2
  0046    | JumpIfFailure 46 -> 54
  0049    | PopInputMark
  0050    | Merge
  0051    | JumpBack 51 -> 33
  0054    | ResetInput
  0055    | Drop
  0056    | Swap
  0057    | Drop
  0058    | JumpIfFailure 58 -> 68
  0061    | GetConstant 5: peek
  0063    | GetLocalMove l1
  0065    | CallFunction 1
  0067    | TakeLeft
  0068    | End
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
  0008    | JumpIfFailure 8 -> 93
  0011    | PushNull
  0012    | GetLocal l2
  0014    | JumpIfFailure 14 -> 20
  0017    | PushNegInteger -1
  0019    | Merge
  0020    | ValidateRepeatPattern
  0021    | JumpIfZero 21 -> 54
  0024    | Swap
  0025    | SetInputMark
  0026    | GetConstant 0: tuple1
  0028    | GetConstant 15: @fn4
  0030    | CreateClosure 2
  0032    | CaptureLocal l1
  0034    | CaptureLocal l0
  0036    | CallFunction 1
  0038    | JumpIfFailure 38 -> 51
  0041    | PopInputMark
  0042    | Merge
  0043    | Swap
  0044    | Decrement
  0045    | JumpIfZero 45 -> 54
  0048    | JumpBack 48 -> 24
  0051    | ResetInput
  0052    | Drop
  0053    | Swap
  0054    | NegateNumber
  0055    | GetLocal l2
  0057    | JumpIfFailure 57 -> 63
  0060    | PushNegInteger -1
  0062    | Merge
  0063    | Merge
  0064    | JumpIfFailure 64 -> 91
  0067    | MatchScrutinee r3
  0069    | MatchMergeNum r4 r3 - -1 fail->87
  0077    | MatchCmp r4 == l2 fail->87
  0084    | Jump 84 -> 88
  0087    | MatchFail
  0088    | MatchRelease r3 2
  0091    | Drop
  0092    | Merge
  0093    | End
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
  0012    | JumpIfFailure 12 -> 78
  0015    | PushNull
  0016    | PushInteger 0
  0018    | ValidateRepeatPattern
  0019    | JumpIfZero 19 -> 49
  0022    | Swap
  0023    | GetConstant 0: tuple1
  0025    | GetConstant 18: @fn6
  0027    | CreateClosure 3
  0029    | CaptureLocal l2
  0031    | CaptureLocal l0
  0033    | CaptureLocal l1
  0035    | CallFunction 1
  0037    | Merge
  0038    | JumpIfFailure 38 -> 75
  0041    | Swap
  0042    | Decrement
  0043    | JumpIfZero 43 -> 49
  0046    | JumpBack 46 -> 22
  0049    | Swap
  0050    | SetInputMark
  0051    | GetConstant 0: tuple1
  0053    | GetConstant 18: @fn6
  0055    | CreateClosure 3
  0057    | CaptureLocal l2
  0059    | CaptureLocal l0
  0061    | CaptureLocal l1
  0063    | CallFunction 1
  0065    | JumpIfFailure 65 -> 73
  0068    | PopInputMark
  0069    | Merge
  0070    | JumpBack 70 -> 50
  0073    | ResetInput
  0074    | Drop
  0075    | Swap
  0076    | Drop
  0077    | Merge
  0078    | End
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
  0059    | TakeRight 59 -> 85
  0062    | GetConstant 20: _rows_padded
  0064    | GetLocalMove l0
  0066    | GetLocalMove l1
  0068    | GetLocalMove l2
  0070    | GetLocalMove l3
  0072    | PushInteger 1
  0074    | GetLocalMove l4
  0076    | GetConstantMutable 21: [_]
  0078    | GetLocalMove l5
  0080    | InsertAtIndex 0
  0082    | PushEmptyArray
  0083    | CallTailFunction 8
  0085    | End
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
  0057    | Jump 57 -> 169
  0060    | SetInputMark
  0061    | CallFunctionLocal l2
  0063    | TakeRight 63 -> 68
  0066    | CallFunctionLocal l0
  0068    | JumpIfFailure 68 -> 73
  0071    | BindLocal l9
  0073    | ConditionalThen 73 -> 133
  0076    | GetConstant 20: _rows_padded
  0078    | GetLocalMove l0
  0080    | GetLocalMove l1
  0082    | GetLocalMove l2
  0084    | GetLocal l3
  0086    | PushInteger 1
  0088    | GetLocal l5
  0090    | GetConstantMutable 29: [_]
  0092    | GetLocalMove l9
  0094    | InsertAtIndex 0
  0096    | PushEmptyArray
  0097    | JumpIfFailure 97 -> 103
  0100    | GetLocalMove l7
  0102    | Merge
  0103    | JumpIfFailure 103 -> 128
  0106    | GetConstantMutable 30: [_]
  0108    | GetConstant 31: Array.AppendN
  0110    | GetLocalMove l6
  0112    | GetLocalMove l3
  0114    | GetLocalMove l5
  0116    | JumpIfFailure 116 -> 123
  0119    | GetLocalMove l4
  0121    | NegateNumber
  0122    | Merge
  0123    | CallFunction 3
  0125    | InsertAtIndex 0
  0127    | Merge
  0128    | CallTailFunction 8
  0130    | Jump 130 -> 169
  0133    | GetConstant 26: const
  0135    | PushEmptyArray
  0136    | JumpIfFailure 136 -> 142
  0139    | GetLocalMove l7
  0141    | Merge
  0142    | JumpIfFailure 142 -> 167
  0145    | GetConstantMutable 32: [_]
  0147    | GetConstant 31: Array.AppendN
  0149    | GetLocalMove l6
  0151    | GetLocalMove l3
  0153    | GetLocalMove l5
  0155    | JumpIfFailure 155 -> 162
  0158    | GetLocalMove l4
  0160    | NegateNumber
  0161    | Merge
  0162    | CallFunction 3
  0164    | InsertAtIndex 0
  0166    | Merge
  0167    | CallTailFunction 1
  0169    | End
  ========================================
  
  =============1:_dimensions==============
  _dimensions(elem, col_sep, row_sep) =
    elem > __dimensions(elem, col_sep, row_sep, $1, $1, $0)
  ========================================
  0000    | CallFunctionLocal l0
  0002    | TakeRight 2 -> 21
  0005    | GetConstant 23: __dimensions
  0007    | GetLocalMove l0
  0009    | GetLocalMove l1
  0011    | GetLocalMove l2
  0013    | PushInteger 1
  0015    | PushInteger 1
  0017    | PushInteger 0
  0019    | CallTailFunction 6
  0021    | End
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
  0031    | Jump 31 -> 94
  0034    | SetInputMark
  0035    | CallFunctionLocal l2
  0037    | TakeRight 37 -> 42
  0040    | CallFunctionLocal l0
  0042    | ConditionalThen 42 -> 74
  0045    | GetConstant 23: __dimensions
  0047    | GetLocalMove l0
  0049    | GetLocalMove l1
  0051    | GetLocalMove l2
  0053    | PushInteger 1
  0055    | GetConstant 24: Num.Inc
  0057    | GetLocalMove l4
  0059    | CallFunction 1
  0061    | GetConstant 25: Num.Max
  0063    | GetLocalMove l3
  0065    | GetLocalMove l5
  0067    | CallFunction 2
  0069    | CallTailFunction 6
  0071    | Jump 71 -> 94
  0074    | GetConstant 26: const
  0076    | GetConstantMutable 27: [_, _]
  0078    | GetConstant 25: Num.Max
  0080    | GetLocalMove l3
  0082    | GetLocalMove l5
  0084    | CallFunction 2
  0086    | InsertAtIndex 0
  0088    | GetLocalMove l4
  0090    | InsertAtIndex 1
  0092    | CallTailFunction 1
  0094    | End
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
  0004    | PushInteger 1
  0006    | CallTailFunction 2
  0008    | End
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
