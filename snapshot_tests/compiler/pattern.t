  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum -p 'const([1,2,3]) -> [1,2,3]' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const([1,2,3]) -> [1,2,3]
  ========================================
  0000    | MatchReserve 4
  0002    | GetConstant 0: const
  0004    | GetConstant 1: [1, 2, 3]
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 67
  0011    | MatchScrutinee r0
  0013    | MatchType r0 array fail->63
  0018    | MatchCount r0 ==3 fail->63
  0024    | MatchElem r1 r0[0]
  0029    | MatchCmp r1 == 1 fail->63
  0036    | MatchElem r2 r0[1]
  0041    | MatchCmp r2 == 2 fail->63
  0048    | MatchElem r3 r0[2]
  0053    | MatchCmp r3 == 3 fail->63
  0060    | Jump 60 -> 64
  0063    | MatchFail
  0064    | MatchRelease r0 4
  0067    | End
  ========================================

  $ possum -p 'const([1,2,3]) -> [A,B,C]' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const([1,2,3]) -> [A,B,C]
  ========================================
  0000    | PushVar A
  0002    | PushVar B
  0004    | PushVar C
  0006    | MatchReserve 4
  0008    | GetConstant 0: const
  0010    | GetConstant 1: [1, 2, 3]
  0012    | CallFunction 1
  0014    | JumpIfFailure 14 -> 61
  0017    | MatchScrutinee r3
  0019    | MatchType r3 array fail->57
  0024    | MatchCount r3 ==3 fail->57
  0030    | MatchElem r4 r3[0]
  0035    | MatchBind l0 r4
  0038    | MatchElem r5 r3[1]
  0043    | MatchBind l1 r5
  0046    | MatchElem r6 r3[2]
  0051    | MatchBind l2 r6
  0054    | Jump 54 -> 58
  0057    | MatchFail
  0058    | MatchRelease r3 4
  0061    | End
  ========================================

  $ possum -p 'A = 1 ; const([1,2,3]) -> [A,B,C]' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const([1,2,3]) -> [A,B,C]
  ========================================
  0000    | PushVar B
  0002    | PushVar C
  0004    | MatchReserve 4
  0006    | GetConstant 0: const
  0008    | GetConstant 1: [1, 2, 3]
  0010    | CallFunction 1
  0012    | JumpIfFailure 12 -> 63
  0015    | MatchScrutinee r2
  0017    | MatchType r2 array fail->59
  0022    | MatchCount r2 ==3 fail->59
  0028    | MatchElem r3 r2[0]
  0033    | MatchCmp r3 == 1 fail->59
  0040    | MatchElem r4 r2[1]
  0045    | MatchBind l0 r4
  0048    | MatchElem r5 r2[2]
  0053    | MatchBind l1 r5
  0056    | Jump 56 -> 60
  0059    | MatchFail
  0060    | MatchRelease r2 4
  0063    | End
  ========================================

  $ possum -p 'const([1,2,3]) -> [A, 2, 3]' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const([1,2,3]) -> [A, 2, 3]
  ========================================
  0000    | PushVar A
  0002    | MatchReserve 4
  0004    | GetConstant 0: const
  0006    | GetConstant 1: [1, 2, 3]
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 65
  0013    | MatchScrutinee r1
  0015    | MatchType r1 array fail->61
  0020    | MatchCount r1 ==3 fail->61
  0026    | MatchElem r2 r1[0]
  0031    | MatchBind l0 r2
  0034    | MatchElem r3 r1[1]
  0039    | MatchCmp r3 == 2 fail->61
  0046    | MatchElem r4 r1[2]
  0051    | MatchCmp r4 == 3 fail->61
  0058    | Jump 58 -> 62
  0061    | MatchFail
  0062    | MatchRelease r1 4
  0065    | End
  ========================================

  $ possum -p 'const([1,[[2],3]]) -> [A, [[B], 3]] $ B' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const([1,[[2],3]]) -> [A, [[B], 3]] $ B
  ========================================
  0000    | PushVar A
  0002    | PushVar B
  0004    | MatchReserve 6
  0006    | GetConstant 0: const
  0008    | GetConstantMutable 1: [1, _]
  0010    | GetConstantMutable 2: [_, 3]
  0012    | GetConstant 3: [2]
  0014    | InsertAtIndex 0
  0016    | InsertAtIndex 1
  0018    | CallFunction 1
  0020    | JumpIfFailure 20 -> 103
  0023    | MatchScrutinee r2
  0025    | MatchType r2 array fail->99
  0030    | MatchCount r2 ==2 fail->99
  0036    | MatchElem r3 r2[0]
  0041    | MatchBind l0 r3
  0044    | MatchElem r4 r2[1]
  0049    | MatchType r4 array fail->99
  0054    | MatchCount r4 ==2 fail->99
  0060    | MatchElem r5 r4[0]
  0065    | MatchType r5 array fail->99
  0070    | MatchCount r5 ==1 fail->99
  0076    | MatchElem r6 r5[0]
  0081    | MatchBind l1 r6
  0084    | MatchElem r7 r4[1]
  0089    | MatchCmp r7 == 3 fail->99
  0096    | Jump 96 -> 100
  0099    | MatchFail
  0100    | MatchRelease r2 6
  0103    | TakeRight 103 -> 108
  0106    | GetLocalMove l1
  0108    | End
  ========================================

  $ possum -p '3 -> (2 + B)' -i '3'
  
  ================2:@main=================
  3 -> (2 + B)
  ========================================
  0000    | PushVar B
  0002    | MatchReserve 2
  0004    | ParseNumberStringChar 3
  0006    | JumpIfFailure 6 -> 29
  0009    | MatchScrutinee r1
  0011    | MatchMergeNum r2 r1 - 2 fail->25
  0019    | MatchBind l0 r2
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchRelease r1 2
  0029    | End
  ========================================

  $ possum -p 'const([1,2,3]) -> [A, 1 + 1, 3]' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const([1,2,3]) -> [A, 1 + 1, 3]
  ========================================
  0000    | PushVar A
  0002    | MatchReserve 4
  0004    | GetConstant 0: const
  0006    | GetConstant 1: [1, 2, 3]
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 65
  0013    | MatchScrutinee r1
  0015    | MatchType r1 array fail->61
  0020    | MatchCount r1 ==3 fail->61
  0026    | MatchElem r2 r1[0]
  0031    | MatchBind l0 r2
  0034    | MatchElem r3 r1[1]
  0039    | MatchCmp r3 == 2 fail->61
  0046    | MatchElem r4 r1[2]
  0051    | MatchCmp r4 == 3 fail->61
  0058    | Jump 58 -> 62
  0061    | MatchFail
  0062    | MatchRelease r1 4
  0065    | End
  ========================================

  $ possum -p 'const([1, @Add(1, 2), 3]) -> [A, @Add(1, 1), 3]' -i ''
  
  =================0:@Add=================
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 1: addNative
  0006    | End
  ========================================
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const([1, @Add(1, 2), 3]) -> [A, @Add(1, 1), 3]
  ========================================
  0000    | PushVar A
  0002    | MatchReserve 4
  0004    | GetConstant 0: const
  0006    | GetConstantMutable 1: [1, _, 3]
  0008    | GetConstant 2: @Add
  0010    | PushInteger 1
  0012    | PushInteger 2
  0014    | CallFunction 2
  0016    | InsertAtIndex 1
  0018    | CallFunction 1
  0020    | JumpIfFailure 20 -> 80
  0023    | MatchScrutinee r1
  0025    | MatchType r1 array fail->76
  0030    | MatchCount r1 ==3 fail->76
  0036    | MatchElem r2 r1[0]
  0041    | MatchBind l0 r2
  0044    | MatchElem r3 r1[1]
  0049    | GetConstant 2: @Add
  0051    | PushInteger 1
  0053    | PushInteger 1
  0055    | CallFunction 2
  0057    | MatchEval r3 fail->76
  0061    | MatchElem r4 r1[2]
  0066    | MatchCmp r4 == 3 fail->76
  0073    | Jump 73 -> 77
  0076    | MatchFail
  0077    | MatchRelease r1 4
  0080    | End
  ========================================

  $ possum -p 'const([1,2]) -> ([1] + [2])' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const([1,2]) -> ([1] + [2])
  ========================================
  0000    | MatchReserve 3
  0002    | GetConstant 0: const
  0004    | GetConstant 1: [1, 2]
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 55
  0011    | MatchScrutinee r0
  0013    | MatchType r0 array fail->51
  0018    | MatchCount r0 ==2 fail->51
  0024    | MatchElem r1 r0[0]
  0029    | MatchCmp r1 == 1 fail->51
  0036    | MatchElem r2 r0[1]
  0041    | MatchCmp r2 == 2 fail->51
  0048    | Jump 48 -> 52
  0051    | MatchFail
  0052    | MatchRelease r0 3
  0055    | End
  ========================================

  $ possum -p 'const([1,2,3]) -> ([1] + B + [3])' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const([1,2,3]) -> ([1] + B + [3])
  ========================================
  0000    | PushVar B
  0002    | MatchReserve 4
  0004    | GetConstant 0: const
  0006    | GetConstant 1: [1, 2, 3]
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 65
  0013    | MatchScrutinee r1
  0015    | MatchType r1 array fail->61
  0020    | MatchCount r1 >=2 fail->61
  0026    | MatchElem r2 r1[0]
  0031    | MatchCmp r2 == 1 fail->61
  0038    | MatchSlice r3 r1[1..^1]
  0043    | MatchBind l0 r3
  0046    | MatchElem r4 r1[^0]
  0051    | MatchCmp r4 == 3 fail->61
  0058    | Jump 58 -> 62
  0061    | MatchFail
  0062    | MatchRelease r1 4
  0065    | End
  ========================================

  $ possum -p 'const([1,[2],2,3]) -> ([1,A] + A + [3])' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const([1,[2],2,3]) -> ([1,A] + A + [3])
  ========================================
  0000    | PushVar A
  0002    | MatchReserve 5
  0004    | GetConstant 0: const
  0006    | GetConstantMutable 1: [1, _, 2, 3]
  0008    | GetConstant 2: [2]
  0010    | InsertAtIndex 1
  0012    | CallFunction 1
  0014    | JumpIfFailure 14 -> 81
  0017    | MatchScrutinee r1
  0019    | MatchType r1 array fail->77
  0024    | MatchCount r1 >=3 fail->77
  0030    | MatchElem r2 r1[0]
  0035    | MatchCmp r2 == 1 fail->77
  0042    | MatchElem r3 r1[1]
  0047    | MatchBind l0 r3
  0050    | MatchSlice r4 r1[2..^1]
  0055    | MatchCmp r4 == l0 fail->77
  0062    | MatchElem r5 r1[^0]
  0067    | MatchCmp r5 == 3 fail->77
  0074    | Jump 74 -> 78
  0077    | MatchFail
  0078    | MatchRelease r1 5
  0081    | End
  ========================================

  $ possum -p '"foobar" -> ("fo" + Ob + "ar") $ Ob' -i ''
  
  ================2:@main=================
  "foobar" -> ("fo" + Ob + "ar") $ Ob
  ========================================
  0000    | PushVar Ob
  0002    | MatchReserve 2
  0004    | CallFunctionConstant 0: "foobar"
  0006    | JumpIfFailure 6 -> 51
  0009    | MatchScrutinee r1
  0011    | MatchType r1 string fail->47
  0016    | MatchCount r1 >=4 fail->47
  0022    | MatchStrEnd r1 prefix "fo" fail->47
  0029    | MatchStrEnd r1 suffix "ar" fail->47
  0036    | MatchSlice r2 r1[2..^2]
  0041    | MatchBind l0 r2
  0044    | Jump 44 -> 48
  0047    | MatchFail
  0048    | MatchRelease r1 2
  0051    | TakeRight 51 -> 56
  0054    | GetLocalMove l0
  0056    | End
  ========================================

  $ possum -p 'const([1,2,3]) -> [1, ...Rest] $ Rest' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const([1,2,3]) -> [1, ...Rest] $ Rest
  ========================================
  0000    | PushVar Rest
  0002    | MatchReserve 3
  0004    | GetConstant 0: const
  0006    | GetConstant 1: [1, 2, 3]
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 53
  0013    | MatchScrutinee r1
  0015    | MatchType r1 array fail->49
  0020    | MatchCount r1 >=1 fail->49
  0026    | MatchElem r2 r1[0]
  0031    | MatchCmp r2 == 1 fail->49
  0038    | MatchSlice r3 r1[1..^0]
  0043    | MatchBind l0 r3
  0046    | Jump 46 -> 50
  0049    | MatchFail
  0050    | MatchRelease r1 3
  0053    | TakeRight 53 -> 58
  0056    | GetLocalMove l0
  0058    | End
  ========================================

  $ possum -p 'const({"a": 1, "b": 2}) -> {"a": 1, "b": 2}' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const({"a": 1, "b": 2}) -> {"a": 1, "b": 2}
  ========================================
  0000    | MatchReserve 3
  0002    | GetConstant 0: const
  0004    | GetConstant 1: {"a": 1, "b": 2}
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 59
  0011    | MatchScrutinee r0
  0013    | MatchType r0 object fail->55
  0018    | MatchCount r0 ==2 fail->55
  0024    | MatchKey r1 r0["a"] fail->55
  0031    | MatchCmp r1 == 1 fail->55
  0038    | MatchKey r2 r0["b"] fail->55
  0045    | MatchCmp r2 == 2 fail->55
  0052    | Jump 52 -> 56
  0055    | MatchFail
  0056    | MatchRelease r0 3
  0059    | End
  ========================================

  $ possum -p 'const({"a": 1, "b": 2}) -> {"a": A, "b": B}' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const({"a": 1, "b": 2}) -> {"a": A, "b": B}
  ========================================
  0000    | PushVar A
  0002    | PushVar B
  0004    | MatchReserve 3
  0006    | GetConstant 0: const
  0008    | GetConstant 1: {"a": 1, "b": 2}
  0010    | CallFunction 1
  0012    | JumpIfFailure 12 -> 55
  0015    | MatchScrutinee r2
  0017    | MatchType r2 object fail->51
  0022    | MatchCount r2 ==2 fail->51
  0028    | MatchKey r3 r2["a"] fail->51
  0035    | MatchBind l0 r3
  0038    | MatchKey r4 r2["b"] fail->51
  0045    | MatchBind l1 r4
  0048    | Jump 48 -> 52
  0051    | MatchFail
  0052    | MatchRelease r2 3
  0055    | End
  ========================================

  $ possum -p 'const({"a": 1, "b": 2}) -> {"a": _, "b": _}' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const({"a": 1, "b": 2}) -> {"a": _, "b": _}
  ========================================
  0000    | MatchReserve 2
  0002    | GetConstant 0: const
  0004    | GetConstant 1: {"a": 1, "b": 2}
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 45
  0011    | MatchScrutinee r0
  0013    | MatchType r0 object fail->41
  0018    | MatchCount r0 ==2 fail->41
  0024    | MatchKey r1 r0["a"] fail->41
  0031    | MatchKey r1 r0["b"] fail->41
  0038    | Jump 38 -> 42
  0041    | MatchFail
  0042    | MatchRelease r0 2
  0045    | End
  ========================================

  $ possum -p 'const({"a": 1, "b": 2}) -> ({"a": 1} + B)' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const({"a": 1, "b": 2}) -> ({"a": 1} + B)
  ========================================
  0000    | PushVar B
  0002    | MatchReserve 3
  0004    | GetConstant 0: const
  0006    | GetConstant 1: {"a": 1, "b": 2}
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 55
  0013    | MatchScrutinee r1
  0015    | MatchType r1 object fail->51
  0020    | MatchCount r1 >=1 fail->51
  0026    | MatchKey r2 r1["a"] fail->51
  0033    | MatchCmp r2 == 1 fail->51
  0040    | MatchObjectRest r3 r1 \ ["a"]
  0045    | MatchBind l0 r3
  0048    | Jump 48 -> 52
  0051    | MatchFail
  0052    | MatchRelease r1 3
  0055    | End
  ========================================

  $ possum -p 'const({"a": 1, "b": 2}) -> ({"b": 2} + A)' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const({"a": 1, "b": 2}) -> ({"b": 2} + A)
  ========================================
  0000    | PushVar A
  0002    | MatchReserve 3
  0004    | GetConstant 0: const
  0006    | GetConstant 1: {"a": 1, "b": 2}
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 55
  0013    | MatchScrutinee r1
  0015    | MatchType r1 object fail->51
  0020    | MatchCount r1 >=1 fail->51
  0026    | MatchKey r2 r1["b"] fail->51
  0033    | MatchCmp r2 == 2 fail->51
  0040    | MatchObjectRest r3 r1 \ ["b"]
  0045    | MatchBind l0 r3
  0048    | Jump 48 -> 52
  0051    | MatchFail
  0052    | MatchRelease r1 3
  0055    | End
  ========================================

  $ possum -p 'const({"a": 1, "b": 2}) -> (A + {"b": 2})' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const({"a": 1, "b": 2}) -> (A + {"b": 2})
  ========================================
  0000    | PushVar A
  0002    | MatchReserve 3
  0004    | GetConstant 0: const
  0006    | GetConstant 1: {"a": 1, "b": 2}
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 55
  0013    | MatchScrutinee r1
  0015    | MatchType r1 object fail->51
  0020    | MatchCount r1 >=1 fail->51
  0026    | MatchObjectRest r2 r1 \ ["b"]
  0031    | MatchBind l0 r2
  0034    | MatchKey r3 r1["b"] fail->51
  0041    | MatchCmp r3 == 2 fail->51
  0048    | Jump 48 -> 52
  0051    | MatchFail
  0052    | MatchRelease r1 3
  0055    | End
  ========================================

  $ possum -p 'const({"a": 1, "b": 2}) -> {"a": 1, ...B}' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const({"a": 1, "b": 2}) -> {"a": 1, ...B}
  ========================================
  0000    | PushVar B
  0002    | MatchReserve 3
  0004    | GetConstant 0: const
  0006    | GetConstant 1: {"a": 1, "b": 2}
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 55
  0013    | MatchScrutinee r1
  0015    | MatchType r1 object fail->51
  0020    | MatchCount r1 >=1 fail->51
  0026    | MatchKey r2 r1["a"] fail->51
  0033    | MatchCmp r2 == 1 fail->51
  0040    | MatchObjectRest r3 r1 \ ["a"]
  0045    | MatchBind l0 r3
  0048    | Jump 48 -> 52
  0051    | MatchFail
  0052    | MatchRelease r1 3
  0055    | End
  ========================================

  $ possum -p '2 -> 0..5' -i '2'
  
  ================2:@main=================
  2 -> 0..5
  ========================================
  0000    | MatchReserve 1
  0002    | ParseNumberStringChar 2
  0004    | JumpIfFailure 4 -> 37
  0007    | MatchScrutinee r0
  0009    | MatchType r0 num_or_codepoint fail->33
  0014    | MatchBound r0 lo 0 fail->33
  0022    | MatchBound r0 hi 5 fail->33
  0030    | Jump 30 -> 34
  0033    | MatchFail
  0034    | MatchRelease r0 1
  0037    | End
  ========================================

  $ possum -p 'char -> "a".."z"' -i 'q'
  
  =================3:char=================
  char = "\u000000"..
  ========================================
  0000    | ParseCodepoint
  0001    | End
  ========================================
  
  ================2:@main=================
  char -> "a".."z"
  ========================================
  0000    | MatchReserve 1
  0002    | CallFunctionConstant 0: char
  0004    | JumpIfFailure 4 -> 37
  0007    | MatchScrutinee r0
  0009    | MatchType r0 num_or_codepoint fail->33
  0014    | MatchBound r0 lo "a" fail->33
  0022    | MatchBound r0 hi "z" fail->33
  0030    | Jump 30 -> 34
  0033    | MatchFail
  0034    | MatchRelease r0 1
  0037    | End
  ========================================

  $ possum -p 'char -> .."z"' -i '!'
  
  =================3:char=================
  char = "\u000000"..
  ========================================
  0000    | ParseCodepoint
  0001    | End
  ========================================
  
  ================2:@main=================
  char -> .."z"
  ========================================
  0000    | MatchReserve 1
  0002    | CallFunctionConstant 0: char
  0004    | JumpIfFailure 4 -> 29
  0007    | MatchScrutinee r0
  0009    | MatchType r0 num_or_codepoint fail->25
  0014    | MatchBound r0 hi "z" fail->25
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchRelease r0 1
  0029    | End
  ========================================

  $ possum -p 'const(Is.Array([1])) ; Is.Array(V) = V -> [..._]' -i '1'
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ===============2:Is.Array===============
  Is.Array(V) = V -> [..._]
  ========================================
  0000    | MatchReserve 1
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 27
  0007    | MatchScrutinee r1
  0009    | MatchType r1 array fail->23
  0014    | MatchCount r1 >=0 fail->23
  0020    | Jump 20 -> 24
  0023    | MatchFail
  0024    | MatchRelease r1 1
  0027    | End
  ========================================
  
  ================2:@main=================
  const(Is.Array([1]))
  ========================================
  0000    | GetConstant 0: const
  0002    | GetConstant 1: Is.Array
  0004    | GetConstant 2: [1]
  0006    | CallFunction 1
  0008    | CallTailFunction 1
  0010    | End
  ========================================

  $ possum -p '
  > __Table.RestPerRow(T, Acc) =
  >   T -> [Row, ...Rest] ? (
  >     Row -> [_, ...RowRest] ?
  >     __Table.RestPerRow(Rest, [...Acc, RowRest]) :
  >     __Table.RestPerRow(Rest, [...Acc, []])
  >   ) :
  >   Acc
  > 1
  > ' -i '1'
  
  ==========2:__Table.RestPerRow==========
  __Table.RestPerRow(T, Acc) =
    T -> [Row, ...Rest] ? (
      Row -> [_, ...RowRest] ?
      __Table.RestPerRow(Rest, [...Acc, RowRest]) :
      __Table.RestPerRow(Rest, [...Acc, []])
    ) :
    Acc
  ========================================
  0000    | PushVar Row
  0002    | PushVar Rest
  0004    | PushVar RowRest
  0006    | MatchReserve 3
  0008    | SetInputMark
  0009    | GetLocalMove l0
  0011    | JumpIfFailure 11 -> 50
  0014    | MatchScrutinee r5
  0016    | MatchType r5 array fail->46
  0021    | MatchCount r5 >=1 fail->46
  0027    | MatchElem r6 r5[0]
  0032    | MatchBind l2 r6
  0035    | MatchSlice r7 r5[1..^0]
  0040    | MatchBind l3 r7
  0043    | Jump 43 -> 47
  0046    | MatchFail
  0047    | MatchRelease r5 3
  0050    | ConditionalThen 50 -> 138
  0053    | SetInputMark
  0054    | GetLocalMove l2
  0056    | JumpIfFailure 56 -> 87
  0059    | MatchScrutinee r5
  0061    | MatchType r5 array fail->83
  0066    | MatchCount r5 >=1 fail->83
  0072    | MatchSlice r6 r5[1..^0]
  0077    | MatchBind l4 r6
  0080    | Jump 80 -> 84
  0083    | MatchFail
  0084    | MatchRelease r5 2
  0087    | ConditionalThen 87 -> 116
  0090    | GetConstant 0: __Table.RestPerRow
  0092    | GetLocalMove l3
  0094    | PushEmptyArray
  0095    | JumpIfFailure 95 -> 101
  0098    | GetLocalMove l1
  0100    | Merge
  0101    | JumpIfFailure 101 -> 111
  0104    | GetConstantMutable 1: [_]
  0106    | GetLocalMove l4
  0108    | InsertAtIndex 0
  0110    | Merge
  0111    | CallTailFunction 2
  0113    | Jump 113 -> 135
  0116    | GetConstant 0: __Table.RestPerRow
  0118    | GetLocalMove l3
  0120    | PushEmptyArray
  0121    | JumpIfFailure 121 -> 127
  0124    | GetLocalMove l1
  0126    | Merge
  0127    | JumpIfFailure 127 -> 133
  0130    | GetConstant 2: [[]]
  0132    | Merge
  0133    | CallTailFunction 2
  0135    | Jump 135 -> 140
  0138    | GetLocalMove l1
  0140    | End
  ========================================
  
  ================2:@main=================
  1
  ========================================
  0000    | ParseNumberStringChar 1
  0002    | End
  ========================================

  $ possum -p 'Obj.Get(O, K) = O -> {K: V, ..._} & V ; 1' -i '1'
  
  ===============2:Obj.Get================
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
  
  ================2:@main=================
  1
  ========================================
  0000    | ParseNumberStringChar 1
  0002    | End
  ========================================

A computed search key matches each candidate member key in its own child
window before the value window, retrying on a mismatch:

  $ possum -p 'const({"123": 1}) -> {"%(0 + N)": 1, ..._} $ N' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const({"123": 1}) -> {"%(0 + N)": 1, ..._} $ N
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 7
  0004    | GetConstant 0: const
  0006    | GetConstant 1: {"123": 1}
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 101
  0013    | MatchScrutinee r1
  0015    | MatchClaimSeed r2 <- []
  0019    | MatchType r1 object fail->97
  0024    | MatchCount r1 >=1 fail->97
  0030    | MatchIterInit r5
  0032    | MatchClaimScan key=r3 val=r4 src=r1 cursor=r5 claims=r2 fail->97
  0040    | MatchSubScrutinee r6 ^r3
  0043    | MatchType r6 string fail->60
  0048    | MatchCast r7 <- num r6 fail->60
  0054    | MatchBind l0 r7
  0057    | Jump 57 -> 66
  0060    | MatchRelease r6 2
  0063    | JumpBack 63 -> 32
  0066    | MatchRelease r6 2
  0069    | MatchSubScrutinee r6 ^r4
  0072    | MatchCmp r6 == 1 fail->82
  0079    | Jump 79 -> 88
  0082    | MatchRelease r6 1
  0085    | JumpBack 85 -> 32
  0088    | MatchRelease r6 1
  0091    | MatchClaimAdd r2 r3
  0094    | Jump 94 -> 98
  0097    | MatchFail
  0098    | MatchRelease r1 5
  0101    | TakeRight 101 -> 106
  0104    | GetLocalMove l0
  0106    | End
  ========================================

  $ possum -p '4 -> (1 + 1 + 2)' -i '4'
  
  ================2:@main=================
  4 -> (1 + 1 + 2)
  ========================================
  0000    | MatchReserve 1
  0002    | ParseNumberStringChar 4
  0004    | JumpIfFailure 4 -> 23
  0007    | MatchScrutinee r0
  0009    | MatchCmp r0 == 4 fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchRelease r0 1
  0023    | End
  ========================================

  $ possum -p '5 -> (2 + 3)' -i '5'
  
  ================2:@main=================
  5 -> (2 + 3)
  ========================================
  0000    | MatchReserve 1
  0002    | ParseNumberStringChar 5
  0004    | JumpIfFailure 4 -> 23
  0007    | MatchScrutinee r0
  0009    | MatchCmp r0 == 5 fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchRelease r0 1
  0023    | End
  ========================================

  $ possum -p '5 -> (2 + X + 3)' -i '5'
  
  ================2:@main=================
  5 -> (2 + X + 3)
  ========================================
  0000    | PushVar X
  0002    | MatchReserve 2
  0004    | ParseNumberStringChar 5
  0006    | JumpIfFailure 6 -> 29
  0009    | MatchScrutinee r1
  0011    | MatchMergeNum r2 r1 - 5 fail->25
  0019    | MatchBind l0 r2
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchRelease r1 2
  0029    | End
  ========================================

  $ possum -p 'X = 3; 7 -> (X + 4)' -i '7'
  
  ================2:@main=================
  7 -> (X + 4)
  ========================================
  0000    | MatchReserve 1
  0002    | ParseNumberStringChar 7
  0004    | JumpIfFailure 4 -> 23
  0007    | MatchScrutinee r0
  0009    | MatchCmp r0 == 7 fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchRelease r0 1
  0023    | End
  ========================================

  $ possum -p 'X = 2; Y = 3; 5 -> (X + Y)' -i '5'
  
  ================2:@main=================
  5 -> (X + Y)
  ========================================
  0000    | MatchReserve 1
  0002    | ParseNumberStringChar 5
  0004    | JumpIfFailure 4 -> 23
  0007    | MatchScrutinee r0
  0009    | MatchCmp r0 == 5 fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchRelease r0 1
  0023    | End
  ========================================

  $ possum -p '6 -> (1 + X + 3) $ X' -i '6'
  
  ================2:@main=================
  6 -> (1 + X + 3) $ X
  ========================================
  0000    | PushVar X
  0002    | MatchReserve 2
  0004    | ParseNumberStringChar 6
  0006    | JumpIfFailure 6 -> 29
  0009    | MatchScrutinee r1
  0011    | MatchMergeNum r2 r1 - 4 fail->25
  0019    | MatchBind l0 r2
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchRelease r1 2
  0029    | TakeRight 29 -> 34
  0032    | GetLocalMove l0
  0034    | End
  ========================================

  $ possum -p '5 -> (2 - 3)' -i '5'
  
  ================2:@main=================
  5 -> (2 - 3)
  ========================================
  0000    | MatchReserve 1
  0002    | ParseNumberStringChar 5
  0004    | JumpIfFailure 4 -> 23
  0007    | MatchScrutinee r0
  0009    | MatchCmp r0 == -1 fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchRelease r0 1
  0023    | End
  ========================================

  $ possum -p '6 -> (1 + X - 3) $ X' -i '6'
  
  ================2:@main=================
  6 -> (1 + X - 3) $ X
  ========================================
  0000    | PushVar X
  0002    | MatchReserve 2
  0004    | ParseNumberStringChar 6
  0006    | JumpIfFailure 6 -> 29
  0009    | MatchScrutinee r1
  0011    | MatchMergeNum r2 r1 - -2 fail->25
  0019    | MatchBind l0 r2
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchRelease r1 2
  0029    | TakeRight 29 -> 34
  0032    | GetLocalMove l0
  0034    | End
  ========================================

  $ possum -p '6 -> (1 - X + 3) $ X' -i '6'
  
  ================2:@main=================
  6 -> (1 - X + 3) $ X
  ========================================
  0000    | PushVar X
  0002    | MatchReserve 2
  0004    | ParseNumberStringChar 6
  0006    | JumpIfFailure 6 -> 29
  0009    | MatchScrutinee r1
  0011    | MatchMergeNum r2 r1 - 4 neg fail->25
  0019    | MatchBind l0 r2
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchRelease r1 2
  0029    | TakeRight 29 -> 34
  0032    | GetLocalMove l0
  0034    | End
  ========================================

  $ possum -p '5 -> (1 + 6 + 3 - (2 + 3))' -i '5'
  
  ================2:@main=================
  5 -> (1 + 6 + 3 - (2 + 3))
  ========================================
  0000    | MatchReserve 1
  0002    | ParseNumberStringChar 5
  0004    | JumpIfFailure 4 -> 23
  0007    | MatchScrutinee r0
  0009    | MatchCmp r0 == 5 fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchRelease r0 1
  0023    | End
  ========================================

  $ possum -p '5 -> -(X + 1) $ X' -i '5'
  
  ================2:@main=================
  5 -> -(X + 1) $ X
  ========================================
  0000    | PushVar X
  0002    | MatchReserve 2
  0004    | ParseNumberStringChar 5
  0006    | JumpIfFailure 6 -> 29
  0009    | MatchScrutinee r1
  0011    | MatchMergeNum r2 r1 - -1 neg fail->25
  0019    | MatchBind l0 r2
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchRelease r1 2
  0029    | TakeRight 29 -> 34
  0032    | GetLocalMove l0
  0034    | End
  ========================================

  $ possum -p 'const([1, 5, 2]) -> [1, -(X + 1), 2] $ X' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const([1, 5, 2]) -> [1, -(X + 1), 2] $ X
  ========================================
  0000    | PushVar X
  0002    | MatchReserve 5
  0004    | GetConstant 0: const
  0006    | GetConstant 1: [1, 5, 2]
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 73
  0013    | MatchScrutinee r1
  0015    | MatchType r1 array fail->69
  0020    | MatchCount r1 ==3 fail->69
  0026    | MatchElem r2 r1[0]
  0031    | MatchCmp r2 == 1 fail->69
  0038    | MatchElem r3 r1[1]
  0043    | MatchMergeNum r5 r3 - -1 neg fail->69
  0051    | MatchBind l0 r5
  0054    | MatchElem r4 r1[2]
  0059    | MatchCmp r4 == 2 fail->69
  0066    | Jump 66 -> 70
  0069    | MatchFail
  0070    | MatchRelease r1 5
  0073    | TakeRight 73 -> 78
  0076    | GetLocalMove l0
  0078    | End
  ========================================

An untyped merge evaluates its non-solvable parts (here a call, pushed by
the eval bridge), then MatchMergeEval pops them and writes the residual
whose type it resolves at match time into the dead register for the
trailing leftover to bind.

  $ possum -p 'I(V) = V ; ("" $ 14) -> (I(2) + X) $ X' -i ''
  
  ==================2:I===================
  I(V) = V
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  ("" $ 14) -> (I(2) + X) $ X
  ========================================
  0000    | PushVar X
  0002    | MatchReserve 2
  0004    | PushInteger 14
  0006    | JumpIfFailure 6 -> 33
  0009    | MatchScrutinee r1
  0011    | GetConstant 0: I
  0013    | PushInteger 2
  0015    | CallFunction 1
  0017    | MatchMergeEval r2 <- r1 - <pop> fail->29
  0023    | MatchBind l0 r2
  0026    | Jump 26 -> 30
  0029    | MatchFail
  0030    | MatchRelease r1 2
  0033    | TakeRight 33 -> 38
  0036    | GetLocalMove l0
  0038    | End
  ========================================

An untyped merge with no solvable part is an equality test: every part
evaluates, so the parts merge into one value on the stack that MatchEval
compares against the scrutinee.

  $ possum -p '("" $ 3 -> A) & ("" $ 4 -> B) & (("" $ 7) -> (A + B))' -i ''
  
  ================2:@main=================
  ("" $ 3 -> A) & ("" $ 4 -> B) & (("" $ 7) -> (A + B))
  ========================================
  0000    | PushVar A
  0002    | PushVar B
  0004    | MatchReserve 1
  0006    | PushInteger 3
  0008    | JumpIfFailure 8 -> 13
  0011    | BindLocal l0
  0013    | TakeRight 13 -> 23
  0016    | PushInteger 4
  0018    | JumpIfFailure 18 -> 23
  0021    | BindLocal l1
  0023    | TakeRight 23 -> 49
  0026    | PushInteger 7
  0028    | JumpIfFailure 28 -> 49
  0031    | MatchScrutinee r2
  0033    | GetLocalMove l0
  0035    | GetLocalMove l1
  0037    | Merge
  0038    | MatchEval r2 fail->45
  0042    | Jump 42 -> 46
  0045    | MatchFail
  0046    | MatchRelease r2 1
  0049    | End
  ========================================

An untyped merge with an interior solvable splits the known parts around
it: the parts before strip from the front (MatchMergeEval) and the parts
after strip from the end (MatchMergeEvalBack), chaining through the dead
register so the solvable binds the span carved out between them.

  $ possum -p 'A = "" $ "x" ; C = "" $ "z" ; ("" $ "xyz") -> (A + M + C) $ M' -i ''
  
  ==================2:A===================
  A = "" $ "x"
  ========================================
  0000    | PushEmptyString
  0001    | TakeRight 1 -> 6
  0004    | PushString "x"
  0006    | End
  ========================================
  
  ==================2:C===================
  C = "" $ "z"
  ========================================
  0000    | PushEmptyString
  0001    | TakeRight 1 -> 6
  0004    | PushString "z"
  0006    | End
  ========================================
  
  ================2:@main=================
  ("" $ "xyz") -> (A + M + C) $ M
  ========================================
  0000    | PushVar M
  0002    | MatchReserve 2
  0004    | PushString "xyz"
  0006    | JumpIfFailure 6 -> 37
  0009    | MatchScrutinee r1
  0011    | CallFunctionConstant 0: A
  0013    | MatchMergeEval r2 <- r1 - <pop> fail->33
  0019    | CallFunctionConstant 1: C
  0021    | MatchMergeEval r2 <- r2 - <pop> (back) fail->33
  0027    | MatchBind l0 r2
  0030    | Jump 30 -> 34
  0033    | MatchFail
  0034    | MatchRelease r1 2
  0037    | TakeRight 37 -> 42
  0040    | GetLocalMove l0
  0042    | End
  ========================================

A string merge of constant and template parts lowers to the span-cursor
path: the template part's segments splice inline with the merge's own
literals, and the solvable binds the residual span.

  $ possum -p '("" $ "xbyc1") -> ("x" + M + "c%(1)") $ M' -i ''
  
  ================2:@main=================
  ("" $ "xbyc1") -> ("x" + M + "c%(1)") $ M
  ========================================
  0000    | PushVar M
  0002    | MatchReserve 4
  0004    | PushString "xbyc1"
  0006    | JumpIfFailure 6 -> 53
  0009    | MatchScrutinee r1
  0011    | MatchType r1 string fail->49
  0016    | MatchSpanInit r1 front=r2 end=r3
  0020    | MatchStrLit r1 cursor=r2 opp=r3 front "x" fail->49
  0029    | MatchStrLit r1 cursor=r3 opp=r2 back "c1" fail->49
  0038    | MatchSpanRest r4 r1[r2..r3]
  0043    | MatchBind l0 r4
  0046    | Jump 46 -> 50
  0049    | MatchFail
  0050    | MatchRelease r1 4
  0053    | TakeRight 53 -> 58
  0056    | GetLocalMove l0
  0058    | End
  ========================================

A string-typed merge with call parts lowers to the same runtime-typed
residual strips as an untyped one.

  $ possum -p 'C = "" $ "z" ; ("" $ "xyz") -> ("x" + M + C) $ M' -i ''
  
  ==================2:C===================
  C = "" $ "z"
  ========================================
  0000    | PushEmptyString
  0001    | TakeRight 1 -> 6
  0004    | PushString "z"
  0006    | End
  ========================================
  
  ================2:@main=================
  ("" $ "xyz") -> ("x" + M + C) $ M
  ========================================
  0000    | PushVar M
  0002    | MatchReserve 2
  0004    | PushString "xyz"
  0006    | JumpIfFailure 6 -> 37
  0009    | MatchScrutinee r1
  0011    | PushString "x"
  0013    | MatchMergeEval r2 <- r1 - <pop> fail->33
  0019    | CallFunctionConstant 0: C
  0021    | MatchMergeEval r2 <- r2 - <pop> (back) fail->33
  0027    | MatchBind l0 r2
  0030    | Jump 30 -> 34
  0033    | MatchFail
  0034    | MatchRelease r1 2
  0037    | TakeRight 37 -> 42
  0040    | GetLocalMove l0
  0042    | End
  ========================================


  $ possum -p '"1" -> "%(1)"' -i '1'
  
  ================2:@main=================
  "1" -> "%(1)"
  ========================================
  0000    | MatchReserve 3
  0002    | ParseChar '1'
  0004    | JumpIfFailure 4 -> 41
  0007    | MatchScrutinee r0
  0009    | MatchType r0 string fail->37
  0014    | MatchSpanInit r0 front=r1 end=r2
  0018    | MatchStrLit r0 cursor=r1 opp=r2 front "1" fail->37
  0027    | MatchCmp r1 == r2 fail->37
  0034    | Jump 34 -> 38
  0037    | MatchFail
  0038    | MatchRelease r0 3
  0041    | End
  ========================================


  $ possum -p '"2" -> "%(1 + 1)"' -i '2'
  
  ================2:@main=================
  "2" -> "%(1 + 1)"
  ========================================
  0000    | MatchReserve 3
  0002    | ParseChar '2'
  0004    | JumpIfFailure 4 -> 41
  0007    | MatchScrutinee r0
  0009    | MatchType r0 string fail->37
  0014    | MatchSpanInit r0 front=r1 end=r2
  0018    | MatchStrLit r0 cursor=r1 opp=r2 front "2" fail->37
  0027    | MatchCmp r1 == r2 fail->37
  0034    | Jump 34 -> 38
  0037    | MatchFail
  0038    | MatchRelease r0 3
  0041    | End
  ========================================

  $ possum -p '"50" -> "%(0 + N)" $ N' -i '50'
  
  ================2:@main=================
  "50" -> "%(0 + N)" $ N
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 2
  0004    | CallFunctionConstant 0: "50"
  0006    | JumpIfFailure 6 -> 32
  0009    | MatchScrutinee r1
  0011    | MatchType r1 string fail->28
  0016    | MatchCast r2 <- num r1 fail->28
  0022    | MatchBind l0 r2
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchRelease r1 2
  0032    | TakeRight 32 -> 37
  0035    | GetLocalMove l0
  0037    | End
  ========================================

  $ possum -p '"ab" * 3' -i 'ababab'
  
  ================2:@main=================
  "ab" * 3
  ========================================
  0000    | PushNull
  0001    | PushInteger 3
  0003    | ValidateRepeatPattern
  0004    | JumpIfZero 4 -> 23
  0007    | Swap
  0008    | CallFunctionConstant 0: "ab"
  0010    | Merge
  0011    | JumpIfFailure 11 -> 22
  0014    | Swap
  0015    | Decrement
  0016    | JumpIfZero 16 -> 23
  0019    | JumpBack 19 -> 7
  0022    | Swap
  0023    | Drop
  0024    | End
  ========================================

  $ possum -p '2 * (2 * 2)' -i '2222'
  
  ================2:@main=================
  2 * (2 * 2)
  ========================================
  0000    | PushNull
  0001    | PushInteger 4
  0003    | ValidateRepeatPattern
  0004    | JumpIfZero 4 -> 23
  0007    | Swap
  0008    | ParseNumberStringChar 2
  0010    | Merge
  0011    | JumpIfFailure 11 -> 22
  0014    | Swap
  0015    | Decrement
  0016    | JumpIfZero 16 -> 23
  0019    | JumpBack 19 -> 7
  0022    | Swap
  0023    | Drop
  0024    | End
  ========================================

  $ possum -p '2 * (2 + (-1 * -1))' -i '2222'
  
  ================2:@main=================
  2 * (2 + (-1 * -1))
  ========================================
  0000    | PushNull
  0001    | PushInteger 3
  0003    | ValidateRepeatPattern
  0004    | JumpIfZero 4 -> 23
  0007    | Swap
  0008    | ParseNumberStringChar 2
  0010    | Merge
  0011    | JumpIfFailure 11 -> 22
  0014    | Swap
  0015    | Decrement
  0016    | JumpIfZero 16 -> 23
  0019    | JumpBack 19 -> 7
  0022    | Swap
  0023    | Drop
  0024    | End
  ========================================

  $ possum -p '123 -> V' -i '123'
  
  ================2:@main=================
  123 -> V
  ========================================
  0000    | PushVar V
  0002    | CallFunctionConstant 0: 123
  0004    | JumpIfFailure 4 -> 9
  0007    | BindLocal l0
  0009    | End
  ========================================

  $ possum -p '"abc" -> "abc"' -i 'abc'
  
  ================2:@main=================
  "abc" -> "abc"
  ========================================
  0000    | MatchReserve 1
  0002    | CallFunctionConstant 0: "abc"
  0004    | JumpIfFailure 4 -> 23
  0007    | MatchScrutinee r0
  0009    | MatchCmp r0 == "abc" fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchRelease r0 1
  0023    | End
  ========================================

  $ possum -p 'many(char) -> `\nfoo`' -i '\nfoo'
  
  =================3:char=================
  char = "\u000000"..
  ========================================
  0000    | ParseCodepoint
  0001    | End
  ========================================
  
  =================4:many=================
  many(p) = p * 1..
  ========================================
  0000    | PushNull
  0001    | PushInteger 1
  0003    | ValidateRepeatPattern
  0004    | JumpIfZero 4 -> 22
  0007    | Swap
  0008    | CallFunctionLocal l0
  0010    | Merge
  0011    | JumpIfFailure 11 -> 36
  0014    | Swap
  0015    | Decrement
  0016    | JumpIfZero 16 -> 22
  0019    | JumpBack 19 -> 7
  0022    | Swap
  0023    | SetInputMark
  0024    | CallFunctionLocal l0
  0026    | JumpIfFailure 26 -> 34
  0029    | PopInputMark
  0030    | Merge
  0031    | JumpBack 31 -> 23
  0034    | ResetInput
  0035    | Drop
  0036    | Swap
  0037    | Drop
  0038    | End
  ========================================
  
  ================2:@main=================
  many(char) -> `\nfoo`
  ========================================
  0000    | MatchReserve 1
  0002    | GetConstant 0: many
  0004    | GetConstant 1: char
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 27
  0011    | MatchScrutinee r0
  0013    | MatchCmp r0 == "\nfoo" fail->23
  0020    | Jump 20 -> 24
  0023    | MatchFail
  0024    | MatchRelease r0 1
  0027    | End
  ========================================

  $ possum -p 'many(char) -> "%(`a`..`z`)%(_)"' -i 'abcd'
  
  =================3:char=================
  char = "\u000000"..
  ========================================
  0000    | ParseCodepoint
  0001    | End
  ========================================
  
  =================4:many=================
  many(p) = p * 1..
  ========================================
  0000    | PushNull
  0001    | PushInteger 1
  0003    | ValidateRepeatPattern
  0004    | JumpIfZero 4 -> 22
  0007    | Swap
  0008    | CallFunctionLocal l0
  0010    | Merge
  0011    | JumpIfFailure 11 -> 36
  0014    | Swap
  0015    | Decrement
  0016    | JumpIfZero 16 -> 22
  0019    | JumpBack 19 -> 7
  0022    | Swap
  0023    | SetInputMark
  0024    | CallFunctionLocal l0
  0026    | JumpIfFailure 26 -> 34
  0029    | PopInputMark
  0030    | Merge
  0031    | JumpBack 31 -> 23
  0034    | ResetInput
  0035    | Drop
  0036    | Swap
  0037    | Drop
  0038    | End
  ========================================
  
  ================2:@main=================
  many(char) -> "%(`a`..`z`)%(_)"
  ========================================
  0000    | MatchReserve 4
  0002    | GetConstant 0: many
  0004    | GetConstant 1: char
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 58
  0011    | MatchScrutinee r0
  0013    | MatchType r0 string fail->54
  0018    | MatchSpanInit r0 front=r1 end=r2
  0022    | MatchStrChar r3 r0 cursor=r1 opp=r2 front fail->54
  0030    | MatchType r3 num_or_codepoint fail->54
  0035    | MatchBound r3 lo "a" fail->54
  0043    | MatchBound r3 hi "z" fail->54
  0051    | Jump 51 -> 55
  0054    | MatchFail
  0055    | MatchRelease r0 4
  0058    | End
  ========================================

  $ possum -p 'numerals -> ("3" * 10)' -i '3333333333'
  
  ===============3:numeral================
  numeral = "0".."9"
  ========================================
  0000    | ParseCodepointRange '0'..'9'
  0003    | End
  ========================================
  
  ===============3:numerals===============
  numerals = many(numeral)
  ========================================
  0000    | GetConstant 0: many
  0002    | GetConstant 1: numeral
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =================4:many=================
  many(p) = p * 1..
  ========================================
  0000    | PushNull
  0001    | PushInteger 1
  0003    | ValidateRepeatPattern
  0004    | JumpIfZero 4 -> 22
  0007    | Swap
  0008    | CallFunctionLocal l0
  0010    | Merge
  0011    | JumpIfFailure 11 -> 36
  0014    | Swap
  0015    | Decrement
  0016    | JumpIfZero 16 -> 22
  0019    | JumpBack 19 -> 7
  0022    | Swap
  0023    | SetInputMark
  0024    | CallFunctionLocal l0
  0026    | JumpIfFailure 26 -> 34
  0029    | PopInputMark
  0030    | Merge
  0031    | JumpBack 31 -> 23
  0034    | ResetInput
  0035    | Drop
  0036    | Swap
  0037    | Drop
  0038    | End
  ========================================
  
  ================2:@main=================
  numerals -> ("3" * 10)
  ========================================
  0000    | MatchReserve 2
  0002    | CallFunctionConstant 0: numerals
  0004    | JumpIfFailure 4 -> 30
  0007    | MatchScrutinee r0
  0009    | PushString "3"
  0011    | MatchRepeatValue r0 r1 fail->26
  0016    | MatchCmp r1 == 10 fail->26
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchRelease r0 2
  0030    | End
  ========================================

  $ possum -p 'many(char) -> ("\u000000".. * 10)' -i '12345678901234567890'
  
  =================3:char=================
  char = "\u000000"..
  ========================================
  0000    | ParseCodepoint
  0001    | End
  ========================================
  
  =================4:many=================
  many(p) = p * 1..
  ========================================
  0000    | PushNull
  0001    | PushInteger 1
  0003    | ValidateRepeatPattern
  0004    | JumpIfZero 4 -> 22
  0007    | Swap
  0008    | CallFunctionLocal l0
  0010    | Merge
  0011    | JumpIfFailure 11 -> 36
  0014    | Swap
  0015    | Decrement
  0016    | JumpIfZero 16 -> 22
  0019    | JumpBack 19 -> 7
  0022    | Swap
  0023    | SetInputMark
  0024    | CallFunctionLocal l0
  0026    | JumpIfFailure 26 -> 34
  0029    | PopInputMark
  0030    | Merge
  0031    | JumpBack 31 -> 23
  0034    | ResetInput
  0035    | Drop
  0036    | Swap
  0037    | Drop
  0038    | End
  ========================================
  
  ================2:@main=================
  many(char) -> ("\u000000".. * 10)
  ========================================
  0000    | MatchReserve 2
  0002    | GetConstant 0: many
  0004    | GetConstant 1: char
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 38
  0011    | MatchScrutinee r0
  0013    | MatchRepeatRange r0 r1 _0_.. fail->34
  0024    | MatchCmp r1 == 10 fail->34
  0031    | Jump 31 -> 35
  0034    | MatchFail
  0035    | MatchRelease r0 2
  0038    | End
  ========================================

A repeat with a literal count of 1 folds away (P * 1 = P). Nested unit
repeats collapse entirely, so this destructures as a plain array with no
repeat steps or match plan.

  $ possum -p '"" $ [1] -> ((([1] * 1) * 1) * 1)' -i ''
  
  ================2:@main=================
  "" $ [1] -> ((([1] * 1) * 1) * 1)
  ========================================
  0000    | MatchReserve 2
  0002    | GetConstant 0: [1]
  0004    | JumpIfFailure 4 -> 39
  0007    | MatchScrutinee r0
  0009    | MatchType r0 array fail->35
  0014    | MatchCount r0 ==1 fail->35
  0020    | MatchElem r1 r0[0]
  0025    | MatchCmp r1 == 1 fail->35
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchRelease r0 2
  0039    | End
  ========================================


The unit wrappers around a non-unit repeat fold away too, leaving the
single array-chunk repeat (`[1] * 2`) that already steps inline.

  $ possum -p '"" $ [1, 1] -> ((([1] * 1) * 2) * 1)' -i ''
  
  ================2:@main=================
  "" $ [1, 1] -> ((([1] * 1) * 2) * 1)
  ========================================
  0000    | MatchReserve 6
  0002    | GetConstant 0: [1, 1]
  0004    | JumpIfFailure 4 -> 128
  0007    | MatchScrutinee r0
  0009    | MatchType r0 array fail->124
  0014    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->124
  0021    | MatchCmp r1 == 2 fail->124
  0028    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->121
  0035    | MatchSubScrutinee r4 ^r3
  0038    | MatchType r4 array fail->64
  0043    | MatchCount r4 ==1 fail->64
  0049    | MatchElem r5 r4[0]
  0054    | MatchCmp r5 == 1 fail->64
  0061    | Jump 61 -> 70
  0064    | MatchRelease r4 2
  0067    | MatchRefail fail->124
  0070    | MatchRelease r4 2
  0073    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->121
  0080    | MatchSubScrutinee r4 ^r3
  0083    | MatchType r4 array fail->109
  0088    | MatchCount r4 ==1 fail->109
  0094    | MatchElem r5 r4[0]
  0099    | MatchCmp r5 == 1 fail->109
  0106    | Jump 106 -> 115
  0109    | MatchRelease r4 2
  0112    | MatchRefail fail->124
  0115    | MatchRelease r4 2
  0118    | JumpBack 118 -> 73
  0121    | Jump 121 -> 125
  0124    | MatchFail
  0125    | MatchRelease r0 4
  0128    | End
  ========================================

Two nested constant repeats consolidate into one: (P * a) * b folds to
P * (a * b), so ([1] * 2) * 3 becomes [1] * 6 with a single chunk loop.

  $ possum -p '"" $ [1, 1] -> (([1] * 2) * 3)' -i ''
  
  ================2:@main=================
  "" $ [1, 1] -> (([1] * 2) * 3)
  ========================================
  0000    | MatchReserve 6
  0002    | GetConstant 0: [1, 1]
  0004    | JumpIfFailure 4 -> 128
  0007    | MatchScrutinee r0
  0009    | MatchType r0 array fail->124
  0014    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->124
  0021    | MatchCmp r1 == 6 fail->124
  0028    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->121
  0035    | MatchSubScrutinee r4 ^r3
  0038    | MatchType r4 array fail->64
  0043    | MatchCount r4 ==1 fail->64
  0049    | MatchElem r5 r4[0]
  0054    | MatchCmp r5 == 1 fail->64
  0061    | Jump 61 -> 70
  0064    | MatchRelease r4 2
  0067    | MatchRefail fail->124
  0070    | MatchRelease r4 2
  0073    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->121
  0080    | MatchSubScrutinee r4 ^r3
  0083    | MatchType r4 array fail->109
  0088    | MatchCount r4 ==1 fail->109
  0094    | MatchElem r5 r4[0]
  0099    | MatchCmp r5 == 1 fail->109
  0106    | Jump 106 -> 115
  0109    | MatchRelease r4 2
  0112    | MatchRefail fail->124
  0115    | MatchRelease r4 2
  0118    | JumpBack 118 -> 73
  0121    | Jump 121 -> 125
  0124    | MatchFail
  0125    | MatchRelease r0 4
  0128    | End
  ========================================

An all-placeholder object repeat reuses MatchRepeatInit (which counts
members instead of elements when the value is an object) and needs no
per-chunk loop — the count check is the whole match.

  $ possum -p '"" $ {"a": 1} -> ({_: _} * S) $ S' -i ''
  
  ================2:@main=================
  "" $ {"a": 1} -> ({_: _} * S) $ S
  ========================================
  0000    | PushVar S
  0002    | MatchReserve 3
  0004    | GetConstant 0: {"a": 1}
  0006    | JumpIfFailure 6 -> 33
  0009    | MatchScrutinee r1
  0011    | MatchType r1 object fail->29
  0016    | MatchRepeatInit r1 /1 n=r2 base=r3 fail->29
  0023    | MatchBind l0 r2
  0026    | Jump 26 -> 30
  0029    | MatchFail
  0030    | MatchRelease r1 3
  0033    | TakeRight 33 -> 38
  0036    | GetLocalMove l0
  0038    | End
  ========================================

A constrained-pair object repeat claims its members into a fresh array
(MatchClaimInit) and matches one group per iteration: MatchClaimScan finds
an unclaimed member, a child window matches its value (binding V in group
0, comparing it in later groups via bind_mode), and MatchClaimAdd records
the key. MatchClaimDone exits once the array covers every member.

  $ possum -p '"" $ {"a": 1, "b": 1} -> ({_: V} * N) $ N' -i ''
  
  ================2:@main=================
  "" $ {"a": 1, "b": 1} -> ({_: V} * N) $ N
  ========================================
  0000    | PushVar V
  0002    | PushVar N
  0004    | MatchReserve 9
  0006    | GetConstant 0: {"a": 1, "b": 1}
  0008    | JumpIfFailure 8 -> 121
  0011    | MatchScrutinee r2
  0013    | MatchType r2 object fail->117
  0018    | MatchRepeatInit r2 /1 n=r3 base=r4 fail->117
  0025    | MatchBind l1 r3
  0028    | MatchClaimSeed r5 <- []
  0032    | MatchClaimCount n=r9 <- (members(r2) - 0) / 1 fail->117
  0039    | MatchClaimDoneCount claims=r5 count=r9 done->109
  0044    | MatchIterInit r8
  0046    | MatchClaimScan key=r6 val=r7 src=r2 cursor=r8 claims=r5 fail->117
  0054    | MatchSubScrutinee r10 ^r7
  0057    | MatchBind l0 r10
  0060    | MatchRelease r10 1
  0063    | MatchClaimAdd r5 r6
  0066    | MatchClaimDoneCount claims=r5 count=r9 done->112
  0071    | MatchIterInit r8
  0073    | MatchClaimScan key=r6 val=r7 src=r2 cursor=r8 claims=r5 fail->117
  0081    | MatchSubScrutinee r10 ^r7
  0084    | MatchCmp r10 == l0 fail->94
  0091    | Jump 91 -> 100
  0094    | MatchRelease r10 1
  0097    | JumpBack 97 -> 73
  0100    | MatchRelease r10 1
  0103    | MatchClaimAdd r5 r6
  0106    | JumpBack 106 -> 66
  0109    | PushUnderscoreVar
  0110    | SetLocal l0
  0112    | MatchNullIfUnbound l0
  0114    | Jump 114 -> 118
  0117    | MatchFail
  0118    | MatchRelease r2 8
  0121    | TakeRight 121 -> 126
  0124    | GetLocalMove l1
  0126    | End
  ========================================


An object merge with a repeat part and a rest loads the known count product
into a target size (MatchCountLoad), seeds the claim array from the const-key
list (MatchClaimSeed, empty here), claims exactly count-many groups
(MatchClaimDoneCount), then builds the rest from the unclaimed members
(MatchClaimRest).

  $ possum -p 'const({"a": 1, "b": 2, "c": 3, "d": 4}) -> {...({_: _} * 3), ...Rest} $ Rest' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const({"a": 1, "b": 2, "c": 3, "d": 4}) -> {...({_: _} * 3), ...Rest} $ Rest
  ========================================
  0000    | PushVar Rest
  0002    | MatchReserve 7
  0004    | GetConstant 0: const
  0006    | GetConstant 1: {"a": 1, "b": 2, "c": 3, "d": 4}
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 85
  0013    | MatchScrutinee r1
  0015    | MatchType r1 object fail->81
  0020    | MatchClaimSeed r3 <- []
  0024    | PushInteger 3
  0026    | MatchCountLoad r7 <- len(r3) + <pop> * 1 fail->81
  0032    | MatchClaimDoneCount claims=r3 count=r7 done->71
  0037    | MatchIterInit r6
  0039    | MatchClaimScan key=r4 val=r5 src=r1 cursor=r6 claims=r3 fail->81
  0047    | MatchClaimAdd r3 r4
  0050    | MatchClaimDoneCount claims=r3 count=r7 done->71
  0055    | MatchIterInit r6
  0057    | MatchClaimScan key=r4 val=r5 src=r1 cursor=r6 claims=r3 fail->81
  0065    | MatchClaimAdd r3 r4
  0068    | JumpBack 68 -> 50
  0071    | MatchClaimRest r2 <- r1 \ claims=r3
  0075    | MatchBind l0 r2
  0078    | Jump 78 -> 82
  0081    | MatchFail
  0082    | MatchRelease r1 7
  0085    | TakeRight 85 -> 90
  0088    | GetLocalMove l0
  0090    | End
  ========================================

The exact (no-rest) shape derives the count from the object's member surplus
over the seeded const keys (MatchClaimCount) and binds it; an all-placeholder
chunk needs no group loop.

  $ possum -p 'const({"a": 1, "b": 2, "c": 3}) -> {"a": 1, ...({_: _} * N)} $ N' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const({"a": 1, "b": 2, "c": 3}) -> {"a": 1, ...({_: _} * N)} $ N
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 3
  0004    | GetConstant 0: const
  0006    | GetConstant 1: {"a": 1, "b": 2, "c": 3}
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 57
  0013    | MatchScrutinee r1
  0015    | MatchType r1 object fail->53
  0020    | MatchCount r1 >=1 fail->53
  0026    | MatchKey r2 r1["a"] fail->53
  0033    | MatchCmp r2 == 1 fail->53
  0040    | MatchClaimCount n=r3 <- (members(r1) - 1) / 1 fail->53
  0047    | MatchBind l0 r3
  0050    | Jump 50 -> 54
  0053    | MatchFail
  0054    | MatchRelease r1 3
  0057    | TakeRight 57 -> 62
  0060    | GetLocalMove l0
  0062    | End
  ========================================

An object merge with structural and runtime parts solves on the claim
array: the structural part probes its const key (MatchClaimKey) and claims
it, the evaluated part pops and claims all of its members (MatchClaimObject),
and the solvable takes the unclaimed rest (MatchClaimRest).

  $ possum -p 'A = {"a": 1} ; const({"a": 1, "q": 5, "r": 6}) -> (A + {"q": Q} + R) $ [Q, R]' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const({"a": 1, "q": 5, "r": 6}) -> (A + {"q": Q} + R) $ [Q, R]
  ========================================
  0000    | PushVar Q
  0002    | PushVar R
  0004    | MatchReserve 6
  0006    | GetConstant 0: const
  0008    | GetConstant 1: {"a": 1, "q": 5, "r": 6}
  0010    | CallFunction 1
  0012    | JumpIfFailure 12 -> 62
  0015    | MatchScrutinee r2
  0017    | MatchType r2 object fail->58
  0022    | MatchClaimSeed r3 <- []
  0026    | GetConstant 3: {"a": 1}
  0028    | MatchClaimObject claims=r3 <- members(<pop>) in r2 fail->58
  0033    | PushString "q"
  0035    | MatchClaimKey key=r4 val=r5 src=r2 claims=r3 fail->58
  0042    | MatchBind l0 r5
  0045    | MatchClaimAdd r3 r4
  0048    | MatchClaimRest r7 <- r2 \ claims=r3
  0052    | MatchBind l1 r7
  0055    | Jump 55 -> 59
  0058    | MatchFail
  0059    | MatchRelease r2 6
  0062    | TakeRight 62 -> 75
  0065    | GetConstantMutable 4: [_, _]
  0067    | GetLocalMove l0
  0069    | InsertAtIndex 0
  0071    | GetLocalMove l1
  0073    | InsertAtIndex 1
  0075    | End
  ========================================

With no solvable, the claims must cover every member: the member count
(MatchClaimCount with a unit pair) feeds a MatchClaimDoneCount that jumps
past the MatchRefail on full coverage.

  $ possum -p 'A = {"a": 1} ; B = {"q": 2} ; const({"a": 1, "q": 2, "z": 3}) -> (A + B + {"z": 3}) $ "ok"' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const({"a": 1, "q": 2, "z": 3}) -> (A + B + {"z": 3}) $ "ok"
  ========================================
  0000    | MatchReserve 6
  0002    | GetConstant 0: const
  0004    | GetConstant 1: {"a": 1, "q": 2, "z": 3}
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 77
  0011    | MatchScrutinee r0
  0013    | MatchType r0 object fail->73
  0018    | MatchClaimSeed r1 <- []
  0022    | GetConstant 3: {"a": 1}
  0024    | MatchClaimObject claims=r1 <- members(<pop>) in r0 fail->73
  0029    | GetConstant 4: {"q": 2}
  0031    | MatchClaimObject claims=r1 <- members(<pop>) in r0 fail->73
  0036    | PushString "z"
  0038    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->73
  0045    | MatchCmp r3 == 3 fail->73
  0052    | MatchClaimAdd r1 r2
  0055    | MatchClaimCount n=r5 <- (members(r0) - 0) / 1 fail->73
  0062    | MatchClaimDoneCount claims=r1 count=r5 done->70
  0067    | MatchRefail fail->73
  0070    | Jump 70 -> 74
  0073    | MatchFail
  0074    | MatchRelease r0 6
  0077    | TakeRight 77 -> 82
  0080    | PushString "ok"
  0082    | End
  ========================================

  $ possum -p 'bool(1, 0) -> true' -i '1'
  
  =================5:true=================
  true(t) = t $ true
  ========================================
  0000    | CallFunctionLocal l0
  0002    | TakeRight 2 -> 6
  0005    | PushTrue
  0006    | End
  ========================================
  
  ================5:false=================
  false(f) = f $ false
  ========================================
  0000    | CallFunctionLocal l0
  0002    | TakeRight 2 -> 6
  0005    | PushFalse
  0006    | End
  ========================================
  
  ===============5:boolean================
  boolean(t, f) = true(t) | false(f)
  ========================================
  0000    | SetInputMark
  0001    | GetConstant 0: true
  0003    | GetLocalMove l0
  0005    | CallFunction 1
  0007    | Or 7 -> 16
  0010    | GetConstant 1: false
  0012    | GetLocalMove l1
  0014    | CallTailFunction 1
  0016    | End
  ========================================
  
  ===============5:boolean================
  boolean(t, f) = true(t) | false(f)
  ========================================
  0000    | SetInputMark
  0001    | GetConstant 0: true
  0003    | GetLocalMove l0
  0005    | CallFunction 1
  0007    | Or 7 -> 16
  0010    | GetConstant 1: false
  0012    | GetLocalMove l1
  0014    | CallTailFunction 1
  0016    | End
  ========================================
  
  ================2:@main=================
  bool(1, 0) -> true
  ========================================
  0000    | MatchReserve 1
  0002    | GetConstant 0: boolean
  0004    | PushNumberStringOne
  0005    | PushNumberStringZero
  0006    | CallFunction 2
  0008    | JumpIfFailure 8 -> 27
  0011    | MatchScrutinee r0
  0013    | MatchCmp r0 == true fail->23
  0020    | Jump 20 -> 24
  0023    | MatchFail
  0024    | MatchRelease r0 1
  0027    | End
  ========================================

  $ possum -p 'int -> 5' -i '5'
  
  ===============3:numeral================
  numeral = "0".."9"
  ========================================
  0000    | ParseCodepointRange '0'..'9'
  0003    | End
  ========================================
  
  ===============3:numerals===============
  numerals = many(numeral)
  ========================================
  0000    | GetConstant 0: many
  0002    | GetConstant 1: numeral
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =================4:many=================
  many(p) = p * 1..
  ========================================
  0000    | PushNull
  0001    | PushInteger 1
  0003    | ValidateRepeatPattern
  0004    | JumpIfZero 4 -> 22
  0007    | Swap
  0008    | CallFunctionLocal l0
  0010    | Merge
  0011    | JumpIfFailure 11 -> 36
  0014    | Swap
  0015    | Decrement
  0016    | JumpIfZero 16 -> 22
  0019    | JumpBack 19 -> 7
  0022    | Swap
  0023    | SetInputMark
  0024    | CallFunctionLocal l0
  0026    | JumpIfFailure 26 -> 34
  0029    | PopInputMark
  0030    | Merge
  0031    | JumpBack 31 -> 23
  0034    | ResetInput
  0035    | Drop
  0036    | Swap
  0037    | Drop
  0038    | End
  ========================================
  
  ================4:maybe=================
  maybe(p) = p | succeed
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionLocal l0
  0003    | Or 3 -> 8
  0006    | CallTailFunctionConstant 0: succeed
  0008    | End
  ========================================
  
  ===============4:succeed================
  succeed = const($null)
  ========================================
  0000    | GetConstant 1: const
  0002    | PushNull
  0003    | CallTailFunction 1
  0005    | End
  ========================================
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ==============4:as_number===============
  as_number(p) = p -> "%(0 + N)" $ N
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 2
  0004    | CallFunctionLocal l0
  0006    | JumpIfFailure 6 -> 32
  0009    | MatchScrutinee r2
  0011    | MatchType r2 string fail->28
  0016    | MatchCast r3 <- num r2 fail->28
  0022    | MatchBind l1 r3
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchRelease r2 2
  0032    | TakeRight 32 -> 37
  0035    | GetLocalMove l1
  0037    | End
  ========================================
  
  ===============6:integer================
  integer = as_number(maybe("-") + _number_integer_part)
  ========================================
  0000    | GetConstant 0: as_number
  0002    | GetConstant 1: @fn0
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ===============6:integer================
  integer = as_number(maybe("-") + _number_integer_part)
  ========================================
  0000    | GetConstant 0: as_number
  0002    | GetConstant 1: @fn0
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =========6:_number_integer_part=========
  _number_integer_part = ("1".."9" + numerals) | numeral
  ========================================
  0000    | SetInputMark
  0001    | ParseCodepointRange '1'..'9'
  0004    | JumpIfFailure 4 -> 10
  0007    | CallFunctionConstant 4: numerals
  0009    | Merge
  0010    | Or 10 -> 15
  0013    | CallTailFunctionConstant 5: numeral
  0015    | End
  ========================================
  
  =================6:@fn0=================
  maybe("-") + _number_integer_part
  ========================================
  0000    | GetConstant 2: maybe
  0002    | PushString "-"
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 12
  0009    | CallFunctionConstant 3: _number_integer_part
  0011    | Merge
  0012    | End
  ========================================
  
  ================2:@main=================
  int -> 5
  ========================================
  0000    | MatchReserve 1
  0002    | CallFunctionConstant 0: integer
  0004    | JumpIfFailure 4 -> 23
  0007    | MatchScrutinee r0
  0009    | MatchCmp r0 == 5 fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchRelease r0 1
  0023    | End
  ========================================

  $ possum -p '5 -> 2..7' -i '5'
  
  ================2:@main=================
  5 -> 2..7
  ========================================
  0000    | MatchReserve 1
  0002    | ParseNumberStringChar 5
  0004    | JumpIfFailure 4 -> 37
  0007    | MatchScrutinee r0
  0009    | MatchType r0 num_or_codepoint fail->33
  0014    | MatchBound r0 lo 2 fail->33
  0022    | MatchBound r0 hi 7 fail->33
  0030    | Jump 30 -> 34
  0033    | MatchFail
  0034    | MatchRelease r0 1
  0037    | End
  ========================================

  $ possum -p '8 -> (0 + N)' -i '8'
  
  ================2:@main=================
  8 -> (0 + N)
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 2
  0004    | ParseNumberStringChar 8
  0006    | JumpIfFailure 6 -> 29
  0009    | MatchScrutinee r1
  0011    | MatchMergeNum r2 r1 - 0 fail->25
  0019    | MatchBind l0 r2
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchRelease r1 2
  0029    | End
  ========================================

  $ possum -p '8 -> (N + 100)' -i '8'
  
  ================2:@main=================
  8 -> (N + 100)
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 2
  0004    | ParseNumberStringChar 8
  0006    | JumpIfFailure 6 -> 29
  0009    | MatchScrutinee r1
  0011    | MatchMergeNum r2 r1 - 100 fail->25
  0019    | MatchBind l0 r2
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchRelease r1 2
  0029    | End
  ========================================

  $ possum -p 'array(digit) -> [1, 2, 3]' -i '123'
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ================7:array=================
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
  
  ================7:tuple1================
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
  
  ================2:@main=================
  array(digit) -> [1, 2, 3]
  ========================================
  0000    | MatchReserve 4
  0002    | GetConstant 0: array
  0004    | GetConstant 1: digit
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 67
  0011    | MatchScrutinee r0
  0013    | MatchType r0 array fail->63
  0018    | MatchCount r0 ==3 fail->63
  0024    | MatchElem r1 r0[0]
  0029    | MatchCmp r1 == 1 fail->63
  0036    | MatchElem r2 r0[1]
  0041    | MatchCmp r2 == 2 fail->63
  0048    | MatchElem r3 r0[2]
  0053    | MatchCmp r3 == 3 fail->63
  0060    | Jump 60 -> 64
  0063    | MatchFail
  0064    | MatchRelease r0 4
  0067    | End
  ========================================

  $ possum -p 'array(digit) -> [A, ..._]' -i '123'
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ================7:array=================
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
  
  ================7:tuple1================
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
  
  ================2:@main=================
  array(digit) -> [A, ..._]
  ========================================
  0000    | PushVar A
  0002    | MatchReserve 2
  0004    | GetConstant 0: array
  0006    | GetConstant 1: digit
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 41
  0013    | MatchScrutinee r1
  0015    | MatchType r1 array fail->37
  0020    | MatchCount r1 >=1 fail->37
  0026    | MatchElem r2 r1[0]
  0031    | MatchBind l0 r2
  0034    | Jump 34 -> 38
  0037    | MatchFail
  0038    | MatchRelease r1 2
  0041    | End
  ========================================

  $ possum -p 'array(digit) -> ([1] * 5)' -i '11111'
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ================7:array=================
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
  
  ================7:tuple1================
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
  
  ================2:@main=================
  array(digit) -> ([1] * 5)
  ========================================
  0000    | MatchReserve 6
  0002    | GetConstant 0: array
  0004    | GetConstant 1: digit
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 132
  0011    | MatchScrutinee r0
  0013    | MatchType r0 array fail->128
  0018    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->128
  0025    | MatchCmp r1 == 5 fail->128
  0032    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->125
  0039    | MatchSubScrutinee r4 ^r3
  0042    | MatchType r4 array fail->68
  0047    | MatchCount r4 ==1 fail->68
  0053    | MatchElem r5 r4[0]
  0058    | MatchCmp r5 == 1 fail->68
  0065    | Jump 65 -> 74
  0068    | MatchRelease r4 2
  0071    | MatchRefail fail->128
  0074    | MatchRelease r4 2
  0077    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->125
  0084    | MatchSubScrutinee r4 ^r3
  0087    | MatchType r4 array fail->113
  0092    | MatchCount r4 ==1 fail->113
  0098    | MatchElem r5 r4[0]
  0103    | MatchCmp r5 == 1 fail->113
  0110    | Jump 110 -> 119
  0113    | MatchRelease r4 2
  0116    | MatchRefail fail->128
  0119    | MatchRelease r4 2
  0122    | JumpBack 122 -> 77
  0125    | Jump 125 -> 129
  0128    | MatchFail
  0129    | MatchRelease r0 4
  0132    | End
  ========================================

  $ possum -p 'array(digit) -> ([A] * 5)' -i '11111'
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ================7:array=================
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
  
  ================7:tuple1================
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
  
  ================2:@main=================
  array(digit) -> ([A] * 5)
  ========================================
  0000    | PushVar A
  0002    | MatchReserve 6
  0004    | GetConstant 0: array
  0006    | GetConstant 1: digit
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 135
  0013    | MatchScrutinee r1
  0015    | MatchType r1 array fail->131
  0020    | MatchRepeatInit r1 /1 n=r2 base=r3 fail->131
  0027    | MatchCmp r2 == 5 fail->131
  0034    | MatchRepeatNext r1 base=r3+1 chunk=r4 done->123
  0041    | MatchSubScrutinee r5 ^r4
  0044    | MatchType r5 array fail->66
  0049    | MatchCount r5 ==1 fail->66
  0055    | MatchElem r6 r5[0]
  0060    | MatchBind l0 r6
  0063    | Jump 63 -> 72
  0066    | MatchRelease r5 2
  0069    | MatchRefail fail->131
  0072    | MatchRelease r5 2
  0075    | MatchRepeatNext r1 base=r3+1 chunk=r4 done->126
  0082    | MatchSubScrutinee r5 ^r4
  0085    | MatchType r5 array fail->111
  0090    | MatchCount r5 ==1 fail->111
  0096    | MatchElem r6 r5[0]
  0101    | MatchCmp r6 == l0 fail->111
  0108    | Jump 108 -> 117
  0111    | MatchRelease r5 2
  0114    | MatchRefail fail->131
  0117    | MatchRelease r5 2
  0120    | JumpBack 120 -> 75
  0123    | PushUnderscoreVar
  0124    | SetLocal l0
  0126    | MatchNullIfUnbound l0
  0128    | Jump 128 -> 132
  0131    | MatchFail
  0132    | MatchRelease r1 4
  0135    | End
  ========================================

  $ possum -p 'array(digit) -> ([1] * N) $ N' -i '11111111'
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ================7:array=================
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
  
  ================7:tuple1================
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
  
  ================2:@main=================
  array(digit) -> ([1] * N) $ N
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 6
  0004    | GetConstant 0: array
  0006    | GetConstant 1: digit
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 130
  0013    | MatchScrutinee r1
  0015    | MatchType r1 array fail->126
  0020    | MatchRepeatInit r1 /1 n=r2 base=r3 fail->126
  0027    | MatchBind l0 r2
  0030    | MatchRepeatNext r1 base=r3+1 chunk=r4 done->123
  0037    | MatchSubScrutinee r5 ^r4
  0040    | MatchType r5 array fail->66
  0045    | MatchCount r5 ==1 fail->66
  0051    | MatchElem r6 r5[0]
  0056    | MatchCmp r6 == 1 fail->66
  0063    | Jump 63 -> 72
  0066    | MatchRelease r5 2
  0069    | MatchRefail fail->126
  0072    | MatchRelease r5 2
  0075    | MatchRepeatNext r1 base=r3+1 chunk=r4 done->123
  0082    | MatchSubScrutinee r5 ^r4
  0085    | MatchType r5 array fail->111
  0090    | MatchCount r5 ==1 fail->111
  0096    | MatchElem r6 r5[0]
  0101    | MatchCmp r6 == 1 fail->111
  0108    | Jump 108 -> 117
  0111    | MatchRelease r5 2
  0114    | MatchRefail fail->126
  0117    | MatchRelease r5 2
  0120    | JumpBack 120 -> 75
  0123    | Jump 123 -> 127
  0126    | MatchFail
  0127    | MatchRelease r1 4
  0130    | TakeRight 130 -> 135
  0133    | GetLocalMove l0
  0135    | End
  ========================================

  $ possum -p 'array(digit) -> [A, ..._, Z]' -i '12345678'
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ================7:array=================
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
  
  ================7:tuple1================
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
  
  ================2:@main=================
  array(digit) -> [A, ..._, Z]
  ========================================
  0000    | PushVar A
  0002    | PushVar Z
  0004    | MatchReserve 3
  0006    | GetConstant 0: array
  0008    | GetConstant 1: digit
  0010    | CallFunction 1
  0012    | JumpIfFailure 12 -> 51
  0015    | MatchScrutinee r2
  0017    | MatchType r2 array fail->47
  0022    | MatchCount r2 >=2 fail->47
  0028    | MatchElem r3 r2[0]
  0033    | MatchBind l0 r3
  0036    | MatchElem r4 r2[^0]
  0041    | MatchBind l1 r4
  0044    | Jump 44 -> 48
  0047    | MatchFail
  0048    | MatchRelease r2 3
  0051    | End
  ========================================

  $ possum -p 'array(digit) -> [1, B, _]' -i '123'
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ================7:array=================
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
  
  ================7:tuple1================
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
  
  ================2:@main=================
  array(digit) -> [1, B, _]
  ========================================
  0000    | PushVar B
  0002    | MatchReserve 3
  0004    | GetConstant 0: array
  0006    | GetConstant 1: digit
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 53
  0013    | MatchScrutinee r1
  0015    | MatchType r1 array fail->49
  0020    | MatchCount r1 ==3 fail->49
  0026    | MatchElem r2 r1[0]
  0031    | MatchCmp r2 == 1 fail->49
  0038    | MatchElem r3 r1[1]
  0043    | MatchBind l0 r3
  0046    | Jump 46 -> 50
  0049    | MatchFail
  0050    | MatchRelease r1 3
  0053    | End
  ========================================

  $ possum -p 'object(alpha, digit) -> {"a": 1, "b": 2}' -i 'a1b2'
  
  ================3:alpha=================
  alpha = "a".."z" | "A".."Z"
  ========================================
  0000    | SetInputMark
  0001    | ParseCodepointRange 'a'..'z'
  0004    | Or 4 -> 10
  0007    | ParseCodepointRange 'A'..'Z'
  0010    | End
  ========================================
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ===============10:object================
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
  
  ================10:pair=================
  pair(key, value) = key -> K & value -> V $ {K: V}
  ========================================
  0000    | PushVar K
  0002    | PushVar V
  0004    | CallFunctionLocal l0
  0006    | JumpIfFailure 6 -> 11
  0009    | BindLocal l2
  0011    | TakeRight 11 -> 32
  0014    | CallFunctionLocal l1
  0016    | JumpIfFailure 16 -> 21
  0019    | BindLocal l3
  0021    | TakeRight 21 -> 32
  0024    | GetConstantMutable 1: {_0_}
  0026    | GetLocalMove l2
  0028    | GetLocalMove l3
  0030    | InsertKeyVal 0
  0032    | End
  ========================================
  
  ================2:@main=================
  object(alpha, digit) -> {"a": 1, "b": 2}
  ========================================
  0000    | MatchReserve 3
  0002    | GetConstant 0: object
  0004    | GetConstant 1: alpha
  0006    | GetConstant 2: digit
  0008    | CallFunction 2
  0010    | JumpIfFailure 10 -> 61
  0013    | MatchScrutinee r0
  0015    | MatchType r0 object fail->57
  0020    | MatchCount r0 ==2 fail->57
  0026    | MatchKey r1 r0["a"] fail->57
  0033    | MatchCmp r1 == 1 fail->57
  0040    | MatchKey r2 r0["b"] fail->57
  0047    | MatchCmp r2 == 2 fail->57
  0054    | Jump 54 -> 58
  0057    | MatchFail
  0058    | MatchRelease r0 3
  0061    | End
  ========================================

  $ possum -p 'object(alpha, digit) -> {"a": 1, ..._}' -i 'a1b2'
  
  ================3:alpha=================
  alpha = "a".."z" | "A".."Z"
  ========================================
  0000    | SetInputMark
  0001    | ParseCodepointRange 'a'..'z'
  0004    | Or 4 -> 10
  0007    | ParseCodepointRange 'A'..'Z'
  0010    | End
  ========================================
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ===============10:object================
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
  
  ================10:pair=================
  pair(key, value) = key -> K & value -> V $ {K: V}
  ========================================
  0000    | PushVar K
  0002    | PushVar V
  0004    | CallFunctionLocal l0
  0006    | JumpIfFailure 6 -> 11
  0009    | BindLocal l2
  0011    | TakeRight 11 -> 32
  0014    | CallFunctionLocal l1
  0016    | JumpIfFailure 16 -> 21
  0019    | BindLocal l3
  0021    | TakeRight 21 -> 32
  0024    | GetConstantMutable 1: {_0_}
  0026    | GetLocalMove l2
  0028    | GetLocalMove l3
  0030    | InsertKeyVal 0
  0032    | End
  ========================================
  
  ================2:@main=================
  object(alpha, digit) -> {"a": 1, ..._}
  ========================================
  0000    | MatchReserve 2
  0002    | GetConstant 0: object
  0004    | GetConstant 1: alpha
  0006    | GetConstant 2: digit
  0008    | CallFunction 2
  0010    | JumpIfFailure 10 -> 47
  0013    | MatchScrutinee r0
  0015    | MatchType r0 object fail->43
  0020    | MatchCount r0 >=1 fail->43
  0026    | MatchKey r1 r0["a"] fail->43
  0033    | MatchCmp r1 == 1 fail->43
  0040    | Jump 40 -> 44
  0043    | MatchFail
  0044    | MatchRelease r0 2
  0047    | End
  ========================================

  $ possum -p 'object(alpha, digit) -> {_: 1, ..._}' -i 'a1b2'
  
  ================3:alpha=================
  alpha = "a".."z" | "A".."Z"
  ========================================
  0000    | SetInputMark
  0001    | ParseCodepointRange 'a'..'z'
  0004    | Or 4 -> 10
  0007    | ParseCodepointRange 'A'..'Z'
  0010    | End
  ========================================
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ===============10:object================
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
  
  ================10:pair=================
  pair(key, value) = key -> K & value -> V $ {K: V}
  ========================================
  0000    | PushVar K
  0002    | PushVar V
  0004    | CallFunctionLocal l0
  0006    | JumpIfFailure 6 -> 11
  0009    | BindLocal l2
  0011    | TakeRight 11 -> 32
  0014    | CallFunctionLocal l1
  0016    | JumpIfFailure 16 -> 21
  0019    | BindLocal l3
  0021    | TakeRight 21 -> 32
  0024    | GetConstantMutable 1: {_0_}
  0026    | GetLocalMove l2
  0028    | GetLocalMove l3
  0030    | InsertKeyVal 0
  0032    | End
  ========================================
  
  ================2:@main=================
  object(alpha, digit) -> {_: 1, ..._}
  ========================================
  0000    | MatchReserve 6
  0002    | GetConstant 0: object
  0004    | GetConstant 1: alpha
  0006    | GetConstant 2: digit
  0008    | CallFunction 2
  0010    | JumpIfFailure 10 -> 72
  0013    | MatchScrutinee r0
  0015    | MatchClaimSeed r1 <- []
  0019    | MatchType r0 object fail->68
  0024    | MatchCount r0 >=1 fail->68
  0030    | MatchIterInit r4
  0032    | MatchClaimScan key=r2 val=r3 src=r0 cursor=r4 claims=r1 fail->68
  0040    | MatchSubScrutinee r5 ^r3
  0043    | MatchCmp r5 == 1 fail->53
  0050    | Jump 50 -> 59
  0053    | MatchRelease r5 1
  0056    | JumpBack 56 -> 32
  0059    | MatchRelease r5 1
  0062    | MatchClaimAdd r1 r2
  0065    | Jump 65 -> 69
  0068    | MatchFail
  0069    | MatchRelease r0 5
  0072    | End
  ========================================

  $ possum -p 'object(alpha, digit) -> {"a": A, ..._}' -i 'a1b2'
  
  ================3:alpha=================
  alpha = "a".."z" | "A".."Z"
  ========================================
  0000    | SetInputMark
  0001    | ParseCodepointRange 'a'..'z'
  0004    | Or 4 -> 10
  0007    | ParseCodepointRange 'A'..'Z'
  0010    | End
  ========================================
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ===============10:object================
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
  
  ================10:pair=================
  pair(key, value) = key -> K & value -> V $ {K: V}
  ========================================
  0000    | PushVar K
  0002    | PushVar V
  0004    | CallFunctionLocal l0
  0006    | JumpIfFailure 6 -> 11
  0009    | BindLocal l2
  0011    | TakeRight 11 -> 32
  0014    | CallFunctionLocal l1
  0016    | JumpIfFailure 16 -> 21
  0019    | BindLocal l3
  0021    | TakeRight 21 -> 32
  0024    | GetConstantMutable 1: {_0_}
  0026    | GetLocalMove l2
  0028    | GetLocalMove l3
  0030    | InsertKeyVal 0
  0032    | End
  ========================================
  
  ================2:@main=================
  object(alpha, digit) -> {"a": A, ..._}
  ========================================
  0000    | PushVar A
  0002    | MatchReserve 2
  0004    | GetConstant 0: object
  0006    | GetConstant 1: alpha
  0008    | GetConstant 2: digit
  0010    | CallFunction 2
  0012    | JumpIfFailure 12 -> 45
  0015    | MatchScrutinee r1
  0017    | MatchType r1 object fail->41
  0022    | MatchCount r1 >=1 fail->41
  0028    | MatchKey r2 r1["a"] fail->41
  0035    | MatchBind l0 r2
  0038    | Jump 38 -> 42
  0041    | MatchFail
  0042    | MatchRelease r1 2
  0045    | End
  ========================================

  $ possum -p 'object(alpha, digit) -> {..._, "a": A}' -i 'a1b2'
  
  ================3:alpha=================
  alpha = "a".."z" | "A".."Z"
  ========================================
  0000    | SetInputMark
  0001    | ParseCodepointRange 'a'..'z'
  0004    | Or 4 -> 10
  0007    | ParseCodepointRange 'A'..'Z'
  0010    | End
  ========================================
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ===============10:object================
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
  
  ================10:pair=================
  pair(key, value) = key -> K & value -> V $ {K: V}
  ========================================
  0000    | PushVar K
  0002    | PushVar V
  0004    | CallFunctionLocal l0
  0006    | JumpIfFailure 6 -> 11
  0009    | BindLocal l2
  0011    | TakeRight 11 -> 32
  0014    | CallFunctionLocal l1
  0016    | JumpIfFailure 16 -> 21
  0019    | BindLocal l3
  0021    | TakeRight 21 -> 32
  0024    | GetConstantMutable 1: {_0_}
  0026    | GetLocalMove l2
  0028    | GetLocalMove l3
  0030    | InsertKeyVal 0
  0032    | End
  ========================================
  
  ================2:@main=================
  object(alpha, digit) -> {..._, "a": A}
  ========================================
  0000    | PushVar A
  0002    | MatchReserve 2
  0004    | GetConstant 0: object
  0006    | GetConstant 1: alpha
  0008    | GetConstant 2: digit
  0010    | CallFunction 2
  0012    | JumpIfFailure 12 -> 45
  0015    | MatchScrutinee r1
  0017    | MatchType r1 object fail->41
  0022    | MatchCount r1 >=1 fail->41
  0028    | MatchKey r2 r1["a"] fail->41
  0035    | MatchBind l0 r2
  0038    | Jump 38 -> 42
  0041    | MatchFail
  0042    | MatchRelease r1 2
  0045    | End
  ========================================

  $ possum -p 'object(alpha, digit) -> {"a": _, "b": B}' -i 'a1b2'
  
  ================3:alpha=================
  alpha = "a".."z" | "A".."Z"
  ========================================
  0000    | SetInputMark
  0001    | ParseCodepointRange 'a'..'z'
  0004    | Or 4 -> 10
  0007    | ParseCodepointRange 'A'..'Z'
  0010    | End
  ========================================
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ===============10:object================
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
  
  ================10:pair=================
  pair(key, value) = key -> K & value -> V $ {K: V}
  ========================================
  0000    | PushVar K
  0002    | PushVar V
  0004    | CallFunctionLocal l0
  0006    | JumpIfFailure 6 -> 11
  0009    | BindLocal l2
  0011    | TakeRight 11 -> 32
  0014    | CallFunctionLocal l1
  0016    | JumpIfFailure 16 -> 21
  0019    | BindLocal l3
  0021    | TakeRight 21 -> 32
  0024    | GetConstantMutable 1: {_0_}
  0026    | GetLocalMove l2
  0028    | GetLocalMove l3
  0030    | InsertKeyVal 0
  0032    | End
  ========================================
  
  ================2:@main=================
  object(alpha, digit) -> {"a": _, "b": B}
  ========================================
  0000    | PushVar B
  0002    | MatchReserve 3
  0004    | GetConstant 0: object
  0006    | GetConstant 1: alpha
  0008    | GetConstant 2: digit
  0010    | CallFunction 2
  0012    | JumpIfFailure 12 -> 52
  0015    | MatchScrutinee r1
  0017    | MatchType r1 object fail->48
  0022    | MatchCount r1 ==2 fail->48
  0028    | MatchKey r3 r1["a"] fail->48
  0035    | MatchKey r2 r1["b"] fail->48
  0042    | MatchBind l0 r2
  0045    | Jump 45 -> 49
  0048    | MatchFail
  0049    | MatchRelease r1 3
  0052    | End
  ========================================

  $ possum -p 'array(digit) -> [...A]' -i '123'
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ================7:array=================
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
  
  ================7:tuple1================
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
  
  ================2:@main=================
  array(digit) -> [...A]
  ========================================
  0000    | PushVar A
  0002    | MatchReserve 2
  0004    | GetConstant 0: array
  0006    | GetConstant 1: digit
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 41
  0013    | MatchScrutinee r1
  0015    | MatchType r1 array fail->37
  0020    | MatchCount r1 >=0 fail->37
  0026    | MatchSlice r2 r1[0..^0]
  0031    | MatchBind l0 r2
  0034    | Jump 34 -> 38
  0037    | MatchFail
  0038    | MatchRelease r1 2
  0041    | End
  ========================================

  $ possum -p 'object(alpha, digit) -> {...O}' -i 'a1b2'
  
  ================3:alpha=================
  alpha = "a".."z" | "A".."Z"
  ========================================
  0000    | SetInputMark
  0001    | ParseCodepointRange 'a'..'z'
  0004    | Or 4 -> 10
  0007    | ParseCodepointRange 'A'..'Z'
  0010    | End
  ========================================
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ===============10:object================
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
  
  ================10:pair=================
  pair(key, value) = key -> K & value -> V $ {K: V}
  ========================================
  0000    | PushVar K
  0002    | PushVar V
  0004    | CallFunctionLocal l0
  0006    | JumpIfFailure 6 -> 11
  0009    | BindLocal l2
  0011    | TakeRight 11 -> 32
  0014    | CallFunctionLocal l1
  0016    | JumpIfFailure 16 -> 21
  0019    | BindLocal l3
  0021    | TakeRight 21 -> 32
  0024    | GetConstantMutable 1: {_0_}
  0026    | GetLocalMove l2
  0028    | GetLocalMove l3
  0030    | InsertKeyVal 0
  0032    | End
  ========================================
  
  ================2:@main=================
  object(alpha, digit) -> {...O}
  ========================================
  0000    | PushVar O
  0002    | MatchReserve 2
  0004    | GetConstant 0: object
  0006    | GetConstant 1: alpha
  0008    | GetConstant 2: digit
  0010    | CallFunction 2
  0012    | JumpIfFailure 12 -> 37
  0015    | MatchScrutinee r1
  0017    | MatchType r1 object fail->33
  0022    | MatchObjectRest r2 r1 \ []
  0027    | MatchBind l0 r2
  0030    | Jump 30 -> 34
  0033    | MatchFail
  0034    | MatchRelease r1 2
  0037    | End
  ========================================

  $ possum -p '"abc" -> "%(S)"' -i 'abc'
  
  ================2:@main=================
  "abc" -> "%(S)"
  ========================================
  0000    | PushVar S
  0002    | MatchReserve 2
  0004    | CallFunctionConstant 0: "abc"
  0006    | JumpIfFailure 6 -> 37
  0009    | MatchScrutinee r1
  0011    | MatchType r1 string fail->33
  0016    | MatchCount r1 >=0 fail->33
  0022    | MatchSlice r2 r1[0..^0]
  0027    | MatchBind l0 r2
  0030    | Jump 30 -> 34
  0033    | MatchFail
  0034    | MatchRelease r1 2
  0037    | End
  ========================================

  $ possum -p '"null" -> "%(null)"' -i 'null'
  
  ================2:@main=================
  "null" -> "%(null)"
  ========================================
  0000    | MatchReserve 3
  0002    | CallFunctionConstant 0: "null"
  0004    | JumpIfFailure 4 -> 41
  0007    | MatchScrutinee r0
  0009    | MatchType r0 string fail->37
  0014    | MatchSpanInit r0 front=r1 end=r2
  0018    | MatchStrLit r0 cursor=r1 opp=r2 front "null" fail->37
  0027    | MatchCmp r1 == r2 fail->37
  0034    | Jump 34 -> 38
  0037    | MatchFail
  0038    | MatchRelease r0 3
  0041    | End
  ========================================

  $ possum -p '"null" -> "%(null + N)" $ N' -i 'null'
  
  ================2:@main=================
  "null" -> "%(null + N)" $ N
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 2
  0004    | CallFunctionConstant 0: "null"
  0006    | JumpIfFailure 6 -> 37
  0009    | MatchScrutinee r1
  0011    | MatchType r1 string fail->33
  0016    | MatchCount r1 >=0 fail->33
  0022    | MatchSlice r2 r1[0..^0]
  0027    | MatchBind l0 r2
  0030    | Jump 30 -> 34
  0033    | MatchFail
  0034    | MatchRelease r1 2
  0037    | TakeRight 37 -> 42
  0040    | GetLocalMove l0
  0042    | End
  ========================================

  $ possum -p '"true" -> "%(true + B)" $ B' -i 'true'
  
  ================2:@main=================
  "true" -> "%(true + B)" $ B
  ========================================
  0000    | PushVar B
  0002    | MatchReserve 3
  0004    | CallFunctionConstant 0: "true"
  0006    | JumpIfFailure 6 -> 39
  0009    | MatchScrutinee r1
  0011    | MatchType r1 string fail->35
  0016    | MatchCast r2 <- bool r1 fail->35
  0022    | MatchMergeBool r3 r2 claim true fail->35
  0029    | MatchBind l0 r3
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchRelease r1 3
  0039    | TakeRight 39 -> 44
  0042    | GetLocalMove l0
  0044    | End
  ========================================

  $ possum -p '"123" -> "%(0 + N)"' -i '123'
  
  ================2:@main=================
  "123" -> "%(0 + N)"
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 2
  0004    | CallFunctionConstant 0: "123"
  0006    | JumpIfFailure 6 -> 32
  0009    | MatchScrutinee r1
  0011    | MatchType r1 string fail->28
  0016    | MatchCast r2 <- num r1 fail->28
  0022    | MatchBind l0 r2
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchRelease r1 2
  0032    | End
  ========================================

  $ possum -p '"123" -> "%(N + 1)"' -i '123'
  
  ================2:@main=================
  "123" -> "%(N + 1)"
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 3
  0004    | CallFunctionConstant 0: "123"
  0006    | JumpIfFailure 6 -> 40
  0009    | MatchScrutinee r1
  0011    | MatchType r1 string fail->36
  0016    | MatchCast r2 <- num r1 fail->36
  0022    | MatchMergeNum r3 r2 - 1 fail->36
  0030    | MatchBind l0 r3
  0033    | Jump 33 -> 37
  0036    | MatchFail
  0037    | MatchRelease r1 3
  0040    | End
  ========================================

  $ possum -p '"[1,2,3]" -> "%([...A])"' -i '[1,2,3]'
  
  ================2:@main=================
  "[1,2,3]" -> "%([...A])"
  ========================================
  0000    | PushVar A
  0002    | MatchReserve 4
  0004    | CallFunctionConstant 0: "[1,2,3]"
  0006    | JumpIfFailure 6 -> 63
  0009    | MatchScrutinee r1
  0011    | MatchType r1 string fail->59
  0016    | MatchCast r2 <- json r1 fail->59
  0022    | MatchSubScrutinee r3 ^r2
  0025    | MatchType r3 array fail->47
  0030    | MatchCount r3 >=0 fail->47
  0036    | MatchSlice r4 r3[0..^0]
  0041    | MatchBind l0 r4
  0044    | Jump 44 -> 53
  0047    | MatchRelease r3 2
  0050    | MatchRefail fail->59
  0053    | MatchRelease r3 2
  0056    | Jump 56 -> 60
  0059    | MatchFail
  0060    | MatchRelease r1 2
  0063    | End
  ========================================

  $ possum -p '`{"a": 1, "b": 2}` -> "%({..._})"' -i '{"a": 1, "b": 2}'
  
  ================2:@main=================
  `{"a": 1, "b": 2}` -> "%({..._})"
  ========================================
  0000    | MatchReserve 3
  0002    | CallFunctionConstant 0: "{"a": 1, "b": 2}"
  0004    | JumpIfFailure 4 -> 47
  0007    | MatchScrutinee r0
  0009    | MatchType r0 string fail->43
  0014    | MatchCast r1 <- json r0 fail->43
  0020    | MatchSubScrutinee r2 ^r1
  0023    | MatchType r2 object fail->31
  0028    | Jump 28 -> 37
  0031    | MatchRelease r2 1
  0034    | MatchRefail fail->43
  0037    | MatchRelease r2 1
  0040    | Jump 40 -> 44
  0043    | MatchFail
  0044    | MatchRelease r0 2
  0047    | End
  ========================================

  $ possum -p '"abcabcabc" -> "%( `abc` * N)" $ N' -i 'abcabcabc'
  
  ================2:@main=================
  "abcabcabc" -> "%( `abc` * N)" $ N
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 3
  0004    | CallFunctionConstant 0: "abcabcabc"
  0006    | JumpIfFailure 6 -> 48
  0009    | MatchScrutinee r1
  0011    | MatchType r1 string fail->44
  0016    | MatchSubScrutinee r2 ^r1
  0019    | PushString "abc"
  0021    | MatchRepeatValue r2 r3 fail->32
  0026    | MatchBind l0 r3
  0029    | Jump 29 -> 38
  0032    | MatchRelease r2 2
  0035    | MatchRefail fail->44
  0038    | MatchRelease r2 2
  0041    | Jump 41 -> 45
  0044    | MatchFail
  0045    | MatchRelease r1 1
  0048    | TakeRight 48 -> 53
  0051    | GetLocalMove l0
  0053    | End
  ========================================

A repeat segment between literals: the cursor scheduler chomps the fixed
prefix and suffix, MatchSpanRest takes the residual span, and the repeat
matches it in a child window.

  $ possum -p '"pre_ababab_end" -> "pre_%(`ab` * N)_end" $ N' -i 'pre_ababab_end'
  
  ================2:@main=================
  "pre_ababab_end" -> "pre_%(`ab` * N)_end" $ N
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 6
  0004    | CallFunctionConstant 0: "pre_ababab_end"
  0006    | JumpIfFailure 6 -> 75
  0009    | MatchScrutinee r1
  0011    | MatchType r1 string fail->71
  0016    | MatchSpanInit r1 front=r2 end=r3
  0020    | MatchStrLit r1 cursor=r2 opp=r3 front "pre_" fail->71
  0029    | MatchStrLit r1 cursor=r3 opp=r2 back "_end" fail->71
  0038    | MatchSpanRest r4 r1[r2..r3]
  0043    | MatchSubScrutinee r5 ^r4
  0046    | PushString "ab"
  0048    | MatchRepeatValue r5 r6 fail->59
  0053    | MatchBind l0 r6
  0056    | Jump 56 -> 65
  0059    | MatchRelease r5 2
  0062    | MatchRefail fail->71
  0065    | MatchRelease r5 2
  0068    | Jump 68 -> 72
  0071    | MatchFail
  0072    | MatchRelease r1 4
  0075    | TakeRight 75 -> 80
  0078    | GetLocalMove l0
  0080    | End
  ========================================

  $ possum -p '"prefix123123suffix" -> "%(`prefix` + (`123` * N) + `suffix`)" $ N' -i 'prefix123123suffix'
  [UnsupportedPattern]
  [1]

  $ possum -p '"" -> ("" * N)' -i ''
  
  ================2:@main=================
  "" -> ("" * N)
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 2
  0004    | PushEmptyString
  0005    | JumpIfFailure 5 -> 26
  0008    | MatchScrutinee r1
  0010    | PushEmptyString
  0011    | MatchRepeatValue r1 r2 fail->22
  0016    | MatchBind l0 r2
  0019    | Jump 19 -> 23
  0022    | MatchFail
  0023    | MatchRelease r1 2
  0026    | End
  ========================================

  $ possum -p '"" -> "%(`` * N)"' -i ''
  
  ================2:@main=================
  "" -> "%(`` * N)"
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 3
  0004    | PushEmptyString
  0005    | JumpIfFailure 5 -> 46
  0008    | MatchScrutinee r1
  0010    | MatchType r1 string fail->42
  0015    | MatchSubScrutinee r2 ^r1
  0018    | PushEmptyString
  0019    | MatchRepeatValue r2 r3 fail->30
  0024    | MatchBind l0 r3
  0027    | Jump 27 -> 36
  0030    | MatchRelease r2 2
  0033    | MatchRefail fail->42
  0036    | MatchRelease r2 2
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchRelease r1 1
  0046    | End
  ========================================

  $ possum -p '"" $ 0 -> (0 * N)' -i ''
  
  ================2:@main=================
  "" $ 0 -> (0 * N)
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 2
  0004    | PushInteger 0
  0006    | JumpIfFailure 6 -> 28
  0009    | MatchScrutinee r1
  0011    | PushInteger 0
  0013    | MatchRepeatValue r1 r2 fail->24
  0018    | MatchBind l0 r2
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchRelease r1 2
  0028    | End
  ========================================

  $ possum -p 'const($true) -> (true * N)' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const($true) -> (true * N)
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 2
  0004    | GetConstant 0: const
  0006    | PushTrue
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 30
  0012    | MatchScrutinee r1
  0014    | PushTrue
  0015    | MatchRepeatValue r1 r2 fail->26
  0020    | MatchBind l0 r2
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchRelease r1 2
  0030    | End
  ========================================

  $ possum -p 'const($false) -> (false * N)' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const($false) -> (false * N)
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 2
  0004    | GetConstant 0: const
  0006    | PushFalse
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 30
  0012    | MatchScrutinee r1
  0014    | PushFalse
  0015    | MatchRepeatValue r1 r2 fail->26
  0020    | MatchBind l0 r2
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchRelease r1 2
  0030    | End
  ========================================

  $ possum -p 'Double(N) = N + N; 6 -> Double(1 + 2)' -i ''
  
  ================2:Double================
  Double(N) = N + N
  ========================================
  0000    | GetLocal l0
  0002    | JumpIfFailure 2 -> 8
  0005    | GetLocalMove l0
  0007    | Merge
  0008    | End
  ========================================
  
  ================2:@main=================
  6 -> Double(1 + 2)
  ========================================
  0000    | MatchReserve 1
  0002    | ParseNumberStringChar 6
  0004    | JumpIfFailure 4 -> 26
  0007    | MatchScrutinee r0
  0009    | GetConstant 0: Double
  0011    | PushInteger 3
  0013    | CallFunction 1
  0015    | MatchEval r0 fail->22
  0019    | Jump 19 -> 23
  0022    | MatchFail
  0023    | MatchRelease r0 1
  0026    | End
  ========================================

  $ possum -p '_Inc(N) = N + 1 ; 6 -> _Inc(5)' -i '6'
  
  =================2:_Inc=================
  _Inc(N) = N + 1
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 8
  0005    | PushInteger 1
  0007    | Merge
  0008    | End
  ========================================
  
  ================2:@main=================
  6 -> _Inc(5)
  ========================================
  0000    | MatchReserve 1
  0002    | ParseNumberStringChar 6
  0004    | JumpIfFailure 4 -> 26
  0007    | MatchScrutinee r0
  0009    | GetConstant 0: _Inc
  0011    | PushInteger 5
  0013    | CallFunction 1
  0015    | MatchEval r0 fail->22
  0019    | Jump 19 -> 23
  0022    | MatchFail
  0023    | MatchRelease r0 1
  0026    | End
  ========================================

  $ possum -p 'Double(F, N) = F(N) + F(N) ; Inc(N) = N + 1 ; ("" $ 4) -> Double(Inc, 1)' -i ''
  
  ================2:Double================
  Double(F, N) = F(N) + F(N)
  ========================================
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 16
  0009    | GetLocalMove l0
  0011    | GetLocalMove l1
  0013    | CallFunction 1
  0015    | Merge
  0016    | End
  ========================================
  
  =================2:Inc==================
  Inc(N) = N + 1
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 8
  0005    | PushInteger 1
  0007    | Merge
  0008    | End
  ========================================
  
  ================2:@main=================
  ("" $ 4) -> Double(Inc, 1)
  ========================================
  0000    | MatchReserve 1
  0002    | PushInteger 4
  0004    | JumpIfFailure 4 -> 28
  0007    | MatchScrutinee r0
  0009    | GetConstant 0: Double
  0011    | GetConstant 1: Inc
  0013    | PushInteger 1
  0015    | CallFunction 2
  0017    | MatchEval r0 fail->24
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchRelease r0 1
  0028    | End
  ========================================

  $ possum -p '"-3" -> "%(-(1..5))"' -i '-3'
  
  ================2:@main=================
  "-3" -> "%(-(1..5))"
  ========================================
  0000    | MatchReserve 2
  0002    | CallFunctionConstant 0: "-3"
  0004    | JumpIfFailure 4 -> 48
  0007    | MatchScrutinee r0
  0009    | MatchType r0 string fail->44
  0014    | MatchCast r1 <- num r0 fail->44
  0020    | MatchType r1 num_or_codepoint fail->44
  0025    | MatchBound r1 lo -5 fail->44
  0033    | MatchBound r1 hi -1 fail->44
  0041    | Jump 41 -> 45
  0044    | MatchFail
  0045    | MatchRelease r0 2
  0048    | End
  ========================================

  $ possum -p '"a-3" -> "a%(-(1..5))"' -i 'a-3'
  
  ================2:@main=================
  "a-3" -> "a%(-(1..5))"
  ========================================
  0000    | MatchReserve 4
  0002    | CallFunctionConstant 0: "a-3"
  0004    | JumpIfFailure 4 -> 66
  0007    | MatchScrutinee r0
  0009    | MatchType r0 string fail->62
  0014    | MatchSpanInit r0 front=r1 end=r2
  0018    | MatchStrLit r0 cursor=r1 opp=r2 front "a" fail->62
  0027    | MatchSpanRest r3 r0[r1..r2]
  0032    | MatchCast r3 <- num r3 fail->62
  0038    | MatchType r3 num_or_codepoint fail->62
  0043    | MatchBound r3 lo -5 fail->62
  0051    | MatchBound r3 hi -1 fail->62
  0059    | Jump 59 -> 63
  0062    | MatchFail
  0063    | MatchRelease r0 4
  0066    | End
  ========================================

  $ possum -p '-4 -> (2 * -(1..5))' -i '-4'
  
  ================2:@main=================
  -4 -> (2 * -(1..5))
  ========================================
  0000    | MatchReserve 2
  0002    | CallFunctionConstant 0: -4
  0004    | JumpIfFailure 4 -> 44
  0007    | MatchScrutinee r0
  0009    | PushInteger 2
  0011    | MatchRepeatValue r0 r1 fail->40
  0016    | MatchType r1 num_or_codepoint fail->40
  0021    | MatchBound r1 lo -5 fail->40
  0029    | MatchBound r1 hi -1 fail->40
  0037    | Jump 37 -> 41
  0040    | MatchFail
  0041    | MatchRelease r0 2
  0044    | End
  ========================================

  $ possum -p '"aa" -> ("a" * -(1..2))' -i 'aa'
  
  ================2:@main=================
  "aa" -> ("a" * -(1..2))
  ========================================
  0000    | MatchReserve 2
  0002    | CallFunctionConstant 0: "aa"
  0004    | JumpIfFailure 4 -> 44
  0007    | MatchScrutinee r0
  0009    | PushString "a"
  0011    | MatchRepeatValue r0 r1 fail->40
  0016    | MatchType r1 num_or_codepoint fail->40
  0021    | MatchBound r1 lo -2 fail->40
  0029    | MatchBound r1 hi -1 fail->40
  0037    | Jump 37 -> 41
  0040    | MatchFail
  0041    | MatchRelease r0 2
  0044    | End
  ========================================

  $ possum -p 'Inc(A) = A + 1 ; "" $ [1, 2] -> [N, Inc(N)]' -i ''
  
  =================2:Inc==================
  Inc(A) = A + 1
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 8
  0005    | PushInteger 1
  0007    | Merge
  0008    | End
  ========================================
  
  ================2:@main=================
  "" $ [1, 2] -> [N, Inc(N)]
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 3
  0004    | GetConstant 0: [1, 2]
  0006    | JumpIfFailure 6 -> 52
  0009    | MatchScrutinee r1
  0011    | MatchType r1 array fail->48
  0016    | MatchCount r1 ==2 fail->48
  0022    | MatchElem r2 r1[0]
  0027    | MatchBind l0 r2
  0030    | MatchElem r3 r1[1]
  0035    | GetConstant 1: Inc
  0037    | GetLocalMove l0
  0039    | CallFunction 1
  0041    | MatchEval r3 fail->48
  0045    | Jump 45 -> 49
  0048    | MatchFail
  0049    | MatchRelease r1 3
  0052    | End
  ========================================

  $ possum -p 'Inc(A) = A + 1 ; "" $ [2, 1] -> [Inc(N), N]' -i ''
  
  =================2:Inc==================
  Inc(A) = A + 1
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 8
  0005    | PushInteger 1
  0007    | Merge
  0008    | End
  ========================================
  
  ================2:@main=================
  "" $ [2, 1] -> [Inc(N), N]
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 3
  0004    | GetConstant 0: [2, 1]
  0006    | JumpIfFailure 6 -> 52
  0009    | MatchScrutinee r1
  0011    | MatchType r1 array fail->48
  0016    | MatchCount r1 ==2 fail->48
  0022    | MatchElem r3 r1[1]
  0027    | MatchBind l0 r3
  0030    | MatchElem r2 r1[0]
  0035    | GetConstant 1: Inc
  0037    | GetLocalMove l0
  0039    | CallFunction 1
  0041    | MatchEval r2 fail->48
  0045    | Jump 45 -> 49
  0048    | MatchFail
  0049    | MatchRelease r1 3
  0052    | End
  ========================================

  $ possum -p 'Inc(A) = A + 1 ; 3 -> Inc(Inc(1))' -i '3'
  
  =================2:Inc==================
  Inc(A) = A + 1
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 8
  0005    | PushInteger 1
  0007    | Merge
  0008    | End
  ========================================
  
  ================2:@main=================
  3 -> Inc(Inc(1))
  ========================================
  0000    | MatchReserve 1
  0002    | ParseNumberStringChar 3
  0004    | JumpIfFailure 4 -> 30
  0007    | MatchScrutinee r0
  0009    | GetConstant 0: Inc
  0011    | GetConstant 0: Inc
  0013    | PushInteger 1
  0015    | CallFunction 1
  0017    | CallFunction 1
  0019    | MatchEval r0 fail->26
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchRelease r0 1
  0030    | End
  ========================================

  $ possum -p 'Inc(A) = A + 1 ; "" $ [1, 3] -> [N, Inc(N + 1)]' -i ''
  
  =================2:Inc==================
  Inc(A) = A + 1
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 8
  0005    | PushInteger 1
  0007    | Merge
  0008    | End
  ========================================
  
  ================2:@main=================
  "" $ [1, 3] -> [N, Inc(N + 1)]
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 3
  0004    | GetConstant 0: [1, 3]
  0006    | JumpIfFailure 6 -> 58
  0009    | MatchScrutinee r1
  0011    | MatchType r1 array fail->54
  0016    | MatchCount r1 ==2 fail->54
  0022    | MatchElem r2 r1[0]
  0027    | MatchBind l0 r2
  0030    | MatchElem r3 r1[1]
  0035    | GetConstant 1: Inc
  0037    | GetLocalMove l0
  0039    | JumpIfFailure 39 -> 45
  0042    | PushInteger 1
  0044    | Merge
  0045    | CallFunction 1
  0047    | MatchEval r3 fail->54
  0051    | Jump 51 -> 55
  0054    | MatchFail
  0055    | MatchRelease r1 3
  0058    | End
  ========================================

  $ possum -p '"" $ {"pt": [3, 4]} -> {K: [X, Y]} $ [K, X, Y]' -i ''
  
  ================2:@main=================
  "" $ {"pt": [3, 4]} -> {K: [X, Y]} $ [K, X, Y]
  ========================================
  0000    | PushVar K
  0002    | PushVar X
  0004    | PushVar Y
  0006    | MatchReserve 8
  0008    | GetConstantMutable 0: {_0_}
  0010    | PushString "pt"
  0012    | GetConstant 1: [3, 4]
  0014    | InsertKeyVal 0
  0016    | JumpIfFailure 16 -> 101
  0019    | MatchScrutinee r3
  0021    | MatchClaimSeed r4 <- []
  0025    | MatchType r3 object fail->97
  0030    | MatchCount r3 ==1 fail->97
  0036    | MatchIterInit r7
  0038    | MatchClaimScan key=r5 val=r6 src=r3 cursor=r7 claims=r4 fail->97
  0046    | MatchBind l0 r5
  0049    | MatchSubScrutinee r8 ^r6
  0052    | MatchType r8 array fail->82
  0057    | MatchCount r8 ==2 fail->82
  0063    | MatchElem r9 r8[0]
  0068    | MatchBind l1 r9
  0071    | MatchElem r10 r8[1]
  0076    | MatchBind l2 r10
  0079    | Jump 79 -> 88
  0082    | MatchRelease r8 3
  0085    | JumpBack 85 -> 38
  0088    | MatchRelease r8 3
  0091    | MatchClaimAdd r4 r5
  0094    | Jump 94 -> 98
  0097    | MatchFail
  0098    | MatchRelease r3 5
  0101    | TakeRight 101 -> 118
  0104    | GetConstantMutable 3: [_, _, _]
  0106    | GetLocalMove l0
  0108    | InsertAtIndex 0
  0110    | GetLocalMove l1
  0112    | InsertAtIndex 1
  0114    | GetLocalMove l2
  0116    | InsertAtIndex 2
  0118    | End
  ========================================

  $ possum -p 'Inc(N) = "" $ N + 1 ; ("" $ [1, -2, 3]) -> [1, -Inc(1), 3]' -i ''
  
  =================2:Inc==================
  Inc(N) = "" $ N + 1
  ========================================
  0000    | PushEmptyString
  0001    | TakeRight 1 -> 6
  0004    | GetLocalMove l0
  0006    | JumpIfFailure 6 -> 12
  0009    | PushInteger 1
  0011    | Merge
  0012    | End
  ========================================
  
  ================2:@main=================
  ("" $ [1, -2, 3]) -> [1, -Inc(1), 3]
  ========================================
  0000    | MatchReserve 4
  0002    | GetConstant 0: [1, -2, 3]
  0004    | JumpIfFailure 4 -> 67
  0007    | MatchScrutinee r0
  0009    | MatchType r0 array fail->63
  0014    | MatchCount r0 ==3 fail->63
  0020    | MatchElem r1 r0[0]
  0025    | MatchCmp r1 == 1 fail->63
  0032    | MatchElem r2 r0[1]
  0037    | GetConstant 2: Inc
  0039    | PushInteger 1
  0041    | CallFunction 1
  0043    | NegateNumber
  0044    | MatchEval r2 fail->63
  0048    | MatchElem r3 r0[2]
  0053    | MatchCmp r3 == 3 fail->63
  0060    | Jump 60 -> 64
  0063    | MatchFail
  0064    | MatchRelease r0 4
  0067    | End
  ========================================

  $ possum -p 'Check(Y) = [1, -2, 3] -> [1, -Y, 3] ; "" $ Check(2)' -i ''
  
  ================2:Check=================
  Check(Y) = [1, -2, 3] -> [1, -Y, 3]
  ========================================
  0000    | MatchReserve 4
  0002    | GetConstant 0: [1, -2, 3]
  0004    | JumpIfFailure 4 -> 63
  0007    | MatchScrutinee r1
  0009    | MatchType r1 array fail->59
  0014    | MatchCount r1 ==3 fail->59
  0020    | MatchElem r2 r1[0]
  0025    | MatchCmp r2 == 1 fail->59
  0032    | MatchElem r3 r1[1]
  0037    | GetLocalMove l0
  0039    | NegateNumber
  0040    | MatchEval r3 fail->59
  0044    | MatchElem r4 r1[2]
  0049    | MatchCmp r4 == 3 fail->59
  0056    | Jump 56 -> 60
  0059    | MatchFail
  0060    | MatchRelease r1 4
  0063    | End
  ========================================
  
  ================2:@main=================
  "" $ Check(2)
  ========================================
  0000    | GetConstant 3: Check
  0002    | PushInteger 2
  0004    | CallTailFunction 1
  0006    | End
  ========================================

  $ possum -p 'F = "" $ [1] ; ("" $ [1, 1]) -> (F() * 2)' -i ''
  
  ==================2:F===================
  F = "" $ [1]
  ========================================
  0000    | PushEmptyString
  0001    | TakeRight 1 -> 6
  0004    | GetConstant 0: [1]
  0006    | End
  ========================================
  
  ================2:@main=================
  ("" $ [1, 1]) -> (F() * 2)
  ========================================
  0000    | MatchReserve 2
  0002    | GetConstant 1: [1, 1]
  0004    | JumpIfFailure 4 -> 30
  0007    | MatchScrutinee r0
  0009    | CallFunctionConstant 2: F
  0011    | MatchRepeatValue r0 r1 fail->26
  0016    | MatchCmp r1 == 2 fail->26
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchRelease r0 2
  0030    | End
  ========================================

  $ possum -p '(("" $ "pt") -> K) & (const({"a": 1, "pt": [3, 4]}) -> {K: [X, Y], ..._}) $ [X, Y]' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  (("" $ "pt") -> K) & (const({"a": 1, "pt": [3, 4]}) -> {K: [X, Y], ..._}) $ [X, Y]
  ========================================
  0000    | PushVar K
  0002    | PushVar X
  0004    | PushVar Y
  0006    | MatchReserve 7
  0008    | PushString "pt"
  0010    | JumpIfFailure 10 -> 15
  0013    | BindLocal l0
  0015    | TakeRight 15 -> 124
  0018    | GetConstant 0: const
  0020    | GetConstantMutable 1: {"a": 1, _1_}
  0022    | PushString "pt"
  0024    | GetConstant 2: [3, 4]
  0026    | InsertKeyVal 1
  0028    | CallFunction 1
  0030    | JumpIfFailure 30 -> 111
  0033    | MatchScrutinee r3
  0035    | MatchClaimSeed r4 <- []
  0039    | MatchType r3 object fail->107
  0044    | MatchCount r3 >=1 fail->107
  0050    | GetLocalMove l0
  0052    | MatchClaimKey key=r5 val=r6 src=r3 claims=r4 fail->107
  0059    | MatchSubScrutinee r7 ^r6
  0062    | MatchType r7 array fail->92
  0067    | MatchCount r7 ==2 fail->92
  0073    | MatchElem r8 r7[0]
  0078    | MatchBind l1 r8
  0081    | MatchElem r9 r7[1]
  0086    | MatchBind l2 r9
  0089    | Jump 89 -> 98
  0092    | MatchRelease r7 3
  0095    | MatchRefail fail->107
  0098    | MatchRelease r7 3
  0101    | MatchClaimAdd r4 r5
  0104    | Jump 104 -> 108
  0107    | MatchFail
  0108    | MatchRelease r3 4
  0111    | TakeRight 111 -> 124
  0114    | GetConstantMutable 4: [_, _]
  0116    | GetLocalMove l1
  0118    | InsertAtIndex 0
  0120    | GetLocalMove l2
  0122    | InsertAtIndex 1
  0124    | End
  ========================================

  $ possum -p '(("" $ "pt") -> K) & (const({"pt": {"x": 9}}) -> {K: {"x": X}, ..._}) $ X' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  (("" $ "pt") -> K) & (const({"pt": {"x": 9}}) -> {K: {"x": X}, ..._}) $ X
  ========================================
  0000    | PushVar K
  0002    | PushVar X
  0004    | MatchReserve 6
  0006    | PushString "pt"
  0008    | JumpIfFailure 8 -> 13
  0011    | BindLocal l0
  0013    | TakeRight 13 -> 108
  0016    | GetConstant 0: const
  0018    | GetConstantMutable 1: {_0_}
  0020    | PushString "pt"
  0022    | GetConstant 2: {"x": 9}
  0024    | InsertKeyVal 0
  0026    | CallFunction 1
  0028    | JumpIfFailure 28 -> 103
  0031    | MatchScrutinee r2
  0033    | MatchClaimSeed r3 <- []
  0037    | MatchType r2 object fail->99
  0042    | MatchCount r2 >=1 fail->99
  0048    | GetLocalMove l0
  0050    | MatchClaimKey key=r4 val=r5 src=r2 claims=r3 fail->99
  0057    | MatchSubScrutinee r6 ^r5
  0060    | MatchType r6 object fail->84
  0065    | MatchCount r6 ==1 fail->84
  0071    | MatchKey r7 r6["x"] fail->84
  0078    | MatchBind l1 r7
  0081    | Jump 81 -> 90
  0084    | MatchRelease r6 2
  0087    | MatchRefail fail->99
  0090    | MatchRelease r6 2
  0093    | MatchClaimAdd r3 r4
  0096    | Jump 96 -> 100
  0099    | MatchFail
  0100    | MatchRelease r2 4
  0103    | TakeRight 103 -> 108
  0106    | GetLocalMove l1
  0108    | End
  ========================================

  $ possum -p '(("" $ "a") -> K) & (const({"a": 5}) -> {K: [X, Y]}) $ X' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  (("" $ "a") -> K) & (const({"a": 5}) -> {K: [X, Y]}) $ X
  ========================================
  0000    | PushVar K
  0002    | PushVar X
  0004    | PushVar Y
  0006    | MatchReserve 7
  0008    | PushString "a"
  0010    | JumpIfFailure 10 -> 15
  0013    | BindLocal l0
  0015    | TakeRight 15 -> 110
  0018    | GetConstant 0: const
  0020    | GetConstant 1: {"a": 5}
  0022    | CallFunction 1
  0024    | JumpIfFailure 24 -> 105
  0027    | MatchScrutinee r3
  0029    | MatchClaimSeed r4 <- []
  0033    | MatchType r3 object fail->101
  0038    | MatchCount r3 ==1 fail->101
  0044    | GetLocalMove l0
  0046    | MatchClaimKey key=r5 val=r6 src=r3 claims=r4 fail->101
  0053    | MatchSubScrutinee r7 ^r6
  0056    | MatchType r7 array fail->86
  0061    | MatchCount r7 ==2 fail->86
  0067    | MatchElem r8 r7[0]
  0072    | MatchBind l1 r8
  0075    | MatchElem r9 r7[1]
  0080    | MatchBind l2 r9
  0083    | Jump 83 -> 92
  0086    | MatchRelease r7 3
  0089    | MatchRefail fail->101
  0092    | MatchRelease r7 3
  0095    | MatchClaimAdd r4 r5
  0098    | Jump 98 -> 102
  0101    | MatchFail
  0102    | MatchRelease r3 4
  0105    | TakeRight 105 -> 110
  0108    | GetLocalMove l1
  0110    | End
  ========================================

  $ possum -p 'Field = "" $ "email" ; ("" $ {"email": 5, "other": 9}) -> {Field: V, ..._} $ V' -i ''
  
  ================2:Field=================
  Field = "" $ "email"
  ========================================
  0000    | PushEmptyString
  0001    | TakeRight 1 -> 6
  0004    | PushString "email"
  0006    | End
  ========================================
  
  ================2:@main=================
  ("" $ {"email": 5, "other": 9}) -> {Field: V, ..._} $ V
  ========================================
  0000    | PushVar V
  0002    | MatchReserve 5
  0004    | GetConstant 0: {"email": 5, "other": 9}
  0006    | JumpIfFailure 6 -> 54
  0009    | MatchScrutinee r1
  0011    | MatchClaimSeed r2 <- []
  0015    | MatchType r1 object fail->50
  0020    | MatchCount r1 >=1 fail->50
  0026    | CallFunctionConstant 2: Field
  0028    | MatchClaimKey key=r3 val=r4 src=r1 claims=r2 fail->50
  0035    | MatchSubScrutinee r5 ^r4
  0038    | MatchBind l0 r5
  0041    | MatchRelease r5 1
  0044    | MatchClaimAdd r2 r3
  0047    | Jump 47 -> 51
  0050    | MatchFail
  0051    | MatchRelease r1 4
  0054    | TakeRight 54 -> 59
  0057    | GetLocalMove l0
  0059    | End
  ========================================

  $ possum -p 'I(V)=V ; "" $ [1,1,1,1,1,1] -> (I([1]) * I(2) * I(3))' -i ''
  
  ==================2:I===================
  I(V)=V
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  "" $ [1,1,1,1,1,1] -> (I([1]) * I(2) * I(3))
  ========================================
  0000    | MatchReserve 2
  0002    | GetConstant 0: [1, 1, 1, 1, 1, 1]
  0004    | JumpIfFailure 4 -> 44
  0007    | MatchScrutinee r0
  0009    | GetConstant 1: I
  0011    | GetConstant 2: [1]
  0013    | CallFunction 1
  0015    | MatchRepeatValue r0 r1 fail->40
  0020    | GetConstant 1: I
  0022    | PushInteger 3
  0024    | CallFunction 1
  0026    | GetConstant 1: I
  0028    | PushInteger 2
  0030    | CallFunction 1
  0032    | RepeatValue
  0033    | MatchEval r1 fail->40
  0037    | Jump 37 -> 41
  0040    | MatchFail
  0041    | MatchRelease r0 2
  0044    | End
  ========================================

  $ possum -p '"" $ [1,1,1,1,1,1] -> ((([1] * 2) * N) * 3) $ N' -i ''
  
  ================2:@main=================
  "" $ [1,1,1,1,1,1] -> ((([1] * 2) * N) * 3) $ N
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 6
  0004    | GetConstant 0: [1, 1, 1, 1, 1, 1]
  0006    | JumpIfFailure 6 -> 136
  0009    | MatchScrutinee r1
  0011    | MatchType r1 array fail->132
  0016    | MatchRepeatInit r1 /1 n=r2 base=r3 fail->132
  0023    | PushInteger 3
  0025    | PushInteger 2
  0027    | RepeatValue
  0028    | MatchDivideEval r2 <- r2 / <pop> fail->132
  0033    | MatchBind l0 r2
  0036    | MatchRepeatNext r1 base=r3+1 chunk=r4 done->129
  0043    | MatchSubScrutinee r5 ^r4
  0046    | MatchType r5 array fail->72
  0051    | MatchCount r5 ==1 fail->72
  0057    | MatchElem r6 r5[0]
  0062    | MatchCmp r6 == 1 fail->72
  0069    | Jump 69 -> 78
  0072    | MatchRelease r5 2
  0075    | MatchRefail fail->132
  0078    | MatchRelease r5 2
  0081    | MatchRepeatNext r1 base=r3+1 chunk=r4 done->129
  0088    | MatchSubScrutinee r5 ^r4
  0091    | MatchType r5 array fail->117
  0096    | MatchCount r5 ==1 fail->117
  0102    | MatchElem r6 r5[0]
  0107    | MatchCmp r6 == 1 fail->117
  0114    | Jump 114 -> 123
  0117    | MatchRelease r5 2
  0120    | MatchRefail fail->132
  0123    | MatchRelease r5 2
  0126    | JumpBack 126 -> 81
  0129    | Jump 129 -> 133
  0132    | MatchFail
  0133    | MatchRelease r1 4
  0136    | TakeRight 136 -> 141
  0139    | GetLocalMove l0
  0141    | End
  ========================================

  $ possum -p '"" $ [1,1,1,1,1,1] -> ([1] * (2 * N)) $ N' -i ''
  
  ================2:@main=================
  "" $ [1,1,1,1,1,1] -> ([1] * (2 * N)) $ N
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 6
  0004    | GetConstant 0: [1, 1, 1, 1, 1, 1]
  0006    | JumpIfFailure 6 -> 133
  0009    | MatchScrutinee r1
  0011    | MatchType r1 array fail->129
  0016    | MatchRepeatInit r1 /1 n=r2 base=r3 fail->129
  0023    | PushInteger 2
  0025    | MatchDivideEval r2 <- r2 / <pop> fail->129
  0030    | MatchBind l0 r2
  0033    | MatchRepeatNext r1 base=r3+1 chunk=r4 done->126
  0040    | MatchSubScrutinee r5 ^r4
  0043    | MatchType r5 array fail->69
  0048    | MatchCount r5 ==1 fail->69
  0054    | MatchElem r6 r5[0]
  0059    | MatchCmp r6 == 1 fail->69
  0066    | Jump 66 -> 75
  0069    | MatchRelease r5 2
  0072    | MatchRefail fail->129
  0075    | MatchRelease r5 2
  0078    | MatchRepeatNext r1 base=r3+1 chunk=r4 done->126
  0085    | MatchSubScrutinee r5 ^r4
  0088    | MatchType r5 array fail->114
  0093    | MatchCount r5 ==1 fail->114
  0099    | MatchElem r6 r5[0]
  0104    | MatchCmp r6 == 1 fail->114
  0111    | Jump 111 -> 120
  0114    | MatchRelease r5 2
  0117    | MatchRefail fail->129
  0120    | MatchRelease r5 2
  0123    | JumpBack 123 -> 78
  0126    | Jump 126 -> 130
  0129    | MatchFail
  0130    | MatchRelease r1 4
  0133    | TakeRight 133 -> 138
  0136    | GetLocalMove l0
  0138    | End
  ========================================

  $ possum -p 'I(V)=V ; array(digit) -> (I([1]) * I(2) * N * I(3)) $ N' -i '111111111111'
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ================7:array=================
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
  
  ================7:tuple1================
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
  
  ==================2:I===================
  I(V)=V
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  array(digit) -> (I([1]) * I(2) * N * I(3)) $ N
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 2
  0004    | GetConstant 0: array
  0006    | GetConstant 1: digit
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 54
  0013    | MatchScrutinee r1
  0015    | GetConstant 2: I
  0017    | GetConstant 3: [1]
  0019    | CallFunction 1
  0021    | MatchRepeatValue r1 r2 fail->50
  0026    | GetConstant 2: I
  0028    | PushInteger 3
  0030    | CallFunction 1
  0032    | GetConstant 2: I
  0034    | PushInteger 2
  0036    | CallFunction 1
  0038    | RepeatValue
  0039    | MatchDivideEval r2 <- r2 / <pop> fail->50
  0044    | MatchBind l0 r2
  0047    | Jump 47 -> 51
  0050    | MatchFail
  0051    | MatchRelease r1 2
  0054    | TakeRight 54 -> 59
  0057    | GetLocalMove l0
  0059    | End
  ========================================

  $ possum -p '("" $ "aaaaaa") -> (("a" * 2..3) * N) $ N' -i ''
  
  ================2:@main=================
  ("" $ "aaaaaa") -> (("a" * 2..3) * N) $ N
  ========================================
  0000    | PushVar N
  0002    | MatchReserve 2
  0004    | PushString "aaaaaa"
  0006    | JumpIfFailure 6 -> 39
  0009    | MatchScrutinee r1
  0011    | PushString "a"
  0013    | MatchRepeatValue r1 r2 fail->35
  0018    | MatchRepeatRangeDivide r2 r2 2..3 fail->35
  0029    | MatchBind l0 r2
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchRelease r1 2
  0039    | TakeRight 39 -> 44
  0042    | GetLocalMove l0
  0044    | End
  ========================================

  $ possum -p 'I(V) = V ; "" $ [1,1] -> (I([1]) * 2)' -i ''
  
  ==================2:I===================
  I(V) = V
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  "" $ [1,1] -> (I([1]) * 2)
  ========================================
  0000    | MatchReserve 2
  0002    | GetConstant 0: [1, 1]
  0004    | JumpIfFailure 4 -> 34
  0007    | MatchScrutinee r0
  0009    | GetConstant 1: I
  0011    | GetConstant 2: [1]
  0013    | CallFunction 1
  0015    | MatchRepeatValue r0 r1 fail->30
  0020    | MatchCmp r1 == 2 fail->30
  0027    | Jump 27 -> 31
  0030    | MatchFail
  0031    | MatchRelease r0 2
  0034    | End
  ========================================

  $ possum -p '("" $ "aaa") -> ("a" * 2..3)' -i ''
  
  ================2:@main=================
  ("" $ "aaa") -> ("a" * 2..3)
  ========================================
  0000    | MatchReserve 2
  0002    | PushString "aaa"
  0004    | JumpIfFailure 4 -> 44
  0007    | MatchScrutinee r0
  0009    | PushString "a"
  0011    | MatchRepeatValue r0 r1 fail->40
  0016    | MatchType r1 num_or_codepoint fail->40
  0021    | MatchBound r1 lo 2 fail->40
  0029    | MatchBound r1 hi 3 fail->40
  0037    | Jump 37 -> 41
  0040    | MatchFail
  0041    | MatchRelease r0 2
  0044    | End
  ========================================

An array merge with a runtime-length part lowers to the span-cursor
scheduler: MatchType/MatchSpanInit open the cursor, the bound suffix rest B
chomps backward (MatchSpanVal), and the solvable A takes the residual span
(MatchSpanRest + MatchBind). No DestructurePlan.

  $ possum -p 'const([[1,2,3],[3]]) -> [[...A, ...B], [...B]] $ [A, B]' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const([[1,2,3],[3]]) -> [[...A, ...B], [...B]] $ [A, B]
  ========================================
  0000    | PushVar A
  0002    | PushVar B
  0004    | MatchReserve 7
  0006    | GetConstant 0: const
  0008    | GetConstantMutable 1: [_, _]
  0010    | GetConstant 2: [1, 2, 3]
  0012    | InsertAtIndex 0
  0014    | GetConstant 3: [3]
  0016    | InsertAtIndex 1
  0018    | CallFunction 1
  0020    | JumpIfFailure 20 -> 98
  0023    | MatchScrutinee r2
  0025    | MatchType r2 array fail->94
  0030    | MatchCount r2 ==2 fail->94
  0036    | MatchElem r4 r2[1]
  0041    | MatchType r4 array fail->94
  0046    | MatchCount r4 >=0 fail->94
  0052    | MatchSlice r5 r4[0..^0]
  0057    | MatchBind l1 r5
  0060    | MatchElem r3 r2[0]
  0065    | MatchType r3 array fail->94
  0070    | MatchSpanInit r3 front=r6 end=r7
  0074    | GetLocal l1
  0076    | MatchSpanVal r3 cursor=r7 opp=r6 back fail->94
  0083    | MatchSpanRest r8 r3[r6..r7]
  0088    | MatchBind l0 r8
  0091    | Jump 91 -> 95
  0094    | MatchFail
  0095    | MatchRelease r2 7
  0098    | TakeRight 98 -> 111
  0101    | GetConstantMutable 4: [_, _]
  0103    | GetLocalMove l0
  0105    | InsertAtIndex 0
  0107    | GetLocalMove l1
  0109    | InsertAtIndex 1
  0111    | End
  ========================================

A non-empty structural merge part (the `[1]` base) slices a fixed-length
chunk with MatchSpanChunk into the chunk register and matches it in a child
window (MatchWindowEnter/MatchSubScrutinee ... MatchRefail on mismatch),
then the cursor scheduler continues.

  $ possum -p 'const([[1,2,3],[3]]) -> [[1, ...A, ...B], [...B]] $ [A, B]' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const([[1,2,3],[3]]) -> [[1, ...A, ...B], [...B]] $ [A, B]
  ========================================
  0000    | PushVar A
  0002    | PushVar B
  0004    | MatchReserve 9
  0006    | GetConstant 0: const
  0008    | GetConstantMutable 1: [_, _]
  0010    | GetConstant 2: [1, 2, 3]
  0012    | InsertAtIndex 0
  0014    | GetConstant 3: [3]
  0016    | InsertAtIndex 1
  0018    | CallFunction 1
  0020    | JumpIfFailure 20 -> 145
  0023    | MatchScrutinee r2
  0025    | MatchType r2 array fail->141
  0030    | MatchCount r2 ==2 fail->141
  0036    | MatchElem r4 r2[1]
  0041    | MatchType r4 array fail->141
  0046    | MatchCount r4 >=0 fail->141
  0052    | MatchSlice r5 r4[0..^0]
  0057    | MatchBind l1 r5
  0060    | MatchElem r3 r2[0]
  0065    | MatchType r3 array fail->141
  0070    | MatchSpanInit r3 front=r6 end=r7
  0074    | MatchSpanChunk r8 r3[1]@cursor=r6 opp=r7 front fail->141
  0083    | MatchSubScrutinee r9 ^r8
  0086    | MatchType r9 array fail->112
  0091    | MatchCount r9 ==1 fail->112
  0097    | MatchElem r10 r9[0]
  0102    | MatchCmp r10 == 1 fail->112
  0109    | Jump 109 -> 118
  0112    | MatchRelease r9 2
  0115    | MatchRefail fail->141
  0118    | MatchRelease r9 2
  0121    | GetLocal l1
  0123    | MatchSpanVal r3 cursor=r7 opp=r6 back fail->141
  0130    | MatchSpanRest r9 r3[r6..r7]
  0135    | MatchBind l0 r9
  0138    | Jump 138 -> 142
  0141    | MatchFail
  0142    | MatchRelease r2 8
  0145    | TakeRight 145 -> 158
  0148    | GetConstantMutable 5: [_, _]
  0150    | GetLocalMove l0
  0152    | InsertAtIndex 0
  0154    | GetLocalMove l1
  0156    | InsertAtIndex 1
  0158    | End
  ========================================

A number merge subtracts each known term whose sign matches the
leftover's and adds the others. `B` is the leftover; `A` and the call
are negated terms, so both are added. The call's negation becomes the
term's sign rather than a `NegateNumber`.

  $ possum -p 'const([2, 5]) -> [A, B - A - Num.Inc(0)] $ B' -i ''
  
  =================0:@Add=================
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 1: addNative
  0006    | End
  ========================================
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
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
  
  ================2:@main=================
  const([2, 5]) -> [A, B - A - Num.Inc(0)] $ B
  ========================================
  0000    | PushVar A
  0002    | PushVar B
  0004    | MatchReserve 4
  0006    | GetConstant 0: const
  0008    | GetConstant 1: [2, 5]
  0010    | CallFunction 1
  0012    | JumpIfFailure 12 -> 77
  0015    | MatchScrutinee r2
  0017    | MatchType r2 array fail->73
  0022    | MatchCount r2 ==2 fail->73
  0028    | MatchElem r3 r2[0]
  0033    | MatchBind l0 r3
  0036    | MatchElem r4 r2[1]
  0041    | MatchMergeNum r5 r4 - 0 fail->73
  0049    | GetLocalMove l0
  0051    | MatchAddEval r5 <- r5 + <pop> fail->73
  0056    | GetConstant 3: Num.Inc
  0058    | PushInteger 0
  0060    | CallFunction 1
  0062    | MatchAddEval r5 <- r5 + <pop> fail->73
  0067    | MatchBind l1 r5
  0070    | Jump 70 -> 74
  0073    | MatchFail
  0074    | MatchRelease r2 4
  0077    | TakeRight 77 -> 82
  0080    | GetLocalMove l1
  0082    | End
  ========================================

A repeat that matches no chunk exits to a block after its loop that leaves
the chunk's variables unbound. A later repeat binds or compares, and a read
turns a still-unbound variable into `null`.

  $ possum -p 'Inc(X) = X + 1 ; const([[], [7], 8]) -> [([A] * N), ([A] * M), Inc(A)] $ A' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  =================2:Inc==================
  Inc(X) = X + 1
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 8
  0005    | PushInteger 1
  0007    | Merge
  0008    | End
  ========================================
  
  ================2:@main=================
  const([[], [7], 8]) -> [([A] * N), ([A] * M), Inc(A)] $ A
  ========================================
  0000    | PushVar A
  0002    | PushVar N
  0004    | PushVar M
  0006    | MatchReserve 9
  0008    | GetConstant 0: const
  0010    | GetConstantMutable 1: [[], _, 8]
  0012    | GetConstant 2: [7]
  0014    | InsertAtIndex 1
  0016    | CallFunction 1
  0018    | JumpIfFailure 18 -> 281
  0021    | MatchScrutinee r3
  0023    | MatchType r3 array fail->277
  0028    | MatchCount r3 ==3 fail->277
  0034    | MatchElem r4 r3[0]
  0039    | MatchType r4 array fail->277
  0044    | MatchRepeatInit r4 /1 n=r7 base=r8 fail->277
  0051    | MatchBind l1 r7
  0054    | MatchRepeatNext r4 base=r8+1 chunk=r9 done->143
  0061    | MatchSubScrutinee r10 ^r9
  0064    | MatchType r10 array fail->86
  0069    | MatchCount r10 ==1 fail->86
  0075    | MatchElem r11 r10[0]
  0080    | MatchBind l0 r11
  0083    | Jump 83 -> 92
  0086    | MatchRelease r10 2
  0089    | MatchRefail fail->277
  0092    | MatchRelease r10 2
  0095    | MatchRepeatNext r4 base=r8+1 chunk=r9 done->146
  0102    | MatchSubScrutinee r10 ^r9
  0105    | MatchType r10 array fail->131
  0110    | MatchCount r10 ==1 fail->131
  0116    | MatchElem r11 r10[0]
  0121    | MatchCmp r11 == l0 fail->131
  0128    | Jump 128 -> 137
  0131    | MatchRelease r10 2
  0134    | MatchRefail fail->277
  0137    | MatchRelease r10 2
  0140    | JumpBack 140 -> 95
  0143    | PushUnderscoreVar
  0144    | SetLocal l0
  0146    | MatchElem r5 r3[1]
  0151    | MatchType r5 array fail->277
  0156    | MatchRepeatInit r5 /1 n=r7 base=r8 fail->277
  0163    | MatchBind l2 r7
  0166    | MatchRepeatNext r5 base=r8+1 chunk=r9 done->257
  0173    | MatchSubScrutinee r10 ^r9
  0176    | MatchType r10 array fail->200
  0181    | MatchCount r10 ==1 fail->200
  0187    | MatchElem r11 r10[0]
  0192    | MatchBindOrCmp l0 r11 fail->200
  0197    | Jump 197 -> 206
  0200    | MatchRelease r10 2
  0203    | MatchRefail fail->277
  0206    | MatchRelease r10 2
  0209    | MatchRepeatNext r5 base=r8+1 chunk=r9 done->257
  0216    | MatchSubScrutinee r10 ^r9
  0219    | MatchType r10 array fail->245
  0224    | MatchCount r10 ==1 fail->245
  0230    | MatchElem r11 r10[0]
  0235    | MatchCmp r11 == l0 fail->245
  0242    | Jump 242 -> 251
  0245    | MatchRelease r10 2
  0248    | MatchRefail fail->277
  0251    | MatchRelease r10 2
  0254    | JumpBack 254 -> 209
  0257    | MatchNullIfUnbound l0
  0259    | MatchElem r6 r3[2]
  0264    | GetConstant 3: Inc
  0266    | GetLocal l0
  0268    | CallFunction 1
  0270    | MatchEval r6 fail->277
  0274    | Jump 274 -> 278
  0277    | MatchFail
  0278    | MatchRelease r3 7
  0281    | TakeRight 281 -> 286
  0284    | GetLocalMove l0
  0286    | End
  ========================================
