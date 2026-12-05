  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/object_value.possum -i '' --no-stdlib
  
  ===============1:Obj.Has================
  Obj.Has(O, K) = O -> {K: _, ..._}
  ========================================
  0000    | MatchReserve 5
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 49
  0007    | MatchScrutinee r2
  0009    | MatchClaimSeed r3 <- []
  0013    | MatchType r2 object fail->45
  0018    | MatchCount r2 >=1 fail->45
  0024    | GetLocalMove l1
  0026    | MatchClaimKey key=r4 val=r5 src=r2 claims=r3 fail->45
  0033    | MatchSubScrutinee r6 ^r5
  0036    | MatchRelease r6 1
  0039    | MatchClaimAdd r3 r4
  0042    | Jump 42 -> 46
  0045    | MatchFail
  0046    | MatchRelease r2 4
  0049    | End
  ========================================
  
  ===============1:Obj.Get================
  Obj.Get(O, K) = O -> {K: V, ..._} & V
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 5
  0003    | GetLocalMove l0
  0005    | JumpIfFailure 5 -> 53
  0008    | MatchScrutinee r3
  0010    | MatchClaimSeed r4 <- []
  0014    | MatchType r3 object fail->49
  0019    | MatchCount r3 >=1 fail->49
  0025    | GetLocalMove l1
  0027    | MatchClaimKey key=r5 val=r6 src=r3 claims=r4 fail->49
  0034    | MatchSubScrutinee r7 ^r6
  0037    | MatchBind l2 r7
  0040    | MatchRelease r7 1
  0043    | MatchClaimAdd r4 r5
  0046    | Jump 46 -> 50
  0049    | MatchFail
  0050    | MatchRelease r3 4
  0053    | TakeRight 53 -> 58
  0056    | GetLocalMove l2
  0058    | End
  ========================================
  
  ===============1:Obj.Put================
  Obj.Put(O, K, V) = {...O, K: V}
  ========================================
  0000    | PushEmptyObject
  0001    | JumpIfFailure 1 -> 7
  0004    | GetLocalMove l0
  0006    | Merge
  0007    | JumpIfFailure 7 -> 19
  0010    | GetConstantMutable 2: {_0_}
  0012    | GetLocalMove l1
  0014    | GetLocalMove l2
  0016    | InsertKeyVal 0
  0018    | Merge
  0019    | End
  ========================================
  
  ===============1:Obj.Size===============
  Obj.Size(O) = O -> ({_: _} * S) & S
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | GetLocalMove l0
  0005    | JumpIfFailure 5 -> 32
  0008    | MatchScrutinee r2
  0010    | MatchType r2 object fail->28
  0015    | MatchRepeatInit r2 /1 n=r3 base=r4 fail->28
  0022    | MatchBind l1 r3
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchRelease r2 3
  0032    | TakeRight 32 -> 37
  0035    | GetLocalMove l1
  0037    | End
  ========================================
  
  ===============1:Obj.Keys===============
  Obj.Keys(O) = _Obj.Keys(O, [])
  ========================================
  0000    | GetConstant 3: _Obj.Keys
  0002    | GetLocalMove l0
  0004    | PushEmptyArray
  0005    | CallTailFunction 2
  0007    | End
  ========================================
  
  ==============1:_Obj.Keys===============
  _Obj.Keys(O, Acc) = O -> {K: _, ...Rest} ? _Obj.Keys(Rest, [...Acc, K]) : Acc
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 7
  0004    | SetInputMark
  0005    | GetLocalMove l0
  0007    | JumpIfFailure 7 -> 63
  0010    | MatchScrutinee r4
  0012    | MatchClaimSeed r6 <- []
  0016    | MatchType r4 object fail->59
  0021    | MatchCount r4 >=1 fail->59
  0027    | MatchIterInit r9
  0029    | MatchClaimScan key=r7 val=r8 src=r4 cursor=r9 claims=r6 fail->59
  0037    | MatchBind l2 r7
  0040    | MatchSubScrutinee r10 ^r8
  0043    | MatchRelease r10 1
  0046    | MatchClaimAdd r6 r7
  0049    | MatchClaimRest r5 <- r4 \ claims=r6
  0053    | MatchBind l3 r5
  0056    | Jump 56 -> 60
  0059    | MatchFail
  0060    | MatchRelease r4 6
  0063    | ConditionalThen 63 -> 92
  0066    | GetConstant 3: _Obj.Keys
  0068    | GetLocalMove l3
  0070    | PushEmptyArray
  0071    | JumpIfFailure 71 -> 77
  0074    | GetLocalMove l1
  0076    | Merge
  0077    | JumpIfFailure 77 -> 87
  0080    | GetConstantMutable 5: [_]
  0082    | GetLocalMove l2
  0084    | InsertAtIndex 0
  0086    | Merge
  0087    | CallTailFunction 2
  0089    | Jump 89 -> 94
  0092    | GetLocalMove l1
  0094    | End
  ========================================
  
  ==============1:Obj.Values==============
  Obj.Values(O) = _Obj.Values(O, [])
  ========================================
  0000    | GetConstant 6: _Obj.Values
  0002    | GetLocalMove l0
  0004    | PushEmptyArray
  0005    | CallTailFunction 2
  0007    | End
  ========================================
  
  =============1:_Obj.Values==============
  _Obj.Values(O, Acc) = O -> {_: V, ...Rest} ? _Obj.Values(Rest, [...Acc, V]) : Acc
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 7
  0004    | SetInputMark
  0005    | GetLocalMove l0
  0007    | JumpIfFailure 7 -> 63
  0010    | MatchScrutinee r4
  0012    | MatchClaimSeed r6 <- []
  0016    | MatchType r4 object fail->59
  0021    | MatchCount r4 >=1 fail->59
  0027    | MatchIterInit r9
  0029    | MatchClaimScan key=r7 val=r8 src=r4 cursor=r9 claims=r6 fail->59
  0037    | MatchSubScrutinee r10 ^r8
  0040    | MatchBind l2 r10
  0043    | MatchRelease r10 1
  0046    | MatchClaimAdd r6 r7
  0049    | MatchClaimRest r5 <- r4 \ claims=r6
  0053    | MatchBind l3 r5
  0056    | Jump 56 -> 60
  0059    | MatchFail
  0060    | MatchRelease r4 6
  0063    | ConditionalThen 63 -> 92
  0066    | GetConstant 6: _Obj.Values
  0068    | GetLocalMove l3
  0070    | PushEmptyArray
  0071    | JumpIfFailure 71 -> 77
  0074    | GetLocalMove l1
  0076    | Merge
  0077    | JumpIfFailure 77 -> 87
  0080    | GetConstantMutable 8: [_]
  0082    | GetLocalMove l2
  0084    | InsertAtIndex 0
  0086    | Merge
  0087    | CallTailFunction 2
  0089    | Jump 89 -> 94
  0092    | GetLocalMove l1
  0094    | End
  ========================================
