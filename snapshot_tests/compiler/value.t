  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum -p '"" $ [1, 2, [1+1+1]]' -i ''
  
  ================2:@main=================
  "" $ [1, 2, [1+1+1]]
  ========================================
  0000    | GetConstantMutable 0: [1, 2, _]
  0002    | GetConstant 1: [3]
  0004    | InsertAtIndex 2
  0006    | End
  ========================================

  $ possum -p '1 -> A $ A' -i ''
  
  ================2:@main=================
  1 -> A $ A
  ========================================
  0000    | PushUnderscoreVar
  0001    | ParseNumberStringChar 1
  0003    | JumpIfFailure 3 -> 8
  0006    | BindLocal l0
  0008    | TakeRight 8 -> 13
  0011    | GetLocalMove l0
  0013    | End
  ========================================

  $ possum -p '1 -> A $ [A]' -i ''
  
  ================2:@main=================
  1 -> A $ [A]
  ========================================
  0000    | PushUnderscoreVar
  0001    | ParseNumberStringChar 1
  0003    | JumpIfFailure 3 -> 8
  0006    | BindLocal l0
  0008    | TakeRight 8 -> 17
  0011    | GetConstantMutable 0: [_]
  0013    | GetLocalMove l0
  0015    | InsertAtIndex 0
  0017    | End
  ========================================

  $ possum -p '2 -> A $ [1, [2]]' -i ''
  
  ================2:@main=================
  2 -> A $ [1, [2]]
  ========================================
  0000    | PushUnderscoreVar
  0001    | ParseNumberStringChar 2
  0003    | JumpIfFailure 3 -> 8
  0006    | BindLocal l0
  0008    | TakeRight 8 -> 17
  0011    | GetConstantMutable 0: [1, _]
  0013    | GetConstant 1: [2]
  0015    | InsertAtIndex 1
  0017    | End
  ========================================

  $ possum -p 'Foo = 1 + 1 ; "" $ [Foo]' -i ''
  
  ================2:@main=================
  "" $ [Foo]
  ========================================
  0000    | GetConstant 0: [2]
  0002    | End
  ========================================

  $ possum -p '1 -> A $ [[A]]' -i ''
  
  ================2:@main=================
  1 -> A $ [[A]]
  ========================================
  0000    | PushUnderscoreVar
  0001    | ParseNumberStringChar 1
  0003    | JumpIfFailure 3 -> 8
  0006    | BindLocal l0
  0008    | TakeRight 8 -> 21
  0011    | GetConstantMutable 0: [_]
  0013    | GetConstantMutable 1: [_]
  0015    | GetLocalMove l0
  0017    | InsertAtIndex 0
  0019    | InsertAtIndex 0
  0021    | End
  ========================================

  $ possum -p 'Foo = 1 -> A & A + A ; "" $ [Foo]' -i ''
  
  =================2:Foo==================
  Foo = 1 -> A & A + A
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushNumberStringOne
  0002    | JumpIfFailure 2 -> 7
  0005    | BindLocal l0
  0007    | TakeRight 7 -> 18
  0010    | GetLocal l0
  0012    | JumpIfFailure 12 -> 18
  0015    | GetLocalMove l0
  0017    | Merge
  0018    | End
  ========================================
  
  ================2:@main=================
  "" $ [Foo]
  ========================================
  0000    | GetConstantMutable 0: [_]
  0002    | CallFunctionConstant 1: Foo
  0004    | InsertAtIndex 0
  0006    | End
  ========================================

  $ possum -p 'A = [1,2,3] ; const([...A, ...A])' -i ''
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const([...A, ...A])
  ========================================
  0000    | GetConstant 0: const
  0002    | PushEmptyArray
  0003    | JumpIfFailure 3 -> 9
  0006    | GetConstant 1: [1, 2, 3]
  0008    | Merge
  0009    | JumpIfFailure 9 -> 15
  0012    | GetConstant 1: [1, 2, 3]
  0014    | Merge
  0015    | CallTailFunction 1
  0017    | End
  ========================================

  $ possum -p '1 -> A & 2 -> B $ {"a": A, "b": B}' -i '12'
  
  ================2:@main=================
  1 -> A & 2 -> B $ {"a": A, "b": B}
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | ParseNumberStringChar 1
  0004    | JumpIfFailure 4 -> 9
  0007    | BindLocal l0
  0009    | TakeRight 9 -> 36
  0012    | ParseNumberStringChar 2
  0014    | JumpIfFailure 14 -> 19
  0017    | BindLocal l1
  0019    | TakeRight 19 -> 36
  0022    | GetConstantMutable 0: {_0_, _1_}
  0024    | PushString "a"
  0026    | GetLocalMove l0
  0028    | InsertKeyVal 0
  0030    | PushString "b"
  0032    | GetLocalMove l1
  0034    | InsertKeyVal 1
  0036    | End
  ========================================

  $ possum -p 'const({"a": 1 + 2 + 3})' -i '12'
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const({"a": 1 + 2 + 3})
  ========================================
  0000    | GetConstant 0: const
  0002    | GetConstant 1: {"a": 6}
  0004    | CallTailFunction 1
  0006    | End
  ========================================

  $ possum -p 'const({"a": [{"b": "foo"}]})' -i '12'
  
  ================4:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ================2:@main=================
  const({"a": [{"b": "foo"}]})
  ========================================
  0000    | GetConstant 0: const
  0002    | GetConstantMutable 1: {_0_}
  0004    | PushString "a"
  0006    | GetConstantMutable 2: [_]
  0008    | GetConstant 3: {"b": "foo"}
  0010    | InsertAtIndex 0
  0012    | InsertKeyVal 0
  0014    | CallTailFunction 1
  0016    | End
  ========================================

  $ possum -p '"" $ "%(1 + 1)"' -i ''
  
  ================2:@main=================
  "" $ "%(1 + 1)"
  ========================================
  0000    | PushEmptyString
  0001    | PushInteger 2
  0003    | MergeAsString
  0004    | End
  ========================================

  $ possum -p 'Obj.Put(O, K, V) = {...O, K: V} ; 1' -i '1'
  
  ===============2:Obj.Put================
  Obj.Put(O, K, V) = {...O, K: V}
  ========================================
  0000    | PushEmptyObject
  0001    | JumpIfFailure 1 -> 7
  0004    | GetLocalMove l0
  0006    | Merge
  0007    | JumpIfFailure 7 -> 19
  0010    | GetConstantMutable 0: {_0_}
  0012    | GetLocalMove l1
  0014    | GetLocalMove l2
  0016    | InsertKeyVal 0
  0018    | Merge
  0019    | End
  ========================================
  
  ================2:@main=================
  1
  ========================================
  0000    | ParseNumberStringChar 1
  0002    | End
  ========================================

  $ possum -p '_Toml.Doc.Empty = {"value": {}, "type": {}} ; 1' -i '1'
  
  ===========2:_Toml.Doc.Empty============
  _Toml.Doc.Empty = {"value": {}, "type": {}}
  ========================================
  0000    | GetConstant 0: {"value": {}, "type": {}}
  0002    | End
  ========================================
  
  ================2:@main=================
  1
  ========================================
  0000    | ParseNumberStringChar 1
  0002    | End
  ========================================

  $ possum -p '"" $ (1 ? 2 : 3)' -i ''
  
  ================2:@main=================
  "" $ (1 ? 2 : 3)
  ========================================
  0000    | SetInputMark
  0001    | PushNumberStringOne
  0002    | ConditionalThen 2 -> 9
  0005    | PushNumberStringTwo
  0006    | Jump 6 -> 10
  0009    | PushNumberStringThree
  0010    | End
  ========================================

  $ possum -p '"" $ [1 ? 2 : 3]' -i ''
  
  ================2:@main=================
  "" $ [1 ? 2 : 3]
  ========================================
  0000    | GetConstantMutable 0: [_]
  0002    | SetInputMark
  0003    | PushNumberStringOne
  0004    | ConditionalThen 4 -> 11
  0007    | PushNumberStringTwo
  0008    | Jump 8 -> 12
  0011    | PushNumberStringThree
  0012    | InsertAtIndex 0
  0014    | End
  ========================================

  $ possum -p 'X = 1 ; "" $ [1, -X, 3]' -i ''
  
  ================2:@main=================
  "" $ [1, -X, 3]
  ========================================
  0000    | GetConstant 0: [1, -1, 3]
  0002    | End
  ========================================

  $ possum -p 'Inc(N) = N + 1 ; "" $ [1, -Inc(1), 3]' -i ''
  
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
  "" $ [1, -Inc(1), 3]
  ========================================
  0000    | GetConstantMutable 0: [1, _, 3]
  0002    | GetConstant 1: Inc
  0004    | PushNumberStringOne
  0005    | CallFunction 1
  0007    | NegateNumber
  0008    | InsertAtIndex 1
  0010    | End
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

  $ possum -p 'A = B ; B = C ; C = 1 ; "" $ A' -i ''
  
  ================2:@main=================
  "" $ A
  ========================================
  0000    | PushNumberStringOne
  0001    | End
  ========================================

  $ possum -p 'A = 1 ; "" $ [A]' -i ''
  
  ================2:@main=================
  "" $ [A]
  ========================================
  0000    | GetConstant 0: [1]
  0002    | End
  ========================================

  $ possum -p 'Foo(X) = X ; A = [Foo] ; "" $ [A]' -i ''
  
  =================2:Foo==================
  Foo(X) = X
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ==================2:A===================
  A = [Foo]
  ========================================
  0000    | GetConstantMutable 0: [_]
  0002    | GetConstant 1: Foo
  0004    | InsertAtIndex 0
  0006    | End
  ========================================
  
  ================2:@main=================
  "" $ [A]
  ========================================
  0000    | GetConstantMutable 2: [_]
  0002    | CallFunctionConstant 3: A
  0004    | InsertAtIndex 0
  0006    | End
  ========================================

