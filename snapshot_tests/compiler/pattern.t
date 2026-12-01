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
  0006    | JumpIfFailure 6 -> 67
  0009    | MatchWindowEnter 4 fail->65
  0013    | MatchScrutinee r0
  0015    | MatchType r0 array fail->65
  0020    | MatchCount r0 ==3 fail->65
  0026    | MatchElem r1 r0[0]
  0031    | MatchCmp r1 == 1 fail->65
  0038    | MatchElem r2 r0[1]
  0043    | MatchCmp r2 == 2 fail->65
  0050    | MatchElem r3 r0[2]
  0055    | MatchCmp r3 == 3 fail->65
  0062    | Jump 62 -> 66
  0065    | MatchFail
  0066    | MatchWindowExit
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
  0006    | GetConstant 0: const
  0008    | GetConstant 1: [1, 2, 3]
  0010    | CallFunction 1
  0012    | JumpIfFailure 12 -> 61
  0015    | MatchWindowEnter 4 fail->59
  0019    | MatchScrutinee r0
  0021    | MatchType r0 array fail->59
  0026    | MatchCount r0 ==3 fail->59
  0032    | MatchElem r1 r0[0]
  0037    | MatchBind l0 r1
  0040    | MatchElem r2 r0[1]
  0045    | MatchBind l1 r2
  0048    | MatchElem r3 r0[2]
  0053    | MatchBind l2 r3
  0056    | Jump 56 -> 60
  0059    | MatchFail
  0060    | MatchWindowExit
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
  0004    | GetConstant 0: const
  0006    | GetConstant 1: [1, 2, 3]
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 63
  0013    | MatchWindowEnter 4 fail->61
  0017    | MatchScrutinee r0
  0019    | MatchType r0 array fail->61
  0024    | MatchCount r0 ==3 fail->61
  0030    | MatchElem r1 r0[0]
  0035    | MatchCmp r1 == 1 fail->61
  0042    | MatchElem r2 r0[1]
  0047    | MatchBind l0 r2
  0050    | MatchElem r3 r0[2]
  0055    | MatchBind l1 r3
  0058    | Jump 58 -> 62
  0061    | MatchFail
  0062    | MatchWindowExit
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: [1, 2, 3]
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 65
  0011    | MatchWindowEnter 4 fail->63
  0015    | MatchScrutinee r0
  0017    | MatchType r0 array fail->63
  0022    | MatchCount r0 ==3 fail->63
  0028    | MatchElem r1 r0[0]
  0033    | MatchBind l0 r1
  0036    | MatchElem r2 r0[1]
  0041    | MatchCmp r2 == 2 fail->63
  0048    | MatchElem r3 r0[2]
  0053    | MatchCmp r3 == 3 fail->63
  0060    | Jump 60 -> 64
  0063    | MatchFail
  0064    | MatchWindowExit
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
  0004    | GetConstant 0: const
  0006    | GetConstantMutable 1: [1, _]
  0008    | GetConstantMutable 2: [_, 3]
  0010    | GetConstant 3: [2]
  0012    | InsertAtIndex 0
  0014    | InsertAtIndex 1
  0016    | CallFunction 1
  0018    | JumpIfFailure 18 -> 103
  0021    | MatchWindowEnter 6 fail->101
  0025    | MatchScrutinee r0
  0027    | MatchType r0 array fail->101
  0032    | MatchCount r0 ==2 fail->101
  0038    | MatchElem r1 r0[0]
  0043    | MatchBind l0 r1
  0046    | MatchElem r2 r0[1]
  0051    | MatchType r2 array fail->101
  0056    | MatchCount r2 ==2 fail->101
  0062    | MatchElem r3 r2[0]
  0067    | MatchType r3 array fail->101
  0072    | MatchCount r3 ==1 fail->101
  0078    | MatchElem r4 r3[0]
  0083    | MatchBind l1 r4
  0086    | MatchElem r5 r2[1]
  0091    | MatchCmp r5 == 3 fail->101
  0098    | Jump 98 -> 102
  0101    | MatchFail
  0102    | MatchWindowExit
  0103    | TakeRight 103 -> 108
  0106    | GetLocalMove l1
  0108    | End
  ========================================

  $ possum -p '3 -> (2 + B)' -i '3'
  
  ================2:@main=================
  3 -> (2 + B)
  ========================================
  0000    | PushVar B
  0002    | ParseNumberStringChar 3
  0004    | JumpIfFailure 4 -> 29
  0007    | MatchWindowEnter 2 fail->27
  0011    | MatchScrutinee r0
  0013    | MatchMergeNum r1 r0 - 2 fail->27
  0021    | MatchBind l0 r1
  0024    | Jump 24 -> 28
  0027    | MatchFail
  0028    | MatchWindowExit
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: [1, 2, 3]
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 65
  0011    | MatchWindowEnter 4 fail->63
  0015    | MatchScrutinee r0
  0017    | MatchType r0 array fail->63
  0022    | MatchCount r0 ==3 fail->63
  0028    | MatchElem r1 r0[0]
  0033    | MatchBind l0 r1
  0036    | MatchElem r2 r0[1]
  0041    | MatchCmp r2 == 2 fail->63
  0048    | MatchElem r3 r0[2]
  0053    | MatchCmp r3 == 3 fail->63
  0060    | Jump 60 -> 64
  0063    | MatchFail
  0064    | MatchWindowExit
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
  0002    | GetConstant 0: const
  0004    | GetConstantMutable 1: [1, _, 3]
  0006    | GetConstant 2: @Add
  0008    | PushInteger 1
  0010    | PushInteger 2
  0012    | CallFunction 2
  0014    | InsertAtIndex 1
  0016    | CallFunction 1
  0018    | JumpIfFailure 18 -> 80
  0021    | MatchWindowEnter 4 fail->78
  0025    | MatchScrutinee r0
  0027    | MatchType r0 array fail->78
  0032    | MatchCount r0 ==3 fail->78
  0038    | MatchElem r1 r0[0]
  0043    | MatchBind l0 r1
  0046    | MatchElem r2 r0[1]
  0051    | GetConstant 2: @Add
  0053    | PushInteger 1
  0055    | PushInteger 1
  0057    | CallFunction 2
  0059    | MatchEval r2 fail->78
  0063    | MatchElem r3 r0[2]
  0068    | MatchCmp r3 == 3 fail->78
  0075    | Jump 75 -> 79
  0078    | MatchFail
  0079    | MatchWindowExit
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
  0000    | GetConstant 0: const
  0002    | GetConstant 1: [1, 2]
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 55
  0009    | MatchWindowEnter 3 fail->53
  0013    | MatchScrutinee r0
  0015    | MatchType r0 array fail->53
  0020    | MatchCount r0 ==2 fail->53
  0026    | MatchElem r1 r0[0]
  0031    | MatchCmp r1 == 1 fail->53
  0038    | MatchElem r2 r0[1]
  0043    | MatchCmp r2 == 2 fail->53
  0050    | Jump 50 -> 54
  0053    | MatchFail
  0054    | MatchWindowExit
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: [1, 2, 3]
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 65
  0011    | MatchWindowEnter 4 fail->63
  0015    | MatchScrutinee r0
  0017    | MatchType r0 array fail->63
  0022    | MatchCount r0 >=2 fail->63
  0028    | MatchElem r1 r0[0]
  0033    | MatchCmp r1 == 1 fail->63
  0040    | MatchSlice r2 r0[1..^1]
  0045    | MatchBind l0 r2
  0048    | MatchElem r3 r0[^0]
  0053    | MatchCmp r3 == 3 fail->63
  0060    | Jump 60 -> 64
  0063    | MatchFail
  0064    | MatchWindowExit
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
  0002    | GetConstant 0: const
  0004    | GetConstantMutable 1: [1, _, 2, 3]
  0006    | GetConstant 2: [2]
  0008    | InsertAtIndex 1
  0010    | CallFunction 1
  0012    | JumpIfFailure 12 -> 81
  0015    | MatchWindowEnter 5 fail->79
  0019    | MatchScrutinee r0
  0021    | MatchType r0 array fail->79
  0026    | MatchCount r0 >=3 fail->79
  0032    | MatchElem r1 r0[0]
  0037    | MatchCmp r1 == 1 fail->79
  0044    | MatchElem r2 r0[1]
  0049    | MatchBind l0 r2
  0052    | MatchSlice r3 r0[2..^1]
  0057    | MatchCmp r3 == l0 fail->79
  0064    | MatchElem r4 r0[^0]
  0069    | MatchCmp r4 == 3 fail->79
  0076    | Jump 76 -> 80
  0079    | MatchFail
  0080    | MatchWindowExit
  0081    | End
  ========================================

  $ possum -p '"foobar" -> ("fo" + Ob + "ar") $ Ob' -i ''
  
  ================2:@main=================
  "foobar" -> ("fo" + Ob + "ar") $ Ob
  ========================================
  0000    | PushVar Ob
  0002    | CallFunctionConstant 0: "foobar"
  0004    | JumpIfFailure 4 -> 51
  0007    | MatchWindowEnter 2 fail->49
  0011    | MatchScrutinee r0
  0013    | MatchType r0 string fail->49
  0018    | MatchCount r0 >=4 fail->49
  0024    | MatchStrEnd r0 prefix "fo" fail->49
  0031    | MatchStrEnd r0 suffix "ar" fail->49
  0038    | MatchSlice r1 r0[2..^2]
  0043    | MatchBind l0 r1
  0046    | Jump 46 -> 50
  0049    | MatchFail
  0050    | MatchWindowExit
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: [1, 2, 3]
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 53
  0011    | MatchWindowEnter 3 fail->51
  0015    | MatchScrutinee r0
  0017    | MatchType r0 array fail->51
  0022    | MatchCount r0 >=1 fail->51
  0028    | MatchElem r1 r0[0]
  0033    | MatchCmp r1 == 1 fail->51
  0040    | MatchSlice r2 r0[1..^0]
  0045    | MatchBind l0 r2
  0048    | Jump 48 -> 52
  0051    | MatchFail
  0052    | MatchWindowExit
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
  0000    | GetConstant 0: const
  0002    | GetConstant 1: {"a": 1, "b": 2}
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 59
  0009    | MatchWindowEnter 3 fail->57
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
  0010    | JumpIfFailure 10 -> 55
  0013    | MatchWindowEnter 3 fail->53
  0017    | MatchScrutinee r0
  0019    | MatchType r0 object fail->53
  0024    | MatchCount r0 ==2 fail->53
  0030    | MatchKey r1 r0["a"] fail->53
  0037    | MatchBind l0 r1
  0040    | MatchKey r2 r0["b"] fail->53
  0047    | MatchBind l1 r2
  0050    | Jump 50 -> 54
  0053    | MatchFail
  0054    | MatchWindowExit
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
  0000    | GetConstant 0: const
  0002    | GetConstant 1: {"a": 1, "b": 2}
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 45
  0009    | MatchWindowEnter 2 fail->43
  0013    | MatchScrutinee r0
  0015    | MatchType r0 object fail->43
  0020    | MatchCount r0 ==2 fail->43
  0026    | MatchKey r1 r0["a"] fail->43
  0033    | MatchKey r1 r0["b"] fail->43
  0040    | Jump 40 -> 44
  0043    | MatchFail
  0044    | MatchWindowExit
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: {"a": 1, "b": 2}
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 55
  0011    | MatchWindowEnter 3 fail->53
  0015    | MatchScrutinee r0
  0017    | MatchType r0 object fail->53
  0022    | MatchCount r0 >=1 fail->53
  0028    | MatchKey r1 r0["a"] fail->53
  0035    | MatchCmp r1 == 1 fail->53
  0042    | MatchObjectRest r2 r0 \ ["a"]
  0047    | MatchBind l0 r2
  0050    | Jump 50 -> 54
  0053    | MatchFail
  0054    | MatchWindowExit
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: {"a": 1, "b": 2}
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 55
  0011    | MatchWindowEnter 3 fail->53
  0015    | MatchScrutinee r0
  0017    | MatchType r0 object fail->53
  0022    | MatchCount r0 >=1 fail->53
  0028    | MatchKey r1 r0["b"] fail->53
  0035    | MatchCmp r1 == 2 fail->53
  0042    | MatchObjectRest r2 r0 \ ["b"]
  0047    | MatchBind l0 r2
  0050    | Jump 50 -> 54
  0053    | MatchFail
  0054    | MatchWindowExit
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: {"a": 1, "b": 2}
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 55
  0011    | MatchWindowEnter 3 fail->53
  0015    | MatchScrutinee r0
  0017    | MatchType r0 object fail->53
  0022    | MatchCount r0 >=1 fail->53
  0028    | MatchObjectRest r1 r0 \ ["b"]
  0033    | MatchBind l0 r1
  0036    | MatchKey r2 r0["b"] fail->53
  0043    | MatchCmp r2 == 2 fail->53
  0050    | Jump 50 -> 54
  0053    | MatchFail
  0054    | MatchWindowExit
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: {"a": 1, "b": 2}
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 55
  0011    | MatchWindowEnter 3 fail->53
  0015    | MatchScrutinee r0
  0017    | MatchType r0 object fail->53
  0022    | MatchCount r0 >=1 fail->53
  0028    | MatchKey r1 r0["a"] fail->53
  0035    | MatchCmp r1 == 1 fail->53
  0042    | MatchObjectRest r2 r0 \ ["a"]
  0047    | MatchBind l0 r2
  0050    | Jump 50 -> 54
  0053    | MatchFail
  0054    | MatchWindowExit
  0055    | End
  ========================================

  $ possum -p '2 -> 0..5' -i '2'
  
  ================2:@main=================
  2 -> 0..5
  ========================================
  0000    | ParseNumberStringChar 2
  0002    | JumpIfFailure 2 -> 37
  0005    | MatchWindowEnter 1 fail->35
  0009    | MatchScrutinee r0
  0011    | MatchType r0 num_or_codepoint fail->35
  0016    | MatchBound r0 lo 0 fail->35
  0024    | MatchBound r0 hi 5 fail->35
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchWindowExit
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
  0000    | CallFunctionConstant 0: char
  0002    | JumpIfFailure 2 -> 37
  0005    | MatchWindowEnter 1 fail->35
  0009    | MatchScrutinee r0
  0011    | MatchType r0 num_or_codepoint fail->35
  0016    | MatchBound r0 lo "a" fail->35
  0024    | MatchBound r0 hi "z" fail->35
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchWindowExit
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
  0000    | CallFunctionConstant 0: char
  0002    | JumpIfFailure 2 -> 29
  0005    | MatchWindowEnter 1 fail->27
  0009    | MatchScrutinee r0
  0011    | MatchType r0 num_or_codepoint fail->27
  0016    | MatchBound r0 hi "z" fail->27
  0024    | Jump 24 -> 28
  0027    | MatchFail
  0028    | MatchWindowExit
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
  0000    | GetLocalMove l0
  0002    | JumpIfFailure 2 -> 27
  0005    | MatchWindowEnter 1 fail->25
  0009    | MatchScrutinee r0
  0011    | MatchType r0 array fail->25
  0016    | MatchCount r0 >=0 fail->25
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchWindowExit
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
  0006    | SetInputMark
  0007    | GetLocalMove l0
  0009    | JumpIfFailure 9 -> 50
  0012    | MatchWindowEnter 3 fail->48
  0016    | MatchScrutinee r0
  0018    | MatchType r0 array fail->48
  0023    | MatchCount r0 >=1 fail->48
  0029    | MatchElem r1 r0[0]
  0034    | MatchBind l2 r1
  0037    | MatchSlice r2 r0[1..^0]
  0042    | MatchBind l3 r2
  0045    | Jump 45 -> 49
  0048    | MatchFail
  0049    | MatchWindowExit
  0050    | ConditionalThen 50 -> 140
  0053    | SetInputMark
  0054    | GetLocalMove l2
  0056    | JumpIfFailure 56 -> 89
  0059    | MatchWindowEnter 2 fail->87
  0063    | MatchScrutinee r0
  0065    | MatchType r0 array fail->87
  0070    | MatchCount r0 >=1 fail->87
  0076    | MatchSlice r1 r0[1..^0]
  0081    | MatchBind l4 r1
  0084    | Jump 84 -> 88
  0087    | MatchFail
  0088    | MatchWindowExit
  0089    | ConditionalThen 89 -> 118
  0092    | GetConstant 0: __Table.RestPerRow
  0094    | GetLocalMove l3
  0096    | PushEmptyArray
  0097    | JumpIfFailure 97 -> 103
  0100    | GetLocalMove l1
  0102    | Merge
  0103    | JumpIfFailure 103 -> 113
  0106    | GetConstantMutable 1: [_]
  0108    | GetLocalMove l4
  0110    | InsertAtIndex 0
  0112    | Merge
  0113    | CallTailFunction 2
  0115    | Jump 115 -> 137
  0118    | GetConstant 0: __Table.RestPerRow
  0120    | GetLocalMove l3
  0122    | PushEmptyArray
  0123    | JumpIfFailure 123 -> 129
  0126    | GetLocalMove l1
  0128    | Merge
  0129    | JumpIfFailure 129 -> 135
  0132    | GetConstant 2: [[]]
  0134    | Merge
  0135    | CallTailFunction 2
  0137    | Jump 137 -> 142
  0140    | GetLocalMove l1
  0142    | End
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
  0008    | JumpIfFailure 8 -> 101
  0011    | MatchWindowEnter 5 fail->99
  0015    | MatchScrutinee r0
  0017    | MatchClaimSeed r1 <- []
  0021    | MatchType r0 object fail->99
  0026    | MatchCount r0 >=1 fail->99
  0032    | MatchIterInit r4
  0034    | MatchClaimScan key=r2 val=r3 src=r0 cursor=r4 claims=r1 fail->99
  0042    | MatchWindowEnter 2 fail->66
  0046    | MatchSubScrutinee r0 ^r2
  0049    | MatchType r0 string fail->66
  0054    | MatchCast r1 <- num r0 fail->66
  0060    | MatchBind l0 r1
  0063    | Jump 63 -> 70
  0066    | MatchWindowExit
  0067    | JumpBack 67 -> 34
  0070    | MatchWindowExit
  0071    | MatchWindowEnter 1 fail->88
  0075    | MatchSubScrutinee r0 ^r3
  0078    | MatchCmp r0 == 1 fail->88
  0085    | Jump 85 -> 92
  0088    | MatchWindowExit
  0089    | JumpBack 89 -> 34
  0092    | MatchWindowExit
  0093    | MatchClaimAdd r1 r2
  0096    | Jump 96 -> 100
  0099    | MatchFail
  0100    | MatchWindowExit
  0101    | TakeRight 101 -> 106
  0104    | GetLocalMove l0
  0106    | End
  ========================================

  $ possum -p '4 -> (1 + 1 + 2)' -i '4'
  
  ================2:@main=================
  4 -> (1 + 1 + 2)
  ========================================
  0000    | ParseNumberStringChar 4
  0002    | JumpIfFailure 2 -> 23
  0005    | MatchWindowEnter 1 fail->21
  0009    | MatchScrutinee r0
  0011    | MatchCmp r0 == 4 fail->21
  0018    | Jump 18 -> 22
  0021    | MatchFail
  0022    | MatchWindowExit
  0023    | End
  ========================================

  $ possum -p '5 -> (2 + 3)' -i '5'
  
  ================2:@main=================
  5 -> (2 + 3)
  ========================================
  0000    | ParseNumberStringChar 5
  0002    | JumpIfFailure 2 -> 23
  0005    | MatchWindowEnter 1 fail->21
  0009    | MatchScrutinee r0
  0011    | MatchCmp r0 == 5 fail->21
  0018    | Jump 18 -> 22
  0021    | MatchFail
  0022    | MatchWindowExit
  0023    | End
  ========================================

  $ possum -p '5 -> (2 + X + 3)' -i '5'
  
  ================2:@main=================
  5 -> (2 + X + 3)
  ========================================
  0000    | PushVar X
  0002    | ParseNumberStringChar 5
  0004    | JumpIfFailure 4 -> 29
  0007    | MatchWindowEnter 2 fail->27
  0011    | MatchScrutinee r0
  0013    | MatchMergeNum r1 r0 - 5 fail->27
  0021    | MatchBind l0 r1
  0024    | Jump 24 -> 28
  0027    | MatchFail
  0028    | MatchWindowExit
  0029    | End
  ========================================

  $ possum -p 'X = 3; 7 -> (X + 4)' -i '7'
  
  ================2:@main=================
  7 -> (X + 4)
  ========================================
  0000    | ParseNumberStringChar 7
  0002    | JumpIfFailure 2 -> 23
  0005    | MatchWindowEnter 1 fail->21
  0009    | MatchScrutinee r0
  0011    | MatchCmp r0 == 7 fail->21
  0018    | Jump 18 -> 22
  0021    | MatchFail
  0022    | MatchWindowExit
  0023    | End
  ========================================

  $ possum -p 'X = 2; Y = 3; 5 -> (X + Y)' -i '5'
  
  ================2:@main=================
  5 -> (X + Y)
  ========================================
  0000    | ParseNumberStringChar 5
  0002    | JumpIfFailure 2 -> 23
  0005    | MatchWindowEnter 1 fail->21
  0009    | MatchScrutinee r0
  0011    | MatchCmp r0 == 5 fail->21
  0018    | Jump 18 -> 22
  0021    | MatchFail
  0022    | MatchWindowExit
  0023    | End
  ========================================

  $ possum -p '6 -> (1 + X + 3) $ X' -i '6'
  
  ================2:@main=================
  6 -> (1 + X + 3) $ X
  ========================================
  0000    | PushVar X
  0002    | ParseNumberStringChar 6
  0004    | JumpIfFailure 4 -> 29
  0007    | MatchWindowEnter 2 fail->27
  0011    | MatchScrutinee r0
  0013    | MatchMergeNum r1 r0 - 4 fail->27
  0021    | MatchBind l0 r1
  0024    | Jump 24 -> 28
  0027    | MatchFail
  0028    | MatchWindowExit
  0029    | TakeRight 29 -> 34
  0032    | GetLocalMove l0
  0034    | End
  ========================================

  $ possum -p '5 -> (2 - 3)' -i '5'
  
  ================2:@main=================
  5 -> (2 - 3)
  ========================================
  0000    | ParseNumberStringChar 5
  0002    | JumpIfFailure 2 -> 23
  0005    | MatchWindowEnter 1 fail->21
  0009    | MatchScrutinee r0
  0011    | MatchCmp r0 == -1 fail->21
  0018    | Jump 18 -> 22
  0021    | MatchFail
  0022    | MatchWindowExit
  0023    | End
  ========================================

  $ possum -p '6 -> (1 + X - 3) $ X' -i '6'
  
  ================2:@main=================
  6 -> (1 + X - 3) $ X
  ========================================
  0000    | PushVar X
  0002    | ParseNumberStringChar 6
  0004    | JumpIfFailure 4 -> 29
  0007    | MatchWindowEnter 2 fail->27
  0011    | MatchScrutinee r0
  0013    | MatchMergeNum r1 r0 - -2 fail->27
  0021    | MatchBind l0 r1
  0024    | Jump 24 -> 28
  0027    | MatchFail
  0028    | MatchWindowExit
  0029    | TakeRight 29 -> 34
  0032    | GetLocalMove l0
  0034    | End
  ========================================

  $ possum -p '6 -> (1 - X + 3) $ X' -i '6'
  
  ================2:@main=================
  6 -> (1 - X + 3) $ X
  ========================================
  0000    | PushVar X
  0002    | ParseNumberStringChar 6
  0004    | JumpIfFailure 4 -> 29
  0007    | MatchWindowEnter 2 fail->27
  0011    | MatchScrutinee r0
  0013    | MatchMergeNum r1 r0 - 4 neg fail->27
  0021    | MatchBind l0 r1
  0024    | Jump 24 -> 28
  0027    | MatchFail
  0028    | MatchWindowExit
  0029    | TakeRight 29 -> 34
  0032    | GetLocalMove l0
  0034    | End
  ========================================

  $ possum -p '5 -> (1 + 6 + 3 - (2 + 3))' -i '5'
  
  ================2:@main=================
  5 -> (1 + 6 + 3 - (2 + 3))
  ========================================
  0000    | ParseNumberStringChar 5
  0002    | JumpIfFailure 2 -> 23
  0005    | MatchWindowEnter 1 fail->21
  0009    | MatchScrutinee r0
  0011    | MatchCmp r0 == 5 fail->21
  0018    | Jump 18 -> 22
  0021    | MatchFail
  0022    | MatchWindowExit
  0023    | End
  ========================================

  $ possum -p '5 -> -(X + 1) $ X' -i '5'
  
  ================2:@main=================
  5 -> -(X + 1) $ X
  ========================================
  0000    | PushVar X
  0002    | ParseNumberStringChar 5
  0004    | JumpIfFailure 4 -> 29
  0007    | MatchWindowEnter 2 fail->27
  0011    | MatchScrutinee r0
  0013    | MatchMergeNum r1 r0 - -1 neg fail->27
  0021    | MatchBind l0 r1
  0024    | Jump 24 -> 28
  0027    | MatchFail
  0028    | MatchWindowExit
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: [1, 5, 2]
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 73
  0011    | MatchWindowEnter 5 fail->71
  0015    | MatchScrutinee r0
  0017    | MatchType r0 array fail->71
  0022    | MatchCount r0 ==3 fail->71
  0028    | MatchElem r1 r0[0]
  0033    | MatchCmp r1 == 1 fail->71
  0040    | MatchElem r2 r0[1]
  0045    | MatchMergeNum r4 r2 - -1 neg fail->71
  0053    | MatchBind l0 r4
  0056    | MatchElem r3 r0[2]
  0061    | MatchCmp r3 == 2 fail->71
  0068    | Jump 68 -> 72
  0071    | MatchFail
  0072    | MatchWindowExit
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
  0002    | PushInteger 14
  0004    | JumpIfFailure 4 -> 33
  0007    | MatchWindowEnter 2 fail->31
  0011    | MatchScrutinee r0
  0013    | GetConstant 0: I
  0015    | PushInteger 2
  0017    | CallFunction 1
  0019    | MatchMergeEval r1 <- r0 - <pop> fail->31
  0025    | MatchBind l0 r1
  0028    | Jump 28 -> 32
  0031    | MatchFail
  0032    | MatchWindowExit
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
  0004    | PushInteger 3
  0006    | JumpIfFailure 6 -> 11
  0009    | BindLocal l0
  0011    | TakeRight 11 -> 21
  0014    | PushInteger 4
  0016    | JumpIfFailure 16 -> 21
  0019    | BindLocal l1
  0021    | TakeRight 21 -> 49
  0024    | PushInteger 7
  0026    | JumpIfFailure 26 -> 49
  0029    | MatchWindowEnter 1 fail->47
  0033    | MatchScrutinee r0
  0035    | GetLocalMove l0
  0037    | GetLocalMove l1
  0039    | Merge
  0040    | MatchEval r0 fail->47
  0044    | Jump 44 -> 48
  0047    | MatchFail
  0048    | MatchWindowExit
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
  0002    | PushString "xyz"
  0004    | JumpIfFailure 4 -> 37
  0007    | MatchWindowEnter 2 fail->35
  0011    | MatchScrutinee r0
  0013    | CallFunctionConstant 0: A
  0015    | MatchMergeEval r1 <- r0 - <pop> fail->35
  0021    | CallFunctionConstant 1: C
  0023    | MatchMergeEval r1 <- r1 - <pop> (back) fail->35
  0029    | MatchBind l0 r1
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchWindowExit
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
  0002    | PushString "xbyc1"
  0004    | JumpIfFailure 4 -> 53
  0007    | MatchWindowEnter 4 fail->51
  0011    | MatchScrutinee r0
  0013    | MatchType r0 string fail->51
  0018    | MatchSpanInit r0 front=r1 end=r2
  0022    | MatchStrLit r0 cursor=r1 opp=r2 front "x" fail->51
  0031    | MatchStrLit r0 cursor=r2 opp=r1 back "c1" fail->51
  0040    | MatchSpanRest r3 r0[r1..r2]
  0045    | MatchBind l0 r3
  0048    | Jump 48 -> 52
  0051    | MatchFail
  0052    | MatchWindowExit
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
  0002    | PushString "xyz"
  0004    | JumpIfFailure 4 -> 37
  0007    | MatchWindowEnter 2 fail->35
  0011    | MatchScrutinee r0
  0013    | PushString "x"
  0015    | MatchMergeEval r1 <- r0 - <pop> fail->35
  0021    | CallFunctionConstant 0: C
  0023    | MatchMergeEval r1 <- r1 - <pop> (back) fail->35
  0029    | MatchBind l0 r1
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchWindowExit
  0037    | TakeRight 37 -> 42
  0040    | GetLocalMove l0
  0042    | End
  ========================================


  $ possum -p '"1" -> "%(1)"' -i '1'
  
  ================2:@main=================
  "1" -> "%(1)"
  ========================================
  0000    | ParseChar '1'
  0002    | JumpIfFailure 2 -> 41
  0005    | MatchWindowEnter 3 fail->39
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->39
  0016    | MatchSpanInit r0 front=r1 end=r2
  0020    | MatchStrLit r0 cursor=r1 opp=r2 front "1" fail->39
  0029    | MatchCmp r1 == r2 fail->39
  0036    | Jump 36 -> 40
  0039    | MatchFail
  0040    | MatchWindowExit
  0041    | End
  ========================================


  $ possum -p '"2" -> "%(1 + 1)"' -i '2'
  
  ================2:@main=================
  "2" -> "%(1 + 1)"
  ========================================
  0000    | ParseChar '2'
  0002    | JumpIfFailure 2 -> 41
  0005    | MatchWindowEnter 3 fail->39
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->39
  0016    | MatchSpanInit r0 front=r1 end=r2
  0020    | MatchStrLit r0 cursor=r1 opp=r2 front "2" fail->39
  0029    | MatchCmp r1 == r2 fail->39
  0036    | Jump 36 -> 40
  0039    | MatchFail
  0040    | MatchWindowExit
  0041    | End
  ========================================

  $ possum -p '"50" -> "%(0 + N)" $ N' -i '50'
  
  ================2:@main=================
  "50" -> "%(0 + N)" $ N
  ========================================
  0000    | PushVar N
  0002    | CallFunctionConstant 0: "50"
  0004    | JumpIfFailure 4 -> 32
  0007    | MatchWindowEnter 2 fail->30
  0011    | MatchScrutinee r0
  0013    | MatchType r0 string fail->30
  0018    | MatchCast r1 <- num r0 fail->30
  0024    | MatchBind l0 r1
  0027    | Jump 27 -> 31
  0030    | MatchFail
  0031    | MatchWindowExit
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
  0000    | CallFunctionConstant 0: "abc"
  0002    | JumpIfFailure 2 -> 23
  0005    | MatchWindowEnter 1 fail->21
  0009    | MatchScrutinee r0
  0011    | MatchCmp r0 == "abc" fail->21
  0018    | Jump 18 -> 22
  0021    | MatchFail
  0022    | MatchWindowExit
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
  0000    | GetConstant 0: many
  0002    | GetConstant 1: char
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 27
  0009    | MatchWindowEnter 1 fail->25
  0013    | MatchScrutinee r0
  0015    | MatchCmp r0 == "\nfoo" fail->25
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchWindowExit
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
  0000    | GetConstant 0: many
  0002    | GetConstant 1: char
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 58
  0009    | MatchWindowEnter 4 fail->56
  0013    | MatchScrutinee r0
  0015    | MatchType r0 string fail->56
  0020    | MatchSpanInit r0 front=r1 end=r2
  0024    | MatchStrChar r3 r0 cursor=r1 opp=r2 front fail->56
  0032    | MatchType r3 num_or_codepoint fail->56
  0037    | MatchBound r3 lo "a" fail->56
  0045    | MatchBound r3 hi "z" fail->56
  0053    | Jump 53 -> 57
  0056    | MatchFail
  0057    | MatchWindowExit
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
  0000    | CallFunctionConstant 0: numerals
  0002    | JumpIfFailure 2 -> 30
  0005    | MatchWindowEnter 2 fail->28
  0009    | MatchScrutinee r0
  0011    | PushString "3"
  0013    | MatchRepeatValue r0 r1 fail->28
  0018    | MatchCmp r1 == 10 fail->28
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchWindowExit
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
  0000    | GetConstant 0: many
  0002    | GetConstant 1: char
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 38
  0009    | MatchWindowEnter 2 fail->36
  0013    | MatchScrutinee r0
  0015    | MatchRepeatRange r0 r1 _0_.. fail->36
  0026    | MatchCmp r1 == 10 fail->36
  0033    | Jump 33 -> 37
  0036    | MatchFail
  0037    | MatchWindowExit
  0038    | End
  ========================================

A repeat with a literal count of 1 folds away (P * 1 = P). Nested unit
repeats collapse entirely, so this destructures as a plain array with no
repeat steps or match plan.

  $ possum -p '"" $ [1] -> ((([1] * 1) * 1) * 1)' -i ''
  
  ================2:@main=================
  "" $ [1] -> ((([1] * 1) * 1) * 1)
  ========================================
  0000    | GetConstant 0: [1]
  0002    | JumpIfFailure 2 -> 39
  0005    | MatchWindowEnter 2 fail->37
  0009    | MatchScrutinee r0
  0011    | MatchType r0 array fail->37
  0016    | MatchCount r0 ==1 fail->37
  0022    | MatchElem r1 r0[0]
  0027    | MatchCmp r1 == 1 fail->37
  0034    | Jump 34 -> 38
  0037    | MatchFail
  0038    | MatchWindowExit
  0039    | End
  ========================================


The unit wrappers around a non-unit repeat fold away too, leaving the
single array-chunk repeat (`[1] * 2`) that already steps inline.

  $ possum -p '"" $ [1, 1] -> ((([1] * 1) * 2) * 1)' -i ''
  
  ================2:@main=================
  "" $ [1, 1] -> ((([1] * 1) * 2) * 1)
  ========================================
  0000    | GetConstant 0: [1, 1]
  0002    | JumpIfFailure 2 -> 128
  0005    | MatchWindowEnter 4 fail->126
  0009    | MatchScrutinee r0
  0011    | MatchType r0 array fail->126
  0016    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->126
  0023    | MatchCmp r1 == 2 fail->126
  0030    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->123
  0037    | MatchWindowEnter 2 fail->70
  0041    | MatchSubScrutinee r0 ^r3
  0044    | MatchType r0 array fail->70
  0049    | MatchCount r0 ==1 fail->70
  0055    | MatchElem r1 r0[0]
  0060    | MatchCmp r1 == 1 fail->70
  0067    | Jump 67 -> 74
  0070    | MatchWindowExit
  0071    | MatchRefail fail->126
  0074    | MatchWindowExit
  0075    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->123
  0082    | MatchWindowEnter 2 fail->115
  0086    | MatchSubScrutinee r0 ^r3
  0089    | MatchType r0 array fail->115
  0094    | MatchCount r0 ==1 fail->115
  0100    | MatchElem r1 r0[0]
  0105    | MatchCmp r1 == 1 fail->115
  0112    | Jump 112 -> 119
  0115    | MatchWindowExit
  0116    | MatchRefail fail->126
  0119    | MatchWindowExit
  0120    | JumpBack 120 -> 75
  0123    | Jump 123 -> 127
  0126    | MatchFail
  0127    | MatchWindowExit
  0128    | End
  ========================================

Two nested constant repeats consolidate into one: (P * a) * b folds to
P * (a * b), so ([1] * 2) * 3 becomes [1] * 6 with a single chunk loop.

  $ possum -p '"" $ [1, 1] -> (([1] * 2) * 3)' -i ''
  
  ================2:@main=================
  "" $ [1, 1] -> (([1] * 2) * 3)
  ========================================
  0000    | GetConstant 0: [1, 1]
  0002    | JumpIfFailure 2 -> 128
  0005    | MatchWindowEnter 4 fail->126
  0009    | MatchScrutinee r0
  0011    | MatchType r0 array fail->126
  0016    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->126
  0023    | MatchCmp r1 == 6 fail->126
  0030    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->123
  0037    | MatchWindowEnter 2 fail->70
  0041    | MatchSubScrutinee r0 ^r3
  0044    | MatchType r0 array fail->70
  0049    | MatchCount r0 ==1 fail->70
  0055    | MatchElem r1 r0[0]
  0060    | MatchCmp r1 == 1 fail->70
  0067    | Jump 67 -> 74
  0070    | MatchWindowExit
  0071    | MatchRefail fail->126
  0074    | MatchWindowExit
  0075    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->123
  0082    | MatchWindowEnter 2 fail->115
  0086    | MatchSubScrutinee r0 ^r3
  0089    | MatchType r0 array fail->115
  0094    | MatchCount r0 ==1 fail->115
  0100    | MatchElem r1 r0[0]
  0105    | MatchCmp r1 == 1 fail->115
  0112    | Jump 112 -> 119
  0115    | MatchWindowExit
  0116    | MatchRefail fail->126
  0119    | MatchWindowExit
  0120    | JumpBack 120 -> 75
  0123    | Jump 123 -> 127
  0126    | MatchFail
  0127    | MatchWindowExit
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
  0002    | GetConstant 0: {"a": 1}
  0004    | JumpIfFailure 4 -> 33
  0007    | MatchWindowEnter 3 fail->31
  0011    | MatchScrutinee r0
  0013    | MatchType r0 object fail->31
  0018    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->31
  0025    | MatchBind l0 r1
  0028    | Jump 28 -> 32
  0031    | MatchFail
  0032    | MatchWindowExit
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
  0004    | GetConstant 0: {"a": 1, "b": 1}
  0006    | JumpIfFailure 6 -> 118
  0009    | MatchWindowEnter 8 fail->116
  0013    | MatchScrutinee r0
  0015    | MatchType r0 object fail->116
  0020    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->116
  0027    | MatchBind l1 r1
  0030    | MatchClaimSeed r3 <- []
  0034    | MatchClaimCount n=r7 <- (members(r0) - 0) / 1 fail->116
  0041    | MatchClaimDoneCount claims=r3 count=r7 done->113
  0046    | MatchIterInit r6
  0048    | MatchClaimScan key=r4 val=r5 src=r0 cursor=r6 claims=r3 fail->116
  0056    | MatchWindowEnter 1 fail->66
  0060    | MatchSubScrutinee r0 ^r5
  0063    | MatchBind l0 r0
  0066    | MatchWindowExit
  0067    | MatchClaimAdd r3 r4
  0070    | MatchClaimDoneCount claims=r3 count=r7 done->113
  0075    | MatchIterInit r6
  0077    | MatchClaimScan key=r4 val=r5 src=r0 cursor=r6 claims=r3 fail->116
  0085    | MatchWindowEnter 1 fail->102
  0089    | MatchSubScrutinee r0 ^r5
  0092    | MatchCmp r0 == l0 fail->102
  0099    | Jump 99 -> 106
  0102    | MatchWindowExit
  0103    | JumpBack 103 -> 77
  0106    | MatchWindowExit
  0107    | MatchClaimAdd r3 r4
  0110    | JumpBack 110 -> 70
  0113    | Jump 113 -> 117
  0116    | MatchFail
  0117    | MatchWindowExit
  0118    | TakeRight 118 -> 123
  0121    | GetLocalMove l1
  0123    | End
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
  0008    | JumpIfFailure 8 -> 85
  0011    | MatchWindowEnter 7 fail->83
  0015    | MatchScrutinee r0
  0017    | MatchType r0 object fail->83
  0022    | MatchClaimSeed r2 <- []
  0026    | PushInteger 3
  0028    | MatchCountLoad r6 <- len(r2) + <pop> * 1 fail->83
  0034    | MatchClaimDoneCount claims=r2 count=r6 done->73
  0039    | MatchIterInit r5
  0041    | MatchClaimScan key=r3 val=r4 src=r0 cursor=r5 claims=r2 fail->83
  0049    | MatchClaimAdd r2 r3
  0052    | MatchClaimDoneCount claims=r2 count=r6 done->73
  0057    | MatchIterInit r5
  0059    | MatchClaimScan key=r3 val=r4 src=r0 cursor=r5 claims=r2 fail->83
  0067    | MatchClaimAdd r2 r3
  0070    | JumpBack 70 -> 52
  0073    | MatchClaimRest r1 <- r0 \ claims=r2
  0077    | MatchBind l0 r1
  0080    | Jump 80 -> 84
  0083    | MatchFail
  0084    | MatchWindowExit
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
  0002    | GetConstant 0: const
  0004    | GetConstant 1: {"a": 1, "b": 2, "c": 3}
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 57
  0011    | MatchWindowEnter 3 fail->55
  0015    | MatchScrutinee r0
  0017    | MatchType r0 object fail->55
  0022    | MatchCount r0 >=1 fail->55
  0028    | MatchKey r1 r0["a"] fail->55
  0035    | MatchCmp r1 == 1 fail->55
  0042    | MatchClaimCount n=r2 <- (members(r0) - 1) / 1 fail->55
  0049    | MatchBind l0 r2
  0052    | Jump 52 -> 56
  0055    | MatchFail
  0056    | MatchWindowExit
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
  0004    | GetConstant 0: const
  0006    | GetConstant 1: {"a": 1, "q": 5, "r": 6}
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 62
  0013    | MatchWindowEnter 6 fail->60
  0017    | MatchScrutinee r0
  0019    | MatchType r0 object fail->60
  0024    | MatchClaimSeed r1 <- []
  0028    | GetConstant 3: {"a": 1}
  0030    | MatchClaimObject claims=r1 <- members(<pop>) in r0 fail->60
  0035    | PushString "q"
  0037    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->60
  0044    | MatchBind l0 r3
  0047    | MatchClaimAdd r1 r2
  0050    | MatchClaimRest r5 <- r0 \ claims=r1
  0054    | MatchBind l1 r5
  0057    | Jump 57 -> 61
  0060    | MatchFail
  0061    | MatchWindowExit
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
  0000    | GetConstant 0: const
  0002    | GetConstant 1: {"a": 1, "q": 2, "z": 3}
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 77
  0009    | MatchWindowEnter 6 fail->75
  0013    | MatchScrutinee r0
  0015    | MatchType r0 object fail->75
  0020    | MatchClaimSeed r1 <- []
  0024    | GetConstant 3: {"a": 1}
  0026    | MatchClaimObject claims=r1 <- members(<pop>) in r0 fail->75
  0031    | GetConstant 4: {"q": 2}
  0033    | MatchClaimObject claims=r1 <- members(<pop>) in r0 fail->75
  0038    | PushString "z"
  0040    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->75
  0047    | MatchCmp r3 == 3 fail->75
  0054    | MatchClaimAdd r1 r2
  0057    | MatchClaimCount n=r5 <- (members(r0) - 0) / 1 fail->75
  0064    | MatchClaimDoneCount claims=r1 count=r5 done->72
  0069    | MatchRefail fail->75
  0072    | Jump 72 -> 76
  0075    | MatchFail
  0076    | MatchWindowExit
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
  0000    | GetConstant 0: boolean
  0002    | PushNumberStringOne
  0003    | PushNumberStringZero
  0004    | CallFunction 2
  0006    | JumpIfFailure 6 -> 27
  0009    | MatchWindowEnter 1 fail->25
  0013    | MatchScrutinee r0
  0015    | MatchCmp r0 == true fail->25
  0022    | Jump 22 -> 26
  0025    | MatchFail
  0026    | MatchWindowExit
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
  0002    | CallFunctionLocal l0
  0004    | JumpIfFailure 4 -> 32
  0007    | MatchWindowEnter 2 fail->30
  0011    | MatchScrutinee r0
  0013    | MatchType r0 string fail->30
  0018    | MatchCast r1 <- num r0 fail->30
  0024    | MatchBind l1 r1
  0027    | Jump 27 -> 31
  0030    | MatchFail
  0031    | MatchWindowExit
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
  0000    | CallFunctionConstant 0: integer
  0002    | JumpIfFailure 2 -> 23
  0005    | MatchWindowEnter 1 fail->21
  0009    | MatchScrutinee r0
  0011    | MatchCmp r0 == 5 fail->21
  0018    | Jump 18 -> 22
  0021    | MatchFail
  0022    | MatchWindowExit
  0023    | End
  ========================================

  $ possum -p '5 -> 2..7' -i '5'
  
  ================2:@main=================
  5 -> 2..7
  ========================================
  0000    | ParseNumberStringChar 5
  0002    | JumpIfFailure 2 -> 37
  0005    | MatchWindowEnter 1 fail->35
  0009    | MatchScrutinee r0
  0011    | MatchType r0 num_or_codepoint fail->35
  0016    | MatchBound r0 lo 2 fail->35
  0024    | MatchBound r0 hi 7 fail->35
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchWindowExit
  0037    | End
  ========================================

  $ possum -p '8 -> (0 + N)' -i '8'
  
  ================2:@main=================
  8 -> (0 + N)
  ========================================
  0000    | PushVar N
  0002    | ParseNumberStringChar 8
  0004    | JumpIfFailure 4 -> 29
  0007    | MatchWindowEnter 2 fail->27
  0011    | MatchScrutinee r0
  0013    | MatchMergeNum r1 r0 - 0 fail->27
  0021    | MatchBind l0 r1
  0024    | Jump 24 -> 28
  0027    | MatchFail
  0028    | MatchWindowExit
  0029    | End
  ========================================

  $ possum -p '8 -> (N + 100)' -i '8'
  
  ================2:@main=================
  8 -> (N + 100)
  ========================================
  0000    | PushVar N
  0002    | ParseNumberStringChar 8
  0004    | JumpIfFailure 4 -> 29
  0007    | MatchWindowEnter 2 fail->27
  0011    | MatchScrutinee r0
  0013    | MatchMergeNum r1 r0 - 100 fail->27
  0021    | MatchBind l0 r1
  0024    | Jump 24 -> 28
  0027    | MatchFail
  0028    | MatchWindowExit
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
  0000    | GetConstant 0: array
  0002    | GetConstant 1: digit
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 67
  0009    | MatchWindowEnter 4 fail->65
  0013    | MatchScrutinee r0
  0015    | MatchType r0 array fail->65
  0020    | MatchCount r0 ==3 fail->65
  0026    | MatchElem r1 r0[0]
  0031    | MatchCmp r1 == 1 fail->65
  0038    | MatchElem r2 r0[1]
  0043    | MatchCmp r2 == 2 fail->65
  0050    | MatchElem r3 r0[2]
  0055    | MatchCmp r3 == 3 fail->65
  0062    | Jump 62 -> 66
  0065    | MatchFail
  0066    | MatchWindowExit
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
  0002    | GetConstant 0: array
  0004    | GetConstant 1: digit
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 41
  0011    | MatchWindowEnter 2 fail->39
  0015    | MatchScrutinee r0
  0017    | MatchType r0 array fail->39
  0022    | MatchCount r0 >=1 fail->39
  0028    | MatchElem r1 r0[0]
  0033    | MatchBind l0 r1
  0036    | Jump 36 -> 40
  0039    | MatchFail
  0040    | MatchWindowExit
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
  0000    | GetConstant 0: array
  0002    | GetConstant 1: digit
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 132
  0009    | MatchWindowEnter 4 fail->130
  0013    | MatchScrutinee r0
  0015    | MatchType r0 array fail->130
  0020    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->130
  0027    | MatchCmp r1 == 5 fail->130
  0034    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->127
  0041    | MatchWindowEnter 2 fail->74
  0045    | MatchSubScrutinee r0 ^r3
  0048    | MatchType r0 array fail->74
  0053    | MatchCount r0 ==1 fail->74
  0059    | MatchElem r1 r0[0]
  0064    | MatchCmp r1 == 1 fail->74
  0071    | Jump 71 -> 78
  0074    | MatchWindowExit
  0075    | MatchRefail fail->130
  0078    | MatchWindowExit
  0079    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->127
  0086    | MatchWindowEnter 2 fail->119
  0090    | MatchSubScrutinee r0 ^r3
  0093    | MatchType r0 array fail->119
  0098    | MatchCount r0 ==1 fail->119
  0104    | MatchElem r1 r0[0]
  0109    | MatchCmp r1 == 1 fail->119
  0116    | Jump 116 -> 123
  0119    | MatchWindowExit
  0120    | MatchRefail fail->130
  0123    | MatchWindowExit
  0124    | JumpBack 124 -> 79
  0127    | Jump 127 -> 131
  0130    | MatchFail
  0131    | MatchWindowExit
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
  0002    | GetConstant 0: array
  0004    | GetConstant 1: digit
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 130
  0011    | MatchWindowEnter 4 fail->128
  0015    | MatchScrutinee r0
  0017    | MatchType r0 array fail->128
  0022    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->128
  0029    | MatchCmp r1 == 5 fail->128
  0036    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->125
  0043    | MatchWindowEnter 2 fail->72
  0047    | MatchSubScrutinee r0 ^r3
  0050    | MatchType r0 array fail->72
  0055    | MatchCount r0 ==1 fail->72
  0061    | MatchElem r1 r0[0]
  0066    | MatchBind l0 r1
  0069    | Jump 69 -> 76
  0072    | MatchWindowExit
  0073    | MatchRefail fail->128
  0076    | MatchWindowExit
  0077    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->125
  0084    | MatchWindowEnter 2 fail->117
  0088    | MatchSubScrutinee r0 ^r3
  0091    | MatchType r0 array fail->117
  0096    | MatchCount r0 ==1 fail->117
  0102    | MatchElem r1 r0[0]
  0107    | MatchCmp r1 == l0 fail->117
  0114    | Jump 114 -> 121
  0117    | MatchWindowExit
  0118    | MatchRefail fail->128
  0121    | MatchWindowExit
  0122    | JumpBack 122 -> 77
  0125    | Jump 125 -> 129
  0128    | MatchFail
  0129    | MatchWindowExit
  0130    | End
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
  0008    | JumpIfFailure 8 -> 130
  0011    | MatchWindowEnter 4 fail->128
  0015    | MatchScrutinee r0
  0017    | MatchType r0 array fail->128
  0022    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->128
  0029    | MatchBind l0 r1
  0032    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->125
  0039    | MatchWindowEnter 2 fail->72
  0043    | MatchSubScrutinee r0 ^r3
  0046    | MatchType r0 array fail->72
  0051    | MatchCount r0 ==1 fail->72
  0057    | MatchElem r1 r0[0]
  0062    | MatchCmp r1 == 1 fail->72
  0069    | Jump 69 -> 76
  0072    | MatchWindowExit
  0073    | MatchRefail fail->128
  0076    | MatchWindowExit
  0077    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->125
  0084    | MatchWindowEnter 2 fail->117
  0088    | MatchSubScrutinee r0 ^r3
  0091    | MatchType r0 array fail->117
  0096    | MatchCount r0 ==1 fail->117
  0102    | MatchElem r1 r0[0]
  0107    | MatchCmp r1 == 1 fail->117
  0114    | Jump 114 -> 121
  0117    | MatchWindowExit
  0118    | MatchRefail fail->128
  0121    | MatchWindowExit
  0122    | JumpBack 122 -> 77
  0125    | Jump 125 -> 129
  0128    | MatchFail
  0129    | MatchWindowExit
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
  0004    | GetConstant 0: array
  0006    | GetConstant 1: digit
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 51
  0013    | MatchWindowEnter 3 fail->49
  0017    | MatchScrutinee r0
  0019    | MatchType r0 array fail->49
  0024    | MatchCount r0 >=2 fail->49
  0030    | MatchElem r1 r0[0]
  0035    | MatchBind l0 r1
  0038    | MatchElem r2 r0[^0]
  0043    | MatchBind l1 r2
  0046    | Jump 46 -> 50
  0049    | MatchFail
  0050    | MatchWindowExit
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
  0002    | GetConstant 0: array
  0004    | GetConstant 1: digit
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 53
  0011    | MatchWindowEnter 3 fail->51
  0015    | MatchScrutinee r0
  0017    | MatchType r0 array fail->51
  0022    | MatchCount r0 ==3 fail->51
  0028    | MatchElem r1 r0[0]
  0033    | MatchCmp r1 == 1 fail->51
  0040    | MatchElem r2 r0[1]
  0045    | MatchBind l0 r2
  0048    | Jump 48 -> 52
  0051    | MatchFail
  0052    | MatchWindowExit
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
  0000    | GetConstant 0: object
  0002    | GetConstant 1: alpha
  0004    | GetConstant 2: digit
  0006    | CallFunction 2
  0008    | JumpIfFailure 8 -> 61
  0011    | MatchWindowEnter 3 fail->59
  0015    | MatchScrutinee r0
  0017    | MatchType r0 object fail->59
  0022    | MatchCount r0 ==2 fail->59
  0028    | MatchKey r1 r0["a"] fail->59
  0035    | MatchCmp r1 == 1 fail->59
  0042    | MatchKey r2 r0["b"] fail->59
  0049    | MatchCmp r2 == 2 fail->59
  0056    | Jump 56 -> 60
  0059    | MatchFail
  0060    | MatchWindowExit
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
  0000    | GetConstant 0: object
  0002    | GetConstant 1: alpha
  0004    | GetConstant 2: digit
  0006    | CallFunction 2
  0008    | JumpIfFailure 8 -> 47
  0011    | MatchWindowEnter 2 fail->45
  0015    | MatchScrutinee r0
  0017    | MatchType r0 object fail->45
  0022    | MatchCount r0 >=1 fail->45
  0028    | MatchKey r1 r0["a"] fail->45
  0035    | MatchCmp r1 == 1 fail->45
  0042    | Jump 42 -> 46
  0045    | MatchFail
  0046    | MatchWindowExit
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
  0000    | GetConstant 0: object
  0002    | GetConstant 1: alpha
  0004    | GetConstant 2: digit
  0006    | CallFunction 2
  0008    | JumpIfFailure 8 -> 72
  0011    | MatchWindowEnter 5 fail->70
  0015    | MatchScrutinee r0
  0017    | MatchClaimSeed r1 <- []
  0021    | MatchType r0 object fail->70
  0026    | MatchCount r0 >=1 fail->70
  0032    | MatchIterInit r4
  0034    | MatchClaimScan key=r2 val=r3 src=r0 cursor=r4 claims=r1 fail->70
  0042    | MatchWindowEnter 1 fail->59
  0046    | MatchSubScrutinee r0 ^r3
  0049    | MatchCmp r0 == 1 fail->59
  0056    | Jump 56 -> 63
  0059    | MatchWindowExit
  0060    | JumpBack 60 -> 34
  0063    | MatchWindowExit
  0064    | MatchClaimAdd r1 r2
  0067    | Jump 67 -> 71
  0070    | MatchFail
  0071    | MatchWindowExit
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
  0002    | GetConstant 0: object
  0004    | GetConstant 1: alpha
  0006    | GetConstant 2: digit
  0008    | CallFunction 2
  0010    | JumpIfFailure 10 -> 45
  0013    | MatchWindowEnter 2 fail->43
  0017    | MatchScrutinee r0
  0019    | MatchType r0 object fail->43
  0024    | MatchCount r0 >=1 fail->43
  0030    | MatchKey r1 r0["a"] fail->43
  0037    | MatchBind l0 r1
  0040    | Jump 40 -> 44
  0043    | MatchFail
  0044    | MatchWindowExit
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
  0002    | GetConstant 0: object
  0004    | GetConstant 1: alpha
  0006    | GetConstant 2: digit
  0008    | CallFunction 2
  0010    | JumpIfFailure 10 -> 45
  0013    | MatchWindowEnter 2 fail->43
  0017    | MatchScrutinee r0
  0019    | MatchType r0 object fail->43
  0024    | MatchCount r0 >=1 fail->43
  0030    | MatchKey r1 r0["a"] fail->43
  0037    | MatchBind l0 r1
  0040    | Jump 40 -> 44
  0043    | MatchFail
  0044    | MatchWindowExit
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
  0002    | GetConstant 0: object
  0004    | GetConstant 1: alpha
  0006    | GetConstant 2: digit
  0008    | CallFunction 2
  0010    | JumpIfFailure 10 -> 52
  0013    | MatchWindowEnter 3 fail->50
  0017    | MatchScrutinee r0
  0019    | MatchType r0 object fail->50
  0024    | MatchCount r0 ==2 fail->50
  0030    | MatchKey r2 r0["a"] fail->50
  0037    | MatchKey r1 r0["b"] fail->50
  0044    | MatchBind l0 r1
  0047    | Jump 47 -> 51
  0050    | MatchFail
  0051    | MatchWindowExit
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
  0002    | GetConstant 0: array
  0004    | GetConstant 1: digit
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 41
  0011    | MatchWindowEnter 2 fail->39
  0015    | MatchScrutinee r0
  0017    | MatchType r0 array fail->39
  0022    | MatchCount r0 >=0 fail->39
  0028    | MatchSlice r1 r0[0..^0]
  0033    | MatchBind l0 r1
  0036    | Jump 36 -> 40
  0039    | MatchFail
  0040    | MatchWindowExit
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
  0002    | GetConstant 0: object
  0004    | GetConstant 1: alpha
  0006    | GetConstant 2: digit
  0008    | CallFunction 2
  0010    | JumpIfFailure 10 -> 37
  0013    | MatchWindowEnter 2 fail->35
  0017    | MatchScrutinee r0
  0019    | MatchType r0 object fail->35
  0024    | MatchObjectRest r1 r0 \ []
  0029    | MatchBind l0 r1
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchWindowExit
  0037    | End
  ========================================

  $ possum -p '"abc" -> "%(S)"' -i 'abc'
  
  ================2:@main=================
  "abc" -> "%(S)"
  ========================================
  0000    | PushVar S
  0002    | CallFunctionConstant 0: "abc"
  0004    | JumpIfFailure 4 -> 37
  0007    | MatchWindowEnter 2 fail->35
  0011    | MatchScrutinee r0
  0013    | MatchType r0 string fail->35
  0018    | MatchCount r0 >=0 fail->35
  0024    | MatchSlice r1 r0[0..^0]
  0029    | MatchBind l0 r1
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchWindowExit
  0037    | End
  ========================================

  $ possum -p '"null" -> "%(null)"' -i 'null'
  
  ================2:@main=================
  "null" -> "%(null)"
  ========================================
  0000    | CallFunctionConstant 0: "null"
  0002    | JumpIfFailure 2 -> 41
  0005    | MatchWindowEnter 3 fail->39
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->39
  0016    | MatchSpanInit r0 front=r1 end=r2
  0020    | MatchStrLit r0 cursor=r1 opp=r2 front "null" fail->39
  0029    | MatchCmp r1 == r2 fail->39
  0036    | Jump 36 -> 40
  0039    | MatchFail
  0040    | MatchWindowExit
  0041    | End
  ========================================

  $ possum -p '"null" -> "%(null + N)" $ N' -i 'null'
  
  ================2:@main=================
  "null" -> "%(null + N)" $ N
  ========================================
  0000    | PushVar N
  0002    | CallFunctionConstant 0: "null"
  0004    | JumpIfFailure 4 -> 37
  0007    | MatchWindowEnter 2 fail->35
  0011    | MatchScrutinee r0
  0013    | MatchType r0 string fail->35
  0018    | MatchCount r0 >=0 fail->35
  0024    | MatchSlice r1 r0[0..^0]
  0029    | MatchBind l0 r1
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchWindowExit
  0037    | TakeRight 37 -> 42
  0040    | GetLocalMove l0
  0042    | End
  ========================================

  $ possum -p '"true" -> "%(true + B)" $ B' -i 'true'
  
  ================2:@main=================
  "true" -> "%(true + B)" $ B
  ========================================
  0000    | PushVar B
  0002    | CallFunctionConstant 0: "true"
  0004    | JumpIfFailure 4 -> 39
  0007    | MatchWindowEnter 3 fail->37
  0011    | MatchScrutinee r0
  0013    | MatchType r0 string fail->37
  0018    | MatchCast r1 <- bool r0 fail->37
  0024    | MatchMergeBool r2 r1 claim true fail->37
  0031    | MatchBind l0 r2
  0034    | Jump 34 -> 38
  0037    | MatchFail
  0038    | MatchWindowExit
  0039    | TakeRight 39 -> 44
  0042    | GetLocalMove l0
  0044    | End
  ========================================

  $ possum -p '"123" -> "%(0 + N)"' -i '123'
  
  ================2:@main=================
  "123" -> "%(0 + N)"
  ========================================
  0000    | PushVar N
  0002    | CallFunctionConstant 0: "123"
  0004    | JumpIfFailure 4 -> 32
  0007    | MatchWindowEnter 2 fail->30
  0011    | MatchScrutinee r0
  0013    | MatchType r0 string fail->30
  0018    | MatchCast r1 <- num r0 fail->30
  0024    | MatchBind l0 r1
  0027    | Jump 27 -> 31
  0030    | MatchFail
  0031    | MatchWindowExit
  0032    | End
  ========================================

  $ possum -p '"123" -> "%(N + 1)"' -i '123'
  
  ================2:@main=================
  "123" -> "%(N + 1)"
  ========================================
  0000    | PushVar N
  0002    | CallFunctionConstant 0: "123"
  0004    | JumpIfFailure 4 -> 40
  0007    | MatchWindowEnter 3 fail->38
  0011    | MatchScrutinee r0
  0013    | MatchType r0 string fail->38
  0018    | MatchCast r1 <- num r0 fail->38
  0024    | MatchMergeNum r2 r1 - 1 fail->38
  0032    | MatchBind l0 r2
  0035    | Jump 35 -> 39
  0038    | MatchFail
  0039    | MatchWindowExit
  0040    | End
  ========================================

  $ possum -p '"[1,2,3]" -> "%([...A])"' -i '[1,2,3]'
  
  ================2:@main=================
  "[1,2,3]" -> "%([...A])"
  ========================================
  0000    | PushVar A
  0002    | CallFunctionConstant 0: "[1,2,3]"
  0004    | JumpIfFailure 4 -> 63
  0007    | MatchWindowEnter 2 fail->61
  0011    | MatchScrutinee r0
  0013    | MatchType r0 string fail->61
  0018    | MatchCast r1 <- json r0 fail->61
  0024    | MatchWindowEnter 2 fail->53
  0028    | MatchSubScrutinee r0 ^r1
  0031    | MatchType r0 array fail->53
  0036    | MatchCount r0 >=0 fail->53
  0042    | MatchSlice r1 r0[0..^0]
  0047    | MatchBind l0 r1
  0050    | Jump 50 -> 57
  0053    | MatchWindowExit
  0054    | MatchRefail fail->61
  0057    | MatchWindowExit
  0058    | Jump 58 -> 62
  0061    | MatchFail
  0062    | MatchWindowExit
  0063    | End
  ========================================

  $ possum -p '`{"a": 1, "b": 2}` -> "%({..._})"' -i '{"a": 1, "b": 2}'
  
  ================2:@main=================
  `{"a": 1, "b": 2}` -> "%({..._})"
  ========================================
  0000    | CallFunctionConstant 0: "{"a": 1, "b": 2}"
  0002    | JumpIfFailure 2 -> 47
  0005    | MatchWindowEnter 2 fail->45
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->45
  0016    | MatchCast r1 <- json r0 fail->45
  0022    | MatchWindowEnter 1 fail->37
  0026    | MatchSubScrutinee r0 ^r1
  0029    | MatchType r0 object fail->37
  0034    | Jump 34 -> 41
  0037    | MatchWindowExit
  0038    | MatchRefail fail->45
  0041    | MatchWindowExit
  0042    | Jump 42 -> 46
  0045    | MatchFail
  0046    | MatchWindowExit
  0047    | End
  ========================================

  $ possum -p '"abcabcabc" -> "%( `abc` * N)" $ N' -i 'abcabcabc'
  
  ================2:@main=================
  "abcabcabc" -> "%( `abc` * N)" $ N
  ========================================
  0000    | PushVar N
  0002    | CallFunctionConstant 0: "abcabcabc"
  0004    | JumpIfFailure 4 -> 48
  0007    | MatchWindowEnter 1 fail->46
  0011    | MatchScrutinee r0
  0013    | MatchType r0 string fail->46
  0018    | MatchWindowEnter 2 fail->38
  0022    | MatchSubScrutinee r0 ^r0
  0025    | PushString "abc"
  0027    | MatchRepeatValue r0 r1 fail->38
  0032    | MatchBind l0 r1
  0035    | Jump 35 -> 42
  0038    | MatchWindowExit
  0039    | MatchRefail fail->46
  0042    | MatchWindowExit
  0043    | Jump 43 -> 47
  0046    | MatchFail
  0047    | MatchWindowExit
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
  0002    | CallFunctionConstant 0: "pre_ababab_end"
  0004    | JumpIfFailure 4 -> 75
  0007    | MatchWindowEnter 4 fail->73
  0011    | MatchScrutinee r0
  0013    | MatchType r0 string fail->73
  0018    | MatchSpanInit r0 front=r1 end=r2
  0022    | MatchStrLit r0 cursor=r1 opp=r2 front "pre_" fail->73
  0031    | MatchStrLit r0 cursor=r2 opp=r1 back "_end" fail->73
  0040    | MatchSpanRest r3 r0[r1..r2]
  0045    | MatchWindowEnter 2 fail->65
  0049    | MatchSubScrutinee r0 ^r3
  0052    | PushString "ab"
  0054    | MatchRepeatValue r0 r1 fail->65
  0059    | MatchBind l0 r1
  0062    | Jump 62 -> 69
  0065    | MatchWindowExit
  0066    | MatchRefail fail->73
  0069    | MatchWindowExit
  0070    | Jump 70 -> 74
  0073    | MatchFail
  0074    | MatchWindowExit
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
  0002    | PushEmptyString
  0003    | JumpIfFailure 3 -> 26
  0006    | MatchWindowEnter 2 fail->24
  0010    | MatchScrutinee r0
  0012    | PushEmptyString
  0013    | MatchRepeatValue r0 r1 fail->24
  0018    | MatchBind l0 r1
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchWindowExit
  0026    | End
  ========================================

  $ possum -p '"" -> "%(`` * N)"' -i ''
  
  ================2:@main=================
  "" -> "%(`` * N)"
  ========================================
  0000    | PushVar N
  0002    | PushEmptyString
  0003    | JumpIfFailure 3 -> 46
  0006    | MatchWindowEnter 1 fail->44
  0010    | MatchScrutinee r0
  0012    | MatchType r0 string fail->44
  0017    | MatchWindowEnter 2 fail->36
  0021    | MatchSubScrutinee r0 ^r0
  0024    | PushEmptyString
  0025    | MatchRepeatValue r0 r1 fail->36
  0030    | MatchBind l0 r1
  0033    | Jump 33 -> 40
  0036    | MatchWindowExit
  0037    | MatchRefail fail->44
  0040    | MatchWindowExit
  0041    | Jump 41 -> 45
  0044    | MatchFail
  0045    | MatchWindowExit
  0046    | End
  ========================================

  $ possum -p '"" $ 0 -> (0 * N)' -i ''
  
  ================2:@main=================
  "" $ 0 -> (0 * N)
  ========================================
  0000    | PushVar N
  0002    | PushInteger 0
  0004    | JumpIfFailure 4 -> 28
  0007    | MatchWindowEnter 2 fail->26
  0011    | MatchScrutinee r0
  0013    | PushInteger 0
  0015    | MatchRepeatValue r0 r1 fail->26
  0020    | MatchBind l0 r1
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchWindowExit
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
  0002    | GetConstant 0: const
  0004    | PushTrue
  0005    | CallFunction 1
  0007    | JumpIfFailure 7 -> 30
  0010    | MatchWindowEnter 2 fail->28
  0014    | MatchScrutinee r0
  0016    | PushTrue
  0017    | MatchRepeatValue r0 r1 fail->28
  0022    | MatchBind l0 r1
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchWindowExit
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
  0002    | GetConstant 0: const
  0004    | PushFalse
  0005    | CallFunction 1
  0007    | JumpIfFailure 7 -> 30
  0010    | MatchWindowEnter 2 fail->28
  0014    | MatchScrutinee r0
  0016    | PushFalse
  0017    | MatchRepeatValue r0 r1 fail->28
  0022    | MatchBind l0 r1
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchWindowExit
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
  0000    | ParseNumberStringChar 6
  0002    | JumpIfFailure 2 -> 26
  0005    | MatchWindowEnter 1 fail->24
  0009    | MatchScrutinee r0
  0011    | GetConstant 0: Double
  0013    | PushInteger 3
  0015    | CallFunction 1
  0017    | MatchEval r0 fail->24
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchWindowExit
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
  0000    | ParseNumberStringChar 6
  0002    | JumpIfFailure 2 -> 26
  0005    | MatchWindowEnter 1 fail->24
  0009    | MatchScrutinee r0
  0011    | GetConstant 0: _Inc
  0013    | PushInteger 5
  0015    | CallFunction 1
  0017    | MatchEval r0 fail->24
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchWindowExit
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
  0000    | PushInteger 4
  0002    | JumpIfFailure 2 -> 28
  0005    | MatchWindowEnter 1 fail->26
  0009    | MatchScrutinee r0
  0011    | GetConstant 0: Double
  0013    | GetConstant 1: Inc
  0015    | PushInteger 1
  0017    | CallFunction 2
  0019    | MatchEval r0 fail->26
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchWindowExit
  0028    | End
  ========================================

  $ possum -p '"-3" -> "%(-(1..5))"' -i '-3'
  
  ================2:@main=================
  "-3" -> "%(-(1..5))"
  ========================================
  0000    | CallFunctionConstant 0: "-3"
  0002    | JumpIfFailure 2 -> 48
  0005    | MatchWindowEnter 2 fail->46
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->46
  0016    | MatchCast r1 <- num r0 fail->46
  0022    | MatchType r1 num_or_codepoint fail->46
  0027    | MatchBound r1 lo -5 fail->46
  0035    | MatchBound r1 hi -1 fail->46
  0043    | Jump 43 -> 47
  0046    | MatchFail
  0047    | MatchWindowExit
  0048    | End
  ========================================

  $ possum -p '"a-3" -> "a%(-(1..5))"' -i 'a-3'
  
  ================2:@main=================
  "a-3" -> "a%(-(1..5))"
  ========================================
  0000    | CallFunctionConstant 0: "a-3"
  0002    | JumpIfFailure 2 -> 66
  0005    | MatchWindowEnter 4 fail->64
  0009    | MatchScrutinee r0
  0011    | MatchType r0 string fail->64
  0016    | MatchSpanInit r0 front=r1 end=r2
  0020    | MatchStrLit r0 cursor=r1 opp=r2 front "a" fail->64
  0029    | MatchSpanRest r3 r0[r1..r2]
  0034    | MatchCast r3 <- num r3 fail->64
  0040    | MatchType r3 num_or_codepoint fail->64
  0045    | MatchBound r3 lo -5 fail->64
  0053    | MatchBound r3 hi -1 fail->64
  0061    | Jump 61 -> 65
  0064    | MatchFail
  0065    | MatchWindowExit
  0066    | End
  ========================================

  $ possum -p '-4 -> (2 * -(1..5))' -i '-4'
  
  ================2:@main=================
  -4 -> (2 * -(1..5))
  ========================================
  0000    | CallFunctionConstant 0: -4
  0002    | JumpIfFailure 2 -> 44
  0005    | MatchWindowEnter 2 fail->42
  0009    | MatchScrutinee r0
  0011    | PushInteger 2
  0013    | MatchRepeatValue r0 r1 fail->42
  0018    | MatchType r1 num_or_codepoint fail->42
  0023    | MatchBound r1 lo -5 fail->42
  0031    | MatchBound r1 hi -1 fail->42
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchWindowExit
  0044    | End
  ========================================

  $ possum -p '"aa" -> ("a" * -(1..2))' -i 'aa'
  
  ================2:@main=================
  "aa" -> ("a" * -(1..2))
  ========================================
  0000    | CallFunctionConstant 0: "aa"
  0002    | JumpIfFailure 2 -> 44
  0005    | MatchWindowEnter 2 fail->42
  0009    | MatchScrutinee r0
  0011    | PushString "a"
  0013    | MatchRepeatValue r0 r1 fail->42
  0018    | MatchType r1 num_or_codepoint fail->42
  0023    | MatchBound r1 lo -2 fail->42
  0031    | MatchBound r1 hi -1 fail->42
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchWindowExit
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
  0002    | GetConstant 0: [1, 2]
  0004    | JumpIfFailure 4 -> 52
  0007    | MatchWindowEnter 3 fail->50
  0011    | MatchScrutinee r0
  0013    | MatchType r0 array fail->50
  0018    | MatchCount r0 ==2 fail->50
  0024    | MatchElem r1 r0[0]
  0029    | MatchBind l0 r1
  0032    | MatchElem r2 r0[1]
  0037    | GetConstant 1: Inc
  0039    | GetLocalMove l0
  0041    | CallFunction 1
  0043    | MatchEval r2 fail->50
  0047    | Jump 47 -> 51
  0050    | MatchFail
  0051    | MatchWindowExit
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
  0002    | GetConstant 0: [2, 1]
  0004    | JumpIfFailure 4 -> 52
  0007    | MatchWindowEnter 3 fail->50
  0011    | MatchScrutinee r0
  0013    | MatchType r0 array fail->50
  0018    | MatchCount r0 ==2 fail->50
  0024    | MatchElem r2 r0[1]
  0029    | MatchBind l0 r2
  0032    | MatchElem r1 r0[0]
  0037    | GetConstant 1: Inc
  0039    | GetLocalMove l0
  0041    | CallFunction 1
  0043    | MatchEval r1 fail->50
  0047    | Jump 47 -> 51
  0050    | MatchFail
  0051    | MatchWindowExit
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
  0000    | ParseNumberStringChar 3
  0002    | JumpIfFailure 2 -> 30
  0005    | MatchWindowEnter 1 fail->28
  0009    | MatchScrutinee r0
  0011    | GetConstant 0: Inc
  0013    | GetConstant 0: Inc
  0015    | PushInteger 1
  0017    | CallFunction 1
  0019    | CallFunction 1
  0021    | MatchEval r0 fail->28
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchWindowExit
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
  0002    | GetConstant 0: [1, 3]
  0004    | JumpIfFailure 4 -> 58
  0007    | MatchWindowEnter 3 fail->56
  0011    | MatchScrutinee r0
  0013    | MatchType r0 array fail->56
  0018    | MatchCount r0 ==2 fail->56
  0024    | MatchElem r1 r0[0]
  0029    | MatchBind l0 r1
  0032    | MatchElem r2 r0[1]
  0037    | GetConstant 1: Inc
  0039    | GetLocalMove l0
  0041    | JumpIfFailure 41 -> 47
  0044    | PushInteger 1
  0046    | Merge
  0047    | CallFunction 1
  0049    | MatchEval r2 fail->56
  0053    | Jump 53 -> 57
  0056    | MatchFail
  0057    | MatchWindowExit
  0058    | End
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
  0014    | JumpIfFailure 14 -> 101
  0017    | MatchWindowEnter 5 fail->99
  0021    | MatchScrutinee r0
  0023    | MatchClaimSeed r1 <- []
  0027    | MatchType r0 object fail->99
  0032    | MatchCount r0 ==1 fail->99
  0038    | MatchIterInit r4
  0040    | MatchClaimScan key=r2 val=r3 src=r0 cursor=r4 claims=r1 fail->99
  0048    | MatchBind l0 r2
  0051    | MatchWindowEnter 3 fail->88
  0055    | MatchSubScrutinee r0 ^r3
  0058    | MatchType r0 array fail->88
  0063    | MatchCount r0 ==2 fail->88
  0069    | MatchElem r1 r0[0]
  0074    | MatchBind l1 r1
  0077    | MatchElem r2 r0[1]
  0082    | MatchBind l2 r2
  0085    | Jump 85 -> 92
  0088    | MatchWindowExit
  0089    | JumpBack 89 -> 40
  0092    | MatchWindowExit
  0093    | MatchClaimAdd r1 r2
  0096    | Jump 96 -> 100
  0099    | MatchFail
  0100    | MatchWindowExit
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
  0000    | GetConstant 0: [1, -2, 3]
  0002    | JumpIfFailure 2 -> 67
  0005    | MatchWindowEnter 4 fail->65
  0009    | MatchScrutinee r0
  0011    | MatchType r0 array fail->65
  0016    | MatchCount r0 ==3 fail->65
  0022    | MatchElem r1 r0[0]
  0027    | MatchCmp r1 == 1 fail->65
  0034    | MatchElem r2 r0[1]
  0039    | GetConstant 2: Inc
  0041    | PushInteger 1
  0043    | CallFunction 1
  0045    | NegateNumber
  0046    | MatchEval r2 fail->65
  0050    | MatchElem r3 r0[2]
  0055    | MatchCmp r3 == 3 fail->65
  0062    | Jump 62 -> 66
  0065    | MatchFail
  0066    | MatchWindowExit
  0067    | End
  ========================================

  $ possum -p 'Check(Y) = [1, -2, 3] -> [1, -Y, 3] ; "" $ Check(2)' -i ''
  
  ================2:Check=================
  Check(Y) = [1, -2, 3] -> [1, -Y, 3]
  ========================================
  0000    | GetConstant 0: [1, -2, 3]
  0002    | JumpIfFailure 2 -> 63
  0005    | MatchWindowEnter 4 fail->61
  0009    | MatchScrutinee r0
  0011    | MatchType r0 array fail->61
  0016    | MatchCount r0 ==3 fail->61
  0022    | MatchElem r1 r0[0]
  0027    | MatchCmp r1 == 1 fail->61
  0034    | MatchElem r2 r0[1]
  0039    | GetLocalMove l0
  0041    | NegateNumber
  0042    | MatchEval r2 fail->61
  0046    | MatchElem r3 r0[2]
  0051    | MatchCmp r3 == 3 fail->61
  0058    | Jump 58 -> 62
  0061    | MatchFail
  0062    | MatchWindowExit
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
  0000    | GetConstant 1: [1, 1]
  0002    | JumpIfFailure 2 -> 30
  0005    | MatchWindowEnter 2 fail->28
  0009    | MatchScrutinee r0
  0011    | CallFunctionConstant 2: F
  0013    | MatchRepeatValue r0 r1 fail->28
  0018    | MatchCmp r1 == 2 fail->28
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchWindowExit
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
  0006    | PushString "pt"
  0008    | JumpIfFailure 8 -> 13
  0011    | BindLocal l0
  0013    | TakeRight 13 -> 124
  0016    | GetConstant 0: const
  0018    | GetConstantMutable 1: {"a": 1, _1_}
  0020    | PushString "pt"
  0022    | GetConstant 2: [3, 4]
  0024    | InsertKeyVal 1
  0026    | CallFunction 1
  0028    | JumpIfFailure 28 -> 111
  0031    | MatchWindowEnter 4 fail->109
  0035    | MatchScrutinee r0
  0037    | MatchClaimSeed r1 <- []
  0041    | MatchType r0 object fail->109
  0046    | MatchCount r0 >=1 fail->109
  0052    | GetLocalMove l0
  0054    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->109
  0061    | MatchWindowEnter 3 fail->98
  0065    | MatchSubScrutinee r0 ^r3
  0068    | MatchType r0 array fail->98
  0073    | MatchCount r0 ==2 fail->98
  0079    | MatchElem r1 r0[0]
  0084    | MatchBind l1 r1
  0087    | MatchElem r2 r0[1]
  0092    | MatchBind l2 r2
  0095    | Jump 95 -> 102
  0098    | MatchWindowExit
  0099    | MatchRefail fail->109
  0102    | MatchWindowExit
  0103    | MatchClaimAdd r1 r2
  0106    | Jump 106 -> 110
  0109    | MatchFail
  0110    | MatchWindowExit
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
  0004    | PushString "pt"
  0006    | JumpIfFailure 6 -> 11
  0009    | BindLocal l0
  0011    | TakeRight 11 -> 108
  0014    | GetConstant 0: const
  0016    | GetConstantMutable 1: {_0_}
  0018    | PushString "pt"
  0020    | GetConstant 2: {"x": 9}
  0022    | InsertKeyVal 0
  0024    | CallFunction 1
  0026    | JumpIfFailure 26 -> 103
  0029    | MatchWindowEnter 4 fail->101
  0033    | MatchScrutinee r0
  0035    | MatchClaimSeed r1 <- []
  0039    | MatchType r0 object fail->101
  0044    | MatchCount r0 >=1 fail->101
  0050    | GetLocalMove l0
  0052    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->101
  0059    | MatchWindowEnter 2 fail->90
  0063    | MatchSubScrutinee r0 ^r3
  0066    | MatchType r0 object fail->90
  0071    | MatchCount r0 ==1 fail->90
  0077    | MatchKey r1 r0["x"] fail->90
  0084    | MatchBind l1 r1
  0087    | Jump 87 -> 94
  0090    | MatchWindowExit
  0091    | MatchRefail fail->101
  0094    | MatchWindowExit
  0095    | MatchClaimAdd r1 r2
  0098    | Jump 98 -> 102
  0101    | MatchFail
  0102    | MatchWindowExit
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
  0006    | PushString "a"
  0008    | JumpIfFailure 8 -> 13
  0011    | BindLocal l0
  0013    | TakeRight 13 -> 110
  0016    | GetConstant 0: const
  0018    | GetConstant 1: {"a": 5}
  0020    | CallFunction 1
  0022    | JumpIfFailure 22 -> 105
  0025    | MatchWindowEnter 4 fail->103
  0029    | MatchScrutinee r0
  0031    | MatchClaimSeed r1 <- []
  0035    | MatchType r0 object fail->103
  0040    | MatchCount r0 ==1 fail->103
  0046    | GetLocalMove l0
  0048    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->103
  0055    | MatchWindowEnter 3 fail->92
  0059    | MatchSubScrutinee r0 ^r3
  0062    | MatchType r0 array fail->92
  0067    | MatchCount r0 ==2 fail->92
  0073    | MatchElem r1 r0[0]
  0078    | MatchBind l1 r1
  0081    | MatchElem r2 r0[1]
  0086    | MatchBind l2 r2
  0089    | Jump 89 -> 96
  0092    | MatchWindowExit
  0093    | MatchRefail fail->103
  0096    | MatchWindowExit
  0097    | MatchClaimAdd r1 r2
  0100    | Jump 100 -> 104
  0103    | MatchFail
  0104    | MatchWindowExit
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
  0002    | GetConstant 0: {"email": 5, "other": 9}
  0004    | JumpIfFailure 4 -> 56
  0007    | MatchWindowEnter 4 fail->54
  0011    | MatchScrutinee r0
  0013    | MatchClaimSeed r1 <- []
  0017    | MatchType r0 object fail->54
  0022    | MatchCount r0 >=1 fail->54
  0028    | CallFunctionConstant 2: Field
  0030    | MatchClaimKey key=r2 val=r3 src=r0 claims=r1 fail->54
  0037    | MatchWindowEnter 1 fail->47
  0041    | MatchSubScrutinee r0 ^r3
  0044    | MatchBind l0 r0
  0047    | MatchWindowExit
  0048    | MatchClaimAdd r1 r2
  0051    | Jump 51 -> 55
  0054    | MatchFail
  0055    | MatchWindowExit
  0056    | TakeRight 56 -> 61
  0059    | GetLocalMove l0
  0061    | End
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
  0002    | JumpIfFailure 2 -> 44
  0005    | MatchWindowEnter 2 fail->42
  0009    | MatchScrutinee r0
  0011    | GetConstant 1: I
  0013    | GetConstant 2: [1]
  0015    | CallFunction 1
  0017    | MatchRepeatValue r0 r1 fail->42
  0022    | GetConstant 1: I
  0024    | PushInteger 3
  0026    | CallFunction 1
  0028    | GetConstant 1: I
  0030    | PushInteger 2
  0032    | CallFunction 1
  0034    | RepeatValue
  0035    | MatchEval r1 fail->42
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchWindowExit
  0044    | End
  ========================================

  $ possum -p '"" $ [1,1,1,1,1,1] -> ((([1] * 2) * N) * 3) $ N' -i ''
  
  ================2:@main=================
  "" $ [1,1,1,1,1,1] -> ((([1] * 2) * N) * 3) $ N
  ========================================
  0000    | PushVar N
  0002    | GetConstant 0: [1, 1, 1, 1, 1, 1]
  0004    | JumpIfFailure 4 -> 136
  0007    | MatchWindowEnter 4 fail->134
  0011    | MatchScrutinee r0
  0013    | MatchType r0 array fail->134
  0018    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->134
  0025    | PushInteger 3
  0027    | PushInteger 2
  0029    | RepeatValue
  0030    | MatchDivideEval r1 <- r1 / <pop> fail->134
  0035    | MatchBind l0 r1
  0038    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->131
  0045    | MatchWindowEnter 2 fail->78
  0049    | MatchSubScrutinee r0 ^r3
  0052    | MatchType r0 array fail->78
  0057    | MatchCount r0 ==1 fail->78
  0063    | MatchElem r1 r0[0]
  0068    | MatchCmp r1 == 1 fail->78
  0075    | Jump 75 -> 82
  0078    | MatchWindowExit
  0079    | MatchRefail fail->134
  0082    | MatchWindowExit
  0083    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->131
  0090    | MatchWindowEnter 2 fail->123
  0094    | MatchSubScrutinee r0 ^r3
  0097    | MatchType r0 array fail->123
  0102    | MatchCount r0 ==1 fail->123
  0108    | MatchElem r1 r0[0]
  0113    | MatchCmp r1 == 1 fail->123
  0120    | Jump 120 -> 127
  0123    | MatchWindowExit
  0124    | MatchRefail fail->134
  0127    | MatchWindowExit
  0128    | JumpBack 128 -> 83
  0131    | Jump 131 -> 135
  0134    | MatchFail
  0135    | MatchWindowExit
  0136    | TakeRight 136 -> 141
  0139    | GetLocalMove l0
  0141    | End
  ========================================

  $ possum -p '"" $ [1,1,1,1,1,1] -> ([1] * (2 * N)) $ N' -i ''
  
  ================2:@main=================
  "" $ [1,1,1,1,1,1] -> ([1] * (2 * N)) $ N
  ========================================
  0000    | PushVar N
  0002    | GetConstant 0: [1, 1, 1, 1, 1, 1]
  0004    | JumpIfFailure 4 -> 133
  0007    | MatchWindowEnter 4 fail->131
  0011    | MatchScrutinee r0
  0013    | MatchType r0 array fail->131
  0018    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->131
  0025    | PushInteger 2
  0027    | MatchDivideEval r1 <- r1 / <pop> fail->131
  0032    | MatchBind l0 r1
  0035    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->128
  0042    | MatchWindowEnter 2 fail->75
  0046    | MatchSubScrutinee r0 ^r3
  0049    | MatchType r0 array fail->75
  0054    | MatchCount r0 ==1 fail->75
  0060    | MatchElem r1 r0[0]
  0065    | MatchCmp r1 == 1 fail->75
  0072    | Jump 72 -> 79
  0075    | MatchWindowExit
  0076    | MatchRefail fail->131
  0079    | MatchWindowExit
  0080    | MatchRepeatNext r0 base=r2+1 chunk=r3 done->128
  0087    | MatchWindowEnter 2 fail->120
  0091    | MatchSubScrutinee r0 ^r3
  0094    | MatchType r0 array fail->120
  0099    | MatchCount r0 ==1 fail->120
  0105    | MatchElem r1 r0[0]
  0110    | MatchCmp r1 == 1 fail->120
  0117    | Jump 117 -> 124
  0120    | MatchWindowExit
  0121    | MatchRefail fail->131
  0124    | MatchWindowExit
  0125    | JumpBack 125 -> 80
  0128    | Jump 128 -> 132
  0131    | MatchFail
  0132    | MatchWindowExit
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
  0002    | GetConstant 0: array
  0004    | GetConstant 1: digit
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 54
  0011    | MatchWindowEnter 2 fail->52
  0015    | MatchScrutinee r0
  0017    | GetConstant 2: I
  0019    | GetConstant 3: [1]
  0021    | CallFunction 1
  0023    | MatchRepeatValue r0 r1 fail->52
  0028    | GetConstant 2: I
  0030    | PushInteger 3
  0032    | CallFunction 1
  0034    | GetConstant 2: I
  0036    | PushInteger 2
  0038    | CallFunction 1
  0040    | RepeatValue
  0041    | MatchDivideEval r1 <- r1 / <pop> fail->52
  0046    | MatchBind l0 r1
  0049    | Jump 49 -> 53
  0052    | MatchFail
  0053    | MatchWindowExit
  0054    | TakeRight 54 -> 59
  0057    | GetLocalMove l0
  0059    | End
  ========================================

  $ possum -p '("" $ "aaaaaa") -> (("a" * 2..3) * N) $ N' -i ''
  
  ================2:@main=================
  ("" $ "aaaaaa") -> (("a" * 2..3) * N) $ N
  ========================================
  0000    | PushVar N
  0002    | PushString "aaaaaa"
  0004    | JumpIfFailure 4 -> 39
  0007    | MatchWindowEnter 2 fail->37
  0011    | MatchScrutinee r0
  0013    | PushString "a"
  0015    | MatchRepeatValue r0 r1 fail->37
  0020    | MatchRepeatRangeDivide r1 r1 2..3 fail->37
  0031    | MatchBind l0 r1
  0034    | Jump 34 -> 38
  0037    | MatchFail
  0038    | MatchWindowExit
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
  0000    | GetConstant 0: [1, 1]
  0002    | JumpIfFailure 2 -> 34
  0005    | MatchWindowEnter 2 fail->32
  0009    | MatchScrutinee r0
  0011    | GetConstant 1: I
  0013    | GetConstant 2: [1]
  0015    | CallFunction 1
  0017    | MatchRepeatValue r0 r1 fail->32
  0022    | MatchCmp r1 == 2 fail->32
  0029    | Jump 29 -> 33
  0032    | MatchFail
  0033    | MatchWindowExit
  0034    | End
  ========================================

  $ possum -p '("" $ "aaa") -> ("a" * 2..3)' -i ''
  
  ================2:@main=================
  ("" $ "aaa") -> ("a" * 2..3)
  ========================================
  0000    | PushString "aaa"
  0002    | JumpIfFailure 2 -> 44
  0005    | MatchWindowEnter 2 fail->42
  0009    | MatchScrutinee r0
  0011    | PushString "a"
  0013    | MatchRepeatValue r0 r1 fail->42
  0018    | MatchType r1 num_or_codepoint fail->42
  0023    | MatchBound r1 lo 2 fail->42
  0031    | MatchBound r1 hi 3 fail->42
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchWindowExit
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
  0004    | GetConstant 0: const
  0006    | GetConstantMutable 1: [_, _]
  0008    | GetConstant 2: [1, 2, 3]
  0010    | InsertAtIndex 0
  0012    | GetConstant 3: [3]
  0014    | InsertAtIndex 1
  0016    | CallFunction 1
  0018    | JumpIfFailure 18 -> 98
  0021    | MatchWindowEnter 7 fail->96
  0025    | MatchScrutinee r0
  0027    | MatchType r0 array fail->96
  0032    | MatchCount r0 ==2 fail->96
  0038    | MatchElem r2 r0[1]
  0043    | MatchType r2 array fail->96
  0048    | MatchCount r2 >=0 fail->96
  0054    | MatchSlice r3 r2[0..^0]
  0059    | MatchBind l1 r3
  0062    | MatchElem r1 r0[0]
  0067    | MatchType r1 array fail->96
  0072    | MatchSpanInit r1 front=r4 end=r5
  0076    | GetLocal l1
  0078    | MatchSpanVal r1 cursor=r5 opp=r4 back fail->96
  0085    | MatchSpanRest r6 r1[r4..r5]
  0090    | MatchBind l0 r6
  0093    | Jump 93 -> 97
  0096    | MatchFail
  0097    | MatchWindowExit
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
  0004    | GetConstant 0: const
  0006    | GetConstantMutable 1: [_, _]
  0008    | GetConstant 2: [1, 2, 3]
  0010    | InsertAtIndex 0
  0012    | GetConstant 3: [3]
  0014    | InsertAtIndex 1
  0016    | CallFunction 1
  0018    | JumpIfFailure 18 -> 145
  0021    | MatchWindowEnter 8 fail->143
  0025    | MatchScrutinee r0
  0027    | MatchType r0 array fail->143
  0032    | MatchCount r0 ==2 fail->143
  0038    | MatchElem r2 r0[1]
  0043    | MatchType r2 array fail->143
  0048    | MatchCount r2 >=0 fail->143
  0054    | MatchSlice r3 r2[0..^0]
  0059    | MatchBind l1 r3
  0062    | MatchElem r1 r0[0]
  0067    | MatchType r1 array fail->143
  0072    | MatchSpanInit r1 front=r4 end=r5
  0076    | MatchSpanChunk r6 r1[1]@cursor=r4 opp=r5 front fail->143
  0085    | MatchWindowEnter 2 fail->118
  0089    | MatchSubScrutinee r0 ^r6
  0092    | MatchType r0 array fail->118
  0097    | MatchCount r0 ==1 fail->118
  0103    | MatchElem r1 r0[0]
  0108    | MatchCmp r1 == 1 fail->118
  0115    | Jump 115 -> 122
  0118    | MatchWindowExit
  0119    | MatchRefail fail->143
  0122    | MatchWindowExit
  0123    | GetLocal l1
  0125    | MatchSpanVal r1 cursor=r5 opp=r4 back fail->143
  0132    | MatchSpanRest r7 r1[r4..r5]
  0137    | MatchBind l0 r7
  0140    | Jump 140 -> 144
  0143    | MatchFail
  0144    | MatchWindowExit
  0145    | TakeRight 145 -> 158
  0148    | GetConstantMutable 5: [_, _]
  0150    | GetLocalMove l0
  0152    | InsertAtIndex 0
  0154    | GetLocalMove l1
  0156    | InsertAtIndex 1
  0158    | End
  ========================================
