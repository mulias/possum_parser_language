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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | MatchReserve 4
  0005    | GetConstant 0: const
  0007    | GetConstant 1: [1, 2, 3]
  0009    | CallFunction 1
  0011    | JumpIfFailure 11 -> 58
  0014    | MatchScrutinee r3
  0016    | MatchType r3 array fail->54
  0021    | MatchCount r3 ==3 fail->54
  0027    | MatchElem r4 r3[0]
  0032    | MatchBind l0 r4
  0035    | MatchElem r5 r3[1]
  0040    | MatchBind l1 r5
  0043    | MatchElem r6 r3[2]
  0048    | MatchBind l2 r6
  0051    | Jump 51 -> 55
  0054    | MatchFail
  0055    | MatchRelease r3 4
  0058    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 4
  0004    | GetConstant 0: const
  0006    | GetConstant 1: [1, 2, 3]
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 61
  0013    | MatchScrutinee r2
  0015    | MatchType r2 array fail->57
  0020    | MatchCount r2 ==3 fail->57
  0026    | MatchElem r3 r2[0]
  0031    | MatchCmp r3 == 1 fail->57
  0038    | MatchElem r4 r2[1]
  0043    | MatchBind l0 r4
  0046    | MatchElem r5 r2[2]
  0051    | MatchBind l1 r5
  0054    | Jump 54 -> 58
  0057    | MatchFail
  0058    | MatchRelease r2 4
  0061    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 4
  0003    | GetConstant 0: const
  0005    | GetConstant 1: [1, 2, 3]
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 64
  0012    | MatchScrutinee r1
  0014    | MatchType r1 array fail->60
  0019    | MatchCount r1 ==3 fail->60
  0025    | MatchElem r2 r1[0]
  0030    | MatchBind l0 r2
  0033    | MatchElem r3 r1[1]
  0038    | MatchCmp r3 == 2 fail->60
  0045    | MatchElem r4 r1[2]
  0050    | MatchCmp r4 == 3 fail->60
  0057    | Jump 57 -> 61
  0060    | MatchFail
  0061    | MatchRelease r1 4
  0064    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 6
  0004    | GetConstant 0: const
  0006    | GetConstantMutable 1: [1, _]
  0008    | GetConstantMutable 2: [_, 3]
  0010    | GetConstant 3: [2]
  0012    | InsertAtIndex 0
  0014    | InsertAtIndex 1
  0016    | CallFunction 1
  0018    | JumpIfFailure 18 -> 101
  0021    | MatchScrutinee r2
  0023    | MatchType r2 array fail->97
  0028    | MatchCount r2 ==2 fail->97
  0034    | MatchElem r3 r2[0]
  0039    | MatchBind l0 r3
  0042    | MatchElem r4 r2[1]
  0047    | MatchType r4 array fail->97
  0052    | MatchCount r4 ==2 fail->97
  0058    | MatchElem r5 r4[0]
  0063    | MatchType r5 array fail->97
  0068    | MatchCount r5 ==1 fail->97
  0074    | MatchElem r6 r5[0]
  0079    | MatchBind l1 r6
  0082    | MatchElem r7 r4[1]
  0087    | MatchCmp r7 == 3 fail->97
  0094    | Jump 94 -> 98
  0097    | MatchFail
  0098    | MatchRelease r2 6
  0101    | TakeRight 101 -> 106
  0104    | GetLocalMove l1
  0106    | End
  ========================================

  $ possum -p '3 -> (2 + B)' -i '3'
  
  ================2:@main=================
  3 -> (2 + B)
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | ParseNumberStringChar 3
  0005    | JumpIfFailure 5 -> 28
  0008    | MatchScrutinee r1
  0010    | MatchMergeNum r2 r1 - 2 fail->24
  0018    | MatchBind l0 r2
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchRelease r1 2
  0028    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 4
  0003    | GetConstant 0: const
  0005    | GetConstant 1: [1, 2, 3]
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 64
  0012    | MatchScrutinee r1
  0014    | MatchType r1 array fail->60
  0019    | MatchCount r1 ==3 fail->60
  0025    | MatchElem r2 r1[0]
  0030    | MatchBind l0 r2
  0033    | MatchElem r3 r1[1]
  0038    | MatchCmp r3 == 2 fail->60
  0045    | MatchElem r4 r1[2]
  0050    | MatchCmp r4 == 3 fail->60
  0057    | Jump 57 -> 61
  0060    | MatchFail
  0061    | MatchRelease r1 4
  0064    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 4
  0003    | GetConstant 0: const
  0005    | GetConstantMutable 1: [1, _, 3]
  0007    | GetConstant 2: @Add
  0009    | PushNumberStringOne
  0010    | PushNumberStringTwo
  0011    | CallFunction 2
  0013    | InsertAtIndex 1
  0015    | CallFunction 1
  0017    | JumpIfFailure 17 -> 75
  0020    | MatchScrutinee r1
  0022    | MatchType r1 array fail->71
  0027    | MatchCount r1 ==3 fail->71
  0033    | MatchElem r2 r1[0]
  0038    | MatchBind l0 r2
  0041    | MatchElem r3 r1[1]
  0046    | GetConstant 2: @Add
  0048    | PushNumberStringOne
  0049    | PushNumberStringOne
  0050    | CallFunction 2
  0052    | MatchEval r3 fail->71
  0056    | MatchElem r4 r1[2]
  0061    | MatchCmp r4 == 3 fail->71
  0068    | Jump 68 -> 72
  0071    | MatchFail
  0072    | MatchRelease r1 4
  0075    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 4
  0003    | GetConstant 0: const
  0005    | GetConstant 1: [1, 2, 3]
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 64
  0012    | MatchScrutinee r1
  0014    | MatchType r1 array fail->60
  0019    | MatchCount r1 >=2 fail->60
  0025    | MatchElem r2 r1[0]
  0030    | MatchCmp r2 == 1 fail->60
  0037    | MatchSlice r3 r1[1..^1]
  0042    | MatchBind l0 r3
  0045    | MatchElem r4 r1[^0]
  0050    | MatchCmp r4 == 3 fail->60
  0057    | Jump 57 -> 61
  0060    | MatchFail
  0061    | MatchRelease r1 4
  0064    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 5
  0003    | GetConstant 0: const
  0005    | GetConstantMutable 1: [1, _, 2, 3]
  0007    | GetConstant 2: [2]
  0009    | InsertAtIndex 1
  0011    | CallFunction 1
  0013    | JumpIfFailure 13 -> 80
  0016    | MatchScrutinee r1
  0018    | MatchType r1 array fail->76
  0023    | MatchCount r1 >=3 fail->76
  0029    | MatchElem r2 r1[0]
  0034    | MatchCmp r2 == 1 fail->76
  0041    | MatchElem r3 r1[1]
  0046    | MatchBind l0 r3
  0049    | MatchSlice r4 r1[2..^1]
  0054    | MatchCmp r4 == l0 fail->76
  0061    | MatchElem r5 r1[^0]
  0066    | MatchCmp r5 == 3 fail->76
  0073    | Jump 73 -> 77
  0076    | MatchFail
  0077    | MatchRelease r1 5
  0080    | End
  ========================================

  $ possum -p '"foobar" -> ("fo" + Ob + "ar") $ Ob' -i ''
  
  ================2:@main=================
  "foobar" -> ("fo" + Ob + "ar") $ Ob
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | CallFunctionConstant 0: "foobar"
  0005    | JumpIfFailure 5 -> 50
  0008    | MatchScrutinee r1
  0010    | MatchType r1 string fail->46
  0015    | MatchCount r1 >=4 fail->46
  0021    | MatchStrEnd r1 prefix "fo" fail->46
  0028    | MatchStrEnd r1 suffix "ar" fail->46
  0035    | MatchSlice r2 r1[2..^2]
  0040    | MatchBind l0 r2
  0043    | Jump 43 -> 47
  0046    | MatchFail
  0047    | MatchRelease r1 2
  0050    | TakeRight 50 -> 55
  0053    | GetLocalMove l0
  0055    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | GetConstant 0: const
  0005    | GetConstant 1: [1, 2, 3]
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 52
  0012    | MatchScrutinee r1
  0014    | MatchType r1 array fail->48
  0019    | MatchCount r1 >=1 fail->48
  0025    | MatchElem r2 r1[0]
  0030    | MatchCmp r2 == 1 fail->48
  0037    | MatchSlice r3 r1[1..^0]
  0042    | MatchBind l0 r3
  0045    | Jump 45 -> 49
  0048    | MatchFail
  0049    | MatchRelease r1 3
  0052    | TakeRight 52 -> 57
  0055    | GetLocalMove l0
  0057    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 3
  0004    | GetConstant 0: const
  0006    | GetConstant 1: {"a": 1, "b": 2}
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 53
  0013    | MatchScrutinee r2
  0015    | MatchType r2 object fail->49
  0020    | MatchCount r2 ==2 fail->49
  0026    | MatchKey r3 r2["a"] fail->49
  0033    | MatchBind l0 r3
  0036    | MatchKey r4 r2["b"] fail->49
  0043    | MatchBind l1 r4
  0046    | Jump 46 -> 50
  0049    | MatchFail
  0050    | MatchRelease r2 3
  0053    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | GetConstant 0: const
  0005    | GetConstant 1: {"a": 1, "b": 2}
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 54
  0012    | MatchScrutinee r1
  0014    | MatchType r1 object fail->50
  0019    | MatchCount r1 >=1 fail->50
  0025    | MatchKey r2 r1["a"] fail->50
  0032    | MatchCmp r2 == 1 fail->50
  0039    | MatchObjectRest r3 r1 \ ["a"]
  0044    | MatchBind l0 r3
  0047    | Jump 47 -> 51
  0050    | MatchFail
  0051    | MatchRelease r1 3
  0054    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | GetConstant 0: const
  0005    | GetConstant 1: {"a": 1, "b": 2}
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 54
  0012    | MatchScrutinee r1
  0014    | MatchType r1 object fail->50
  0019    | MatchCount r1 >=1 fail->50
  0025    | MatchKey r2 r1["b"] fail->50
  0032    | MatchCmp r2 == 2 fail->50
  0039    | MatchObjectRest r3 r1 \ ["b"]
  0044    | MatchBind l0 r3
  0047    | Jump 47 -> 51
  0050    | MatchFail
  0051    | MatchRelease r1 3
  0054    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | GetConstant 0: const
  0005    | GetConstant 1: {"a": 1, "b": 2}
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 54
  0012    | MatchScrutinee r1
  0014    | MatchType r1 object fail->50
  0019    | MatchCount r1 >=1 fail->50
  0025    | MatchObjectRest r2 r1 \ ["b"]
  0030    | MatchBind l0 r2
  0033    | MatchKey r3 r1["b"] fail->50
  0040    | MatchCmp r3 == 2 fail->50
  0047    | Jump 47 -> 51
  0050    | MatchFail
  0051    | MatchRelease r1 3
  0054    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | GetConstant 0: const
  0005    | GetConstant 1: {"a": 1, "b": 2}
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 54
  0012    | MatchScrutinee r1
  0014    | MatchType r1 object fail->50
  0019    | MatchCount r1 >=1 fail->50
  0025    | MatchKey r2 r1["a"] fail->50
  0032    | MatchCmp r2 == 1 fail->50
  0039    | MatchObjectRest r3 r1 \ ["a"]
  0044    | MatchBind l0 r3
  0047    | Jump 47 -> 51
  0050    | MatchFail
  0051    | MatchRelease r1 3
  0054    | End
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
  0087    | GetConstant 0: __Table.RestPerRow
  0089    | GetLocalMove l3
  0091    | PushEmptyArray
  0092    | JumpIfFailure 92 -> 98
  0095    | GetLocalMove l1
  0097    | Merge
  0098    | JumpIfFailure 98 -> 108
  0101    | GetConstantMutable 1: [_]
  0103    | GetLocalMove l4
  0105    | InsertAtIndex 0
  0107    | Merge
  0108    | CallTailFunction 2
  0110    | Jump 110 -> 132
  0113    | GetConstant 0: __Table.RestPerRow
  0115    | GetLocalMove l3
  0117    | PushEmptyArray
  0118    | JumpIfFailure 118 -> 124
  0121    | GetLocalMove l1
  0123    | Merge
  0124    | JumpIfFailure 124 -> 130
  0127    | GetConstant 2: [[]]
  0129    | Merge
  0130    | CallTailFunction 2
  0132    | Jump 132 -> 137
  0135    | GetLocalMove l1
  0137    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 7
  0003    | GetConstant 0: const
  0005    | GetConstant 1: {"123": 1}
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 100
  0012    | MatchScrutinee r1
  0014    | MatchClaimSeed r2 <- []
  0018    | MatchType r1 object fail->96
  0023    | MatchCount r1 >=1 fail->96
  0029    | MatchIterInit r5
  0031    | MatchClaimScan key=r3 val=r4 src=r1 cursor=r5 claims=r2 fail->96
  0039    | MatchSubScrutinee r6 ^r3
  0042    | MatchType r6 string fail->59
  0047    | MatchCast r7 <- num r6 fail->59
  0053    | MatchBind l0 r7
  0056    | Jump 56 -> 65
  0059    | MatchRelease r6 2
  0062    | JumpBack 62 -> 31
  0065    | MatchRelease r6 2
  0068    | MatchSubScrutinee r6 ^r4
  0071    | MatchCmp r6 == 1 fail->81
  0078    | Jump 78 -> 87
  0081    | MatchRelease r6 1
  0084    | JumpBack 84 -> 31
  0087    | MatchRelease r6 1
  0090    | MatchClaimAdd r2 r3
  0093    | Jump 93 -> 97
  0096    | MatchFail
  0097    | MatchRelease r1 5
  0100    | TakeRight 100 -> 105
  0103    | GetLocalMove l0
  0105    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | ParseNumberStringChar 5
  0005    | JumpIfFailure 5 -> 28
  0008    | MatchScrutinee r1
  0010    | MatchMergeNum r2 r1 - 5 fail->24
  0018    | MatchBind l0 r2
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchRelease r1 2
  0028    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | ParseNumberStringChar 6
  0005    | JumpIfFailure 5 -> 28
  0008    | MatchScrutinee r1
  0010    | MatchMergeNum r2 r1 - 4 fail->24
  0018    | MatchBind l0 r2
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchRelease r1 2
  0028    | TakeRight 28 -> 33
  0031    | GetLocalMove l0
  0033    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | ParseNumberStringChar 6
  0005    | JumpIfFailure 5 -> 28
  0008    | MatchScrutinee r1
  0010    | MatchMergeNum r2 r1 - -2 fail->24
  0018    | MatchBind l0 r2
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchRelease r1 2
  0028    | TakeRight 28 -> 33
  0031    | GetLocalMove l0
  0033    | End
  ========================================

  $ possum -p '6 -> (1 - X + 3) $ X' -i '6'
  
  ================2:@main=================
  6 -> (1 - X + 3) $ X
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | ParseNumberStringChar 6
  0005    | JumpIfFailure 5 -> 28
  0008    | MatchScrutinee r1
  0010    | MatchMergeNum r2 r1 - 4 neg fail->24
  0018    | MatchBind l0 r2
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchRelease r1 2
  0028    | TakeRight 28 -> 33
  0031    | GetLocalMove l0
  0033    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | ParseNumberStringChar 5
  0005    | JumpIfFailure 5 -> 28
  0008    | MatchScrutinee r1
  0010    | MatchMergeNum r2 r1 - -1 neg fail->24
  0018    | MatchBind l0 r2
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchRelease r1 2
  0028    | TakeRight 28 -> 33
  0031    | GetLocalMove l0
  0033    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 5
  0003    | GetConstant 0: const
  0005    | GetConstant 1: [1, 5, 2]
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 72
  0012    | MatchScrutinee r1
  0014    | MatchType r1 array fail->68
  0019    | MatchCount r1 ==3 fail->68
  0025    | MatchElem r2 r1[0]
  0030    | MatchCmp r2 == 1 fail->68
  0037    | MatchElem r3 r1[1]
  0042    | MatchMergeNum r5 r3 - -1 neg fail->68
  0050    | MatchBind l0 r5
  0053    | MatchElem r4 r1[2]
  0058    | MatchCmp r4 == 2 fail->68
  0065    | Jump 65 -> 69
  0068    | MatchFail
  0069    | MatchRelease r1 5
  0072    | TakeRight 72 -> 77
  0075    | GetLocalMove l0
  0077    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | GetConstant 0: 14
  0005    | JumpIfFailure 5 -> 31
  0008    | MatchScrutinee r1
  0010    | GetConstant 1: I
  0012    | PushNumberStringTwo
  0013    | CallFunction 1
  0015    | MatchMergeEval r2 <- r1 - <pop> fail->27
  0021    | MatchBind l0 r2
  0024    | Jump 24 -> 28
  0027    | MatchFail
  0028    | MatchRelease r1 2
  0031    | TakeRight 31 -> 36
  0034    | GetLocalMove l0
  0036    | End
  ========================================

An untyped merge with no solvable part is an equality test: every part
evaluates, so the parts merge into one value on the stack that MatchEval
compares against the scrutinee.

  $ possum -p '("" $ 3 -> A) & ("" $ 4 -> B) & (("" $ 7) -> (A + B))' -i ''
  
  ================2:@main=================
  ("" $ 3 -> A) & ("" $ 4 -> B) & (("" $ 7) -> (A + B))
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 1
  0004    | PushNumberStringThree
  0005    | JumpIfFailure 5 -> 10
  0008    | BindLocal l0
  0010    | TakeRight 10 -> 20
  0013    | GetConstant 0: 4
  0015    | JumpIfFailure 15 -> 20
  0018    | BindLocal l1
  0020    | TakeRight 20 -> 46
  0023    | GetConstant 1: 7
  0025    | JumpIfFailure 25 -> 46
  0028    | MatchScrutinee r2
  0030    | GetLocalMove l0
  0032    | GetLocalMove l1
  0034    | Merge
  0035    | MatchEval r2 fail->42
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchRelease r2 1
  0046    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | PushString "xyz"
  0005    | JumpIfFailure 5 -> 36
  0008    | MatchScrutinee r1
  0010    | CallFunctionConstant 0: A
  0012    | MatchMergeEval r2 <- r1 - <pop> fail->32
  0018    | CallFunctionConstant 1: C
  0020    | MatchMergeEval r2 <- r2 - <pop> (back) fail->32
  0026    | MatchBind l0 r2
  0029    | Jump 29 -> 33
  0032    | MatchFail
  0033    | MatchRelease r1 2
  0036    | TakeRight 36 -> 41
  0039    | GetLocalMove l0
  0041    | End
  ========================================

A string merge of constant and template parts lowers to the span-cursor
path: the template part's segments splice inline with the merge's own
literals, and the solvable binds the residual span.

  $ possum -p '("" $ "xbyc1") -> ("x" + M + "c%(1)") $ M' -i ''
  
  ================2:@main=================
  ("" $ "xbyc1") -> ("x" + M + "c%(1)") $ M
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 4
  0003    | PushString "xbyc1"
  0005    | JumpIfFailure 5 -> 52
  0008    | MatchScrutinee r1
  0010    | MatchType r1 string fail->48
  0015    | MatchSpanInit r1 front=r2 end=r3
  0019    | MatchStrLit r1 cursor=r2 opp=r3 front "x" fail->48
  0028    | MatchStrLit r1 cursor=r3 opp=r2 back "c1" fail->48
  0037    | MatchSpanRest r4 r1[r2..r3]
  0042    | MatchBind l0 r4
  0045    | Jump 45 -> 49
  0048    | MatchFail
  0049    | MatchRelease r1 4
  0052    | TakeRight 52 -> 57
  0055    | GetLocalMove l0
  0057    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | PushString "xyz"
  0005    | JumpIfFailure 5 -> 36
  0008    | MatchScrutinee r1
  0010    | PushString "x"
  0012    | MatchMergeEval r2 <- r1 - <pop> fail->32
  0018    | CallFunctionConstant 0: C
  0020    | MatchMergeEval r2 <- r2 - <pop> (back) fail->32
  0026    | MatchBind l0 r2
  0029    | Jump 29 -> 33
  0032    | MatchFail
  0033    | MatchRelease r1 2
  0036    | TakeRight 36 -> 41
  0039    | GetLocalMove l0
  0041    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | CallFunctionConstant 0: "50"
  0005    | JumpIfFailure 5 -> 31
  0008    | MatchScrutinee r1
  0010    | MatchType r1 string fail->27
  0015    | MatchCast r2 <- num r1 fail->27
  0021    | MatchBind l0 r2
  0024    | Jump 24 -> 28
  0027    | MatchFail
  0028    | MatchRelease r1 2
  0031    | TakeRight 31 -> 36
  0034    | GetLocalMove l0
  0036    | End
  ========================================

  $ possum -p '"ab" * 3' -i 'ababab'
  
  ================2:@main=================
  "ab" * 3
  ========================================
  0000    | PushNull
  0001    | PushNumberStringThree
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 22
  0006    | Swap
  0007    | CallFunctionConstant 0: "ab"
  0009    | Merge
  0010    | JumpIfFailure 10 -> 21
  0013    | Swap
  0014    | Decrement
  0015    | JumpIfZero 15 -> 22
  0018    | JumpBack 18 -> 6
  0021    | Swap
  0022    | Drop
  0023    | End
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
  0000    | PushUnderscoreVar
  0001    | CallFunctionConstant 0: 123
  0003    | JumpIfFailure 3 -> 8
  0006    | BindLocal l0
  0008    | End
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
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 21
  0006    | Swap
  0007    | CallFunctionLocal l0
  0009    | Merge
  0010    | JumpIfFailure 10 -> 35
  0013    | Swap
  0014    | Decrement
  0015    | JumpIfZero 15 -> 21
  0018    | JumpBack 18 -> 6
  0021    | Swap
  0022    | SetInputMark
  0023    | CallFunctionLocal l0
  0025    | JumpIfFailure 25 -> 33
  0028    | PopInputMark
  0029    | Merge
  0030    | JumpBack 30 -> 22
  0033    | ResetInput
  0034    | Drop
  0035    | Swap
  0036    | Drop
  0037    | End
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
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 21
  0006    | Swap
  0007    | CallFunctionLocal l0
  0009    | Merge
  0010    | JumpIfFailure 10 -> 35
  0013    | Swap
  0014    | Decrement
  0015    | JumpIfZero 15 -> 21
  0018    | JumpBack 18 -> 6
  0021    | Swap
  0022    | SetInputMark
  0023    | CallFunctionLocal l0
  0025    | JumpIfFailure 25 -> 33
  0028    | PopInputMark
  0029    | Merge
  0030    | JumpBack 30 -> 22
  0033    | ResetInput
  0034    | Drop
  0035    | Swap
  0036    | Drop
  0037    | End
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
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 21
  0006    | Swap
  0007    | CallFunctionLocal l0
  0009    | Merge
  0010    | JumpIfFailure 10 -> 35
  0013    | Swap
  0014    | Decrement
  0015    | JumpIfZero 15 -> 21
  0018    | JumpBack 18 -> 6
  0021    | Swap
  0022    | SetInputMark
  0023    | CallFunctionLocal l0
  0025    | JumpIfFailure 25 -> 33
  0028    | PopInputMark
  0029    | Merge
  0030    | JumpBack 30 -> 22
  0033    | ResetInput
  0034    | Drop
  0035    | Swap
  0036    | Drop
  0037    | End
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
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 21
  0006    | Swap
  0007    | CallFunctionLocal l0
  0009    | Merge
  0010    | JumpIfFailure 10 -> 35
  0013    | Swap
  0014    | Decrement
  0015    | JumpIfZero 15 -> 21
  0018    | JumpBack 18 -> 6
  0021    | Swap
  0022    | SetInputMark
  0023    | CallFunctionLocal l0
  0025    | JumpIfFailure 25 -> 33
  0028    | PopInputMark
  0029    | Merge
  0030    | JumpBack 30 -> 22
  0033    | ResetInput
  0034    | Drop
  0035    | Swap
  0036    | Drop
  0037    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | GetConstant 0: {"a": 1}
  0005    | JumpIfFailure 5 -> 32
  0008    | MatchScrutinee r1
  0010    | MatchType r1 object fail->28
  0015    | MatchRepeatInit r1 /1 n=r2 base=r3 fail->28
  0022    | MatchBind l0 r2
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchRelease r1 3
  0032    | TakeRight 32 -> 37
  0035    | GetLocalMove l0
  0037    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 9
  0004    | GetConstant 0: {"a": 1, "b": 1}
  0006    | JumpIfFailure 6 -> 119
  0009    | MatchScrutinee r2
  0011    | MatchType r2 object fail->115
  0016    | MatchRepeatInit r2 /1 n=r3 base=r4 fail->115
  0023    | MatchBind l1 r3
  0026    | MatchClaimSeed r5 <- []
  0030    | MatchClaimCount n=r9 <- (members(r2) - 0) / 1 fail->115
  0037    | MatchClaimDoneCount claims=r5 count=r9 done->107
  0042    | MatchIterInit r8
  0044    | MatchClaimScan key=r6 val=r7 src=r2 cursor=r8 claims=r5 fail->115
  0052    | MatchSubScrutinee r10 ^r7
  0055    | MatchBind l0 r10
  0058    | MatchRelease r10 1
  0061    | MatchClaimAdd r5 r6
  0064    | MatchClaimDoneCount claims=r5 count=r9 done->110
  0069    | MatchIterInit r8
  0071    | MatchClaimScan key=r6 val=r7 src=r2 cursor=r8 claims=r5 fail->115
  0079    | MatchSubScrutinee r10 ^r7
  0082    | MatchCmp r10 == l0 fail->92
  0089    | Jump 89 -> 98
  0092    | MatchRelease r10 1
  0095    | JumpBack 95 -> 71
  0098    | MatchRelease r10 1
  0101    | MatchClaimAdd r5 r6
  0104    | JumpBack 104 -> 64
  0107    | PushUnderscoreVar
  0108    | SetLocal l0
  0110    | MatchNullIfUnbound l0
  0112    | Jump 112 -> 116
  0115    | MatchFail
  0116    | MatchRelease r2 8
  0119    | TakeRight 119 -> 124
  0122    | GetLocalMove l1
  0124    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 7
  0003    | GetConstant 0: const
  0005    | GetConstant 1: {"a": 1, "b": 2, "c": 3, "d": 4}
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 83
  0012    | MatchScrutinee r1
  0014    | MatchType r1 object fail->79
  0019    | MatchClaimSeed r3 <- []
  0023    | PushNumberStringThree
  0024    | MatchCountLoad r7 <- len(r3) + <pop> * 1 fail->79
  0030    | MatchClaimDoneCount claims=r3 count=r7 done->69
  0035    | MatchIterInit r6
  0037    | MatchClaimScan key=r4 val=r5 src=r1 cursor=r6 claims=r3 fail->79
  0045    | MatchClaimAdd r3 r4
  0048    | MatchClaimDoneCount claims=r3 count=r7 done->69
  0053    | MatchIterInit r6
  0055    | MatchClaimScan key=r4 val=r5 src=r1 cursor=r6 claims=r3 fail->79
  0063    | MatchClaimAdd r3 r4
  0066    | JumpBack 66 -> 48
  0069    | MatchClaimRest r2 <- r1 \ claims=r3
  0073    | MatchBind l0 r2
  0076    | Jump 76 -> 80
  0079    | MatchFail
  0080    | MatchRelease r1 7
  0083    | TakeRight 83 -> 88
  0086    | GetLocalMove l0
  0088    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | GetConstant 0: const
  0005    | GetConstant 1: {"a": 1, "b": 2, "c": 3}
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 56
  0012    | MatchScrutinee r1
  0014    | MatchType r1 object fail->52
  0019    | MatchCount r1 >=1 fail->52
  0025    | MatchKey r2 r1["a"] fail->52
  0032    | MatchCmp r2 == 1 fail->52
  0039    | MatchClaimCount n=r3 <- (members(r1) - 1) / 1 fail->52
  0046    | MatchBind l0 r3
  0049    | Jump 49 -> 53
  0052    | MatchFail
  0053    | MatchRelease r1 3
  0056    | TakeRight 56 -> 61
  0059    | GetLocalMove l0
  0061    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 6
  0004    | GetConstant 0: const
  0006    | GetConstant 1: {"a": 1, "q": 5, "r": 6}
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 60
  0013    | MatchScrutinee r2
  0015    | MatchType r2 object fail->56
  0020    | MatchClaimSeed r3 <- []
  0024    | GetConstant 3: {"a": 1}
  0026    | MatchClaimObject claims=r3 <- members(<pop>) in r2 fail->56
  0031    | PushString "q"
  0033    | MatchClaimKey key=r4 val=r5 src=r2 claims=r3 fail->56
  0040    | MatchBind l0 r5
  0043    | MatchClaimAdd r3 r4
  0046    | MatchClaimRest r7 <- r2 \ claims=r3
  0050    | MatchBind l1 r7
  0053    | Jump 53 -> 57
  0056    | MatchFail
  0057    | MatchRelease r2 6
  0060    | TakeRight 60 -> 73
  0063    | GetConstantMutable 4: [_, _]
  0065    | GetLocalMove l0
  0067    | InsertAtIndex 0
  0069    | GetLocalMove l1
  0071    | InsertAtIndex 1
  0073    | End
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
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 21
  0006    | Swap
  0007    | CallFunctionLocal l0
  0009    | Merge
  0010    | JumpIfFailure 10 -> 35
  0013    | Swap
  0014    | Decrement
  0015    | JumpIfZero 15 -> 21
  0018    | JumpBack 18 -> 6
  0021    | Swap
  0022    | SetInputMark
  0023    | CallFunctionLocal l0
  0025    | JumpIfFailure 25 -> 33
  0028    | PopInputMark
  0029    | Merge
  0030    | JumpBack 30 -> 22
  0033    | ResetInput
  0034    | Drop
  0035    | Swap
  0036    | Drop
  0037    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | CallFunctionLocal l0
  0005    | JumpIfFailure 5 -> 31
  0008    | MatchScrutinee r2
  0010    | MatchType r2 string fail->27
  0015    | MatchCast r3 <- num r2 fail->27
  0021    | MatchBind l1 r3
  0024    | Jump 24 -> 28
  0027    | MatchFail
  0028    | MatchRelease r2 2
  0031    | TakeRight 31 -> 36
  0034    | GetLocalMove l1
  0036    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | ParseNumberStringChar 8
  0005    | JumpIfFailure 5 -> 28
  0008    | MatchScrutinee r1
  0010    | MatchMergeNum r2 r1 - 0 fail->24
  0018    | MatchBind l0 r2
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchRelease r1 2
  0028    | End
  ========================================

  $ possum -p '8 -> (N + 100)' -i '8'
  
  ================2:@main=================
  8 -> (N + 100)
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | ParseNumberStringChar 8
  0005    | JumpIfFailure 5 -> 28
  0008    | MatchScrutinee r1
  0010    | MatchMergeNum r2 r1 - 100 fail->24
  0018    | MatchBind l0 r2
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchRelease r1 2
  0028    | End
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
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 25
  0006    | Swap
  0007    | GetConstant 0: tuple1
  0009    | GetLocal l0
  0011    | CallFunction 1
  0013    | Merge
  0014    | JumpIfFailure 14 -> 43
  0017    | Swap
  0018    | Decrement
  0019    | JumpIfZero 19 -> 25
  0022    | JumpBack 22 -> 6
  0025    | Swap
  0026    | SetInputMark
  0027    | GetConstant 0: tuple1
  0029    | GetLocal l0
  0031    | CallFunction 1
  0033    | JumpIfFailure 33 -> 41
  0036    | PopInputMark
  0037    | Merge
  0038    | JumpBack 38 -> 26
  0041    | ResetInput
  0042    | Drop
  0043    | Swap
  0044    | Drop
  0045    | End
  ========================================
  
  ================7:tuple1================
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
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 25
  0006    | Swap
  0007    | GetConstant 0: tuple1
  0009    | GetLocal l0
  0011    | CallFunction 1
  0013    | Merge
  0014    | JumpIfFailure 14 -> 43
  0017    | Swap
  0018    | Decrement
  0019    | JumpIfZero 19 -> 25
  0022    | JumpBack 22 -> 6
  0025    | Swap
  0026    | SetInputMark
  0027    | GetConstant 0: tuple1
  0029    | GetLocal l0
  0031    | CallFunction 1
  0033    | JumpIfFailure 33 -> 41
  0036    | PopInputMark
  0037    | Merge
  0038    | JumpBack 38 -> 26
  0041    | ResetInput
  0042    | Drop
  0043    | Swap
  0044    | Drop
  0045    | End
  ========================================
  
  ================7:tuple1================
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
  
  ================2:@main=================
  array(digit) -> [A, ..._]
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | GetConstant 0: array
  0005    | GetConstant 1: digit
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 40
  0012    | MatchScrutinee r1
  0014    | MatchType r1 array fail->36
  0019    | MatchCount r1 >=1 fail->36
  0025    | MatchElem r2 r1[0]
  0030    | MatchBind l0 r2
  0033    | Jump 33 -> 37
  0036    | MatchFail
  0037    | MatchRelease r1 2
  0040    | End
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
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 25
  0006    | Swap
  0007    | GetConstant 0: tuple1
  0009    | GetLocal l0
  0011    | CallFunction 1
  0013    | Merge
  0014    | JumpIfFailure 14 -> 43
  0017    | Swap
  0018    | Decrement
  0019    | JumpIfZero 19 -> 25
  0022    | JumpBack 22 -> 6
  0025    | Swap
  0026    | SetInputMark
  0027    | GetConstant 0: tuple1
  0029    | GetLocal l0
  0031    | CallFunction 1
  0033    | JumpIfFailure 33 -> 41
  0036    | PopInputMark
  0037    | Merge
  0038    | JumpBack 38 -> 26
  0041    | ResetInput
  0042    | Drop
  0043    | Swap
  0044    | Drop
  0045    | End
  ========================================
  
  ================7:tuple1================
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
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 25
  0006    | Swap
  0007    | GetConstant 0: tuple1
  0009    | GetLocal l0
  0011    | CallFunction 1
  0013    | Merge
  0014    | JumpIfFailure 14 -> 43
  0017    | Swap
  0018    | Decrement
  0019    | JumpIfZero 19 -> 25
  0022    | JumpBack 22 -> 6
  0025    | Swap
  0026    | SetInputMark
  0027    | GetConstant 0: tuple1
  0029    | GetLocal l0
  0031    | CallFunction 1
  0033    | JumpIfFailure 33 -> 41
  0036    | PopInputMark
  0037    | Merge
  0038    | JumpBack 38 -> 26
  0041    | ResetInput
  0042    | Drop
  0043    | Swap
  0044    | Drop
  0045    | End
  ========================================
  
  ================7:tuple1================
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
  
  ================2:@main=================
  array(digit) -> ([A] * 5)
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 6
  0003    | GetConstant 0: array
  0005    | GetConstant 1: digit
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 134
  0012    | MatchScrutinee r1
  0014    | MatchType r1 array fail->130
  0019    | MatchRepeatInit r1 /1 n=r2 base=r3 fail->130
  0026    | MatchCmp r2 == 5 fail->130
  0033    | MatchRepeatNext r1 base=r3+1 chunk=r4 done->122
  0040    | MatchSubScrutinee r5 ^r4
  0043    | MatchType r5 array fail->65
  0048    | MatchCount r5 ==1 fail->65
  0054    | MatchElem r6 r5[0]
  0059    | MatchBind l0 r6
  0062    | Jump 62 -> 71
  0065    | MatchRelease r5 2
  0068    | MatchRefail fail->130
  0071    | MatchRelease r5 2
  0074    | MatchRepeatNext r1 base=r3+1 chunk=r4 done->125
  0081    | MatchSubScrutinee r5 ^r4
  0084    | MatchType r5 array fail->110
  0089    | MatchCount r5 ==1 fail->110
  0095    | MatchElem r6 r5[0]
  0100    | MatchCmp r6 == l0 fail->110
  0107    | Jump 107 -> 116
  0110    | MatchRelease r5 2
  0113    | MatchRefail fail->130
  0116    | MatchRelease r5 2
  0119    | JumpBack 119 -> 74
  0122    | PushUnderscoreVar
  0123    | SetLocal l0
  0125    | MatchNullIfUnbound l0
  0127    | Jump 127 -> 131
  0130    | MatchFail
  0131    | MatchRelease r1 4
  0134    | End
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
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 25
  0006    | Swap
  0007    | GetConstant 0: tuple1
  0009    | GetLocal l0
  0011    | CallFunction 1
  0013    | Merge
  0014    | JumpIfFailure 14 -> 43
  0017    | Swap
  0018    | Decrement
  0019    | JumpIfZero 19 -> 25
  0022    | JumpBack 22 -> 6
  0025    | Swap
  0026    | SetInputMark
  0027    | GetConstant 0: tuple1
  0029    | GetLocal l0
  0031    | CallFunction 1
  0033    | JumpIfFailure 33 -> 41
  0036    | PopInputMark
  0037    | Merge
  0038    | JumpBack 38 -> 26
  0041    | ResetInput
  0042    | Drop
  0043    | Swap
  0044    | Drop
  0045    | End
  ========================================
  
  ================7:tuple1================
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
  
  ================2:@main=================
  array(digit) -> ([1] * N) $ N
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 6
  0003    | GetConstant 0: array
  0005    | GetConstant 1: digit
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 129
  0012    | MatchScrutinee r1
  0014    | MatchType r1 array fail->125
  0019    | MatchRepeatInit r1 /1 n=r2 base=r3 fail->125
  0026    | MatchBind l0 r2
  0029    | MatchRepeatNext r1 base=r3+1 chunk=r4 done->122
  0036    | MatchSubScrutinee r5 ^r4
  0039    | MatchType r5 array fail->65
  0044    | MatchCount r5 ==1 fail->65
  0050    | MatchElem r6 r5[0]
  0055    | MatchCmp r6 == 1 fail->65
  0062    | Jump 62 -> 71
  0065    | MatchRelease r5 2
  0068    | MatchRefail fail->125
  0071    | MatchRelease r5 2
  0074    | MatchRepeatNext r1 base=r3+1 chunk=r4 done->122
  0081    | MatchSubScrutinee r5 ^r4
  0084    | MatchType r5 array fail->110
  0089    | MatchCount r5 ==1 fail->110
  0095    | MatchElem r6 r5[0]
  0100    | MatchCmp r6 == 1 fail->110
  0107    | Jump 107 -> 116
  0110    | MatchRelease r5 2
  0113    | MatchRefail fail->125
  0116    | MatchRelease r5 2
  0119    | JumpBack 119 -> 74
  0122    | Jump 122 -> 126
  0125    | MatchFail
  0126    | MatchRelease r1 4
  0129    | TakeRight 129 -> 134
  0132    | GetLocalMove l0
  0134    | End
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
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 25
  0006    | Swap
  0007    | GetConstant 0: tuple1
  0009    | GetLocal l0
  0011    | CallFunction 1
  0013    | Merge
  0014    | JumpIfFailure 14 -> 43
  0017    | Swap
  0018    | Decrement
  0019    | JumpIfZero 19 -> 25
  0022    | JumpBack 22 -> 6
  0025    | Swap
  0026    | SetInputMark
  0027    | GetConstant 0: tuple1
  0029    | GetLocal l0
  0031    | CallFunction 1
  0033    | JumpIfFailure 33 -> 41
  0036    | PopInputMark
  0037    | Merge
  0038    | JumpBack 38 -> 26
  0041    | ResetInput
  0042    | Drop
  0043    | Swap
  0044    | Drop
  0045    | End
  ========================================
  
  ================7:tuple1================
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
  
  ================2:@main=================
  array(digit) -> [A, ..._, Z]
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 3
  0004    | GetConstant 0: array
  0006    | GetConstant 1: digit
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 49
  0013    | MatchScrutinee r2
  0015    | MatchType r2 array fail->45
  0020    | MatchCount r2 >=2 fail->45
  0026    | MatchElem r3 r2[0]
  0031    | MatchBind l0 r3
  0034    | MatchElem r4 r2[^0]
  0039    | MatchBind l1 r4
  0042    | Jump 42 -> 46
  0045    | MatchFail
  0046    | MatchRelease r2 3
  0049    | End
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
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 25
  0006    | Swap
  0007    | GetConstant 0: tuple1
  0009    | GetLocal l0
  0011    | CallFunction 1
  0013    | Merge
  0014    | JumpIfFailure 14 -> 43
  0017    | Swap
  0018    | Decrement
  0019    | JumpIfZero 19 -> 25
  0022    | JumpBack 22 -> 6
  0025    | Swap
  0026    | SetInputMark
  0027    | GetConstant 0: tuple1
  0029    | GetLocal l0
  0031    | CallFunction 1
  0033    | JumpIfFailure 33 -> 41
  0036    | PopInputMark
  0037    | Merge
  0038    | JumpBack 38 -> 26
  0041    | ResetInput
  0042    | Drop
  0043    | Swap
  0044    | Drop
  0045    | End
  ========================================
  
  ================7:tuple1================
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
  
  ================2:@main=================
  array(digit) -> [1, B, _]
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | GetConstant 0: array
  0005    | GetConstant 1: digit
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 52
  0012    | MatchScrutinee r1
  0014    | MatchType r1 array fail->48
  0019    | MatchCount r1 ==3 fail->48
  0025    | MatchElem r2 r1[0]
  0030    | MatchCmp r2 == 1 fail->48
  0037    | MatchElem r3 r1[1]
  0042    | MatchBind l0 r3
  0045    | Jump 45 -> 49
  0048    | MatchFail
  0049    | MatchRelease r1 3
  0052    | End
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
  
  ================10:pair=================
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
  
  ================10:pair=================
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
  
  ================10:pair=================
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
  
  ================10:pair=================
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
  
  ================2:@main=================
  object(alpha, digit) -> {"a": A, ..._}
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | GetConstant 0: object
  0005    | GetConstant 1: alpha
  0007    | GetConstant 2: digit
  0009    | CallFunction 2
  0011    | JumpIfFailure 11 -> 44
  0014    | MatchScrutinee r1
  0016    | MatchType r1 object fail->40
  0021    | MatchCount r1 >=1 fail->40
  0027    | MatchKey r2 r1["a"] fail->40
  0034    | MatchBind l0 r2
  0037    | Jump 37 -> 41
  0040    | MatchFail
  0041    | MatchRelease r1 2
  0044    | End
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
  
  ================10:pair=================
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
  
  ================2:@main=================
  object(alpha, digit) -> {..._, "a": A}
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | GetConstant 0: object
  0005    | GetConstant 1: alpha
  0007    | GetConstant 2: digit
  0009    | CallFunction 2
  0011    | JumpIfFailure 11 -> 44
  0014    | MatchScrutinee r1
  0016    | MatchType r1 object fail->40
  0021    | MatchCount r1 >=1 fail->40
  0027    | MatchKey r2 r1["a"] fail->40
  0034    | MatchBind l0 r2
  0037    | Jump 37 -> 41
  0040    | MatchFail
  0041    | MatchRelease r1 2
  0044    | End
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
  
  ================10:pair=================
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
  
  ================2:@main=================
  object(alpha, digit) -> {"a": _, "b": B}
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | GetConstant 0: object
  0005    | GetConstant 1: alpha
  0007    | GetConstant 2: digit
  0009    | CallFunction 2
  0011    | JumpIfFailure 11 -> 51
  0014    | MatchScrutinee r1
  0016    | MatchType r1 object fail->47
  0021    | MatchCount r1 ==2 fail->47
  0027    | MatchKey r3 r1["a"] fail->47
  0034    | MatchKey r2 r1["b"] fail->47
  0041    | MatchBind l0 r2
  0044    | Jump 44 -> 48
  0047    | MatchFail
  0048    | MatchRelease r1 3
  0051    | End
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
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 25
  0006    | Swap
  0007    | GetConstant 0: tuple1
  0009    | GetLocal l0
  0011    | CallFunction 1
  0013    | Merge
  0014    | JumpIfFailure 14 -> 43
  0017    | Swap
  0018    | Decrement
  0019    | JumpIfZero 19 -> 25
  0022    | JumpBack 22 -> 6
  0025    | Swap
  0026    | SetInputMark
  0027    | GetConstant 0: tuple1
  0029    | GetLocal l0
  0031    | CallFunction 1
  0033    | JumpIfFailure 33 -> 41
  0036    | PopInputMark
  0037    | Merge
  0038    | JumpBack 38 -> 26
  0041    | ResetInput
  0042    | Drop
  0043    | Swap
  0044    | Drop
  0045    | End
  ========================================
  
  ================7:tuple1================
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
  
  ================2:@main=================
  array(digit) -> [...A]
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | GetConstant 0: array
  0005    | GetConstant 1: digit
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 40
  0012    | MatchScrutinee r1
  0014    | MatchType r1 array fail->36
  0019    | MatchCount r1 >=0 fail->36
  0025    | MatchSlice r2 r1[0..^0]
  0030    | MatchBind l0 r2
  0033    | Jump 33 -> 37
  0036    | MatchFail
  0037    | MatchRelease r1 2
  0040    | End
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
  
  ================10:pair=================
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
  
  ================2:@main=================
  object(alpha, digit) -> {...O}
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | GetConstant 0: object
  0005    | GetConstant 1: alpha
  0007    | GetConstant 2: digit
  0009    | CallFunction 2
  0011    | JumpIfFailure 11 -> 36
  0014    | MatchScrutinee r1
  0016    | MatchType r1 object fail->32
  0021    | MatchObjectRest r2 r1 \ []
  0026    | MatchBind l0 r2
  0029    | Jump 29 -> 33
  0032    | MatchFail
  0033    | MatchRelease r1 2
  0036    | End
  ========================================

  $ possum -p '"abc" -> "%(S)"' -i 'abc'
  
  ================2:@main=================
  "abc" -> "%(S)"
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | CallFunctionConstant 0: "abc"
  0005    | JumpIfFailure 5 -> 36
  0008    | MatchScrutinee r1
  0010    | MatchType r1 string fail->32
  0015    | MatchCount r1 >=0 fail->32
  0021    | MatchSlice r2 r1[0..^0]
  0026    | MatchBind l0 r2
  0029    | Jump 29 -> 33
  0032    | MatchFail
  0033    | MatchRelease r1 2
  0036    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | CallFunctionConstant 0: "null"
  0005    | JumpIfFailure 5 -> 36
  0008    | MatchScrutinee r1
  0010    | MatchType r1 string fail->32
  0015    | MatchCount r1 >=0 fail->32
  0021    | MatchSlice r2 r1[0..^0]
  0026    | MatchBind l0 r2
  0029    | Jump 29 -> 33
  0032    | MatchFail
  0033    | MatchRelease r1 2
  0036    | TakeRight 36 -> 41
  0039    | GetLocalMove l0
  0041    | End
  ========================================

  $ possum -p '"true" -> "%(true + B)" $ B' -i 'true'
  
  ================2:@main=================
  "true" -> "%(true + B)" $ B
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | CallFunctionConstant 0: "true"
  0005    | JumpIfFailure 5 -> 38
  0008    | MatchScrutinee r1
  0010    | MatchType r1 string fail->34
  0015    | MatchCast r2 <- bool r1 fail->34
  0021    | MatchMergeBool r3 r2 claim true fail->34
  0028    | MatchBind l0 r3
  0031    | Jump 31 -> 35
  0034    | MatchFail
  0035    | MatchRelease r1 3
  0038    | TakeRight 38 -> 43
  0041    | GetLocalMove l0
  0043    | End
  ========================================

  $ possum -p '"123" -> "%(0 + N)"' -i '123'
  
  ================2:@main=================
  "123" -> "%(0 + N)"
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | CallFunctionConstant 0: "123"
  0005    | JumpIfFailure 5 -> 31
  0008    | MatchScrutinee r1
  0010    | MatchType r1 string fail->27
  0015    | MatchCast r2 <- num r1 fail->27
  0021    | MatchBind l0 r2
  0024    | Jump 24 -> 28
  0027    | MatchFail
  0028    | MatchRelease r1 2
  0031    | End
  ========================================

  $ possum -p '"123" -> "%(N + 1)"' -i '123'
  
  ================2:@main=================
  "123" -> "%(N + 1)"
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | CallFunctionConstant 0: "123"
  0005    | JumpIfFailure 5 -> 39
  0008    | MatchScrutinee r1
  0010    | MatchType r1 string fail->35
  0015    | MatchCast r2 <- num r1 fail->35
  0021    | MatchMergeNum r3 r2 - 1 fail->35
  0029    | MatchBind l0 r3
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchRelease r1 3
  0039    | End
  ========================================

  $ possum -p '"[1,2,3]" -> "%([...A])"' -i '[1,2,3]'
  
  ================2:@main=================
  "[1,2,3]" -> "%([...A])"
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 4
  0003    | CallFunctionConstant 0: "[1,2,3]"
  0005    | JumpIfFailure 5 -> 62
  0008    | MatchScrutinee r1
  0010    | MatchType r1 string fail->58
  0015    | MatchCast r2 <- json r1 fail->58
  0021    | MatchSubScrutinee r3 ^r2
  0024    | MatchType r3 array fail->46
  0029    | MatchCount r3 >=0 fail->46
  0035    | MatchSlice r4 r3[0..^0]
  0040    | MatchBind l0 r4
  0043    | Jump 43 -> 52
  0046    | MatchRelease r3 2
  0049    | MatchRefail fail->58
  0052    | MatchRelease r3 2
  0055    | Jump 55 -> 59
  0058    | MatchFail
  0059    | MatchRelease r1 2
  0062    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | CallFunctionConstant 0: "abcabcabc"
  0005    | JumpIfFailure 5 -> 47
  0008    | MatchScrutinee r1
  0010    | MatchType r1 string fail->43
  0015    | MatchSubScrutinee r2 ^r1
  0018    | PushString "abc"
  0020    | MatchRepeatValue r2 r3 fail->31
  0025    | MatchBind l0 r3
  0028    | Jump 28 -> 37
  0031    | MatchRelease r2 2
  0034    | MatchRefail fail->43
  0037    | MatchRelease r2 2
  0040    | Jump 40 -> 44
  0043    | MatchFail
  0044    | MatchRelease r1 1
  0047    | TakeRight 47 -> 52
  0050    | GetLocalMove l0
  0052    | End
  ========================================

A repeat segment between literals: the cursor scheduler chomps the fixed
prefix and suffix, MatchSpanRest takes the residual span, and the repeat
matches it in a child window.

  $ possum -p '"pre_ababab_end" -> "pre_%(`ab` * N)_end" $ N' -i 'pre_ababab_end'
  
  ================2:@main=================
  "pre_ababab_end" -> "pre_%(`ab` * N)_end" $ N
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 6
  0003    | CallFunctionConstant 0: "pre_ababab_end"
  0005    | JumpIfFailure 5 -> 74
  0008    | MatchScrutinee r1
  0010    | MatchType r1 string fail->70
  0015    | MatchSpanInit r1 front=r2 end=r3
  0019    | MatchStrLit r1 cursor=r2 opp=r3 front "pre_" fail->70
  0028    | MatchStrLit r1 cursor=r3 opp=r2 back "_end" fail->70
  0037    | MatchSpanRest r4 r1[r2..r3]
  0042    | MatchSubScrutinee r5 ^r4
  0045    | PushString "ab"
  0047    | MatchRepeatValue r5 r6 fail->58
  0052    | MatchBind l0 r6
  0055    | Jump 55 -> 64
  0058    | MatchRelease r5 2
  0061    | MatchRefail fail->70
  0064    | MatchRelease r5 2
  0067    | Jump 67 -> 71
  0070    | MatchFail
  0071    | MatchRelease r1 4
  0074    | TakeRight 74 -> 79
  0077    | GetLocalMove l0
  0079    | End
  ========================================

  $ possum -p '"prefix123123suffix" -> "%(`prefix` + (`123` * N) + `suffix`)" $ N' -i 'prefix123123suffix'
  [UnsupportedPattern]
  [1]

  $ possum -p '"" -> ("" * N)' -i ''
  
  ================2:@main=================
  "" -> ("" * N)
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | PushEmptyString
  0004    | JumpIfFailure 4 -> 25
  0007    | MatchScrutinee r1
  0009    | PushEmptyString
  0010    | MatchRepeatValue r1 r2 fail->21
  0015    | MatchBind l0 r2
  0018    | Jump 18 -> 22
  0021    | MatchFail
  0022    | MatchRelease r1 2
  0025    | End
  ========================================

  $ possum -p '"" -> "%(`` * N)"' -i ''
  
  ================2:@main=================
  "" -> "%(`` * N)"
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | PushEmptyString
  0004    | JumpIfFailure 4 -> 45
  0007    | MatchScrutinee r1
  0009    | MatchType r1 string fail->41
  0014    | MatchSubScrutinee r2 ^r1
  0017    | PushEmptyString
  0018    | MatchRepeatValue r2 r3 fail->29
  0023    | MatchBind l0 r3
  0026    | Jump 26 -> 35
  0029    | MatchRelease r2 2
  0032    | MatchRefail fail->41
  0035    | MatchRelease r2 2
  0038    | Jump 38 -> 42
  0041    | MatchFail
  0042    | MatchRelease r1 1
  0045    | End
  ========================================

  $ possum -p '"" $ 0 -> (0 * N)' -i ''
  
  ================2:@main=================
  "" $ 0 -> (0 * N)
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | PushNumberStringZero
  0004    | JumpIfFailure 4 -> 25
  0007    | MatchScrutinee r1
  0009    | PushNumberStringZero
  0010    | MatchRepeatValue r1 r2 fail->21
  0015    | MatchBind l0 r2
  0018    | Jump 18 -> 22
  0021    | MatchFail
  0022    | MatchRelease r1 2
  0025    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | GetConstant 0: const
  0005    | PushTrue
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 29
  0011    | MatchScrutinee r1
  0013    | PushTrue
  0014    | MatchRepeatValue r1 r2 fail->25
  0019    | MatchBind l0 r2
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchRelease r1 2
  0029    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | GetConstant 0: const
  0005    | PushFalse
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 29
  0011    | MatchScrutinee r1
  0013    | PushFalse
  0014    | MatchRepeatValue r1 r2 fail->25
  0019    | MatchBind l0 r2
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchRelease r1 2
  0029    | End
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
  0002    | JumpIfFailure 2 -> 7
  0005    | PushNumberStringOne
  0006    | Merge
  0007    | End
  ========================================
  
  ================2:@main=================
  6 -> _Inc(5)
  ========================================
  0000    | MatchReserve 1
  0002    | ParseNumberStringChar 6
  0004    | JumpIfFailure 4 -> 26
  0007    | MatchScrutinee r0
  0009    | GetConstant 0: _Inc
  0011    | GetConstant 1: 5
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
  0002    | JumpIfFailure 2 -> 7
  0005    | PushNumberStringOne
  0006    | Merge
  0007    | End
  ========================================
  
  ================2:@main=================
  ("" $ 4) -> Double(Inc, 1)
  ========================================
  0000    | MatchReserve 1
  0002    | GetConstant 0: 4
  0004    | JumpIfFailure 4 -> 27
  0007    | MatchScrutinee r0
  0009    | GetConstant 1: Double
  0011    | GetConstant 2: Inc
  0013    | PushNumberStringOne
  0014    | CallFunction 2
  0016    | MatchEval r0 fail->23
  0020    | Jump 20 -> 24
  0023    | MatchFail
  0024    | MatchRelease r0 1
  0027    | End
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
  0004    | JumpIfFailure 4 -> 43
  0007    | MatchScrutinee r0
  0009    | PushNumberStringTwo
  0010    | MatchRepeatValue r0 r1 fail->39
  0015    | MatchType r1 num_or_codepoint fail->39
  0020    | MatchBound r1 lo -5 fail->39
  0028    | MatchBound r1 hi -1 fail->39
  0036    | Jump 36 -> 40
  0039    | MatchFail
  0040    | MatchRelease r0 2
  0043    | End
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
  0002    | JumpIfFailure 2 -> 7
  0005    | PushNumberStringOne
  0006    | Merge
  0007    | End
  ========================================
  
  ================2:@main=================
  "" $ [1, 2] -> [N, Inc(N)]
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | GetConstant 0: [1, 2]
  0005    | JumpIfFailure 5 -> 51
  0008    | MatchScrutinee r1
  0010    | MatchType r1 array fail->47
  0015    | MatchCount r1 ==2 fail->47
  0021    | MatchElem r2 r1[0]
  0026    | MatchBind l0 r2
  0029    | MatchElem r3 r1[1]
  0034    | GetConstant 1: Inc
  0036    | GetLocalMove l0
  0038    | CallFunction 1
  0040    | MatchEval r3 fail->47
  0044    | Jump 44 -> 48
  0047    | MatchFail
  0048    | MatchRelease r1 3
  0051    | End
  ========================================

  $ possum -p 'Inc(A) = A + 1 ; "" $ [2, 1] -> [Inc(N), N]' -i ''
  
  =================2:Inc==================
  Inc(A) = A + 1
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 7
  0005    | PushNumberStringOne
  0006    | Merge
  0007    | End
  ========================================
  
  ================2:@main=================
  "" $ [2, 1] -> [Inc(N), N]
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | GetConstant 0: [2, 1]
  0005    | JumpIfFailure 5 -> 51
  0008    | MatchScrutinee r1
  0010    | MatchType r1 array fail->47
  0015    | MatchCount r1 ==2 fail->47
  0021    | MatchElem r3 r1[1]
  0026    | MatchBind l0 r3
  0029    | MatchElem r2 r1[0]
  0034    | GetConstant 1: Inc
  0036    | GetLocalMove l0
  0038    | CallFunction 1
  0040    | MatchEval r2 fail->47
  0044    | Jump 44 -> 48
  0047    | MatchFail
  0048    | MatchRelease r1 3
  0051    | End
  ========================================

  $ possum -p 'Inc(A) = A + 1 ; 3 -> Inc(Inc(1))' -i '3'
  
  =================2:Inc==================
  Inc(A) = A + 1
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 7
  0005    | PushNumberStringOne
  0006    | Merge
  0007    | End
  ========================================
  
  ================2:@main=================
  3 -> Inc(Inc(1))
  ========================================
  0000    | MatchReserve 1
  0002    | ParseNumberStringChar 3
  0004    | JumpIfFailure 4 -> 29
  0007    | MatchScrutinee r0
  0009    | GetConstant 0: Inc
  0011    | GetConstant 0: Inc
  0013    | PushNumberStringOne
  0014    | CallFunction 1
  0016    | CallFunction 1
  0018    | MatchEval r0 fail->25
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchRelease r0 1
  0029    | End
  ========================================

  $ possum -p 'Inc(A) = A + 1 ; "" $ [1, 3] -> [N, Inc(N + 1)]' -i ''
  
  =================2:Inc==================
  Inc(A) = A + 1
  ========================================
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 7
  0005    | PushNumberStringOne
  0006    | Merge
  0007    | End
  ========================================
  
  ================2:@main=================
  "" $ [1, 3] -> [N, Inc(N + 1)]
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | GetConstant 0: [1, 3]
  0005    | JumpIfFailure 5 -> 56
  0008    | MatchScrutinee r1
  0010    | MatchType r1 array fail->52
  0015    | MatchCount r1 ==2 fail->52
  0021    | MatchElem r2 r1[0]
  0026    | MatchBind l0 r2
  0029    | MatchElem r3 r1[1]
  0034    | GetConstant 1: Inc
  0036    | GetLocalMove l0
  0038    | JumpIfFailure 38 -> 43
  0041    | PushNumberStringOne
  0042    | Merge
  0043    | CallFunction 1
  0045    | MatchEval r3 fail->52
  0049    | Jump 49 -> 53
  0052    | MatchFail
  0053    | MatchRelease r1 3
  0056    | End
  ========================================

  $ possum -p '"" $ {"pt": [3, 4]} -> {K: [X, Y]} $ [K, X, Y]' -i ''
  
  ================2:@main=================
  "" $ {"pt": [3, 4]} -> {K: [X, Y]} $ [K, X, Y]
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | MatchReserve 8
  0005    | GetConstantMutable 0: {_0_}
  0007    | PushString "pt"
  0009    | GetConstant 1: [3, 4]
  0011    | InsertKeyVal 0
  0013    | JumpIfFailure 13 -> 98
  0016    | MatchScrutinee r3
  0018    | MatchClaimSeed r4 <- []
  0022    | MatchType r3 object fail->94
  0027    | MatchCount r3 ==1 fail->94
  0033    | MatchIterInit r7
  0035    | MatchClaimScan key=r5 val=r6 src=r3 cursor=r7 claims=r4 fail->94
  0043    | MatchBind l0 r5
  0046    | MatchSubScrutinee r8 ^r6
  0049    | MatchType r8 array fail->79
  0054    | MatchCount r8 ==2 fail->79
  0060    | MatchElem r9 r8[0]
  0065    | MatchBind l1 r9
  0068    | MatchElem r10 r8[1]
  0073    | MatchBind l2 r10
  0076    | Jump 76 -> 85
  0079    | MatchRelease r8 3
  0082    | JumpBack 82 -> 35
  0085    | MatchRelease r8 3
  0088    | MatchClaimAdd r4 r5
  0091    | Jump 91 -> 95
  0094    | MatchFail
  0095    | MatchRelease r3 5
  0098    | TakeRight 98 -> 115
  0101    | GetConstantMutable 3: [_, _, _]
  0103    | GetLocalMove l0
  0105    | InsertAtIndex 0
  0107    | GetLocalMove l1
  0109    | InsertAtIndex 1
  0111    | GetLocalMove l2
  0113    | InsertAtIndex 2
  0115    | End
  ========================================

  $ possum -p 'Inc(N) = "" $ N + 1 ; ("" $ [1, -2, 3]) -> [1, -Inc(1), 3]' -i ''
  
  =================2:Inc==================
  Inc(N) = "" $ N + 1
  ========================================
  0000    | PushEmptyString
  0001    | TakeRight 1 -> 6
  0004    | GetLocalMove l0
  0006    | JumpIfFailure 6 -> 11
  0009    | PushNumberStringOne
  0010    | Merge
  0011    | End
  ========================================
  
  ================2:@main=================
  ("" $ [1, -2, 3]) -> [1, -Inc(1), 3]
  ========================================
  0000    | MatchReserve 4
  0002    | GetConstant 0: [1, -2, 3]
  0004    | JumpIfFailure 4 -> 66
  0007    | MatchScrutinee r0
  0009    | MatchType r0 array fail->62
  0014    | MatchCount r0 ==3 fail->62
  0020    | MatchElem r1 r0[0]
  0025    | MatchCmp r1 == 1 fail->62
  0032    | MatchElem r2 r0[1]
  0037    | GetConstant 2: Inc
  0039    | PushNumberStringOne
  0040    | CallFunction 1
  0042    | NegateNumber
  0043    | MatchEval r2 fail->62
  0047    | MatchElem r3 r0[2]
  0052    | MatchCmp r3 == 3 fail->62
  0059    | Jump 59 -> 63
  0062    | MatchFail
  0063    | MatchRelease r0 4
  0066    | End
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
  0002    | PushNumberStringTwo
  0003    | CallTailFunction 1
  0005    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | MatchReserve 7
  0005    | PushString "pt"
  0007    | JumpIfFailure 7 -> 12
  0010    | BindLocal l0
  0012    | TakeRight 12 -> 121
  0015    | GetConstant 0: const
  0017    | GetConstantMutable 1: {"a": 1, _1_}
  0019    | PushString "pt"
  0021    | GetConstant 2: [3, 4]
  0023    | InsertKeyVal 1
  0025    | CallFunction 1
  0027    | JumpIfFailure 27 -> 108
  0030    | MatchScrutinee r3
  0032    | MatchClaimSeed r4 <- []
  0036    | MatchType r3 object fail->104
  0041    | MatchCount r3 >=1 fail->104
  0047    | GetLocalMove l0
  0049    | MatchClaimKey key=r5 val=r6 src=r3 claims=r4 fail->104
  0056    | MatchSubScrutinee r7 ^r6
  0059    | MatchType r7 array fail->89
  0064    | MatchCount r7 ==2 fail->89
  0070    | MatchElem r8 r7[0]
  0075    | MatchBind l1 r8
  0078    | MatchElem r9 r7[1]
  0083    | MatchBind l2 r9
  0086    | Jump 86 -> 95
  0089    | MatchRelease r7 3
  0092    | MatchRefail fail->104
  0095    | MatchRelease r7 3
  0098    | MatchClaimAdd r4 r5
  0101    | Jump 101 -> 105
  0104    | MatchFail
  0105    | MatchRelease r3 4
  0108    | TakeRight 108 -> 121
  0111    | GetConstantMutable 4: [_, _]
  0113    | GetLocalMove l1
  0115    | InsertAtIndex 0
  0117    | GetLocalMove l2
  0119    | InsertAtIndex 1
  0121    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 6
  0004    | PushString "pt"
  0006    | JumpIfFailure 6 -> 11
  0009    | BindLocal l0
  0011    | TakeRight 11 -> 106
  0014    | GetConstant 0: const
  0016    | GetConstantMutable 1: {_0_}
  0018    | PushString "pt"
  0020    | GetConstant 2: {"x": 9}
  0022    | InsertKeyVal 0
  0024    | CallFunction 1
  0026    | JumpIfFailure 26 -> 101
  0029    | MatchScrutinee r2
  0031    | MatchClaimSeed r3 <- []
  0035    | MatchType r2 object fail->97
  0040    | MatchCount r2 >=1 fail->97
  0046    | GetLocalMove l0
  0048    | MatchClaimKey key=r4 val=r5 src=r2 claims=r3 fail->97
  0055    | MatchSubScrutinee r6 ^r5
  0058    | MatchType r6 object fail->82
  0063    | MatchCount r6 ==1 fail->82
  0069    | MatchKey r7 r6["x"] fail->82
  0076    | MatchBind l1 r7
  0079    | Jump 79 -> 88
  0082    | MatchRelease r6 2
  0085    | MatchRefail fail->97
  0088    | MatchRelease r6 2
  0091    | MatchClaimAdd r3 r4
  0094    | Jump 94 -> 98
  0097    | MatchFail
  0098    | MatchRelease r2 4
  0101    | TakeRight 101 -> 106
  0104    | GetLocalMove l1
  0106    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | MatchReserve 7
  0005    | PushString "a"
  0007    | JumpIfFailure 7 -> 12
  0010    | BindLocal l0
  0012    | TakeRight 12 -> 107
  0015    | GetConstant 0: const
  0017    | GetConstant 1: {"a": 5}
  0019    | CallFunction 1
  0021    | JumpIfFailure 21 -> 102
  0024    | MatchScrutinee r3
  0026    | MatchClaimSeed r4 <- []
  0030    | MatchType r3 object fail->98
  0035    | MatchCount r3 ==1 fail->98
  0041    | GetLocalMove l0
  0043    | MatchClaimKey key=r5 val=r6 src=r3 claims=r4 fail->98
  0050    | MatchSubScrutinee r7 ^r6
  0053    | MatchType r7 array fail->83
  0058    | MatchCount r7 ==2 fail->83
  0064    | MatchElem r8 r7[0]
  0069    | MatchBind l1 r8
  0072    | MatchElem r9 r7[1]
  0077    | MatchBind l2 r9
  0080    | Jump 80 -> 89
  0083    | MatchRelease r7 3
  0086    | MatchRefail fail->98
  0089    | MatchRelease r7 3
  0092    | MatchClaimAdd r4 r5
  0095    | Jump 95 -> 99
  0098    | MatchFail
  0099    | MatchRelease r3 4
  0102    | TakeRight 102 -> 107
  0105    | GetLocalMove l1
  0107    | End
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
  0000    | PushUnderscoreVar
  0001    | MatchReserve 5
  0003    | GetConstant 0: {"email": 5, "other": 9}
  0005    | JumpIfFailure 5 -> 53
  0008    | MatchScrutinee r1
  0010    | MatchClaimSeed r2 <- []
  0014    | MatchType r1 object fail->49
  0019    | MatchCount r1 >=1 fail->49
  0025    | CallFunctionConstant 2: Field
  0027    | MatchClaimKey key=r3 val=r4 src=r1 claims=r2 fail->49
  0034    | MatchSubScrutinee r5 ^r4
  0037    | MatchBind l0 r5
  0040    | MatchRelease r5 1
  0043    | MatchClaimAdd r2 r3
  0046    | Jump 46 -> 50
  0049    | MatchFail
  0050    | MatchRelease r1 4
  0053    | TakeRight 53 -> 58
  0056    | GetLocalMove l0
  0058    | End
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
  0004    | JumpIfFailure 4 -> 42
  0007    | MatchScrutinee r0
  0009    | GetConstant 1: I
  0011    | GetConstant 2: [1]
  0013    | CallFunction 1
  0015    | MatchRepeatValue r0 r1 fail->38
  0020    | GetConstant 1: I
  0022    | PushNumberStringThree
  0023    | CallFunction 1
  0025    | GetConstant 1: I
  0027    | PushNumberStringTwo
  0028    | CallFunction 1
  0030    | RepeatValue
  0031    | MatchEval r1 fail->38
  0035    | Jump 35 -> 39
  0038    | MatchFail
  0039    | MatchRelease r0 2
  0042    | End
  ========================================

  $ possum -p '"" $ [1,1,1,1,1,1] -> ((([1] * 2) * N) * 3) $ N' -i ''
  
  ================2:@main=================
  "" $ [1,1,1,1,1,1] -> ((([1] * 2) * N) * 3) $ N
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 6
  0003    | GetConstant 0: [1, 1, 1, 1, 1, 1]
  0005    | JumpIfFailure 5 -> 133
  0008    | MatchScrutinee r1
  0010    | MatchType r1 array fail->129
  0015    | MatchRepeatInit r1 /1 n=r2 base=r3 fail->129
  0022    | PushNumberStringThree
  0023    | PushNumberStringTwo
  0024    | RepeatValue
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

  $ possum -p '"" $ [1,1,1,1,1,1] -> ([1] * (2 * N)) $ N' -i ''
  
  ================2:@main=================
  "" $ [1,1,1,1,1,1] -> ([1] * (2 * N)) $ N
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 6
  0003    | GetConstant 0: [1, 1, 1, 1, 1, 1]
  0005    | JumpIfFailure 5 -> 131
  0008    | MatchScrutinee r1
  0010    | MatchType r1 array fail->127
  0015    | MatchRepeatInit r1 /1 n=r2 base=r3 fail->127
  0022    | PushNumberStringTwo
  0023    | MatchDivideEval r2 <- r2 / <pop> fail->127
  0028    | MatchBind l0 r2
  0031    | MatchRepeatNext r1 base=r3+1 chunk=r4 done->124
  0038    | MatchSubScrutinee r5 ^r4
  0041    | MatchType r5 array fail->67
  0046    | MatchCount r5 ==1 fail->67
  0052    | MatchElem r6 r5[0]
  0057    | MatchCmp r6 == 1 fail->67
  0064    | Jump 64 -> 73
  0067    | MatchRelease r5 2
  0070    | MatchRefail fail->127
  0073    | MatchRelease r5 2
  0076    | MatchRepeatNext r1 base=r3+1 chunk=r4 done->124
  0083    | MatchSubScrutinee r5 ^r4
  0086    | MatchType r5 array fail->112
  0091    | MatchCount r5 ==1 fail->112
  0097    | MatchElem r6 r5[0]
  0102    | MatchCmp r6 == 1 fail->112
  0109    | Jump 109 -> 118
  0112    | MatchRelease r5 2
  0115    | MatchRefail fail->127
  0118    | MatchRelease r5 2
  0121    | JumpBack 121 -> 76
  0124    | Jump 124 -> 128
  0127    | MatchFail
  0128    | MatchRelease r1 4
  0131    | TakeRight 131 -> 136
  0134    | GetLocalMove l0
  0136    | End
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
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 25
  0006    | Swap
  0007    | GetConstant 0: tuple1
  0009    | GetLocal l0
  0011    | CallFunction 1
  0013    | Merge
  0014    | JumpIfFailure 14 -> 43
  0017    | Swap
  0018    | Decrement
  0019    | JumpIfZero 19 -> 25
  0022    | JumpBack 22 -> 6
  0025    | Swap
  0026    | SetInputMark
  0027    | GetConstant 0: tuple1
  0029    | GetLocal l0
  0031    | CallFunction 1
  0033    | JumpIfFailure 33 -> 41
  0036    | PopInputMark
  0037    | Merge
  0038    | JumpBack 38 -> 26
  0041    | ResetInput
  0042    | Drop
  0043    | Swap
  0044    | Drop
  0045    | End
  ========================================
  
  ================7:tuple1================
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
  
  ==================2:I===================
  I(V)=V
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  array(digit) -> (I([1]) * I(2) * N * I(3)) $ N
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | GetConstant 0: array
  0005    | GetConstant 1: digit
  0007    | CallFunction 1
  0009    | JumpIfFailure 9 -> 51
  0012    | MatchScrutinee r1
  0014    | GetConstant 2: I
  0016    | GetConstant 3: [1]
  0018    | CallFunction 1
  0020    | MatchRepeatValue r1 r2 fail->47
  0025    | GetConstant 2: I
  0027    | PushNumberStringThree
  0028    | CallFunction 1
  0030    | GetConstant 2: I
  0032    | PushNumberStringTwo
  0033    | CallFunction 1
  0035    | RepeatValue
  0036    | MatchDivideEval r2 <- r2 / <pop> fail->47
  0041    | MatchBind l0 r2
  0044    | Jump 44 -> 48
  0047    | MatchFail
  0048    | MatchRelease r1 2
  0051    | TakeRight 51 -> 56
  0054    | GetLocalMove l0
  0056    | End
  ========================================

  $ possum -p '("" $ "aaaaaa") -> (("a" * 2..3) * N) $ N' -i ''
  
  ================2:@main=================
  ("" $ "aaaaaa") -> (("a" * 2..3) * N) $ N
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 2
  0003    | PushString "aaaaaa"
  0005    | JumpIfFailure 5 -> 38
  0008    | MatchScrutinee r1
  0010    | PushString "a"
  0012    | MatchRepeatValue r1 r2 fail->34
  0017    | MatchRepeatRangeDivide r2 r2 2..3 fail->34
  0028    | MatchBind l0 r2
  0031    | Jump 31 -> 35
  0034    | MatchFail
  0035    | MatchRelease r1 2
  0038    | TakeRight 38 -> 43
  0041    | GetLocalMove l0
  0043    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 7
  0004    | GetConstant 0: const
  0006    | GetConstantMutable 1: [_, _]
  0008    | GetConstant 2: [1, 2, 3]
  0010    | InsertAtIndex 0
  0012    | GetConstant 3: [3]
  0014    | InsertAtIndex 1
  0016    | CallFunction 1
  0018    | JumpIfFailure 18 -> 96
  0021    | MatchScrutinee r2
  0023    | MatchType r2 array fail->92
  0028    | MatchCount r2 ==2 fail->92
  0034    | MatchElem r4 r2[1]
  0039    | MatchType r4 array fail->92
  0044    | MatchCount r4 >=0 fail->92
  0050    | MatchSlice r5 r4[0..^0]
  0055    | MatchBind l1 r5
  0058    | MatchElem r3 r2[0]
  0063    | MatchType r3 array fail->92
  0068    | MatchSpanInit r3 front=r6 end=r7
  0072    | GetLocal l1
  0074    | MatchSpanVal r3 cursor=r7 opp=r6 back fail->92
  0081    | MatchSpanRest r8 r3[r6..r7]
  0086    | MatchBind l0 r8
  0089    | Jump 89 -> 93
  0092    | MatchFail
  0093    | MatchRelease r2 7
  0096    | TakeRight 96 -> 109
  0099    | GetConstantMutable 4: [_, _]
  0101    | GetLocalMove l0
  0103    | InsertAtIndex 0
  0105    | GetLocalMove l1
  0107    | InsertAtIndex 1
  0109    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 9
  0004    | GetConstant 0: const
  0006    | GetConstantMutable 1: [_, _]
  0008    | GetConstant 2: [1, 2, 3]
  0010    | InsertAtIndex 0
  0012    | GetConstant 3: [3]
  0014    | InsertAtIndex 1
  0016    | CallFunction 1
  0018    | JumpIfFailure 18 -> 143
  0021    | MatchScrutinee r2
  0023    | MatchType r2 array fail->139
  0028    | MatchCount r2 ==2 fail->139
  0034    | MatchElem r4 r2[1]
  0039    | MatchType r4 array fail->139
  0044    | MatchCount r4 >=0 fail->139
  0050    | MatchSlice r5 r4[0..^0]
  0055    | MatchBind l1 r5
  0058    | MatchElem r3 r2[0]
  0063    | MatchType r3 array fail->139
  0068    | MatchSpanInit r3 front=r6 end=r7
  0072    | MatchSpanChunk r8 r3[1]@cursor=r6 opp=r7 front fail->139
  0081    | MatchSubScrutinee r9 ^r8
  0084    | MatchType r9 array fail->110
  0089    | MatchCount r9 ==1 fail->110
  0095    | MatchElem r10 r9[0]
  0100    | MatchCmp r10 == 1 fail->110
  0107    | Jump 107 -> 116
  0110    | MatchRelease r9 2
  0113    | MatchRefail fail->139
  0116    | MatchRelease r9 2
  0119    | GetLocal l1
  0121    | MatchSpanVal r3 cursor=r7 opp=r6 back fail->139
  0128    | MatchSpanRest r9 r3[r6..r7]
  0133    | MatchBind l0 r9
  0136    | Jump 136 -> 140
  0139    | MatchFail
  0140    | MatchRelease r2 8
  0143    | TakeRight 143 -> 156
  0146    | GetConstantMutable 5: [_, _]
  0148    | GetLocalMove l0
  0150    | InsertAtIndex 0
  0152    | GetLocalMove l1
  0154    | InsertAtIndex 1
  0156    | End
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
  0004    | PushNumberStringOne
  0005    | CallTailFunction 2
  0007    | End
  ========================================
  
  ================2:@main=================
  const([2, 5]) -> [A, B - A - Num.Inc(0)] $ B
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 4
  0004    | GetConstant 0: const
  0006    | GetConstant 1: [2, 5]
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 74
  0013    | MatchScrutinee r2
  0015    | MatchType r2 array fail->70
  0020    | MatchCount r2 ==2 fail->70
  0026    | MatchElem r3 r2[0]
  0031    | MatchBind l0 r3
  0034    | MatchElem r4 r2[1]
  0039    | MatchMergeNum r5 r4 - 0 fail->70
  0047    | GetLocalMove l0
  0049    | MatchAddEval r5 <- r5 + <pop> fail->70
  0054    | GetConstant 3: Num.Inc
  0056    | PushNumberStringZero
  0057    | CallFunction 1
  0059    | MatchAddEval r5 <- r5 + <pop> fail->70
  0064    | MatchBind l1 r5
  0067    | Jump 67 -> 71
  0070    | MatchFail
  0071    | MatchRelease r2 4
  0074    | TakeRight 74 -> 79
  0077    | GetLocalMove l1
  0079    | End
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
  0002    | JumpIfFailure 2 -> 7
  0005    | PushNumberStringOne
  0006    | Merge
  0007    | End
  ========================================
  
  ================2:@main=================
  const([[], [7], 8]) -> [([A] * N), ([A] * M), Inc(A)] $ A
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | MatchReserve 9
  0005    | GetConstant 0: const
  0007    | GetConstantMutable 1: [[], _, 8]
  0009    | GetConstant 2: [7]
  0011    | InsertAtIndex 1
  0013    | CallFunction 1
  0015    | JumpIfFailure 15 -> 278
  0018    | MatchScrutinee r3
  0020    | MatchType r3 array fail->274
  0025    | MatchCount r3 ==3 fail->274
  0031    | MatchElem r4 r3[0]
  0036    | MatchType r4 array fail->274
  0041    | MatchRepeatInit r4 /1 n=r7 base=r8 fail->274
  0048    | MatchBind l1 r7
  0051    | MatchRepeatNext r4 base=r8+1 chunk=r9 done->140
  0058    | MatchSubScrutinee r10 ^r9
  0061    | MatchType r10 array fail->83
  0066    | MatchCount r10 ==1 fail->83
  0072    | MatchElem r11 r10[0]
  0077    | MatchBind l0 r11
  0080    | Jump 80 -> 89
  0083    | MatchRelease r10 2
  0086    | MatchRefail fail->274
  0089    | MatchRelease r10 2
  0092    | MatchRepeatNext r4 base=r8+1 chunk=r9 done->143
  0099    | MatchSubScrutinee r10 ^r9
  0102    | MatchType r10 array fail->128
  0107    | MatchCount r10 ==1 fail->128
  0113    | MatchElem r11 r10[0]
  0118    | MatchCmp r11 == l0 fail->128
  0125    | Jump 125 -> 134
  0128    | MatchRelease r10 2
  0131    | MatchRefail fail->274
  0134    | MatchRelease r10 2
  0137    | JumpBack 137 -> 92
  0140    | PushUnderscoreVar
  0141    | SetLocal l0
  0143    | MatchElem r5 r3[1]
  0148    | MatchType r5 array fail->274
  0153    | MatchRepeatInit r5 /1 n=r7 base=r8 fail->274
  0160    | MatchBind l2 r7
  0163    | MatchRepeatNext r5 base=r8+1 chunk=r9 done->254
  0170    | MatchSubScrutinee r10 ^r9
  0173    | MatchType r10 array fail->197
  0178    | MatchCount r10 ==1 fail->197
  0184    | MatchElem r11 r10[0]
  0189    | MatchBindOrCmp l0 r11 fail->197
  0194    | Jump 194 -> 203
  0197    | MatchRelease r10 2
  0200    | MatchRefail fail->274
  0203    | MatchRelease r10 2
  0206    | MatchRepeatNext r5 base=r8+1 chunk=r9 done->254
  0213    | MatchSubScrutinee r10 ^r9
  0216    | MatchType r10 array fail->242
  0221    | MatchCount r10 ==1 fail->242
  0227    | MatchElem r11 r10[0]
  0232    | MatchCmp r11 == l0 fail->242
  0239    | Jump 239 -> 248
  0242    | MatchRelease r10 2
  0245    | MatchRefail fail->274
  0248    | MatchRelease r10 2
  0251    | JumpBack 251 -> 206
  0254    | MatchNullIfUnbound l0
  0256    | MatchElem r6 r3[2]
  0261    | GetConstant 3: Inc
  0263    | GetLocal l0
  0265    | CallFunction 1
  0267    | MatchEval r6 fail->274
  0271    | Jump 271 -> 275
  0274    | MatchFail
  0275    | MatchRelease r3 7
  0278    | TakeRight 278 -> 283
  0281    | GetLocalMove l0
  0283    | End
  ========================================
