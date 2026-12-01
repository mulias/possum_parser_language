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
  0000    | GetConstant 0: const
  0002    | GetConstant 1: [1, 2, 3]
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 65
  0009    | MatchWindowEnter 4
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
  0064    | MatchWindowExit
  0065    | End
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
  0006    | GetConstant 0: const
  0008    | GetConstant 1: [1, 2, 3]
  0010    | CallFunction 1
  0012    | JumpIfFailure 12 -> 59
  0015    | MatchWindowEnter 4
  0017    | MatchScrutinee r0
  0019    | MatchType r0 array fail->57
  0024    | MatchCount r0 ==3 fail->57
  0030    | MatchElem r1 r0[0]
  0035    | MatchBind l0 r1
  0038    | MatchElem r2 r0[1]
  0043    | MatchBind l1 r2
  0046    | MatchElem r3 r0[2]
  0051    | MatchBind l2 r3
  0054    | Jump 54 -> 58
  0057    | MatchFail
  0058    | MatchWindowExit
  0059    | End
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
  0004    | GetConstant 0: const
  0006    | GetConstant 1: [1, 2, 3]
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 61
  0013    | MatchWindowEnter 4
  0015    | MatchScrutinee r0
  0017    | MatchType r0 array fail->59
  0022    | MatchCount r0 ==3 fail->59
  0028    | MatchElem r1 r0[0]
  0033    | MatchCmp r1 == 1 fail->59
  0040    | MatchElem r2 r0[1]
  0045    | MatchBind l0 r2
  0048    | MatchElem r3 r0[2]
  0053    | MatchBind l1 r3
  0056    | Jump 56 -> 60
  0059    | MatchFail
  0060    | MatchWindowExit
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
  0000    | PushVar A
  0002    | GetConstant 0: const
  0004    | GetConstant 1: [1, 2, 3]
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 63
  0011    | MatchWindowEnter 4
  0013    | MatchScrutinee r0
  0015    | MatchType r0 array fail->61
  0020    | MatchCount r0 ==3 fail->61
  0026    | MatchElem r1 r0[0]
  0031    | MatchBind l0 r1
  0034    | MatchElem r2 r0[1]
  0039    | MatchCmp r2 == 2 fail->61
  0046    | MatchElem r3 r0[2]
  0051    | MatchCmp r3 == 3 fail->61
  0058    | Jump 58 -> 62
  0061    | MatchFail
  0062    | MatchWindowExit
  0063    | End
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
  0004    | GetConstant 0: const
  0006    | GetConstantMutable 1: [1, _]
  0008    | GetConstantMutable 2: [_, 3]
  0010    | GetConstant 3: [2]
  0012    | InsertAtIndex 0
  0014    | InsertAtIndex 1
  0016    | CallFunction 1
  0018    | JumpIfFailure 18 -> 101
  0021    | MatchWindowEnter 6
  0023    | MatchScrutinee r0
  0025    | MatchType r0 array fail->99
  0030    | MatchCount r0 ==2 fail->99
  0036    | MatchElem r1 r0[0]
  0041    | MatchBind l0 r1
  0044    | MatchElem r2 r0[1]
  0049    | MatchType r2 array fail->99
  0054    | MatchCount r2 ==2 fail->99
  0060    | MatchElem r3 r2[0]
  0065    | MatchType r3 array fail->99
  0070    | MatchCount r3 ==1 fail->99
  0076    | MatchElem r4 r3[0]
  0081    | MatchBind l1 r4
  0084    | MatchElem r5 r2[1]
  0089    | MatchCmp r5 == 3 fail->99
  0096    | Jump 96 -> 100
  0099    | MatchFail
  0100    | MatchWindowExit
  0101    | TakeRight 101 -> 106
  0104    | GetLocalMove l1
  0106    | End
  ========================================

  $ possum -p '3 -> (2 + B)' -i '3'
  
  ================2:@main=================
  3 -> (2 + B)
  ========================================
  0000    | PushVar B
  0002    | ParseNumberStringChar 3
  0004    | JumpIfFailure 4 -> 27
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | MatchMergeNum r1 r0 - 2 fail->25
  0019    | MatchBind l0 r1
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchWindowExit
  0027    | End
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: [1, 2, 3]
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 63
  0011    | MatchWindowEnter 4
  0013    | MatchScrutinee r0
  0015    | MatchType r0 array fail->61
  0020    | MatchCount r0 ==3 fail->61
  0026    | MatchElem r1 r0[0]
  0031    | MatchBind l0 r1
  0034    | MatchElem r2 r0[1]
  0039    | MatchCmp r2 == 2 fail->61
  0046    | MatchElem r3 r0[2]
  0051    | MatchCmp r3 == 3 fail->61
  0058    | Jump 58 -> 62
  0061    | MatchFail
  0062    | MatchWindowExit
  0063    | End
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
  0002    | GetConstant 0: const
  0004    | GetConstantMutable 1: [1, _, 3]
  0006    | GetConstant 2: @Add
  0008    | PushInteger 1
  0010    | PushInteger 2
  0012    | CallFunction 2
  0014    | InsertAtIndex 1
  0016    | CallFunction 1
  0018    | JumpIfFailure 18 -> 78
  0021    | MatchWindowEnter 4
  0023    | MatchScrutinee r0
  0025    | MatchType r0 array fail->76
  0030    | MatchCount r0 ==3 fail->76
  0036    | MatchElem r1 r0[0]
  0041    | MatchBind l0 r1
  0044    | MatchElem r2 r0[1]
  0049    | GetConstant 2: @Add
  0051    | PushInteger 1
  0053    | PushInteger 1
  0055    | CallFunction 2
  0057    | MatchEval r2 fail->76
  0061    | MatchElem r3 r0[2]
  0066    | MatchCmp r3 == 3 fail->76
  0073    | Jump 73 -> 77
  0076    | MatchFail
  0077    | MatchWindowExit
  0078    | End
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
  0000    | GetConstant 0: const
  0002    | GetConstant 1: [1, 2]
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 53
  0009    | MatchWindowEnter 3
  0011    | MatchScrutinee r0
  0013    | MatchType r0 array fail->51
  0018    | MatchCount r0 ==2 fail->51
  0024    | MatchElem r1 r0[0]
  0029    | MatchCmp r1 == 1 fail->51
  0036    | MatchElem r2 r0[1]
  0041    | MatchCmp r2 == 2 fail->51
  0048    | Jump 48 -> 52
  0051    | MatchFail
  0052    | MatchWindowExit
  0053    | End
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: [1, 2, 3]
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 63
  0011    | MatchWindowEnter 4
  0013    | MatchScrutinee r0
  0015    | MatchType r0 array fail->61
  0020    | MatchCount r0 >=2 fail->61
  0026    | MatchElem r1 r0[0]
  0031    | MatchCmp r1 == 1 fail->61
  0038    | MatchSlice r2 r0[1..^1]
  0043    | MatchBind l0 r2
  0046    | MatchElem r3 r0[^0]
  0051    | MatchCmp r3 == 3 fail->61
  0058    | Jump 58 -> 62
  0061    | MatchFail
  0062    | MatchWindowExit
  0063    | End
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
  0002    | GetConstant 0: const
  0004    | GetConstantMutable 1: [1, _, 2, 3]
  0006    | GetConstant 2: [2]
  0008    | InsertAtIndex 1
  0010    | CallFunction 1
  0012    | JumpIfFailure 12 -> 79
  0015    | MatchWindowEnter 5
  0017    | MatchScrutinee r0
  0019    | MatchType r0 array fail->77
  0024    | MatchCount r0 >=3 fail->77
  0030    | MatchElem r1 r0[0]
  0035    | MatchCmp r1 == 1 fail->77
  0042    | MatchElem r2 r0[1]
  0047    | MatchBind l0 r2
  0050    | MatchSlice r3 r0[2..^1]
  0055    | MatchCmp r3 == l0 fail->77
  0062    | MatchElem r4 r0[^0]
  0067    | MatchCmp r4 == 3 fail->77
  0074    | Jump 74 -> 78
  0077    | MatchFail
  0078    | MatchWindowExit
  0079    | End
  ========================================

  $ possum -p '"foobar" -> ("fo" + Ob + "ar") $ Ob' -i ''
  
  ================2:@main=================
  "foobar" -> ("fo" + Ob + "ar") $ Ob
  ========================================
  0000    | PushVar Ob
  0002    | CallFunctionConstant 0: "foobar"
  0004    | JumpIfFailure 4 -> 49
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->47
  0016    | MatchCount r0 >=4 fail->47
  0022    | MatchStrEnd r0 prefix "fo" fail->47
  0029    | MatchStrEnd r0 suffix "ar" fail->47
  0036    | MatchSlice r1 r0[2..^2]
  0041    | MatchBind l0 r1
  0044    | Jump 44 -> 48
  0047    | MatchFail
  0048    | MatchWindowExit
  0049    | TakeRight 49 -> 54
  0052    | GetLocalMove l0
  0054    | End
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: [1, 2, 3]
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 51
  0011    | MatchWindowEnter 3
  0013    | MatchScrutinee r0
  0015    | MatchType r0 array fail->49
  0020    | MatchCount r0 >=1 fail->49
  0026    | MatchElem r1 r0[0]
  0031    | MatchCmp r1 == 1 fail->49
  0038    | MatchSlice r2 r0[1..^0]
  0043    | MatchBind l0 r2
  0046    | Jump 46 -> 50
  0049    | MatchFail
  0050    | MatchWindowExit
  0051    | TakeRight 51 -> 56
  0054    | GetLocalMove l0
  0056    | End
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
  0000    | GetConstant 0: const
  0002    | GetConstant 1: {"a": 1, "b": 2}
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 57
  0009    | MatchWindowEnter 3
  0011    | MatchScrutinee r0
  0013    | MatchType r0 object fail->55
  0018    | MatchCount r0 ==2 fail->55
  0024    | MatchKey r1 r0["a"] fail->55
  0031    | MatchCmp r1 == 1 fail->55
  0038    | MatchKey r2 r0["b"] fail->55
  0045    | MatchCmp r2 == 2 fail->55
  0052    | Jump 52 -> 56
  0055    | MatchFail
  0056    | MatchWindowExit
  0057    | End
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
  0004    | GetConstant 0: const
  0006    | GetConstant 1: {"a": 1, "b": 2}
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 53
  0013    | MatchWindowEnter 3
  0015    | MatchScrutinee r0
  0017    | MatchType r0 object fail->51
  0022    | MatchCount r0 ==2 fail->51
  0028    | MatchKey r1 r0["a"] fail->51
  0035    | MatchBind l0 r1
  0038    | MatchKey r2 r0["b"] fail->51
  0045    | MatchBind l1 r2
  0048    | Jump 48 -> 52
  0051    | MatchFail
  0052    | MatchWindowExit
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
  0000    | GetConstant 0: const
  0002    | GetConstant 1: {"a": 1, "b": 2}
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 43
  0009    | MatchWindowEnter 2
  0011    | MatchScrutinee r0
  0013    | MatchType r0 object fail->41
  0018    | MatchCount r0 ==2 fail->41
  0024    | MatchKey r1 r0["a"] fail->41
  0031    | MatchKey r1 r0["b"] fail->41
  0038    | Jump 38 -> 42
  0041    | MatchFail
  0042    | MatchWindowExit
  0043    | End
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: {"a": 1, "b": 2}
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 53
  0011    | MatchWindowEnter 3
  0013    | MatchScrutinee r0
  0015    | MatchType r0 object fail->51
  0020    | MatchCount r0 >=1 fail->51
  0026    | MatchKey r1 r0["a"] fail->51
  0033    | MatchCmp r1 == 1 fail->51
  0040    | MatchObjectRest r2 r0 \ ["a"]
  0045    | MatchBind l0 r2
  0048    | Jump 48 -> 52
  0051    | MatchFail
  0052    | MatchWindowExit
  0053    | End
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: {"a": 1, "b": 2}
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 53
  0011    | MatchWindowEnter 3
  0013    | MatchScrutinee r0
  0015    | MatchType r0 object fail->51
  0020    | MatchCount r0 >=1 fail->51
  0026    | MatchKey r1 r0["b"] fail->51
  0033    | MatchCmp r1 == 2 fail->51
  0040    | MatchObjectRest r2 r0 \ ["b"]
  0045    | MatchBind l0 r2
  0048    | Jump 48 -> 52
  0051    | MatchFail
  0052    | MatchWindowExit
  0053    | End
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: {"a": 1, "b": 2}
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 53
  0011    | MatchWindowEnter 3
  0013    | MatchScrutinee r0
  0015    | MatchType r0 object fail->51
  0020    | MatchCount r0 >=1 fail->51
  0026    | MatchObjectRest r1 r0 \ ["b"]
  0031    | MatchBind l0 r1
  0034    | MatchKey r2 r0["b"] fail->51
  0041    | MatchCmp r2 == 2 fail->51
  0048    | Jump 48 -> 52
  0051    | MatchFail
  0052    | MatchWindowExit
  0053    | End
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: {"a": 1, "b": 2}
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 53
  0011    | MatchWindowEnter 3
  0013    | MatchScrutinee r0
  0015    | MatchType r0 object fail->51
  0020    | MatchCount r0 >=1 fail->51
  0026    | MatchKey r1 r0["a"] fail->51
  0033    | MatchCmp r1 == 1 fail->51
  0040    | MatchObjectRest r2 r0 \ ["a"]
  0045    | MatchBind l0 r2
  0048    | Jump 48 -> 52
  0051    | MatchFail
  0052    | MatchWindowExit
  0053    | End
  ========================================

  $ possum -p '2 -> 0..5' -i '2'
  
  ================2:@main=================
  2 -> 0..5
  ========================================
  0000    | ParseNumberStringChar 2
  0002    | JumpIfFailure 2 -> 35
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | MatchType r0 num_or_codepoint fail->33
  0014    | MatchBound r0 lo 0 fail->33
  0022    | MatchBound r0 hi 5 fail->33
  0030    | Jump 30 -> 34
  0033    | MatchFail
  0034    | MatchWindowExit
  0035    | End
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
  0000    | CallFunctionConstant 0: char
  0002    | JumpIfFailure 2 -> 35
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | MatchType r0 num_or_codepoint fail->33
  0014    | MatchBound r0 lo "a" fail->33
  0022    | MatchBound r0 hi "z" fail->33
  0030    | Jump 30 -> 34
  0033    | MatchFail
  0034    | MatchWindowExit
  0035    | End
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
  0000    | CallFunctionConstant 0: char
  0002    | JumpIfFailure 2 -> 27
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | MatchType r0 num_or_codepoint fail->25
  0014    | MatchBound r0 hi "z" fail->25
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchWindowExit
  0027    | End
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
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 25
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | MatchType r0 array fail->23
  0014    | MatchCount r0 >=0 fail->23
  0020    | Jump 20 -> 24
  0023    | MatchFail
  0024    | MatchWindowExit
  0025    | End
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
  0006    | SetInputMark
  0007    | GetLocalMove l0
  0009    | JumpIfFailure 9 -> 48
  0012    | MatchWindowEnter 3
  0014    | MatchScrutinee r0
  0016    | MatchType r0 array fail->46
  0021    | MatchCount r0 >=1 fail->46
  0027    | MatchElem r1 r0[0]
  0032    | MatchBind l2 r1
  0035    | MatchSlice r2 r0[1..^0]
  0040    | MatchBind l3 r2
  0043    | Jump 43 -> 47
  0046    | MatchFail
  0047    | MatchWindowExit
  0048    | ConditionalThen 48 -> 136
  0051    | SetInputMark
  0052    | GetLocalMove l2
  0054    | JumpIfFailure 54 -> 85
  0057    | MatchWindowEnter 2
  0059    | MatchScrutinee r0
  0061    | MatchType r0 array fail->83
  0066    | MatchCount r0 >=1 fail->83
  0072    | MatchSlice r1 r0[1..^0]
  0077    | MatchBind l4 r1
  0080    | Jump 80 -> 84
  0083    | MatchFail
  0084    | MatchWindowExit
  0085    | ConditionalThen 85 -> 114
  0088    | GetConstant 0: __Table.RestPerRow
  0090    | GetLocalMove l3
  0092    | PushEmptyArray
  0093    | JumpIfFailure 93 -> 99
  0096    | GetLocalMove l1
  0098    | Merge
  0099    | JumpIfFailure 99 -> 109
  0102    | GetConstantMutable 1: [_]
  0104    | GetLocalMove l4
  0106    | InsertAtIndex 0
  0108    | Merge
  0109    | CallTailFunction 2
  0111    | Jump 111 -> 133
  0114    | GetConstant 0: __Table.RestPerRow
  0116    | GetLocalMove l3
  0118    | PushEmptyArray
  0119    | JumpIfFailure 119 -> 125
  0122    | GetLocalMove l1
  0124    | Merge
  0125    | JumpIfFailure 125 -> 131
  0128    | GetConstant 2: [[]]
  0130    | Merge
  0131    | CallTailFunction 2
  0133    | Jump 133 -> 138
  0136    | GetLocalMove l1
  0138    | End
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: {"123": 1}
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 95
  0011    | MatchWindowEnter 5
  0013    | MatchScrutinee r0
  0015    | MatchClaimSeed r1 <- []
  0019    | MatchType r0 object fail->93
  0024    | MatchCount r0 >=1 fail->93
  0030    | MatchIterInit r4
  0032    | MatchClaimScan key=r2 val=r3 src=r0 cursor=r4 claims=r1 fail->93
  0040    | MatchWindowEnter 2
  0042    | MatchSubScrutinee r0 ^r2
  0045    | MatchType r0 string fail->62
  0050    | MatchCast r1 <- num r0 fail->62
  0056    | MatchBind l0 r1
  0059    | Jump 59 -> 66
  0062    | MatchWindowExit
  0063    | JumpBack 63 -> 32
  0066    | MatchWindowExit
  0067    | MatchWindowEnter 1
  0069    | MatchSubScrutinee r0 ^r3
  0072    | MatchCmp r0 == 1 fail->82
  0079    | Jump 79 -> 86
  0082    | MatchWindowExit
  0083    | JumpBack 83 -> 32
  0086    | MatchWindowExit
  0087    | MatchClaimAdd r1 r2
  0090    | Jump 90 -> 94
  0093    | MatchFail
  0094    | MatchWindowExit
  0095    | TakeRight 95 -> 100
  0098    | GetLocalMove l0
  0100    | End
  ========================================

  $ possum -p '4 -> (1 + 1 + 2)' -i '4'
  
  ================2:@main=================
  4 -> (1 + 1 + 2)
  ========================================
  0000    | ParseNumberStringChar 4
  0002    | JumpIfFailure 2 -> 21
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | MatchCmp r0 == 4 fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchWindowExit
  0021    | End
  ========================================

  $ possum -p '5 -> (2 + 3)' -i '5'
  
  ================2:@main=================
  5 -> (2 + 3)
  ========================================
  0000    | ParseNumberStringChar 5
  0002    | JumpIfFailure 2 -> 21
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | MatchCmp r0 == 5 fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchWindowExit
  0021    | End
  ========================================

  $ possum -p '5 -> (2 + X + 3)' -i '5'
  
  ================2:@main=================
  5 -> (2 + X + 3)
  ========================================
  0000    | PushVar X
  0002    | ParseNumberStringChar 5
  0004    | JumpIfFailure 4 -> 27
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | MatchMergeNum r1 r0 - 5 fail->25
  0019    | MatchBind l0 r1
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchWindowExit
  0027    | End
  ========================================

  $ possum -p 'X = 3; 7 -> (X + 4)' -i '7'
  
  ================2:@main=================
  7 -> (X + 4)
  ========================================
  0000    | ParseNumberStringChar 7
  0002    | JumpIfFailure 2 -> 21
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | MatchCmp r0 == 7 fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchWindowExit
  0021    | End
  ========================================

  $ possum -p 'X = 2; Y = 3; 5 -> (X + Y)' -i '5'
  
  ================2:@main=================
  5 -> (X + Y)
  ========================================
  0000    | ParseNumberStringChar 5
  0002    | JumpIfFailure 2 -> 21
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | MatchCmp r0 == 5 fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchWindowExit
  0021    | End
  ========================================

  $ possum -p '6 -> (1 + X + 3) $ X' -i '6'
  
  ================2:@main=================
  6 -> (1 + X + 3) $ X
  ========================================
  0000    | PushVar X
  0002    | ParseNumberStringChar 6
  0004    | JumpIfFailure 4 -> 27
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | MatchMergeNum r1 r0 - 4 fail->25
  0019    | MatchBind l0 r1
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchWindowExit
  0027    | TakeRight 27 -> 32
  0030    | GetLocalMove l0
  0032    | End
  ========================================

  $ possum -p '5 -> (2 - 3)' -i '5'
  
  ================2:@main=================
  5 -> (2 - 3)
  ========================================
  0000    | ParseNumberStringChar 5
  0002    | JumpIfFailure 2 -> 21
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | MatchCmp r0 == -1 fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchWindowExit
  0021    | End
  ========================================

  $ possum -p '6 -> (1 + X - 3) $ X' -i '6'
  
  ================2:@main=================
  6 -> (1 + X - 3) $ X
  ========================================
  0000    | PushVar X
  0002    | ParseNumberStringChar 6
  0004    | JumpIfFailure 4 -> 27
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | MatchMergeNum r1 r0 - -2 fail->25
  0019    | MatchBind l0 r1
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchWindowExit
  0027    | TakeRight 27 -> 32
  0030    | GetLocalMove l0
  0032    | End
  ========================================

  $ possum -p '6 -> (1 - X + 3) $ X' -i '6'
  
  ================2:@main=================
  6 -> (1 - X + 3) $ X
  ========================================
  0000    | PushVar X
  0002    | ParseNumberStringChar 6
  0004    | JumpIfFailure 4 -> 27
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | MatchMergeNum r1 r0 - 4 neg fail->25
  0019    | MatchBind l0 r1
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchWindowExit
  0027    | TakeRight 27 -> 32
  0030    | GetLocalMove l0
  0032    | End
  ========================================

  $ possum -p '5 -> (1 + 6 + 3 - (2 + 3))' -i '5'
  
  ================2:@main=================
  5 -> (1 + 6 + 3 - (2 + 3))
  ========================================
  0000    | ParseNumberStringChar 5
  0002    | JumpIfFailure 2 -> 21
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | MatchCmp r0 == 5 fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchWindowExit
  0021    | End
  ========================================

  $ possum -p '5 -> -(X + 1) $ X' -i '5'
  
  ================2:@main=================
  5 -> -(X + 1) $ X
  ========================================
  0000    | PushVar X
  0002    | ParseNumberStringChar 5
  0004    | JumpIfFailure 4 -> 27
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | MatchMergeNum r1 r0 - -1 neg fail->25
  0019    | MatchBind l0 r1
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchWindowExit
  0027    | TakeRight 27 -> 32
  0030    | GetLocalMove l0
  0032    | End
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: [1, 5, 2]
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 71
  0011    | MatchWindowEnter 5
  0013    | MatchScrutinee r0
  0015    | MatchType r0 array fail->69
  0020    | MatchCount r0 ==3 fail->69
  0026    | MatchElem r1 r0[0]
  0031    | MatchCmp r1 == 1 fail->69
  0038    | MatchElem r2 r0[1]
  0043    | MatchMergeNum r4 r2 - -1 neg fail->69
  0051    | MatchBind l0 r4
  0054    | MatchElem r3 r0[2]
  0059    | MatchCmp r3 == 2 fail->69
  0066    | Jump 66 -> 70
  0069    | MatchFail
  0070    | MatchWindowExit
  0071    | TakeRight 71 -> 76
  0074    | GetLocalMove l0
  0076    | End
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
  0002    | PushInteger 14
  0004    | JumpIfFailure 4 -> 31
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | GetConstant 0: I
  0013    | PushInteger 2
  0015    | CallFunction 1
  0017    | MatchMergeEval r1 <- r0 - <pop> fail->29
  0023    | MatchBind l0 r1
  0026    | Jump 26 -> 30
  0029    | MatchFail
  0030    | MatchWindowExit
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
  0000    | PushVar A
  0002    | PushVar B
  0004    | PushInteger 3
  0006    | JumpIfFailure 6 -> 11
  0009    | BindLocal l0
  0011    | TakeRight 11 -> 21
  0014    | PushInteger 4
  0016    | JumpIfFailure 16 -> 21
  0019    | BindLocal l1
  0021    | TakeRight 21 -> 47
  0024    | PushInteger 7
  0026    | JumpIfFailure 26 -> 47
  0029    | MatchWindowEnter 1
  0031    | MatchScrutinee r0
  0033    | GetLocalMove l0
  0035    | GetLocalMove l1
  0037    | Merge
  0038    | MatchEval r0 fail->45
  0042    | Jump 42 -> 46
  0045    | MatchFail
  0046    | MatchWindowExit
  0047    | End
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
  0002    | PushString "xyz"
  0004    | JumpIfFailure 4 -> 35
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | CallFunctionConstant 0: A
  0013    | MatchMergeEval r1 <- r0 - <pop> fail->33
  0019    | CallFunctionConstant 1: C
  0021    | MatchMergeEval r1 <- r1 - <pop> (back) fail->33
  0027    | MatchBind l0 r1
  0030    | Jump 30 -> 34
  0033    | MatchFail
  0034    | MatchWindowExit
  0035    | TakeRight 35 -> 40
  0038    | GetLocalMove l0
  0040    | End
  ========================================

A string merge of constant and template parts lowers to the span-cursor
path: the template part's segments splice inline with the merge's own
literals, and the solvable binds the residual span.

  $ possum -p '("" $ "xbyc1") -> ("x" + M + "c%(1)") $ M' -i ''
  
  ================2:@main=================
  ("" $ "xbyc1") -> ("x" + M + "c%(1)") $ M
  ========================================
  0000    | PushVar M
  0002    | PushString "xbyc1"
  0004    | JumpIfFailure 4 -> 51
  0007    | MatchWindowEnter 4
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->49
  0016    | MatchSpanInit r0 front=r1 end=r2
  0020    | MatchStrLit r0 cursor=r1 opp=r2 front "x" fail->49
  0029    | MatchStrLit r0 cursor=r2 opp=r1 back "c1" fail->49
  0038    | MatchSpanRest r3 r0[r1..r2]
  0043    | MatchBind l0 r3
  0046    | Jump 46 -> 50
  0049    | MatchFail
  0050    | MatchWindowExit
  0051    | TakeRight 51 -> 56
  0054    | GetLocalMove l0
  0056    | End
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
  0002    | PushString "xyz"
  0004    | JumpIfFailure 4 -> 35
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | PushString "x"
  0013    | MatchMergeEval r1 <- r0 - <pop> fail->33
  0019    | CallFunctionConstant 0: C
  0021    | MatchMergeEval r1 <- r1 - <pop> (back) fail->33
  0027    | MatchBind l0 r1
  0030    | Jump 30 -> 34
  0033    | MatchFail
  0034    | MatchWindowExit
  0035    | TakeRight 35 -> 40
  0038    | GetLocalMove l0
  0040    | End
  ========================================


  $ possum -p '"1" -> "%(1)"' -i '1'
  
  ================2:@main=================
  "1" -> "%(1)"
  ========================================
  0000    | ParseChar '1'
  0002    | JumpIfFailure 2 -> 39
  0005    | MatchWindowEnter 3
  0007    | MatchScrutinee r0
  0009    | MatchType r0 string fail->37
  0014    | MatchSpanInit r0 front=r1 end=r2
  0018    | MatchStrLit r0 cursor=r1 opp=r2 front "1" fail->37
  0027    | MatchCmp r1 == r2 fail->37
  0034    | Jump 34 -> 38
  0037    | MatchFail
  0038    | MatchWindowExit
  0039    | End
  ========================================


  $ possum -p '"2" -> "%(1 + 1)"' -i '2'
  
  ================2:@main=================
  "2" -> "%(1 + 1)"
  ========================================
  0000    | ParseChar '2'
  0002    | JumpIfFailure 2 -> 39
  0005    | MatchWindowEnter 3
  0007    | MatchScrutinee r0
  0009    | MatchType r0 string fail->37
  0014    | MatchSpanInit r0 front=r1 end=r2
  0018    | MatchStrLit r0 cursor=r1 opp=r2 front "2" fail->37
  0027    | MatchCmp r1 == r2 fail->37
  0034    | Jump 34 -> 38
  0037    | MatchFail
  0038    | MatchWindowExit
  0039    | End
  ========================================

  $ possum -p '"50" -> "%(0 + N)" $ N' -i '50'
  
  ================2:@main=================
  "50" -> "%(0 + N)" $ N
  ========================================
  0000    | PushVar N
  0002    | CallFunctionConstant 0: "50"
  0004    | JumpIfFailure 4 -> 30
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->28
  0016    | MatchCast r1 <- num r0 fail->28
  0022    | MatchBind l0 r1
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchWindowExit
  0030    | TakeRight 30 -> 35
  0033    | GetLocalMove l0
  0035    | End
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
  0000    | CallFunctionConstant 0: "abc"
  0002    | JumpIfFailure 2 -> 21
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | MatchCmp r0 == "abc" fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchWindowExit
  0021    | End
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
  0000    | GetConstant 0: many
  0002    | GetConstant 1: char
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 25
  0009    | MatchWindowEnter 1
  0011    | MatchScrutinee r0
  0013    | MatchCmp r0 == "\nfoo" fail->23
  0020    | Jump 20 -> 24
  0023    | MatchFail
  0024    | MatchWindowExit
  0025    | End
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
  0000    | GetConstant 0: many
  0002    | GetConstant 1: char
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 56
  0009    | MatchWindowEnter 4
  0011    | MatchScrutinee r0
  0013    | MatchType r0 string fail->54
  0018    | MatchSpanInit r0 front=r1 end=r2
  0022    | MatchStrChar r3 r0 cursor=r1 opp=r2 front fail->54
  0030    | MatchType r3 num_or_codepoint fail->54
  0035    | MatchBound r3 lo "a" fail->54
  0043    | MatchBound r3 hi "z" fail->54
  0051    | Jump 51 -> 55
  0054    | MatchFail
  0055    | MatchWindowExit
  0056    | End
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
  0000    | CallFunctionConstant 0: numerals
  0002    | JumpIfFailure 2 -> 28
  0005    | MatchWindowEnter 2
  0007    | MatchScrutinee r0
  0009    | PushString "3"
  0011    | MatchRepeatValue r0 r1 fail->26
  0016    | MatchCmp r1 == 10 fail->26
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchWindowExit
  0028    | End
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
  0000    | GetConstant 0: many
  0002    | GetConstant 1: char
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 36
  0009    | MatchWindowEnter 2
  0011    | MatchScrutinee r0
  0013    | MatchRepeatRange r0 r1 _0_.. fail->34
  0024    | MatchCmp r1 == 10 fail->34
  0031    | Jump 31 -> 35
  0034    | MatchFail
  0035    | MatchWindowExit
  0036    | End
  ========================================

A repeat with a literal count of 1 folds away (P * 1 = P). Nested unit
repeats collapse entirely, so this destructures as a plain array with no
repeat steps or match plan.

  $ possum -p '"" $ [1] -> ((([1] * 1) * 1) * 1)' -i ''
  
  ================2:@main=================
  "" $ [1] -> ((([1] * 1) * 1) * 1)
  ========================================
  0000    | GetConstant 0: [1]
  0002    | JumpIfFailure 2 -> 37
  0005    | MatchWindowEnter 2
  0007    | MatchScrutinee r0
  0009    | MatchType r0 array fail->35
  0014    | MatchCount r0 ==1 fail->35
  0020    | MatchElem r1 r0[0]
  0025    | MatchCmp r1 == 1 fail->35
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchWindowExit
  0037    | End
  ========================================


The unit wrappers around a non-unit repeat fold away too, leaving the
single array-chunk repeat (`[1] * 2`) that already steps inline.

  $ possum -p '"" $ [1, 1] -> ((([1] * 1) * 2) * 1)' -i ''
  
  ================2:@main=================
  "" $ [1, 1] -> ((([1] * 1) * 2) * 1)
  ========================================
  0000    | GetConstant 0: [1, 1]
  0002    | JumpIfFailure 2 -> 122
  0005    | MatchWindowEnter 4
  0007    | MatchScrutinee r0
  0009    | MatchType r0 array fail->120
  0014    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->120
  0021    | MatchCmp r1 == 2 fail->120
  0028    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->117
  0035    | MatchWindowEnter 2
  0037    | MatchSubScrutinee r0 ^r3
  0040    | MatchType r0 array fail->66
  0045    | MatchCount r0 ==1 fail->66
  0051    | MatchElem r1 r0[0]
  0056    | MatchCmp r1 == 1 fail->66
  0063    | Jump 63 -> 70
  0066    | MatchWindowExit
  0067    | MatchRefail fail->120
  0070    | MatchWindowExit
  0071    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->117
  0078    | MatchWindowEnter 2
  0080    | MatchSubScrutinee r0 ^r3
  0083    | MatchType r0 array fail->109
  0088    | MatchCount r0 ==1 fail->109
  0094    | MatchElem r1 r0[0]
  0099    | MatchCmp r1 == 1 fail->109
  0106    | Jump 106 -> 113
  0109    | MatchWindowExit
  0110    | MatchRefail fail->120
  0113    | MatchWindowExit
  0114    | JumpBack 114 -> 71
  0117    | Jump 117 -> 121
  0120    | MatchFail
  0121    | MatchWindowExit
  0122    | End
  ========================================

Two nested constant repeats consolidate into one: (P * a) * b folds to
P * (a * b), so ([1] * 2) * 3 becomes [1] * 6 with a single chunk loop.

  $ possum -p '"" $ [1, 1] -> (([1] * 2) * 3)' -i ''
  
  ================2:@main=================
  "" $ [1, 1] -> (([1] * 2) * 3)
  ========================================
  0000    | GetConstant 0: [1, 1]
  0002    | JumpIfFailure 2 -> 122
  0005    | MatchWindowEnter 4
  0007    | MatchScrutinee r0
  0009    | MatchType r0 array fail->120
  0014    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->120
  0021    | MatchCmp r1 == 6 fail->120
  0028    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->117
  0035    | MatchWindowEnter 2
  0037    | MatchSubScrutinee r0 ^r3
  0040    | MatchType r0 array fail->66
  0045    | MatchCount r0 ==1 fail->66
  0051    | MatchElem r1 r0[0]
  0056    | MatchCmp r1 == 1 fail->66
  0063    | Jump 63 -> 70
  0066    | MatchWindowExit
  0067    | MatchRefail fail->120
  0070    | MatchWindowExit
  0071    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->117
  0078    | MatchWindowEnter 2
  0080    | MatchSubScrutinee r0 ^r3
  0083    | MatchType r0 array fail->109
  0088    | MatchCount r0 ==1 fail->109
  0094    | MatchElem r1 r0[0]
  0099    | MatchCmp r1 == 1 fail->109
  0106    | Jump 106 -> 113
  0109    | MatchWindowExit
  0110    | MatchRefail fail->120
  0113    | MatchWindowExit
  0114    | JumpBack 114 -> 71
  0117    | Jump 117 -> 121
  0120    | MatchFail
  0121    | MatchWindowExit
  0122    | End
  ========================================

An all-placeholder object repeat reuses MatchRepeatInit (which counts
members instead of elements when the value is an object) and needs no
per-chunk loop — the count check is the whole match.

  $ possum -p '"" $ {"a": 1} -> ({_: _} * S) $ S' -i ''
  
  ================2:@main=================
  "" $ {"a": 1} -> ({_: _} * S) $ S
  ========================================
  0000    | PushVar S
  0002    | GetConstant 0: {"a": 1}
  0004    | JumpIfFailure 4 -> 31
  0007    | MatchWindowEnter 3
  0009    | MatchScrutinee r0
  0011    | MatchType r0 object fail->29
  0016    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->29
  0023    | MatchBind l0 r1
  0026    | Jump 26 -> 30
  0029    | MatchFail
  0030    | MatchWindowExit
  0031    | TakeRight 31 -> 36
  0034    | GetLocalMove l0
  0036    | End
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
  0004    | GetConstant 0: {"a": 1, "b": 1}
  0006    | JumpIfFailure 6 -> 112
  0009    | MatchWindowEnter 8
  0011    | MatchScrutinee r0
  0013    | MatchType r0 object fail->110
  0018    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->110
  0025    | MatchBind l1 r1
  0028    | MatchClaimSeed r3 <- []
  0032    | MatchClaimCount n=r7 <- (members(r0) - 0) / 1 fail->110
  0039    | MatchClaimDoneCount claims=r3 count=r7 done->107
  0044    | MatchIterInit r6
  0046    | MatchClaimScan key=r4 val=r5 src=r0 cursor=r6 claims=r3 fail->110
  0054    | MatchWindowEnter 1
  0056    | MatchSubScrutinee r0 ^r5
  0059    | MatchBind l0 r0
  0062    | MatchWindowExit
  0063    | MatchClaimAdd r3 r4
  0066    | MatchClaimDoneCount claims=r3 count=r7 done->107
  0071    | MatchIterInit r6
  0073    | MatchClaimScan key=r4 val=r5 src=r0 cursor=r6 claims=r3 fail->110
  0081    | MatchWindowEnter 1
  0083    | MatchSubScrutinee r0 ^r5
  0086    | MatchCmp r0 == l0 fail->96
  0093    | Jump 93 -> 100
  0096    | MatchWindowExit
  0097    | JumpBack 97 -> 73
  0100    | MatchWindowExit
  0101    | MatchClaimAdd r3 r4
  0104    | JumpBack 104 -> 66
  0107    | Jump 107 -> 111
  0110    | MatchFail
  0111    | MatchWindowExit
  0112    | TakeRight 112 -> 117
  0115    | GetLocalMove l1
  0117    | End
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: {"a": 1, "b": 2, "c": 3, "d": 4}
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 83
  0011    | MatchWindowEnter 7
  0013    | MatchScrutinee r0
  0015    | MatchType r0 object fail->81
  0020    | MatchClaimSeed r2 <- []
  0024    | PushInteger 3
  0026    | MatchCountLoad r6 <- len(r2) + <pop> * 1 fail->81
  0032    | MatchClaimDoneCount claims=r2 count=r6 done->71
  0037    | MatchIterInit r5
  0039    | MatchClaimScan key=r3 val=r4 src=r0 cursor=r5 claims=r2 fail->81
  0047    | MatchClaimAdd r2 r3
  0050    | MatchClaimDoneCount claims=r2 count=r6 done->71
  0055    | MatchIterInit r5
  0057    | MatchClaimScan key=r3 val=r4 src=r0 cursor=r5 claims=r2 fail->81
  0065    | MatchClaimAdd r2 r3
  0068    | JumpBack 68 -> 50
  0071    | MatchClaimRest r1 <- r0 \ claims=r2
  0075    | MatchBind l0 r1
  0078    | Jump 78 -> 82
  0081    | MatchFail
  0082    | MatchWindowExit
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
  0000    | PushVar N
  0002    | GetConstant 0: const
  0004    | GetConstant 1: {"a": 1, "b": 2, "c": 3}
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 55
  0011    | MatchWindowEnter 3
  0013    | MatchScrutinee r0
  0015    | MatchType r0 object fail->53
  0020    | MatchCount r0 >=1 fail->53
  0026    | MatchKey r1 r0["a"] fail->53
  0033    | MatchCmp r1 == 1 fail->53
  0040    | MatchClaimCount n=r2 <- (members(r0) - 1) / 1 fail->53
  0047    | MatchBind l0 r2
  0050    | Jump 50 -> 54
  0053    | MatchFail
  0054    | MatchWindowExit
  0055    | TakeRight 55 -> 60
  0058    | GetLocalMove l0
  0060    | End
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
  0004    | GetConstant 0: const
  0006    | GetConstant 1: {"a": 1, "q": 5, "r": 6}
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 60
  0013    | MatchWindowEnter 6
  0015    | MatchScrutinee r0
  0017    | MatchType r0 object fail->58
  0022    | MatchClaimSeed r1 <- []
  0026    | GetConstant 3: {"a": 1}
  0028    | MatchClaimObject claims=r1 <- members(<pop>) in r0 fail->58
  0033    | PushString "q"
  0035    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->58
  0042    | MatchBind l0 r3
  0045    | MatchClaimAdd r1 r2
  0048    | MatchClaimRest r5 <- r0 \ claims=r1
  0052    | MatchBind l1 r5
  0055    | Jump 55 -> 59
  0058    | MatchFail
  0059    | MatchWindowExit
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
  0000    | GetConstant 0: const
  0002    | GetConstant 1: {"a": 1, "q": 2, "z": 3}
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 75
  0009    | MatchWindowEnter 6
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
  0074    | MatchWindowExit
  0075    | TakeRight 75 -> 80
  0078    | PushString "ok"
  0080    | End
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
  0000    | GetConstant 0: boolean
  0002    | PushNumberStringOne
  0003    | PushNumberStringZero
  0004    | CallFunction 2
  0006    | JumpIfFailure 6 -> 25
  0009    | MatchWindowEnter 1
  0011    | MatchScrutinee r0
  0013    | MatchCmp r0 == true fail->23
  0020    | Jump 20 -> 24
  0023    | MatchFail
  0024    | MatchWindowExit
  0025    | End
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
  0002    | CallFunctionLocal l0
  0004    | JumpIfFailure 4 -> 30
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->28
  0016    | MatchCast r1 <- num r0 fail->28
  0022    | MatchBind l1 r1
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchWindowExit
  0030    | TakeRight 30 -> 35
  0033    | GetLocalMove l1
  0035    | End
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
  0000    | CallFunctionConstant 0: integer
  0002    | JumpIfFailure 2 -> 21
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | MatchCmp r0 == 5 fail->19
  0016    | Jump 16 -> 20
  0019    | MatchFail
  0020    | MatchWindowExit
  0021    | End
  ========================================

  $ possum -p '5 -> 2..7' -i '5'
  
  ================2:@main=================
  5 -> 2..7
  ========================================
  0000    | ParseNumberStringChar 5
  0002    | JumpIfFailure 2 -> 35
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | MatchType r0 num_or_codepoint fail->33
  0014    | MatchBound r0 lo 2 fail->33
  0022    | MatchBound r0 hi 7 fail->33
  0030    | Jump 30 -> 34
  0033    | MatchFail
  0034    | MatchWindowExit
  0035    | End
  ========================================

  $ possum -p '8 -> (0 + N)' -i '8'
  
  ================2:@main=================
  8 -> (0 + N)
  ========================================
  0000    | PushVar N
  0002    | ParseNumberStringChar 8
  0004    | JumpIfFailure 4 -> 27
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | MatchMergeNum r1 r0 - 0 fail->25
  0019    | MatchBind l0 r1
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchWindowExit
  0027    | End
  ========================================

  $ possum -p '8 -> (N + 100)' -i '8'
  
  ================2:@main=================
  8 -> (N + 100)
  ========================================
  0000    | PushVar N
  0002    | ParseNumberStringChar 8
  0004    | JumpIfFailure 4 -> 27
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | MatchMergeNum r1 r0 - 100 fail->25
  0019    | MatchBind l0 r1
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchWindowExit
  0027    | End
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
  0000    | GetConstant 0: array
  0002    | GetConstant 1: digit
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 65
  0009    | MatchWindowEnter 4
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
  0064    | MatchWindowExit
  0065    | End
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
  0002    | GetConstant 0: array
  0004    | GetConstant 1: digit
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 39
  0011    | MatchWindowEnter 2
  0013    | MatchScrutinee r0
  0015    | MatchType r0 array fail->37
  0020    | MatchCount r0 >=1 fail->37
  0026    | MatchElem r1 r0[0]
  0031    | MatchBind l0 r1
  0034    | Jump 34 -> 38
  0037    | MatchFail
  0038    | MatchWindowExit
  0039    | End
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
  0000    | GetConstant 0: array
  0002    | GetConstant 1: digit
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 126
  0009    | MatchWindowEnter 4
  0011    | MatchScrutinee r0
  0013    | MatchType r0 array fail->124
  0018    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->124
  0025    | MatchCmp r1 == 5 fail->124
  0032    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->121
  0039    | MatchWindowEnter 2
  0041    | MatchSubScrutinee r0 ^r3
  0044    | MatchType r0 array fail->70
  0049    | MatchCount r0 ==1 fail->70
  0055    | MatchElem r1 r0[0]
  0060    | MatchCmp r1 == 1 fail->70
  0067    | Jump 67 -> 74
  0070    | MatchWindowExit
  0071    | MatchRefail fail->124
  0074    | MatchWindowExit
  0075    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->121
  0082    | MatchWindowEnter 2
  0084    | MatchSubScrutinee r0 ^r3
  0087    | MatchType r0 array fail->113
  0092    | MatchCount r0 ==1 fail->113
  0098    | MatchElem r1 r0[0]
  0103    | MatchCmp r1 == 1 fail->113
  0110    | Jump 110 -> 117
  0113    | MatchWindowExit
  0114    | MatchRefail fail->124
  0117    | MatchWindowExit
  0118    | JumpBack 118 -> 75
  0121    | Jump 121 -> 125
  0124    | MatchFail
  0125    | MatchWindowExit
  0126    | End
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
  0002    | GetConstant 0: array
  0004    | GetConstant 1: digit
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 124
  0011    | MatchWindowEnter 4
  0013    | MatchScrutinee r0
  0015    | MatchType r0 array fail->122
  0020    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->122
  0027    | MatchCmp r1 == 5 fail->122
  0034    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->119
  0041    | MatchWindowEnter 2
  0043    | MatchSubScrutinee r0 ^r3
  0046    | MatchType r0 array fail->68
  0051    | MatchCount r0 ==1 fail->68
  0057    | MatchElem r1 r0[0]
  0062    | MatchBind l0 r1
  0065    | Jump 65 -> 72
  0068    | MatchWindowExit
  0069    | MatchRefail fail->122
  0072    | MatchWindowExit
  0073    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->119
  0080    | MatchWindowEnter 2
  0082    | MatchSubScrutinee r0 ^r3
  0085    | MatchType r0 array fail->111
  0090    | MatchCount r0 ==1 fail->111
  0096    | MatchElem r1 r0[0]
  0101    | MatchCmp r1 == l0 fail->111
  0108    | Jump 108 -> 115
  0111    | MatchWindowExit
  0112    | MatchRefail fail->122
  0115    | MatchWindowExit
  0116    | JumpBack 116 -> 73
  0119    | Jump 119 -> 123
  0122    | MatchFail
  0123    | MatchWindowExit
  0124    | End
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
  0002    | GetConstant 0: array
  0004    | GetConstant 1: digit
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 124
  0011    | MatchWindowEnter 4
  0013    | MatchScrutinee r0
  0015    | MatchType r0 array fail->122
  0020    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->122
  0027    | MatchBind l0 r1
  0030    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->119
  0037    | MatchWindowEnter 2
  0039    | MatchSubScrutinee r0 ^r3
  0042    | MatchType r0 array fail->68
  0047    | MatchCount r0 ==1 fail->68
  0053    | MatchElem r1 r0[0]
  0058    | MatchCmp r1 == 1 fail->68
  0065    | Jump 65 -> 72
  0068    | MatchWindowExit
  0069    | MatchRefail fail->122
  0072    | MatchWindowExit
  0073    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->119
  0080    | MatchWindowEnter 2
  0082    | MatchSubScrutinee r0 ^r3
  0085    | MatchType r0 array fail->111
  0090    | MatchCount r0 ==1 fail->111
  0096    | MatchElem r1 r0[0]
  0101    | MatchCmp r1 == 1 fail->111
  0108    | Jump 108 -> 115
  0111    | MatchWindowExit
  0112    | MatchRefail fail->122
  0115    | MatchWindowExit
  0116    | JumpBack 116 -> 73
  0119    | Jump 119 -> 123
  0122    | MatchFail
  0123    | MatchWindowExit
  0124    | TakeRight 124 -> 129
  0127    | GetLocalMove l0
  0129    | End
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
  0004    | GetConstant 0: array
  0006    | GetConstant 1: digit
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 49
  0013    | MatchWindowEnter 3
  0015    | MatchScrutinee r0
  0017    | MatchType r0 array fail->47
  0022    | MatchCount r0 >=2 fail->47
  0028    | MatchElem r1 r0[0]
  0033    | MatchBind l0 r1
  0036    | MatchElem r2 r0[^0]
  0041    | MatchBind l1 r2
  0044    | Jump 44 -> 48
  0047    | MatchFail
  0048    | MatchWindowExit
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
  0002    | GetConstant 0: array
  0004    | GetConstant 1: digit
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 51
  0011    | MatchWindowEnter 3
  0013    | MatchScrutinee r0
  0015    | MatchType r0 array fail->49
  0020    | MatchCount r0 ==3 fail->49
  0026    | MatchElem r1 r0[0]
  0031    | MatchCmp r1 == 1 fail->49
  0038    | MatchElem r2 r0[1]
  0043    | MatchBind l0 r2
  0046    | Jump 46 -> 50
  0049    | MatchFail
  0050    | MatchWindowExit
  0051    | End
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
  0000    | GetConstant 0: object
  0002    | GetConstant 1: alpha
  0004    | GetConstant 2: digit
  0006    | CallFunction 2
  0008    | JumpIfFailure 8 -> 59
  0011    | MatchWindowEnter 3
  0013    | MatchScrutinee r0
  0015    | MatchType r0 object fail->57
  0020    | MatchCount r0 ==2 fail->57
  0026    | MatchKey r1 r0["a"] fail->57
  0033    | MatchCmp r1 == 1 fail->57
  0040    | MatchKey r2 r0["b"] fail->57
  0047    | MatchCmp r2 == 2 fail->57
  0054    | Jump 54 -> 58
  0057    | MatchFail
  0058    | MatchWindowExit
  0059    | End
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
  0000    | GetConstant 0: object
  0002    | GetConstant 1: alpha
  0004    | GetConstant 2: digit
  0006    | CallFunction 2
  0008    | JumpIfFailure 8 -> 45
  0011    | MatchWindowEnter 2
  0013    | MatchScrutinee r0
  0015    | MatchType r0 object fail->43
  0020    | MatchCount r0 >=1 fail->43
  0026    | MatchKey r1 r0["a"] fail->43
  0033    | MatchCmp r1 == 1 fail->43
  0040    | Jump 40 -> 44
  0043    | MatchFail
  0044    | MatchWindowExit
  0045    | End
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
  0000    | GetConstant 0: object
  0002    | GetConstant 1: alpha
  0004    | GetConstant 2: digit
  0006    | CallFunction 2
  0008    | JumpIfFailure 8 -> 68
  0011    | MatchWindowEnter 5
  0013    | MatchScrutinee r0
  0015    | MatchClaimSeed r1 <- []
  0019    | MatchType r0 object fail->66
  0024    | MatchCount r0 >=1 fail->66
  0030    | MatchIterInit r4
  0032    | MatchClaimScan key=r2 val=r3 src=r0 cursor=r4 claims=r1 fail->66
  0040    | MatchWindowEnter 1
  0042    | MatchSubScrutinee r0 ^r3
  0045    | MatchCmp r0 == 1 fail->55
  0052    | Jump 52 -> 59
  0055    | MatchWindowExit
  0056    | JumpBack 56 -> 32
  0059    | MatchWindowExit
  0060    | MatchClaimAdd r1 r2
  0063    | Jump 63 -> 67
  0066    | MatchFail
  0067    | MatchWindowExit
  0068    | End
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
  0002    | GetConstant 0: object
  0004    | GetConstant 1: alpha
  0006    | GetConstant 2: digit
  0008    | CallFunction 2
  0010    | JumpIfFailure 10 -> 43
  0013    | MatchWindowEnter 2
  0015    | MatchScrutinee r0
  0017    | MatchType r0 object fail->41
  0022    | MatchCount r0 >=1 fail->41
  0028    | MatchKey r1 r0["a"] fail->41
  0035    | MatchBind l0 r1
  0038    | Jump 38 -> 42
  0041    | MatchFail
  0042    | MatchWindowExit
  0043    | End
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
  0002    | GetConstant 0: object
  0004    | GetConstant 1: alpha
  0006    | GetConstant 2: digit
  0008    | CallFunction 2
  0010    | JumpIfFailure 10 -> 43
  0013    | MatchWindowEnter 2
  0015    | MatchScrutinee r0
  0017    | MatchType r0 object fail->41
  0022    | MatchCount r0 >=1 fail->41
  0028    | MatchKey r1 r0["a"] fail->41
  0035    | MatchBind l0 r1
  0038    | Jump 38 -> 42
  0041    | MatchFail
  0042    | MatchWindowExit
  0043    | End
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
  0002    | GetConstant 0: object
  0004    | GetConstant 1: alpha
  0006    | GetConstant 2: digit
  0008    | CallFunction 2
  0010    | JumpIfFailure 10 -> 50
  0013    | MatchWindowEnter 3
  0015    | MatchScrutinee r0
  0017    | MatchType r0 object fail->48
  0022    | MatchCount r0 ==2 fail->48
  0028    | MatchKey r2 r0["a"] fail->48
  0035    | MatchKey r1 r0["b"] fail->48
  0042    | MatchBind l0 r1
  0045    | Jump 45 -> 49
  0048    | MatchFail
  0049    | MatchWindowExit
  0050    | End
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
  0002    | GetConstant 0: array
  0004    | GetConstant 1: digit
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 39
  0011    | MatchWindowEnter 2
  0013    | MatchScrutinee r0
  0015    | MatchType r0 array fail->37
  0020    | MatchCount r0 >=0 fail->37
  0026    | MatchSlice r1 r0[0..^0]
  0031    | MatchBind l0 r1
  0034    | Jump 34 -> 38
  0037    | MatchFail
  0038    | MatchWindowExit
  0039    | End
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
  0002    | GetConstant 0: object
  0004    | GetConstant 1: alpha
  0006    | GetConstant 2: digit
  0008    | CallFunction 2
  0010    | JumpIfFailure 10 -> 35
  0013    | MatchWindowEnter 2
  0015    | MatchScrutinee r0
  0017    | MatchType r0 object fail->33
  0022    | MatchObjectRest r1 r0 \ []
  0027    | MatchBind l0 r1
  0030    | Jump 30 -> 34
  0033    | MatchFail
  0034    | MatchWindowExit
  0035    | End
  ========================================

  $ possum -p '"abc" -> "%(S)"' -i 'abc'
  
  ================2:@main=================
  "abc" -> "%(S)"
  ========================================
  0000    | PushVar S
  0002    | CallFunctionConstant 0: "abc"
  0004    | JumpIfFailure 4 -> 35
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->33
  0016    | MatchCount r0 >=0 fail->33
  0022    | MatchSlice r1 r0[0..^0]
  0027    | MatchBind l0 r1
  0030    | Jump 30 -> 34
  0033    | MatchFail
  0034    | MatchWindowExit
  0035    | End
  ========================================

  $ possum -p '"null" -> "%(null)"' -i 'null'
  
  ================2:@main=================
  "null" -> "%(null)"
  ========================================
  0000    | CallFunctionConstant 0: "null"
  0002    | JumpIfFailure 2 -> 39
  0005    | MatchWindowEnter 3
  0007    | MatchScrutinee r0
  0009    | MatchType r0 string fail->37
  0014    | MatchSpanInit r0 front=r1 end=r2
  0018    | MatchStrLit r0 cursor=r1 opp=r2 front "null" fail->37
  0027    | MatchCmp r1 == r2 fail->37
  0034    | Jump 34 -> 38
  0037    | MatchFail
  0038    | MatchWindowExit
  0039    | End
  ========================================

  $ possum -p '"null" -> "%(null + N)" $ N' -i 'null'
  
  ================2:@main=================
  "null" -> "%(null + N)" $ N
  ========================================
  0000    | PushVar N
  0002    | CallFunctionConstant 0: "null"
  0004    | JumpIfFailure 4 -> 35
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->33
  0016    | MatchCount r0 >=0 fail->33
  0022    | MatchSlice r1 r0[0..^0]
  0027    | MatchBind l0 r1
  0030    | Jump 30 -> 34
  0033    | MatchFail
  0034    | MatchWindowExit
  0035    | TakeRight 35 -> 40
  0038    | GetLocalMove l0
  0040    | End
  ========================================

  $ possum -p '"true" -> "%(true + B)" $ B' -i 'true'
  
  ================2:@main=================
  "true" -> "%(true + B)" $ B
  ========================================
  0000    | PushVar B
  0002    | CallFunctionConstant 0: "true"
  0004    | JumpIfFailure 4 -> 37
  0007    | MatchWindowEnter 3
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->35
  0016    | MatchCast r1 <- bool r0 fail->35
  0022    | MatchMergeBool r2 r1 claim true fail->35
  0029    | MatchBind l0 r2
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchWindowExit
  0037    | TakeRight 37 -> 42
  0040    | GetLocalMove l0
  0042    | End
  ========================================

  $ possum -p '"123" -> "%(0 + N)"' -i '123'
  
  ================2:@main=================
  "123" -> "%(0 + N)"
  ========================================
  0000    | PushVar N
  0002    | CallFunctionConstant 0: "123"
  0004    | JumpIfFailure 4 -> 30
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->28
  0016    | MatchCast r1 <- num r0 fail->28
  0022    | MatchBind l0 r1
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchWindowExit
  0030    | End
  ========================================

  $ possum -p '"123" -> "%(N + 1)"' -i '123'
  
  ================2:@main=================
  "123" -> "%(N + 1)"
  ========================================
  0000    | PushVar N
  0002    | CallFunctionConstant 0: "123"
  0004    | JumpIfFailure 4 -> 38
  0007    | MatchWindowEnter 3
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->36
  0016    | MatchCast r1 <- num r0 fail->36
  0022    | MatchMergeNum r2 r1 - 1 fail->36
  0030    | MatchBind l0 r2
  0033    | Jump 33 -> 37
  0036    | MatchFail
  0037    | MatchWindowExit
  0038    | End
  ========================================

  $ possum -p '"[1,2,3]" -> "%([...A])"' -i '[1,2,3]'
  
  ================2:@main=================
  "[1,2,3]" -> "%([...A])"
  ========================================
  0000    | PushVar A
  0002    | CallFunctionConstant 0: "[1,2,3]"
  0004    | JumpIfFailure 4 -> 59
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->57
  0016    | MatchCast r1 <- json r0 fail->57
  0022    | MatchWindowEnter 2
  0024    | MatchSubScrutinee r0 ^r1
  0027    | MatchType r0 array fail->49
  0032    | MatchCount r0 >=0 fail->49
  0038    | MatchSlice r1 r0[0..^0]
  0043    | MatchBind l0 r1
  0046    | Jump 46 -> 53
  0049    | MatchWindowExit
  0050    | MatchRefail fail->57
  0053    | MatchWindowExit
  0054    | Jump 54 -> 58
  0057    | MatchFail
  0058    | MatchWindowExit
  0059    | End
  ========================================

  $ possum -p '`{"a": 1, "b": 2}` -> "%({..._})"' -i '{"a": 1, "b": 2}'
  
  ================2:@main=================
  `{"a": 1, "b": 2}` -> "%({..._})"
  ========================================
  0000    | CallFunctionConstant 0: "{"a": 1, "b": 2}"
  0002    | JumpIfFailure 2 -> 43
  0005    | MatchWindowEnter 2
  0007    | MatchScrutinee r0
  0009    | MatchType r0 string fail->41
  0014    | MatchCast r1 <- json r0 fail->41
  0020    | MatchWindowEnter 1
  0022    | MatchSubScrutinee r0 ^r1
  0025    | MatchType r0 object fail->33
  0030    | Jump 30 -> 37
  0033    | MatchWindowExit
  0034    | MatchRefail fail->41
  0037    | MatchWindowExit
  0038    | Jump 38 -> 42
  0041    | MatchFail
  0042    | MatchWindowExit
  0043    | End
  ========================================

  $ possum -p '"abcabcabc" -> "%( `abc` * N)" $ N' -i 'abcabcabc'
  
  ================2:@main=================
  "abcabcabc" -> "%( `abc` * N)" $ N
  ========================================
  0000    | PushVar N
  0002    | CallFunctionConstant 0: "abcabcabc"
  0004    | JumpIfFailure 4 -> 44
  0007    | MatchWindowEnter 1
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->42
  0016    | MatchWindowEnter 2
  0018    | MatchSubScrutinee r0 ^r0
  0021    | PushString "abc"
  0023    | MatchRepeatValue r0 r1 fail->34
  0028    | MatchBind l0 r1
  0031    | Jump 31 -> 38
  0034    | MatchWindowExit
  0035    | MatchRefail fail->42
  0038    | MatchWindowExit
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchWindowExit
  0044    | TakeRight 44 -> 49
  0047    | GetLocalMove l0
  0049    | End
  ========================================

A repeat segment between literals: the cursor scheduler chomps the fixed
prefix and suffix, MatchSpanRest takes the residual span, and the repeat
matches it in a child window.

  $ possum -p '"pre_ababab_end" -> "pre_%(`ab` * N)_end" $ N' -i 'pre_ababab_end'
  
  ================2:@main=================
  "pre_ababab_end" -> "pre_%(`ab` * N)_end" $ N
  ========================================
  0000    | PushVar N
  0002    | CallFunctionConstant 0: "pre_ababab_end"
  0004    | JumpIfFailure 4 -> 71
  0007    | MatchWindowEnter 4
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->69
  0016    | MatchSpanInit r0 front=r1 end=r2
  0020    | MatchStrLit r0 cursor=r1 opp=r2 front "pre_" fail->69
  0029    | MatchStrLit r0 cursor=r2 opp=r1 back "_end" fail->69
  0038    | MatchSpanRest r3 r0[r1..r2]
  0043    | MatchWindowEnter 2
  0045    | MatchSubScrutinee r0 ^r3
  0048    | PushString "ab"
  0050    | MatchRepeatValue r0 r1 fail->61
  0055    | MatchBind l0 r1
  0058    | Jump 58 -> 65
  0061    | MatchWindowExit
  0062    | MatchRefail fail->69
  0065    | MatchWindowExit
  0066    | Jump 66 -> 70
  0069    | MatchFail
  0070    | MatchWindowExit
  0071    | TakeRight 71 -> 76
  0074    | GetLocalMove l0
  0076    | End
  ========================================

  $ possum -p '"prefix123123suffix" -> "%(`prefix` + (`123` * N) + `suffix`)" $ N' -i 'prefix123123suffix'
  [UnsupportedPattern]
  [1]

  $ possum -p '"" -> ("" * N)' -i ''
  
  ================2:@main=================
  "" -> ("" * N)
  ========================================
  0000    | PushVar N
  0002    | PushEmptyString
  0003    | JumpIfFailure 3 -> 24
  0006    | MatchWindowEnter 2
  0008    | MatchScrutinee r0
  0010    | PushEmptyString
  0011    | MatchRepeatValue r0 r1 fail->22
  0016    | MatchBind l0 r1
  0019    | Jump 19 -> 23
  0022    | MatchFail
  0023    | MatchWindowExit
  0024    | End
  ========================================

  $ possum -p '"" -> "%(`` * N)"' -i ''
  
  ================2:@main=================
  "" -> "%(`` * N)"
  ========================================
  0000    | PushVar N
  0002    | PushEmptyString
  0003    | JumpIfFailure 3 -> 42
  0006    | MatchWindowEnter 1
  0008    | MatchScrutinee r0
  0010    | MatchType r0 string fail->40
  0015    | MatchWindowEnter 2
  0017    | MatchSubScrutinee r0 ^r0
  0020    | PushEmptyString
  0021    | MatchRepeatValue r0 r1 fail->32
  0026    | MatchBind l0 r1
  0029    | Jump 29 -> 36
  0032    | MatchWindowExit
  0033    | MatchRefail fail->40
  0036    | MatchWindowExit
  0037    | Jump 37 -> 41
  0040    | MatchFail
  0041    | MatchWindowExit
  0042    | End
  ========================================

  $ possum -p '"" $ 0 -> (0 * N)' -i ''
  
  ================2:@main=================
  "" $ 0 -> (0 * N)
  ========================================
  0000    | PushVar N
  0002    | PushInteger 0
  0004    | JumpIfFailure 4 -> 26
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | PushInteger 0
  0013    | MatchRepeatValue r0 r1 fail->24
  0018    | MatchBind l0 r1
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchWindowExit
  0026    | End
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
  0002    | GetConstant 0: const
  0004    | PushTrue
  0005    | CallFunction 1
  0007    | JumpIfFailure 7 -> 28
  0010    | MatchWindowEnter 2
  0012    | MatchScrutinee r0
  0014    | PushTrue
  0015    | MatchRepeatValue r0 r1 fail->26
  0020    | MatchBind l0 r1
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchWindowExit
  0028    | End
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
  0002    | GetConstant 0: const
  0004    | PushFalse
  0005    | CallFunction 1
  0007    | JumpIfFailure 7 -> 28
  0010    | MatchWindowEnter 2
  0012    | MatchScrutinee r0
  0014    | PushFalse
  0015    | MatchRepeatValue r0 r1 fail->26
  0020    | MatchBind l0 r1
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchWindowExit
  0028    | End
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
  0000    | ParseNumberStringChar 6
  0002    | JumpIfFailure 2 -> 24
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | GetConstant 0: Double
  0011    | PushInteger 3
  0013    | CallFunction 1
  0015    | MatchEval r0 fail->22
  0019    | Jump 19 -> 23
  0022    | MatchFail
  0023    | MatchWindowExit
  0024    | End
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
  0000    | ParseNumberStringChar 6
  0002    | JumpIfFailure 2 -> 24
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | GetConstant 0: _Inc
  0011    | PushInteger 5
  0013    | CallFunction 1
  0015    | MatchEval r0 fail->22
  0019    | Jump 19 -> 23
  0022    | MatchFail
  0023    | MatchWindowExit
  0024    | End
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
  0000    | PushInteger 4
  0002    | JumpIfFailure 2 -> 26
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | GetConstant 0: Double
  0011    | GetConstant 1: Inc
  0013    | PushInteger 1
  0015    | CallFunction 2
  0017    | MatchEval r0 fail->24
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchWindowExit
  0026    | End
  ========================================

  $ possum -p '"-3" -> "%(-(1..5))"' -i '-3'
  
  ================2:@main=================
  "-3" -> "%(-(1..5))"
  ========================================
  0000    | CallFunctionConstant 0: "-3"
  0002    | JumpIfFailure 2 -> 46
  0005    | MatchWindowEnter 2
  0007    | MatchScrutinee r0
  0009    | MatchType r0 string fail->44
  0014    | MatchCast r1 <- num r0 fail->44
  0020    | MatchType r1 num_or_codepoint fail->44
  0025    | MatchBound r1 lo -5 fail->44
  0033    | MatchBound r1 hi -1 fail->44
  0041    | Jump 41 -> 45
  0044    | MatchFail
  0045    | MatchWindowExit
  0046    | End
  ========================================

  $ possum -p '"a-3" -> "a%(-(1..5))"' -i 'a-3'
  
  ================2:@main=================
  "a-3" -> "a%(-(1..5))"
  ========================================
  0000    | CallFunctionConstant 0: "a-3"
  0002    | JumpIfFailure 2 -> 64
  0005    | MatchWindowEnter 4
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
  0063    | MatchWindowExit
  0064    | End
  ========================================

  $ possum -p '-4 -> (2 * -(1..5))' -i '-4'
  
  ================2:@main=================
  -4 -> (2 * -(1..5))
  ========================================
  0000    | CallFunctionConstant 0: -4
  0002    | JumpIfFailure 2 -> 42
  0005    | MatchWindowEnter 2
  0007    | MatchScrutinee r0
  0009    | PushInteger 2
  0011    | MatchRepeatValue r0 r1 fail->40
  0016    | MatchType r1 num_or_codepoint fail->40
  0021    | MatchBound r1 lo -5 fail->40
  0029    | MatchBound r1 hi -1 fail->40
  0037    | Jump 37 -> 41
  0040    | MatchFail
  0041    | MatchWindowExit
  0042    | End
  ========================================

  $ possum -p '"aa" -> ("a" * -(1..2))' -i 'aa'
  
  ================2:@main=================
  "aa" -> ("a" * -(1..2))
  ========================================
  0000    | CallFunctionConstant 0: "aa"
  0002    | JumpIfFailure 2 -> 42
  0005    | MatchWindowEnter 2
  0007    | MatchScrutinee r0
  0009    | PushString "a"
  0011    | MatchRepeatValue r0 r1 fail->40
  0016    | MatchType r1 num_or_codepoint fail->40
  0021    | MatchBound r1 lo -2 fail->40
  0029    | MatchBound r1 hi -1 fail->40
  0037    | Jump 37 -> 41
  0040    | MatchFail
  0041    | MatchWindowExit
  0042    | End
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
  0002    | GetConstant 0: [1, 2]
  0004    | JumpIfFailure 4 -> 50
  0007    | MatchWindowEnter 3
  0009    | MatchScrutinee r0
  0011    | MatchType r0 array fail->48
  0016    | MatchCount r0 ==2 fail->48
  0022    | MatchElem r1 r0[0]
  0027    | MatchBind l0 r1
  0030    | MatchElem r2 r0[1]
  0035    | GetConstant 1: Inc
  0037    | GetLocalMove l0
  0039    | CallFunction 1
  0041    | MatchEval r2 fail->48
  0045    | Jump 45 -> 49
  0048    | MatchFail
  0049    | MatchWindowExit
  0050    | End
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
  0002    | GetConstant 0: [2, 1]
  0004    | JumpIfFailure 4 -> 50
  0007    | MatchWindowEnter 3
  0009    | MatchScrutinee r0
  0011    | MatchType r0 array fail->48
  0016    | MatchCount r0 ==2 fail->48
  0022    | MatchElem r2 r0[1]
  0027    | MatchBind l0 r2
  0030    | MatchElem r1 r0[0]
  0035    | GetConstant 1: Inc
  0037    | GetLocalMove l0
  0039    | CallFunction 1
  0041    | MatchEval r1 fail->48
  0045    | Jump 45 -> 49
  0048    | MatchFail
  0049    | MatchWindowExit
  0050    | End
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
  0000    | ParseNumberStringChar 3
  0002    | JumpIfFailure 2 -> 28
  0005    | MatchWindowEnter 1
  0007    | MatchScrutinee r0
  0009    | GetConstant 0: Inc
  0011    | GetConstant 0: Inc
  0013    | PushInteger 1
  0015    | CallFunction 1
  0017    | CallFunction 1
  0019    | MatchEval r0 fail->26
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchWindowExit
  0028    | End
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
  0002    | GetConstant 0: [1, 3]
  0004    | JumpIfFailure 4 -> 56
  0007    | MatchWindowEnter 3
  0009    | MatchScrutinee r0
  0011    | MatchType r0 array fail->54
  0016    | MatchCount r0 ==2 fail->54
  0022    | MatchElem r1 r0[0]
  0027    | MatchBind l0 r1
  0030    | MatchElem r2 r0[1]
  0035    | GetConstant 1: Inc
  0037    | GetLocalMove l0
  0039    | JumpIfFailure 39 -> 45
  0042    | PushInteger 1
  0044    | Merge
  0045    | CallFunction 1
  0047    | MatchEval r2 fail->54
  0051    | Jump 51 -> 55
  0054    | MatchFail
  0055    | MatchWindowExit
  0056    | End
  ========================================

  $ possum -p '"" $ {"pt": [3, 4]} -> {K: [X, Y]} $ [K, X, Y]' -i ''
  
  ================2:@main=================
  "" $ {"pt": [3, 4]} -> {K: [X, Y]} $ [K, X, Y]
  ========================================
  0000    | PushVar K
  0002    | PushVar X
  0004    | PushVar Y
  0006    | GetConstantMutable 0: {_0_}
  0008    | PushString "pt"
  0010    | GetConstant 1: [3, 4]
  0012    | InsertKeyVal 0
  0014    | JumpIfFailure 14 -> 97
  0017    | MatchWindowEnter 5
  0019    | MatchScrutinee r0
  0021    | MatchClaimSeed r1 <- []
  0025    | MatchType r0 object fail->95
  0030    | MatchCount r0 ==1 fail->95
  0036    | MatchIterInit r4
  0038    | MatchClaimScan key=r2 val=r3 src=r0 cursor=r4 claims=r1 fail->95
  0046    | MatchBind l0 r2
  0049    | MatchWindowEnter 3
  0051    | MatchSubScrutinee r0 ^r3
  0054    | MatchType r0 array fail->84
  0059    | MatchCount r0 ==2 fail->84
  0065    | MatchElem r1 r0[0]
  0070    | MatchBind l1 r1
  0073    | MatchElem r2 r0[1]
  0078    | MatchBind l2 r2
  0081    | Jump 81 -> 88
  0084    | MatchWindowExit
  0085    | JumpBack 85 -> 38
  0088    | MatchWindowExit
  0089    | MatchClaimAdd r1 r2
  0092    | Jump 92 -> 96
  0095    | MatchFail
  0096    | MatchWindowExit
  0097    | TakeRight 97 -> 114
  0100    | GetConstantMutable 3: [_, _, _]
  0102    | GetLocalMove l0
  0104    | InsertAtIndex 0
  0106    | GetLocalMove l1
  0108    | InsertAtIndex 1
  0110    | GetLocalMove l2
  0112    | InsertAtIndex 2
  0114    | End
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
  0000    | GetConstant 0: [1, -2, 3]
  0002    | JumpIfFailure 2 -> 65
  0005    | MatchWindowEnter 4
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
  0064    | MatchWindowExit
  0065    | End
  ========================================

  $ possum -p 'Check(Y) = [1, -2, 3] -> [1, -Y, 3] ; "" $ Check(2)' -i ''
  
  ================2:Check=================
  Check(Y) = [1, -2, 3] -> [1, -Y, 3]
  ========================================
  0000    | GetConstant 0: [1, -2, 3]
  0002    | JumpIfFailure 2 -> 61
  0005    | MatchWindowEnter 4
  0007    | MatchScrutinee r0
  0009    | MatchType r0 array fail->59
  0014    | MatchCount r0 ==3 fail->59
  0020    | MatchElem r1 r0[0]
  0025    | MatchCmp r1 == 1 fail->59
  0032    | MatchElem r2 r0[1]
  0037    | GetLocalMove l0
  0039    | NegateNumber
  0040    | MatchEval r2 fail->59
  0044    | MatchElem r3 r0[2]
  0049    | MatchCmp r3 == 3 fail->59
  0056    | Jump 56 -> 60
  0059    | MatchFail
  0060    | MatchWindowExit
  0061    | End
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
  0000    | GetConstant 1: [1, 1]
  0002    | JumpIfFailure 2 -> 28
  0005    | MatchWindowEnter 2
  0007    | MatchScrutinee r0
  0009    | CallFunctionConstant 2: F
  0011    | MatchRepeatValue r0 r1 fail->26
  0016    | MatchCmp r1 == 2 fail->26
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchWindowExit
  0028    | End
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
  0006    | PushString "pt"
  0008    | JumpIfFailure 8 -> 13
  0011    | BindLocal l0
  0013    | TakeRight 13 -> 120
  0016    | GetConstant 0: const
  0018    | GetConstantMutable 1: {"a": 1, _1_}
  0020    | PushString "pt"
  0022    | GetConstant 2: [3, 4]
  0024    | InsertKeyVal 1
  0026    | CallFunction 1
  0028    | JumpIfFailure 28 -> 107
  0031    | MatchWindowEnter 4
  0033    | MatchScrutinee r0
  0035    | MatchClaimSeed r1 <- []
  0039    | MatchType r0 object fail->105
  0044    | MatchCount r0 >=1 fail->105
  0050    | GetLocalMove l0
  0052    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->105
  0059    | MatchWindowEnter 3
  0061    | MatchSubScrutinee r0 ^r3
  0064    | MatchType r0 array fail->94
  0069    | MatchCount r0 ==2 fail->94
  0075    | MatchElem r1 r0[0]
  0080    | MatchBind l1 r1
  0083    | MatchElem r2 r0[1]
  0088    | MatchBind l2 r2
  0091    | Jump 91 -> 98
  0094    | MatchWindowExit
  0095    | MatchRefail fail->105
  0098    | MatchWindowExit
  0099    | MatchClaimAdd r1 r2
  0102    | Jump 102 -> 106
  0105    | MatchFail
  0106    | MatchWindowExit
  0107    | TakeRight 107 -> 120
  0110    | GetConstantMutable 4: [_, _]
  0112    | GetLocalMove l1
  0114    | InsertAtIndex 0
  0116    | GetLocalMove l2
  0118    | InsertAtIndex 1
  0120    | End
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
  0004    | PushString "pt"
  0006    | JumpIfFailure 6 -> 11
  0009    | BindLocal l0
  0011    | TakeRight 11 -> 104
  0014    | GetConstant 0: const
  0016    | GetConstantMutable 1: {_0_}
  0018    | PushString "pt"
  0020    | GetConstant 2: {"x": 9}
  0022    | InsertKeyVal 0
  0024    | CallFunction 1
  0026    | JumpIfFailure 26 -> 99
  0029    | MatchWindowEnter 4
  0031    | MatchScrutinee r0
  0033    | MatchClaimSeed r1 <- []
  0037    | MatchType r0 object fail->97
  0042    | MatchCount r0 >=1 fail->97
  0048    | GetLocalMove l0
  0050    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->97
  0057    | MatchWindowEnter 2
  0059    | MatchSubScrutinee r0 ^r3
  0062    | MatchType r0 object fail->86
  0067    | MatchCount r0 ==1 fail->86
  0073    | MatchKey r1 r0["x"] fail->86
  0080    | MatchBind l1 r1
  0083    | Jump 83 -> 90
  0086    | MatchWindowExit
  0087    | MatchRefail fail->97
  0090    | MatchWindowExit
  0091    | MatchClaimAdd r1 r2
  0094    | Jump 94 -> 98
  0097    | MatchFail
  0098    | MatchWindowExit
  0099    | TakeRight 99 -> 104
  0102    | GetLocalMove l1
  0104    | End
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
  0006    | PushString "a"
  0008    | JumpIfFailure 8 -> 13
  0011    | BindLocal l0
  0013    | TakeRight 13 -> 106
  0016    | GetConstant 0: const
  0018    | GetConstant 1: {"a": 5}
  0020    | CallFunction 1
  0022    | JumpIfFailure 22 -> 101
  0025    | MatchWindowEnter 4
  0027    | MatchScrutinee r0
  0029    | MatchClaimSeed r1 <- []
  0033    | MatchType r0 object fail->99
  0038    | MatchCount r0 ==1 fail->99
  0044    | GetLocalMove l0
  0046    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->99
  0053    | MatchWindowEnter 3
  0055    | MatchSubScrutinee r0 ^r3
  0058    | MatchType r0 array fail->88
  0063    | MatchCount r0 ==2 fail->88
  0069    | MatchElem r1 r0[0]
  0074    | MatchBind l1 r1
  0077    | MatchElem r2 r0[1]
  0082    | MatchBind l2 r2
  0085    | Jump 85 -> 92
  0088    | MatchWindowExit
  0089    | MatchRefail fail->99
  0092    | MatchWindowExit
  0093    | MatchClaimAdd r1 r2
  0096    | Jump 96 -> 100
  0099    | MatchFail
  0100    | MatchWindowExit
  0101    | TakeRight 101 -> 106
  0104    | GetLocalMove l1
  0106    | End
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
  0002    | GetConstant 0: {"email": 5, "other": 9}
  0004    | JumpIfFailure 4 -> 52
  0007    | MatchWindowEnter 4
  0009    | MatchScrutinee r0
  0011    | MatchClaimSeed r1 <- []
  0015    | MatchType r0 object fail->50
  0020    | MatchCount r0 >=1 fail->50
  0026    | CallFunctionConstant 2: Field
  0028    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->50
  0035    | MatchWindowEnter 1
  0037    | MatchSubScrutinee r0 ^r3
  0040    | MatchBind l0 r0
  0043    | MatchWindowExit
  0044    | MatchClaimAdd r1 r2
  0047    | Jump 47 -> 51
  0050    | MatchFail
  0051    | MatchWindowExit
  0052    | TakeRight 52 -> 57
  0055    | GetLocalMove l0
  0057    | End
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
  0000    | GetConstant 0: [1, 1, 1, 1, 1, 1]
  0002    | JumpIfFailure 2 -> 42
  0005    | MatchWindowEnter 2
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
  0041    | MatchWindowExit
  0042    | End
  ========================================

  $ possum -p '"" $ [1,1,1,1,1,1] -> ((([1] * 2) * N) * 3) $ N' -i ''
  
  ================2:@main=================
  "" $ [1,1,1,1,1,1] -> ((([1] * 2) * N) * 3) $ N
  ========================================
  0000    | PushVar N
  0002    | GetConstant 0: [1, 1, 1, 1, 1, 1]
  0004    | JumpIfFailure 4 -> 130
  0007    | MatchWindowEnter 4
  0009    | MatchScrutinee r0
  0011    | MatchType r0 array fail->128
  0016    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->128
  0023    | PushInteger 3
  0025    | PushInteger 2
  0027    | RepeatValue
  0028    | MatchDivideEval r1 <- r1 / <pop> fail->128
  0033    | MatchBind l0 r1
  0036    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->125
  0043    | MatchWindowEnter 2
  0045    | MatchSubScrutinee r0 ^r3
  0048    | MatchType r0 array fail->74
  0053    | MatchCount r0 ==1 fail->74
  0059    | MatchElem r1 r0[0]
  0064    | MatchCmp r1 == 1 fail->74
  0071    | Jump 71 -> 78
  0074    | MatchWindowExit
  0075    | MatchRefail fail->128
  0078    | MatchWindowExit
  0079    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->125
  0086    | MatchWindowEnter 2
  0088    | MatchSubScrutinee r0 ^r3
  0091    | MatchType r0 array fail->117
  0096    | MatchCount r0 ==1 fail->117
  0102    | MatchElem r1 r0[0]
  0107    | MatchCmp r1 == 1 fail->117
  0114    | Jump 114 -> 121
  0117    | MatchWindowExit
  0118    | MatchRefail fail->128
  0121    | MatchWindowExit
  0122    | JumpBack 122 -> 79
  0125    | Jump 125 -> 129
  0128    | MatchFail
  0129    | MatchWindowExit
  0130    | TakeRight 130 -> 135
  0133    | GetLocalMove l0
  0135    | End
  ========================================

  $ possum -p '"" $ [1,1,1,1,1,1] -> ([1] * (2 * N)) $ N' -i ''
  
  ================2:@main=================
  "" $ [1,1,1,1,1,1] -> ([1] * (2 * N)) $ N
  ========================================
  0000    | PushVar N
  0002    | GetConstant 0: [1, 1, 1, 1, 1, 1]
  0004    | JumpIfFailure 4 -> 127
  0007    | MatchWindowEnter 4
  0009    | MatchScrutinee r0
  0011    | MatchType r0 array fail->125
  0016    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->125
  0023    | PushInteger 2
  0025    | MatchDivideEval r1 <- r1 / <pop> fail->125
  0030    | MatchBind l0 r1
  0033    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->122
  0040    | MatchWindowEnter 2
  0042    | MatchSubScrutinee r0 ^r3
  0045    | MatchType r0 array fail->71
  0050    | MatchCount r0 ==1 fail->71
  0056    | MatchElem r1 r0[0]
  0061    | MatchCmp r1 == 1 fail->71
  0068    | Jump 68 -> 75
  0071    | MatchWindowExit
  0072    | MatchRefail fail->125
  0075    | MatchWindowExit
  0076    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->122
  0083    | MatchWindowEnter 2
  0085    | MatchSubScrutinee r0 ^r3
  0088    | MatchType r0 array fail->114
  0093    | MatchCount r0 ==1 fail->114
  0099    | MatchElem r1 r0[0]
  0104    | MatchCmp r1 == 1 fail->114
  0111    | Jump 111 -> 118
  0114    | MatchWindowExit
  0115    | MatchRefail fail->125
  0118    | MatchWindowExit
  0119    | JumpBack 119 -> 76
  0122    | Jump 122 -> 126
  0125    | MatchFail
  0126    | MatchWindowExit
  0127    | TakeRight 127 -> 132
  0130    | GetLocalMove l0
  0132    | End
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
  0002    | GetConstant 0: array
  0004    | GetConstant 1: digit
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 52
  0011    | MatchWindowEnter 2
  0013    | MatchScrutinee r0
  0015    | GetConstant 2: I
  0017    | GetConstant 3: [1]
  0019    | CallFunction 1
  0021    | MatchRepeatValue r0 r1 fail->50
  0026    | GetConstant 2: I
  0028    | PushInteger 3
  0030    | CallFunction 1
  0032    | GetConstant 2: I
  0034    | PushInteger 2
  0036    | CallFunction 1
  0038    | RepeatValue
  0039    | MatchDivideEval r1 <- r1 / <pop> fail->50
  0044    | MatchBind l0 r1
  0047    | Jump 47 -> 51
  0050    | MatchFail
  0051    | MatchWindowExit
  0052    | TakeRight 52 -> 57
  0055    | GetLocalMove l0
  0057    | End
  ========================================

  $ possum -p '("" $ "aaaaaa") -> (("a" * 2..3) * N) $ N' -i ''
  
  ================2:@main=================
  ("" $ "aaaaaa") -> (("a" * 2..3) * N) $ N
  ========================================
  0000    | PushVar N
  0002    | PushString "aaaaaa"
  0004    | JumpIfFailure 4 -> 37
  0007    | MatchWindowEnter 2
  0009    | MatchScrutinee r0
  0011    | PushString "a"
  0013    | MatchRepeatValue r0 r1 fail->35
  0018    | MatchRepeatRangeDivide r1 r1 2..3 fail->35
  0029    | MatchBind l0 r1
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchWindowExit
  0037    | TakeRight 37 -> 42
  0040    | GetLocalMove l0
  0042    | End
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
  0000    | GetConstant 0: [1, 1]
  0002    | JumpIfFailure 2 -> 32
  0005    | MatchWindowEnter 2
  0007    | MatchScrutinee r0
  0009    | GetConstant 1: I
  0011    | GetConstant 2: [1]
  0013    | CallFunction 1
  0015    | MatchRepeatValue r0 r1 fail->30
  0020    | MatchCmp r1 == 2 fail->30
  0027    | Jump 27 -> 31
  0030    | MatchFail
  0031    | MatchWindowExit
  0032    | End
  ========================================

  $ possum -p '("" $ "aaa") -> ("a" * 2..3)' -i ''
  
  ================2:@main=================
  ("" $ "aaa") -> ("a" * 2..3)
  ========================================
  0000    | PushString "aaa"
  0002    | JumpIfFailure 2 -> 42
  0005    | MatchWindowEnter 2
  0007    | MatchScrutinee r0
  0009    | PushString "a"
  0011    | MatchRepeatValue r0 r1 fail->40
  0016    | MatchType r1 num_or_codepoint fail->40
  0021    | MatchBound r1 lo 2 fail->40
  0029    | MatchBound r1 hi 3 fail->40
  0037    | Jump 37 -> 41
  0040    | MatchFail
  0041    | MatchWindowExit
  0042    | End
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
  0004    | GetConstant 0: const
  0006    | GetConstantMutable 1: [_, _]
  0008    | GetConstant 2: [1, 2, 3]
  0010    | InsertAtIndex 0
  0012    | GetConstant 3: [3]
  0014    | InsertAtIndex 1
  0016    | CallFunction 1
  0018    | JumpIfFailure 18 -> 96
  0021    | MatchWindowEnter 7
  0023    | MatchScrutinee r0
  0025    | MatchType r0 array fail->94
  0030    | MatchCount r0 ==2 fail->94
  0036    | MatchElem r2 r0[1]
  0041    | MatchType r2 array fail->94
  0046    | MatchCount r2 >=0 fail->94
  0052    | MatchSlice r3 r2[0..^0]
  0057    | MatchBind l1 r3
  0060    | MatchElem r1 r0[0]
  0065    | MatchType r1 array fail->94
  0070    | MatchSpanInit r1 front=r4 end=r5
  0074    | GetLocal l1
  0076    | MatchSpanVal r1 cursor=r5 opp=r4 back fail->94
  0083    | MatchSpanRest r6 r1[r4..r5]
  0088    | MatchBind l0 r6
  0091    | Jump 91 -> 95
  0094    | MatchFail
  0095    | MatchWindowExit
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
  0000    | PushVar A
  0002    | PushVar B
  0004    | GetConstant 0: const
  0006    | GetConstantMutable 1: [_, _]
  0008    | GetConstant 2: [1, 2, 3]
  0010    | InsertAtIndex 0
  0012    | GetConstant 3: [3]
  0014    | InsertAtIndex 1
  0016    | CallFunction 1
  0018    | JumpIfFailure 18 -> 141
  0021    | MatchWindowEnter 8
  0023    | MatchScrutinee r0
  0025    | MatchType r0 array fail->139
  0030    | MatchCount r0 ==2 fail->139
  0036    | MatchElem r2 r0[1]
  0041    | MatchType r2 array fail->139
  0046    | MatchCount r2 >=0 fail->139
  0052    | MatchSlice r3 r2[0..^0]
  0057    | MatchBind l1 r3
  0060    | MatchElem r1 r0[0]
  0065    | MatchType r1 array fail->139
  0070    | MatchSpanInit r1 front=r4 end=r5
  0074    | MatchSpanChunk r6 r1[1]@cursor=r4 opp=r5 front fail->139
  0083    | MatchWindowEnter 2
  0085    | MatchSubScrutinee r0 ^r6
  0088    | MatchType r0 array fail->114
  0093    | MatchCount r0 ==1 fail->114
  0099    | MatchElem r1 r0[0]
  0104    | MatchCmp r1 == 1 fail->114
  0111    | Jump 111 -> 118
  0114    | MatchWindowExit
  0115    | MatchRefail fail->139
  0118    | MatchWindowExit
  0119    | GetLocal l1
  0121    | MatchSpanVal r1 cursor=r5 opp=r4 back fail->139
  0128    | MatchSpanRest r7 r1[r4..r5]
  0133    | MatchBind l0 r7
  0136    | Jump 136 -> 140
  0139    | MatchFail
  0140    | MatchWindowExit
  0141    | TakeRight 141 -> 154
  0144    | GetConstantMutable 5: [_, _]
  0146    | GetLocalMove l0
  0148    | InsertAtIndex 0
  0150    | GetLocalMove l1
  0152    | InsertAtIndex 1
  0154    | End
  ========================================
