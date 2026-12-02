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
  0000    | PushVar V
  0002    | MatchReserve 5
  0004    | GetLocalMove l0
  0006    | JumpIfFailure 6 -> 54
  0009    | MatchScrutinee r3
  0011    | MatchClaimSeed r4 <- []
  0015    | MatchType r3 object fail->50
  0020    | MatchCount r3 >=1 fail->50
  0026    | GetLocalMove l1
  0028    | MatchClaimKey key=r5 val=r6 src=r3 claims=r4 fail->50
  0035    | MatchSubScrutinee r7 ^r6
  0038    | MatchBind l2 r7
  0041    | MatchRelease r7 1
  0044    | MatchClaimAdd r4 r5
  0047    | Jump 47 -> 51
  0050    | MatchFail
  0051    | MatchRelease r3 4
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
  0009    | MatchScrutinee r2
  0011    | MatchType r2 object fail->29
  0016    | MatchRepeatInit r2 /1 n=r3 base=r4 fail->29
  0023    | MatchBind l1 r3
  0026    | Jump 26 -> 30
  0029    | MatchFail
  0030    | MatchRelease r2 3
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
  0012    | MatchScrutinee r4
  0014    | MatchClaimSeed r6 <- []
  0018    | MatchType r4 object fail->61
  0023    | MatchCount r4 >=1 fail->61
  0029    | MatchIterInit r9
  0031    | MatchClaimScan key=r7 val=r8 src=r4 cursor=r9 claims=r6 fail->61
  0039    | MatchBind l2 r7
  0042    | MatchSubScrutinee r10 ^r8
  0045    | MatchRelease r10 1
  0048    | MatchClaimAdd r6 r7
  0051    | MatchClaimRest r5 <- r4 \ claims=r6
  0055    | MatchBind l3 r5
  0058    | Jump 58 -> 62
  0061    | MatchFail
  0062    | MatchRelease r4 6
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
  0012    | MatchScrutinee r4
  0014    | MatchClaimSeed r6 <- []
  0018    | MatchType r4 object fail->61
  0023    | MatchCount r4 >=1 fail->61
  0029    | MatchIterInit r9
  0031    | MatchClaimScan key=r7 val=r8 src=r4 cursor=r9 claims=r6 fail->61
  0039    | MatchSubScrutinee r10 ^r8
  0042    | MatchBind l2 r10
  0045    | MatchRelease r10 1
  0048    | MatchClaimAdd r6 r7
  0051    | MatchClaimRest r5 <- r4 \ claims=r6
  0055    | MatchBind l3 r5
  0058    | Jump 58 -> 62
  0061    | MatchFail
  0062    | MatchRelease r4 6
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
