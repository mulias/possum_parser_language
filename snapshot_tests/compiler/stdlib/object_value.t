  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/object_value.possum -i '' --no-stdlib
  
  ===============1:Obj.Has================
  Obj.Has(O, K) = O -> {K: _, ..._}
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 47
  0005    | MatchWindowEnter 4
  0007    | MatchScrutinee r0
  0009    | MatchClaimSeed r1 <- []
  0013    | MatchType r0 object fail->45
  0018    | MatchCount r0 >=1 fail->45
  0024    | GetLocalMove l1
  0026    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->45
  0033    | MatchWindowEnter 1
  0035    | MatchSubScrutinee r0 ^r3
  0038    | MatchWindowExit
  0039    | MatchClaimAdd r1 r2
  0042    | Jump 42 -> 46
  0045    | MatchFail
  0046    | MatchWindowExit
  0047    | End
  ========================================
  
  ===============1:Obj.Get================
  Obj.Get(O, K) = O -> {K: V, ..._} & V
  ========================================
  0000    | PushVar V
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 52
  0007    | MatchWindowEnter 4
  0009    | MatchScrutinee r0
  0011    | MatchClaimSeed r1 <- []
  0015    | MatchType r0 object fail->50
  0020    | MatchCount r0 >=1 fail->50
  0026    | GetLocalMove l1
  0028    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->50
  0035    | MatchWindowEnter 1
  0037    | MatchSubScrutinee r0 ^r3
  0040    | MatchBind l2 r0
  0043    | MatchWindowExit
  0044    | MatchClaimAdd r1 r2
  0047    | Jump 47 -> 51
  0050    | MatchFail
  0051    | MatchWindowExit
  0052    | TakeRight 52 -> 57
  0055    | GetLocalMove l2
  0057    | End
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
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 31
  0007    | MatchWindowEnter 3
  0009    | MatchScrutinee r0
  0011    | MatchType r0 object fail->29
  0016    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->29
  0023    | MatchBind l1 r1
  0026    | Jump 26 -> 30
  0029    | MatchFail
  0030    | MatchWindowExit
  0031    | TakeRight 31 -> 36
  0034    | GetLocalMove l1
  0036    | End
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
  0004    | SetInputMark
  0005    | GetLocalMove l0
  0007    | JumpIfFailure 7 -> 63
  0010    | MatchWindowEnter 6
  0012    | MatchScrutinee r0
  0014    | MatchClaimSeed r2 <- []
  0018    | MatchType r0 object fail->61
  0023    | MatchCount r0 >=1 fail->61
  0029    | MatchIterInit r5
  0031    | MatchClaimScan key=r3 val=r4 src=r0 cursor=r5 claims=r2 fail->61
  0039    | MatchBind l2 r3
  0042    | MatchWindowEnter 1
  0044    | MatchSubScrutinee r0 ^r4
  0047    | MatchWindowExit
  0048    | MatchClaimAdd r2 r3
  0051    | MatchClaimRest r1 <- r0 \ claims=r2
  0055    | MatchBind l3 r1
  0058    | Jump 58 -> 62
  0061    | MatchFail
  0062    | MatchWindowExit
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
  0000    | PushVar V
  0002    | PushVar Rest
  0004    | SetInputMark
  0005    | GetLocalMove l0
  0007    | JumpIfFailure 7 -> 63
  0010    | MatchWindowEnter 6
  0012    | MatchScrutinee r0
  0014    | MatchClaimSeed r2 <- []
  0018    | MatchType r0 object fail->61
  0023    | MatchCount r0 >=1 fail->61
  0029    | MatchIterInit r5
  0031    | MatchClaimScan key=r3 val=r4 src=r0 cursor=r5 claims=r2 fail->61
  0039    | MatchWindowEnter 1
  0041    | MatchSubScrutinee r0 ^r4
  0044    | MatchBind l2 r0
  0047    | MatchWindowExit
  0048    | MatchClaimAdd r2 r3
  0051    | MatchClaimRest r1 <- r0 \ claims=r2
  0055    | MatchBind l3 r1
  0058    | Jump 58 -> 62
  0061    | MatchFail
  0062    | MatchWindowExit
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
