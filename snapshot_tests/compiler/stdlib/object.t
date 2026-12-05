  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/object.possum -i '' --no-stdlib
  
  ================0:@fail=================
  0000    | PushFail
  0001    | End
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
  
  ================1:object================
  object(key, value) = pair(key, value) * 1..
  ========================================
  0000    | PushNull
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 27
  0006    | Swap
  0007    | GetConstant 0: pair
  0009    | GetLocal l0
  0011    | GetLocal l1
  0013    | CallFunction 2
  0015    | Merge
  0016    | JumpIfFailure 16 -> 47
  0019    | Swap
  0020    | Decrement
  0021    | JumpIfZero 21 -> 27
  0024    | JumpBack 24 -> 6
  0027    | Swap
  0028    | SetInputMark
  0029    | GetConstant 0: pair
  0031    | GetLocal l0
  0033    | GetLocal l1
  0035    | CallFunction 2
  0037    | JumpIfFailure 37 -> 45
  0040    | PopInputMark
  0041    | Merge
  0042    | JumpBack 42 -> 28
  0045    | ResetInput
  0046    | Drop
  0047    | Swap
  0048    | Drop
  0049    | End
  ========================================
  
  ==============1:object_sep==============
  object_sep(key, kv_sep, value, sep) =
    pair_sep(key, kv_sep, value) +
    ((sep > pair_sep(key, kv_sep, value)) * 0..)
  ========================================
  0000    | GetConstant 2: pair_sep
  0002    | GetLocal l0
  0004    | GetLocal l1
  0006    | GetLocal l2
  0008    | CallFunction 3
  0010    | JumpIfFailure 10 -> 77
  0013    | PushNull
  0014    | PushNumberStringZero
  0015    | ValidateRepeatPattern
  0016    | JumpIfZero 16 -> 47
  0019    | Swap
  0020    | CallFunctionLocal l3
  0022    | TakeRight 22 -> 35
  0025    | GetConstant 2: pair_sep
  0027    | GetLocal l0
  0029    | GetLocal l1
  0031    | GetLocal l2
  0033    | CallFunction 3
  0035    | Merge
  0036    | JumpIfFailure 36 -> 74
  0039    | Swap
  0040    | Decrement
  0041    | JumpIfZero 41 -> 47
  0044    | JumpBack 44 -> 19
  0047    | Swap
  0048    | SetInputMark
  0049    | CallFunctionLocal l3
  0051    | TakeRight 51 -> 64
  0054    | GetConstant 2: pair_sep
  0056    | GetLocal l0
  0058    | GetLocal l1
  0060    | GetLocal l2
  0062    | CallFunction 3
  0064    | JumpIfFailure 64 -> 72
  0067    | PopInputMark
  0068    | Merge
  0069    | JumpBack 69 -> 48
  0072    | ResetInput
  0073    | Drop
  0074    | Swap
  0075    | Drop
  0076    | Merge
  0077    | End
  ========================================
  
  =============1:object_until=============
  object_until(key, value, stop) =
    unless(pair(key, value), stop) * 1.. < peek(stop)
  ========================================
  0000    | PushNull
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 33
  0006    | Swap
  0007    | GetConstant 4: unless
  0009    | GetConstant 5: @fn0
  0011    | CreateClosure 2
  0013    | CaptureLocal l0
  0015    | CaptureLocal l1
  0017    | GetLocal l2
  0019    | CallFunction 2
  0021    | Merge
  0022    | JumpIfFailure 22 -> 59
  0025    | Swap
  0026    | Decrement
  0027    | JumpIfZero 27 -> 33
  0030    | JumpBack 30 -> 6
  0033    | Swap
  0034    | SetInputMark
  0035    | GetConstant 4: unless
  0037    | GetConstant 5: @fn0
  0039    | CreateClosure 2
  0041    | CaptureLocal l0
  0043    | CaptureLocal l1
  0045    | GetLocal l2
  0047    | CallFunction 2
  0049    | JumpIfFailure 49 -> 57
  0052    | PopInputMark
  0053    | Merge
  0054    | JumpBack 54 -> 34
  0057    | ResetInput
  0058    | Drop
  0059    | Swap
  0060    | Drop
  0061    | JumpIfFailure 61 -> 71
  0064    | GetConstant 6: peek
  0066    | GetLocalMove l2
  0068    | CallFunction 1
  0070    | TakeLeft
  0071    | End
  ========================================
  
  =============1:maybe_object=============
  maybe_object(key, value) = default(object(key, value), {})
  ========================================
  0000    | GetConstant 7: default
  0002    | GetConstant 8: @fn1
  0004    | CreateClosure 2
  0006    | CaptureLocal l0
  0008    | CaptureLocal l1
  0010    | PushEmptyObject
  0011    | CallTailFunction 2
  0013    | End
  ========================================
  
  ===========1:maybe_object_sep===========
  maybe_object_sep(key, pair_sep, value, sep) =
    default(object_sep(key, pair_sep, value, sep), {})
  ========================================
  0000    | GetConstant 7: default
  0002    | GetConstant 10: @fn2
  0004    | CreateClosure 4
  0006    | CaptureLocal l0
  0008    | CaptureLocal l1
  0010    | CaptureLocal l2
  0012    | CaptureLocal l3
  0014    | PushEmptyObject
  0015    | CallTailFunction 2
  0017    | End
  ========================================
  
  =================1:pair=================
  pair(key, value) = key -> K & value -> V $ {K: V}
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | CallFunctionLocal l0
  0004    | JumpIfFailure 4 -> 9
  0007    | BindLocal l2
  0009    | TakeRight 9 -> 30
  0012    | CallFunctionLocal l1
  0014    | JumpIfFailure 14 -> 19
  0017    | BindLocal l3
  0019    | TakeRight 19 -> 30
  0022    | GetConstantMutable 1: {_0_}
  0024    | GetLocalMove l2
  0026    | GetLocalMove l3
  0028    | InsertKeyVal 0
  0030    | End
  ========================================
  
  ===============1:pair_sep===============
  pair_sep(key, sep, value) = key -> K & sep & value -> V $ {K: V}
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | CallFunctionLocal l0
  0004    | JumpIfFailure 4 -> 9
  0007    | BindLocal l3
  0009    | TakeRight 9 -> 14
  0012    | CallFunctionLocal l1
  0014    | TakeRight 14 -> 35
  0017    | CallFunctionLocal l2
  0019    | JumpIfFailure 19 -> 24
  0022    | BindLocal l4
  0024    | TakeRight 24 -> 35
  0027    | GetConstantMutable 3: {_0_}
  0029    | GetLocalMove l3
  0031    | GetLocalMove l4
  0033    | InsertKeyVal 0
  0035    | End
  ========================================
  
  ===============1:record1================
  record1(Key, value) = value -> Value $ {Key: Value}
  ========================================
  0000    | PushUnderscoreVar
  0001    | CallFunctionLocal l1
  0003    | JumpIfFailure 3 -> 8
  0006    | BindLocal l2
  0008    | TakeRight 8 -> 19
  0011    | GetConstantMutable 12: {_0_}
  0013    | GetLocalMove l0
  0015    | GetLocalMove l2
  0017    | InsertKeyVal 0
  0019    | End
  ========================================
  
  ===============1:record2================
  record2(Key1, value1, Key2, value2) =
    value1 -> V1 &
    value2 -> V2 $
    {Key1: V1, Key2: V2}
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | CallFunctionLocal l1
  0004    | JumpIfFailure 4 -> 9
  0007    | BindLocal l4
  0009    | TakeRight 9 -> 36
  0012    | CallFunctionLocal l3
  0014    | JumpIfFailure 14 -> 19
  0017    | BindLocal l5
  0019    | TakeRight 19 -> 36
  0022    | GetConstantMutable 13: {_0_, _1_}
  0024    | GetLocalMove l0
  0026    | GetLocalMove l4
  0028    | InsertKeyVal 0
  0030    | GetLocalMove l2
  0032    | GetLocalMove l5
  0034    | InsertKeyVal 1
  0036    | End
  ========================================
  
  =============1:record2_sep==============
  record2_sep(Key1, value1, sep, Key2, value2) =
    value1 -> V1 & sep &
    value2 -> V2 $
    {Key1: V1, Key2: V2}
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | CallFunctionLocal l1
  0004    | JumpIfFailure 4 -> 9
  0007    | BindLocal l5
  0009    | TakeRight 9 -> 14
  0012    | CallFunctionLocal l2
  0014    | TakeRight 14 -> 41
  0017    | CallFunctionLocal l4
  0019    | JumpIfFailure 19 -> 24
  0022    | BindLocal l6
  0024    | TakeRight 24 -> 41
  0027    | GetConstantMutable 14: {_0_, _1_}
  0029    | GetLocalMove l0
  0031    | GetLocalMove l5
  0033    | InsertKeyVal 0
  0035    | GetLocalMove l3
  0037    | GetLocalMove l6
  0039    | InsertKeyVal 1
  0041    | End
  ========================================
  
  ===============1:record3================
  record3(Key1, value1, Key2, value2, Key3, value3) =
    value1 -> V1 &
    value2 -> V2 &
    value3 -> V3 $
    {Key1: V1, Key2: V2, Key3: V3}
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | CallFunctionLocal l1
  0005    | JumpIfFailure 5 -> 10
  0008    | BindLocal l6
  0010    | TakeRight 10 -> 20
  0013    | CallFunctionLocal l3
  0015    | JumpIfFailure 15 -> 20
  0018    | BindLocal l7
  0020    | TakeRight 20 -> 53
  0023    | CallFunctionLocal l5
  0025    | JumpIfFailure 25 -> 30
  0028    | BindLocal l8
  0030    | TakeRight 30 -> 53
  0033    | GetConstantMutable 15: {_0_, _1_, _2_}
  0035    | GetLocalMove l0
  0037    | GetLocalMove l6
  0039    | InsertKeyVal 0
  0041    | GetLocalMove l2
  0043    | GetLocalMove l7
  0045    | InsertKeyVal 1
  0047    | GetLocalMove l4
  0049    | GetLocalMove l8
  0051    | InsertKeyVal 2
  0053    | End
  ========================================
  
  =============1:record3_sep==============
  record3_sep(Key1, value1, sep1, Key2, value2, sep2, Key3, value3) =
    value1 -> V1 & sep1 &
    value2 -> V2 & sep2 &
    value3 -> V3 $
    {Key1: V1, Key2: V2, Key3: V3}
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | CallFunctionLocal l1
  0005    | JumpIfFailure 5 -> 10
  0008    | BindLocal l8
  0010    | TakeRight 10 -> 15
  0013    | CallFunctionLocal l2
  0015    | TakeRight 15 -> 25
  0018    | CallFunctionLocal l4
  0020    | JumpIfFailure 20 -> 25
  0023    | BindLocal l9
  0025    | TakeRight 25 -> 30
  0028    | CallFunctionLocal l5
  0030    | TakeRight 30 -> 63
  0033    | CallFunctionLocal l7
  0035    | JumpIfFailure 35 -> 40
  0038    | BindLocal l10
  0040    | TakeRight 40 -> 63
  0043    | GetConstantMutable 16: {_0_, _1_, _2_}
  0045    | GetLocalMove l0
  0047    | GetLocalMove l8
  0049    | InsertKeyVal 0
  0051    | GetLocalMove l3
  0053    | GetLocalMove l9
  0055    | InsertKeyVal 1
  0057    | GetLocalMove l6
  0059    | GetLocalMove l10
  0061    | InsertKeyVal 2
  0063    | End
  ========================================
  
  =================1:@fn0=================
  pair(key, value)
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | SetClosureCaptures
  0003    | GetConstant 0: pair
  0005    | GetLocalMove l0
  0007    | GetLocalMove l1
  0009    | CallTailFunction 2
  0011    | End
  ========================================
  
  =================1:@fn1=================
  object(key, value)
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | SetClosureCaptures
  0003    | GetConstant 9: object
  0005    | GetLocalMove l0
  0007    | GetLocalMove l1
  0009    | CallTailFunction 2
  0011    | End
  ========================================
  
  =================1:@fn2=================
  object_sep(key, pair_sep, value, sep)
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | PushUnderscoreVar
  0004    | SetClosureCaptures
  0005    | GetConstant 11: object_sep
  0007    | GetLocalMove l0
  0009    | GetLocalMove l1
  0011    | GetLocalMove l2
  0013    | GetLocalMove l3
  0015    | CallTailFunction 4
  0017    | End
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
