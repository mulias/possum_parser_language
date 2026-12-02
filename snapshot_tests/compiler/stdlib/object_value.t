  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/object_value.possum -i '' --no-stdlib
  
  ===============1:Obj.Has================
  Obj.Has(O, K) = O -> {K: _, ..._}
  ========================================
  0000    | MatchReserve 5
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 49
  0007    | MatchWindowEnter 4
  0009    | MatchScrutinee r0
  0011    | MatchClaimSeed r1 <- []
  0015    | MatchType r0 object fail->47
  0020    | MatchCount r0 >=1 fail->47
  0026    | GetLocalMove l1
  0028    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->47
  0035    | MatchWindowEnter 1
  0037    | MatchSubScrutinee r0 ^r3
  0040    | MatchWindowExit
  0041    | MatchClaimAdd r1 r2
  0044    | Jump 44 -> 48
  0047    | MatchFail
  0048    | MatchWindowExit
  0049    | End
  ========================================
  
  ===============1:Obj.Get================
  Obj.Get(O, K) = O -> {K: V, ..._} & V
  ========================================
  0000    | PushVar V
  0002    | MatchReserve 5
  0004    | GetLocalMove l0
  0006    | JumpIfFailure 6 -> 54
  0009    | MatchWindowEnter 4
  0011    | MatchScrutinee r0
  0013    | MatchClaimSeed r1 <- []
  0017    | MatchType r0 object fail->52
  0022    | MatchCount r0 >=1 fail->52
  0028    | GetLocalMove l1
  0030    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->52
  0037    | MatchWindowEnter 1
  0039    | MatchSubScrutinee r0 ^r3
  0042    | MatchBind l2 r0
  0045    | MatchWindowExit
  0046    | MatchClaimAdd r1 r2
  0049    | Jump 49 -> 53
  0052    | MatchFail
  0053    | MatchWindowExit
  0054    | TakeRight 54 -> 59
  0057    | GetLocalMove l2
  0059    | End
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
  0000    | PushVar S
  0002    | MatchReserve 3
  0004    | GetLocalMove l0
  0006    | JumpIfFailure 6 -> 33
  0009    | MatchWindowEnter 3
  0011    | MatchScrutinee r0
  0013    | MatchType r0 object fail->31
  0018    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->31
  0025    | MatchBind l1 r1
  0028    | Jump 28 -> 32
  0031    | MatchFail
  0032    | MatchWindowExit
  0033    | TakeRight 33 -> 38
  0036    | GetLocalMove l1
  0038    | End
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
  0000    | PushVar K
  0002    | PushVar Rest
  0004    | MatchReserve 7
  0006    | SetInputMark
  0007    | GetLocalMove l0
  0009    | JumpIfFailure 9 -> 65
  0012    | MatchWindowEnter 6
  0014    | MatchScrutinee r0
  0016    | MatchClaimSeed r2 <- []
  0020    | MatchType r0 object fail->63
  0025    | MatchCount r0 >=1 fail->63
  0031    | MatchIterInit r5
  0033    | MatchClaimScan key=r3 val=r4 src=r0 cursor=r5 claims=r2 fail->63
  0041    | MatchBind l2 r3
  0044    | MatchWindowEnter 1
  0046    | MatchSubScrutinee r0 ^r4
  0049    | MatchWindowExit
  0050    | MatchClaimAdd r2 r3
  0053    | MatchClaimRest r1 <- r0 \ claims=r2
  0057    | MatchBind l3 r1
  0060    | Jump 60 -> 64
  0063    | MatchFail
  0064    | MatchWindowExit
  0065    | ConditionalThen 65 -> 94
  0068    | GetConstant 3: _Obj.Keys
  0070    | GetLocalMove l3
  0072    | PushEmptyArray
  0073    | JumpIfFailure 73 -> 79
  0076    | GetLocalMove l1
  0078    | Merge
  0079    | JumpIfFailure 79 -> 89
  0082    | GetConstantMutable 5: [_]
  0084    | GetLocalMove l2
  0086    | InsertAtIndex 0
  0088    | Merge
  0089    | CallTailFunction 2
  0091    | Jump 91 -> 96
  0094    | GetLocalMove l1
  0096    | End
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
  0000    | PushVar V
  0002    | PushVar Rest
  0004    | MatchReserve 7
  0006    | SetInputMark
  0007    | GetLocalMove l0
  0009    | JumpIfFailure 9 -> 65
  0012    | MatchWindowEnter 6
  0014    | MatchScrutinee r0
  0016    | MatchClaimSeed r2 <- []
  0020    | MatchType r0 object fail->63
  0025    | MatchCount r0 >=1 fail->63
  0031    | MatchIterInit r5
  0033    | MatchClaimScan key=r3 val=r4 src=r0 cursor=r5 claims=r2 fail->63
  0041    | MatchWindowEnter 1
  0043    | MatchSubScrutinee r0 ^r4
  0046    | MatchBind l2 r0
  0049    | MatchWindowExit
  0050    | MatchClaimAdd r2 r3
  0053    | MatchClaimRest r1 <- r0 \ claims=r2
  0057    | MatchBind l3 r1
  0060    | Jump 60 -> 64
  0063    | MatchFail
  0064    | MatchWindowExit
  0065    | ConditionalThen 65 -> 94
  0068    | GetConstant 6: _Obj.Values
  0070    | GetLocalMove l3
  0072    | PushEmptyArray
  0073    | JumpIfFailure 73 -> 79
  0076    | GetLocalMove l1
  0078    | Merge
  0079    | JumpIfFailure 79 -> 89
  0082    | GetConstantMutable 8: [_]
  0084    | GetLocalMove l2
  0086    | InsertAtIndex 0
  0088    | Merge
  0089    | CallTailFunction 2
  0091    | Jump 91 -> 96
  0094    | GetLocalMove l1
  0096    | End
  ========================================
