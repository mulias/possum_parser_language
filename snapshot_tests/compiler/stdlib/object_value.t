  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/object_value.possum -i '' --no-stdlib
  
  ===============1:Obj.Has================
  Obj.Has(O, K) = O -> {K: _, ..._}
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 51
  0005    | MatchWindowEnter 4 fail->49
  0009    | MatchScrutinee r0
  0011    | MatchClaimSeed r1 <- []
  0015    | MatchType r0 object fail->49
  0020    | MatchCount r0 >=1 fail->49
  0026    | GetLocalMove l1
  0028    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->49
  0035    | MatchWindowEnter 1 fail->42
  0039    | MatchSubScrutinee r0 ^r3
  0042    | MatchWindowExit
  0043    | MatchClaimAdd r1 r2
  0046    | Jump 46 -> 50
  0049    | MatchFail
  0050    | MatchWindowExit
  0051    | End
  ========================================
  
  ===============1:Obj.Get================
  Obj.Get(O, K) = O -> {K: V, ..._} & V
  ========================================
  0000    | PushVar V
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 56
  0007    | MatchWindowEnter 4 fail->54
  0011    | MatchScrutinee r0
  0013    | MatchClaimSeed r1 <- []
  0017    | MatchType r0 object fail->54
  0022    | MatchCount r0 >=1 fail->54
  0028    | GetLocalMove l1
  0030    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->54
  0037    | MatchWindowEnter 1 fail->47
  0041    | MatchSubScrutinee r0 ^r3
  0044    | MatchBind l2 r0
  0047    | MatchWindowExit
  0048    | MatchClaimAdd r1 r2
  0051    | Jump 51 -> 55
  0054    | MatchFail
  0055    | MatchWindowExit
  0056    | TakeRight 56 -> 61
  0059    | GetLocalMove l2
  0061    | End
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
  0004    | JumpIfFailure 4 -> 33
  0007    | MatchWindowEnter 3 fail->31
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
  0004    | SetInputMark
  0005    | GetLocalMove l0
  0007    | JumpIfFailure 7 -> 67
  0010    | MatchWindowEnter 6 fail->65
  0014    | MatchScrutinee r0
  0016    | MatchClaimSeed r2 <- []
  0020    | MatchType r0 object fail->65
  0025    | MatchCount r0 >=1 fail->65
  0031    | MatchIterInit r5
  0033    | MatchClaimScan key=r3 val=r4 src=r0 cursor=r5 claims=r2 fail->65
  0041    | MatchBind l2 r3
  0044    | MatchWindowEnter 1 fail->51
  0048    | MatchSubScrutinee r0 ^r4
  0051    | MatchWindowExit
  0052    | MatchClaimAdd r2 r3
  0055    | MatchClaimRest r1 <- r0 \ claims=r2
  0059    | MatchBind l3 r1
  0062    | Jump 62 -> 66
  0065    | MatchFail
  0066    | MatchWindowExit
  0067    | ConditionalThen 67 -> 96
  0070    | GetConstant 3: _Obj.Keys
  0072    | GetLocalMove l3
  0074    | PushEmptyArray
  0075    | JumpIfFailure 75 -> 81
  0078    | GetLocalMove l1
  0080    | Merge
  0081    | JumpIfFailure 81 -> 91
  0084    | GetConstantMutable 5: [_]
  0086    | GetLocalMove l2
  0088    | InsertAtIndex 0
  0090    | Merge
  0091    | CallTailFunction 2
  0093    | Jump 93 -> 98
  0096    | GetLocalMove l1
  0098    | End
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
  0007    | JumpIfFailure 7 -> 67
  0010    | MatchWindowEnter 6 fail->65
  0014    | MatchScrutinee r0
  0016    | MatchClaimSeed r2 <- []
  0020    | MatchType r0 object fail->65
  0025    | MatchCount r0 >=1 fail->65
  0031    | MatchIterInit r5
  0033    | MatchClaimScan key=r3 val=r4 src=r0 cursor=r5 claims=r2 fail->65
  0041    | MatchWindowEnter 1 fail->51
  0045    | MatchSubScrutinee r0 ^r4
  0048    | MatchBind l2 r0
  0051    | MatchWindowExit
  0052    | MatchClaimAdd r2 r3
  0055    | MatchClaimRest r1 <- r0 \ claims=r2
  0059    | MatchBind l3 r1
  0062    | Jump 62 -> 66
  0065    | MatchFail
  0066    | MatchWindowExit
  0067    | ConditionalThen 67 -> 96
  0070    | GetConstant 6: _Obj.Values
  0072    | GetLocalMove l3
  0074    | PushEmptyArray
  0075    | JumpIfFailure 75 -> 81
  0078    | GetLocalMove l1
  0080    | Merge
  0081    | JumpIfFailure 81 -> 91
  0084    | GetConstantMutable 8: [_]
  0086    | GetLocalMove l2
  0088    | InsertAtIndex 0
  0090    | Merge
  0091    | CallTailFunction 2
  0093    | Jump 93 -> 98
  0096    | GetLocalMove l1
  0098    | End
  ========================================
