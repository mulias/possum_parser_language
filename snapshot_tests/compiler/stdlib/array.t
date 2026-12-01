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
  0000    | PushVar Elem
  0002    | CallFunctionLocal l0
  0004    | JumpIfFailure 4 -> 9
  0007    | BindLocal l1
  0009    | TakeRight 9 -> 18
  0012    | GetConstantMutable 1: [_]
  0014    | GetLocalMove l1
  0016    | InsertAtIndex 0
  0018    | End
  ========================================
  
  ================1:tuple2================
  tuple2(elem1, elem2) = elem1 -> E1 & elem2 -> E2 $ [E1, E2]
  ========================================
  0000    | PushVar E1
  0002    | PushVar E2
  0004    | CallFunctionLocal l0
  0006    | JumpIfFailure 6 -> 11
  0009    | BindLocal l2
  0011    | TakeRight 11 -> 34
  0014    | CallFunctionLocal l1
  0016    | JumpIfFailure 16 -> 21
  0019    | BindLocal l3
  0021    | TakeRight 21 -> 34
  0024    | GetConstantMutable 11: [_, _]
  0026    | GetLocalMove l2
  0028    | InsertAtIndex 0
  0030    | GetLocalMove l3
  0032    | InsertAtIndex 1
  0034    | End
  ========================================
  
  ==============1:tuple2_sep==============
  tuple2_sep(elem1, sep, elem2) = elem1 -> E1 & sep & elem2 -> E2 $ [E1, E2]
  ========================================
  0000    | PushVar E1
  0002    | PushVar E2
  0004    | CallFunctionLocal l0
  0006    | JumpIfFailure 6 -> 11
  0009    | BindLocal l3
  0011    | TakeRight 11 -> 16
  0014    | CallFunctionLocal l1
  0016    | TakeRight 16 -> 39
  0019    | CallFunctionLocal l2
  0021    | JumpIfFailure 21 -> 26
  0024    | BindLocal l4
  0026    | TakeRight 26 -> 39
  0029    | GetConstantMutable 12: [_, _]
  0031    | GetLocalMove l3
  0033    | InsertAtIndex 0
  0035    | GetLocalMove l4
  0037    | InsertAtIndex 1
  0039    | End
  ========================================
  
  ================1:tuple3================
  tuple3(elem1, elem2, elem3) =
    elem1 -> E1 &
    elem2 -> E2 &
    elem3 -> E3 $
    [E1, E2, E3]
  ========================================
  0000    | PushVar E1
  0002    | PushVar E2
  0004    | PushVar E3
  0006    | CallFunctionLocal l0
  0008    | JumpIfFailure 8 -> 13
  0011    | BindLocal l3
  0013    | TakeRight 13 -> 23
  0016    | CallFunctionLocal l1
  0018    | JumpIfFailure 18 -> 23
  0021    | BindLocal l4
  0023    | TakeRight 23 -> 50
  0026    | CallFunctionLocal l2
  0028    | JumpIfFailure 28 -> 33
  0031    | BindLocal l5
  0033    | TakeRight 33 -> 50
  0036    | GetConstantMutable 13: [_, _, _]
  0038    | GetLocalMove l3
  0040    | InsertAtIndex 0
  0042    | GetLocalMove l4
  0044    | InsertAtIndex 1
  0046    | GetLocalMove l5
  0048    | InsertAtIndex 2
  0050    | End
  ========================================
  
  ==============1:tuple3_sep==============
  tuple3_sep(elem1, sep1, elem2, sep2, elem3) =
    elem1 -> E1 & sep1 &
    elem2 -> E2 & sep2 &
    elem3 -> E3 $
    [E1, E2, E3]
  ========================================
  0000    | PushVar E1
  0002    | PushVar E2
  0004    | PushVar E3
  0006    | CallFunctionLocal l0
  0008    | JumpIfFailure 8 -> 13
  0011    | BindLocal l5
  0013    | TakeRight 13 -> 18
  0016    | CallFunctionLocal l1
  0018    | TakeRight 18 -> 28
  0021    | CallFunctionLocal l2
  0023    | JumpIfFailure 23 -> 28
  0026    | BindLocal l6
  0028    | TakeRight 28 -> 33
  0031    | CallFunctionLocal l3
  0033    | TakeRight 33 -> 60
  0036    | CallFunctionLocal l4
  0038    | JumpIfFailure 38 -> 43
  0041    | BindLocal l7
  0043    | TakeRight 43 -> 60
  0046    | GetConstantMutable 14: [_, _, _]
  0048    | GetLocalMove l5
  0050    | InsertAtIndex 0
  0052    | GetLocalMove l6
  0054    | InsertAtIndex 1
  0056    | GetLocalMove l7
  0058    | InsertAtIndex 2
  0060    | End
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
  0000    | GetConstant 0: tuple1
  0002    | GetLocal l0
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 91
  0009    | PushNull
  0010    | GetLocal l2
  0012    | JumpIfFailure 12 -> 18
  0015    | PushNegInteger -1
  0017    | Merge
  0018    | ValidateRepeatPattern
  0019    | JumpIfZero 19 -> 52
  0022    | Swap
  0023    | SetInputMark
  0024    | GetConstant 0: tuple1
  0026    | GetConstant 15: @fn4
  0028    | CreateClosure 2
  0030    | CaptureLocal l1
  0032    | CaptureLocal l0
  0034    | CallFunction 1
  0036    | JumpIfFailure 36 -> 49
  0039    | PopInputMark
  0040    | Merge
  0041    | Swap
  0042    | Decrement
  0043    | JumpIfZero 43 -> 52
  0046    | JumpBack 46 -> 22
  0049    | ResetInput
  0050    | Drop
  0051    | Swap
  0052    | NegateNumber
  0053    | GetLocal l2
  0055    | JumpIfFailure 55 -> 61
  0058    | PushNegInteger -1
  0060    | Merge
  0061    | Merge
  0062    | JumpIfFailure 62 -> 89
  0065    | MatchWindowEnter 2
  0067    | MatchScrutinee r0
  0069    | MatchMergeNum r1 r0 - -1 fail->87
  0077    | MatchCmp r1 == l2 fail->87
  0084    | Jump 84 -> 88
  0087    | MatchFail
  0088    | MatchWindowExit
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
  0000    | PushVar2 MaxRowLen
  0003    | PushVar2 First
  0006    | GetConstant 5: peek
  0008    | GetConstant 19: @fn7
  0010    | CreateClosure 3
  0012    | CaptureLocal l0
  0014    | CaptureLocal l1
  0016    | CaptureLocal l2
  0018    | CallFunction 1
  0020    | JumpIfFailure 20 -> 51
  0023    | MatchWindowEnter 2
  0025    | MatchScrutinee r0
  0027    | MatchType r0 array fail->49
  0032    | MatchCount r0 ==2 fail->49
  0038    | MatchElem r1 r0[0]
  0043    | MatchBind l4 r1
  0046    | Jump 46 -> 50
  0049    | MatchFail
  0050    | MatchWindowExit
  0051    | TakeRight 51 -> 61
  0054    | CallFunctionLocal l0
  0056    | JumpIfFailure 56 -> 61
  0059    | BindLocal l5
  0061    | TakeRight 61 -> 87
  0064    | GetConstant 20: _rows_padded
  0066    | GetLocalMove l0
  0068    | GetLocalMove l1
  0070    | GetLocalMove l2
  0072    | GetLocalMove l3
  0074    | PushInteger 1
  0076    | GetLocalMove l4
  0078    | GetConstantMutable 21: [_]
  0080    | GetLocalMove l5
  0082    | InsertAtIndex 0
  0084    | PushEmptyArray
  0085    | CallTailFunction 8
  0087    | End
  ========================================
  
  =============1:_rows_padded=============
  _rows_padded(elem, col_sep, row_sep, Pad, RowLen, MaxRowLen, AccRow, AccRows) =
    col_sep > elem -> Elem ?
    _rows_padded(elem, col_sep, row_sep, Pad, Num.Inc(RowLen), MaxRowLen, [...AccRow, Elem], AccRows) :
    row_sep > elem -> NextRow ?
    _rows_padded(elem, col_sep, row_sep, Pad, $1, MaxRowLen, [NextRow], [...AccRows, Array.AppendN(AccRow, Pad, MaxRowLen - RowLen)]) :
    const([...AccRows, Array.AppendN(AccRow, Pad, MaxRowLen - RowLen)])
  ========================================
  0000    | PushVar Elem
  0002    | PushVar2 NextRow
  0005    | SetInputMark
  0006    | CallFunctionLocal l1
  0008    | TakeRight 8 -> 13
  0011    | CallFunctionLocal l0
  0013    | JumpIfFailure 13 -> 18
  0016    | BindLocal l8
  0018    | ConditionalThen 18 -> 63
  0021    | GetConstant 20: _rows_padded
  0023    | GetLocalMove l0
  0025    | GetLocalMove l1
  0027    | GetLocalMove l2
  0029    | GetLocalMove l3
  0031    | GetConstant 24: Num.Inc
  0033    | GetLocalMove l4
  0035    | CallFunction 1
  0037    | GetLocalMove l5
  0039    | PushEmptyArray
  0040    | JumpIfFailure 40 -> 46
  0043    | GetLocalMove l6
  0045    | Merge
  0046    | JumpIfFailure 46 -> 56
  0049    | GetConstantMutable 28: [_]
  0051    | GetLocalMove l8
  0053    | InsertAtIndex 0
  0055    | Merge
  0056    | GetLocalMove l7
  0058    | CallTailFunction 8
  0060    | Jump 60 -> 172
  0063    | SetInputMark
  0064    | CallFunctionLocal l2
  0066    | TakeRight 66 -> 71
  0069    | CallFunctionLocal l0
  0071    | JumpIfFailure 71 -> 76
  0074    | BindLocal l9
  0076    | ConditionalThen 76 -> 136
  0079    | GetConstant 20: _rows_padded
  0081    | GetLocalMove l0
  0083    | GetLocalMove l1
  0085    | GetLocalMove l2
  0087    | GetLocal l3
  0089    | PushInteger 1
  0091    | GetLocal l5
  0093    | GetConstantMutable 29: [_]
  0095    | GetLocalMove l9
  0097    | InsertAtIndex 0
  0099    | PushEmptyArray
  0100    | JumpIfFailure 100 -> 106
  0103    | GetLocalMove l7
  0105    | Merge
  0106    | JumpIfFailure 106 -> 131
  0109    | GetConstantMutable 30: [_]
  0111    | GetConstant 31: Array.AppendN
  0113    | GetLocalMove l6
  0115    | GetLocalMove l3
  0117    | GetLocalMove l5
  0119    | JumpIfFailure 119 -> 126
  0122    | GetLocalMove l4
  0124    | NegateNumber
  0125    | Merge
  0126    | CallFunction 3
  0128    | InsertAtIndex 0
  0130    | Merge
  0131    | CallTailFunction 8
  0133    | Jump 133 -> 172
  0136    | GetConstant 26: const
  0138    | PushEmptyArray
  0139    | JumpIfFailure 139 -> 145
  0142    | GetLocalMove l7
  0144    | Merge
  0145    | JumpIfFailure 145 -> 170
  0148    | GetConstantMutable 32: [_]
  0150    | GetConstant 31: Array.AppendN
  0152    | GetLocalMove l6
  0154    | GetLocalMove l3
  0156    | GetLocalMove l5
  0158    | JumpIfFailure 158 -> 165
  0161    | GetLocalMove l4
  0163    | NegateNumber
  0164    | Merge
  0165    | CallFunction 3
  0167    | InsertAtIndex 0
  0169    | Merge
  0170    | CallTailFunction 1
  0172    | End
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
  0000    | PushVar2 Rows
  0003    | GetConstant 33: rows
  0005    | GetLocalMove l0
  0007    | GetLocalMove l1
  0009    | GetLocalMove l2
  0011    | CallFunction 3
  0013    | JumpIfFailure 13 -> 18
  0016    | BindLocal l3
  0018    | TakeRight 18 -> 27
  0021    | GetConstant 34: Table.Transpose
  0023    | GetLocalMove l3
  0025    | CallTailFunction 1
  0027    | End
  ========================================
  
  ===============1:columns================
  columns(elem, col_sep, row_sep) =
    rows(elem, col_sep, row_sep) -> Rows $
    Table.Transpose(Rows)
  ========================================
  0000    | PushVar2 Rows
  0003    | GetConstant 33: rows
  0005    | GetLocalMove l0
  0007    | GetLocalMove l1
  0009    | GetLocalMove l2
  0011    | CallFunction 3
  0013    | JumpIfFailure 13 -> 18
  0016    | BindLocal l3
  0018    | TakeRight 18 -> 27
  0021    | GetConstant 34: Table.Transpose
  0023    | GetLocalMove l3
  0025    | CallTailFunction 1
  0027    | End
  ========================================
  
  ============1:columns_padded============
  columns_padded(elem, col_sep, row_sep, Pad) =
    rows_padded(elem, col_sep, row_sep, Pad) -> Rows $
    Table.Transpose(Rows)
  ========================================
  0000    | PushVar2 Rows
  0003    | GetConstant 35: rows_padded
  0005    | GetLocalMove l0
  0007    | GetLocalMove l1
  0009    | GetLocalMove l2
  0011    | GetLocalMove l3
  0013    | CallFunction 4
  0015    | JumpIfFailure 15 -> 20
  0018    | BindLocal l4
  0020    | TakeRight 20 -> 29
  0023    | GetConstant 34: Table.Transpose
  0025    | GetLocalMove l4
  0027    | CallTailFunction 1
  0029    | End
  ========================================
  
  ============1:columns_padded============
  columns_padded(elem, col_sep, row_sep, Pad) =
    rows_padded(elem, col_sep, row_sep, Pad) -> Rows $
    Table.Transpose(Rows)
  ========================================
  0000    | PushVar2 Rows
  0003    | GetConstant 35: rows_padded
  0005    | GetLocalMove l0
  0007    | GetLocalMove l1
  0009    | GetLocalMove l2
  0011    | GetLocalMove l3
  0013    | CallFunction 4
  0015    | JumpIfFailure 15 -> 20
  0018    | BindLocal l4
  0020    | TakeRight 20 -> 29
  0023    | GetConstant 34: Table.Transpose
  0025    | GetLocalMove l4
  0027    | CallTailFunction 1
  0029    | End
  ========================================
  
  =================1:@fn0=================
  sep > elem
  ========================================
  0000    | PushVar sep
  0002    | PushVar elem
  0004    | SetClosureCaptures
  0005    | CallFunctionLocal l0
  0007    | TakeRight 7 -> 12
  0010    | CallTailFunctionLocal l1
  0012    | End
  ========================================
  
  =================1:@fn1=================
  tuple1(elem)
  ========================================
  0000    | PushVar elem
  0002    | SetClosureCaptures
  0003    | GetConstant 0: tuple1
  0005    | GetLocalMove l0
  0007    | CallTailFunction 1
  0009    | End
  ========================================
  
  =================1:@fn2=================
  array(elem)
  ========================================
  0000    | PushVar elem
  0002    | SetClosureCaptures
  0003    | GetConstant 8: array
  0005    | GetLocalMove l0
  0007    | CallTailFunction 1
  0009    | End
  ========================================
  
  =================1:@fn3=================
  array_sep(elem, sep)
  ========================================
  0000    | PushVar elem
  0002    | PushVar sep
  0004    | SetClosureCaptures
  0005    | GetConstant 10: array_sep
  0007    | GetLocalMove l0
  0009    | GetLocalMove l1
  0011    | CallTailFunction 2
  0013    | End
  ========================================
  
  =================1:@fn4=================
  sep > elem
  ========================================
  0000    | PushVar sep
  0002    | PushVar elem
  0004    | SetClosureCaptures
  0005    | CallFunctionLocal l0
  0007    | TakeRight 7 -> 12
  0010    | CallTailFunctionLocal l1
  0012    | End
  ========================================
  
  =================1:@fn5=================
  array_sep(elem, col_sep)
  ========================================
  0000    | PushVar elem
  0002    | PushVar col_sep
  0004    | SetClosureCaptures
  0005    | GetConstant 10: array_sep
  0007    | GetLocalMove l0
  0009    | GetLocalMove l1
  0011    | CallTailFunction 2
  0013    | End
  ========================================
  
  =================1:@fn6=================
  row_sep > array_sep(elem, col_sep)
  ========================================
  0000    | PushVar row_sep
  0002    | PushVar elem
  0004    | PushVar col_sep
  0006    | SetClosureCaptures
  0007    | CallFunctionLocal l0
  0009    | TakeRight 9 -> 20
  0012    | GetConstant 10: array_sep
  0014    | GetLocalMove l1
  0016    | GetLocalMove l2
  0018    | CallTailFunction 2
  0020    | End
  ========================================
  
  =================1:@fn7=================
  _dimensions(elem, col_sep, row_sep)
  ========================================
  0000    | PushVar elem
  0002    | PushVar col_sep
  0004    | PushVar row_sep
  0006    | SetClosureCaptures
  0007    | GetConstant 22: _dimensions
  0009    | GetLocalMove l0
  0011    | GetLocalMove l1
  0013    | GetLocalMove l2
  0015    | CallTailFunction 3
  0017    | End
  ========================================
  
  =================2:peek=================
  peek(p) = @input.offset -> Pos & @at(Pos, p)
  ========================================
  0000    | PushVar Pos
  0002    | CallFunctionConstant 1: @input.offset
  0004    | JumpIfFailure 4 -> 9
  0007    | BindLocal l1
  0009    | TakeRight 9 -> 20
  0012    | GetConstant 2: @at
  0014    | GetLocalMove l1
  0016    | GetLocalMove l0
  0018    | CallTailFunction 2
  0020    | End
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
  0000    | PushVar2 FirstPerRow
  0003    | PushVar2 RestPerRow
  0006    | SetInputMark
  0007    | GetConstant 2: _Table.FirstPerRow
  0009    | GetLocal l0
  0011    | CallFunction 1
  0013    | JumpIfFailure 13 -> 18
  0016    | BindLocal l2
  0018    | TakeRight 18 -> 32
  0021    | GetConstant 3: _Table.RestPerRow
  0023    | GetLocalMove l0
  0025    | CallFunction 1
  0027    | JumpIfFailure 27 -> 32
  0030    | BindLocal l3
  0032    | ConditionalThen 32 -> 61
  0035    | GetConstant 1: _Table.Transpose
  0037    | GetLocalMove l3
  0039    | PushEmptyArray
  0040    | JumpIfFailure 40 -> 46
  0043    | GetLocalMove l1
  0045    | Merge
  0046    | JumpIfFailure 46 -> 56
  0049    | GetConstantMutable 4: [_]
  0051    | GetLocalMove l2
  0053    | InsertAtIndex 0
  0055    | Merge
  0056    | CallTailFunction 2
  0058    | Jump 58 -> 63
  0061    | GetLocalMove l1
  0063    | End
  ========================================
  
  ==========8:_Table.FirstPerRow==========
  _Table.FirstPerRow(T) =
    T -> [Row, ...Rest] & Row -> [VeryFirst, ..._] &
    __Table.FirstPerRow(Rest, [VeryFirst])
  ========================================
  0000    | PushVar2 Row
  0003    | PushVar2 Rest
  0006    | PushVar2 VeryFirst
  0009    | GetLocalMove l0
  0011    | JumpIfFailure 11 -> 50
  0014    | MatchWindowEnter 3
  0016    | MatchScrutinee r0
  0018    | MatchType r0 array fail->48
  0023    | MatchCount r0 >=1 fail->48
  0029    | MatchElem r1 r0[0]
  0034    | MatchBind l1 r1
  0037    | MatchSlice r2 r0[1..^0]
  0042    | MatchBind l2 r2
  0045    | Jump 45 -> 49
  0048    | MatchFail
  0049    | MatchWindowExit
  0050    | TakeRight 50 -> 86
  0053    | GetLocalMove l1
  0055    | JumpIfFailure 55 -> 86
  0058    | MatchWindowEnter 2
  0060    | MatchScrutinee r0
  0062    | MatchType r0 array fail->84
  0067    | MatchCount r0 >=1 fail->84
  0073    | MatchElem r1 r0[0]
  0078    | MatchBind l3 r1
  0081    | Jump 81 -> 85
  0084    | MatchFail
  0085    | MatchWindowExit
  0086    | TakeRight 86 -> 101
  0089    | GetConstant 5: __Table.FirstPerRow
  0091    | GetLocalMove l2
  0093    | GetConstantMutable 6: [_]
  0095    | GetLocalMove l3
  0097    | InsertAtIndex 0
  0099    | CallTailFunction 2
  0101    | End
  ========================================
  
  =========8:__Table.FirstPerRow==========
  __Table.FirstPerRow(T, Acc) =
    T -> [Row, ...Rest] & Row -> [First, ..._] ?
    __Table.FirstPerRow(Rest, [...Acc, First]) :
    Acc
  ========================================
  0000    | PushVar2 Row
  0003    | PushVar2 Rest
  0006    | PushVar2 First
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
  0090    | GetConstant 5: __Table.FirstPerRow
  0092    | GetLocalMove l3
  0094    | PushEmptyArray
  0095    | JumpIfFailure 95 -> 101
  0098    | GetLocalMove l1
  0100    | Merge
  0101    | JumpIfFailure 101 -> 111
  0104    | GetConstantMutable 7: [_]
  0106    | GetLocalMove l4
  0108    | InsertAtIndex 0
  0110    | Merge
  0111    | CallTailFunction 2
  0113    | Jump 113 -> 118
  0116    | GetLocalMove l1
  0118    | End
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
  0000    | PushVar2 Row
  0003    | PushVar2 Rest
  0006    | PushVar2 RowRest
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
  0051    | ConditionalThen 51 -> 139
  0054    | SetInputMark
  0055    | GetLocalMove l2
  0057    | JumpIfFailure 57 -> 88
  0060    | MatchWindowEnter 2
  0062    | MatchScrutinee r0
  0064    | MatchType r0 array fail->86
  0069    | MatchCount r0 >=1 fail->86
  0075    | MatchSlice r1 r0[1..^0]
  0080    | MatchBind l4 r1
  0083    | Jump 83 -> 87
  0086    | MatchFail
  0087    | MatchWindowExit
  0088    | ConditionalThen 88 -> 117
  0091    | GetConstant 8: __Table.RestPerRow
  0093    | GetLocalMove l3
  0095    | PushEmptyArray
  0096    | JumpIfFailure 96 -> 102
  0099    | GetLocalMove l1
  0101    | Merge
  0102    | JumpIfFailure 102 -> 112
  0105    | GetConstantMutable 9: [_]
  0107    | GetLocalMove l4
  0109    | InsertAtIndex 0
  0111    | Merge
  0112    | CallTailFunction 2
  0114    | Jump 114 -> 136
  0117    | GetConstant 8: __Table.RestPerRow
  0119    | GetLocalMove l3
  0121    | PushEmptyArray
  0122    | JumpIfFailure 122 -> 128
  0125    | GetLocalMove l1
  0127    | Merge
  0128    | JumpIfFailure 128 -> 134
  0131    | GetConstant 10: [[]]
  0133    | Merge
  0134    | CallTailFunction 2
  0136    | Jump 136 -> 141
  0139    | GetLocalMove l1
  0141    | End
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
  0000    | SetInputMark
  0001    | GetLocal l0
  0003    | JumpIfFailure 3 -> 28
  0006    | MatchWindowEnter 1
  0008    | MatchScrutinee r0
  0010    | MatchType r0 num_or_codepoint fail->26
  0015    | MatchBound r0 lo s1 fail->26
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchWindowExit
  0028    | ConditionalThen 28 -> 36
  0031    | GetLocalMove l0
  0033    | Jump 33 -> 38
  0036    | GetLocalMove l1
  0038    | End
  ========================================
