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
  0001    | PushInteger 1
  0003    | ValidateRepeatPattern
  0004    | JumpIfZero 4 -> 28
  0007    | Swap
  0008    | GetConstant 0: pair
  0010    | GetLocal l0
  0012    | GetLocal l1
  0014    | CallFunction 2
  0016    | Merge
  0017    | JumpIfFailure 17 -> 48
  0020    | Swap
  0021    | Decrement
  0022    | JumpIfZero 22 -> 28
  0025    | JumpBack 25 -> 7
  0028    | Swap
  0029    | SetInputMark
  0030    | GetConstant 0: pair
  0032    | GetLocal l0
  0034    | GetLocal l1
  0036    | CallFunction 2
  0038    | JumpIfFailure 38 -> 46
  0041    | PopInputMark
  0042    | Merge
  0043    | JumpBack 43 -> 29
  0046    | ResetInput
  0047    | Drop
  0048    | Swap
  0049    | Drop
  0050    | End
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
  0010    | JumpIfFailure 10 -> 78
  0013    | PushNull
  0014    | PushInteger 0
  0016    | ValidateRepeatPattern
  0017    | JumpIfZero 17 -> 48
  0020    | Swap
  0021    | CallFunctionLocal l3
  0023    | TakeRight 23 -> 36
  0026    | GetConstant 2: pair_sep
  0028    | GetLocal l0
  0030    | GetLocal l1
  0032    | GetLocal l2
  0034    | CallFunction 3
  0036    | Merge
  0037    | JumpIfFailure 37 -> 75
  0040    | Swap
  0041    | Decrement
  0042    | JumpIfZero 42 -> 48
  0045    | JumpBack 45 -> 20
  0048    | Swap
  0049    | SetInputMark
  0050    | CallFunctionLocal l3
  0052    | TakeRight 52 -> 65
  0055    | GetConstant 2: pair_sep
  0057    | GetLocal l0
  0059    | GetLocal l1
  0061    | GetLocal l2
  0063    | CallFunction 3
  0065    | JumpIfFailure 65 -> 73
  0068    | PopInputMark
  0069    | Merge
  0070    | JumpBack 70 -> 49
  0073    | ResetInput
  0074    | Drop
  0075    | Swap
  0076    | Drop
  0077    | Merge
  0078    | End
  ========================================
  
  =============1:object_until=============
  object_until(key, value, stop) =
    unless(pair(key, value), stop) * 1.. < peek(stop)
  ========================================
  0000    | PushNull
  0001    | PushInteger 1
  0003    | ValidateRepeatPattern
  0004    | JumpIfZero 4 -> 34
  0007    | Swap
  0008    | GetConstant 4: unless
  0010    | GetConstant 5: @fn0
  0012    | CreateClosure 2
  0014    | CaptureLocal l0
  0016    | CaptureLocal l1
  0018    | GetLocal l2
  0020    | CallFunction 2
  0022    | Merge
  0023    | JumpIfFailure 23 -> 60
  0026    | Swap
  0027    | Decrement
  0028    | JumpIfZero 28 -> 34
  0031    | JumpBack 31 -> 7
  0034    | Swap
  0035    | SetInputMark
  0036    | GetConstant 4: unless
  0038    | GetConstant 5: @fn0
  0040    | CreateClosure 2
  0042    | CaptureLocal l0
  0044    | CaptureLocal l1
  0046    | GetLocal l2
  0048    | CallFunction 2
  0050    | JumpIfFailure 50 -> 58
  0053    | PopInputMark
  0054    | Merge
  0055    | JumpBack 55 -> 35
  0058    | ResetInput
  0059    | Drop
  0060    | Swap
  0061    | Drop
  0062    | JumpIfFailure 62 -> 72
  0065    | GetConstant 6: peek
  0067    | GetLocalMove l2
  0069    | CallFunction 1
  0071    | TakeLeft
  0072    | End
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
