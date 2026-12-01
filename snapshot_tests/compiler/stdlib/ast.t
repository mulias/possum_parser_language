  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/ast.possum -i '' --no-stdlib
  
  ================0:@Fail=================
  0000    | PushFail
  0001    | End
  ========================================
  
  ============0:@input.offset=============
  0000    | NativeCode 2: inputOffsetNative
  0002    | End
  ========================================
  
  =============0:@input.line==============
  0000    | NativeCode 4: inputLineNative
  0002    | End
  ========================================
  
  ==========0:@input.line_offset==========
  0000    | NativeCode 6: inputLineOffsetNative
  0002    | End
  ========================================
  
  =======1:with_operator_precedence=======
  with_operator_precedence(operand, prefix, infix, postfix) =
    _with_precedence_start(operand, prefix, infix, postfix, $0)
  ========================================
  0000    | GetConstant 0: _with_precedence_start
  0002    | GetLocalMove l0
  0004    | GetLocalMove l1
  0006    | GetLocalMove l2
  0008    | GetLocalMove l3
  0010    | PushInteger 0
  0012    | CallTailFunction 5
  0014    | End
  ========================================
  
  ========1:_with_precedence_start========
  _with_precedence_start(operand, prefix, infix, postfix, LeftBindingPower) =
    prefix -> {"power": PrefixBindingPower, ...PrefixNode} ? (
      _with_precedence_start(
        operand, prefix, infix, postfix,
        PrefixBindingPower
      ) -> Node &
      _with_precedence_rest(
        operand, prefix, infix, postfix,
        LeftBindingPower,
        {...PrefixNode, "prefixed": Node, ..._MergePos(PrefixNode, Node)}
      )
    ) : (
      operand -> Node &
      _with_precedence_rest(
        operand, prefix, infix, postfix,
        LeftBindingPower,
        Node
      )
    )
  ========================================
  0000    | PushVar PrefixBindingPower
  0002    | PushVar PrefixNode
  0004    | PushVar Node
  0006    | SetInputMark
  0007    | CallFunctionLocal l1
  0009    | JumpIfFailure 9 -> 50
  0012    | MatchWindowEnter 3
  0014    | MatchScrutinee r0
  0016    | MatchType r0 object fail->48
  0021    | MatchCount r0 >=1 fail->48
  0027    | MatchKey r1 r0["power"] fail->48
  0034    | MatchBind l5 r1
  0037    | MatchObjectRest r2 r0 \ ["power"]
  0042    | MatchBind l6 r2
  0045    | Jump 45 -> 49
  0048    | MatchFail
  0049    | MatchWindowExit
  0050    | ConditionalThen 50 -> 123
  0053    | GetConstant 0: _with_precedence_start
  0055    | GetLocal l0
  0057    | GetLocal l1
  0059    | GetLocal l2
  0061    | GetLocal l3
  0063    | GetLocalMove l5
  0065    | CallFunction 5
  0067    | JumpIfFailure 67 -> 72
  0070    | BindLocal l7
  0072    | TakeRight 72 -> 120
  0075    | GetConstant 3: _with_precedence_rest
  0077    | GetLocalMove l0
  0079    | GetLocalMove l1
  0081    | GetLocalMove l2
  0083    | GetLocalMove l3
  0085    | GetLocalMove l4
  0087    | PushEmptyObject
  0088    | JumpIfFailure 88 -> 94
  0091    | GetLocal l6
  0093    | Merge
  0094    | JumpIfFailure 94 -> 118
  0097    | GetConstantMutable 4: {_0_}
  0099    | PushString "prefixed"
  0101    | GetLocal l7
  0103    | InsertKeyVal 0
  0105    | JumpIfFailure 105 -> 117
  0108    | GetConstant 5: _MergePos
  0110    | GetLocalMove l6
  0112    | GetLocalMove l7
  0114    | CallFunction 2
  0116    | Merge
  0117    | Merge
  0118    | CallTailFunction 6
  0120    | Jump 120 -> 149
  0123    | CallFunctionLocal l0
  0125    | JumpIfFailure 125 -> 130
  0128    | BindLocal l7
  0130    | TakeRight 130 -> 149
  0133    | GetConstant 3: _with_precedence_rest
  0135    | GetLocalMove l0
  0137    | GetLocalMove l1
  0139    | GetLocalMove l2
  0141    | GetLocalMove l3
  0143    | GetLocalMove l4
  0145    | GetLocalMove l7
  0147    | CallTailFunction 6
  0149    | End
  ========================================
  
  ========1:_with_precedence_rest=========
  _with_precedence_rest(operand, prefix, infix, postfix, LeftBindingPower, Node) =
    postfix -> {"power": RightBindingPower, ...PostfixNode} &
    const(Is.LessThan(LeftBindingPower, RightBindingPower)) ? (
      _with_precedence_rest(
        operand, prefix, infix, postfix,
        LeftBindingPower,
        {...PostfixNode, "postfixed": Node, ..._MergePos(Node, PostfixNode)}
      )
    ) :
    infix -> {"power": [RightBindingPower, NextLeftBindingPower], ...InfixNode} &
    const(Is.LessThan(LeftBindingPower, RightBindingPower)) ? (
      _with_precedence_start(
        operand, prefix, infix, postfix,
        NextLeftBindingPower
      ) -> RightNode &
      _with_precedence_rest(
        operand, prefix, infix, postfix,
        LeftBindingPower,
        {...InfixNode, "left": Node, "right": RightNode, ..._MergePos(Node, RightNode)}
      )
    ) :
    const(Node)
  ========================================
  0000    | PushVar RightBindingPower
  0002    | PushVar PostfixNode
  0004    | PushVar NextLeftBindingPower
  0006    | PushVar InfixNode
  0008    | PushVar RightNode
  0010    | SetInputMark
  0011    | CallFunctionLocal l3
  0013    | JumpIfFailure 13 -> 54
  0016    | MatchWindowEnter 3
  0018    | MatchScrutinee r0
  0020    | MatchType r0 object fail->52
  0025    | MatchCount r0 >=1 fail->52
  0031    | MatchKey r1 r0["power"] fail->52
  0038    | MatchBind l6 r1
  0041    | MatchObjectRest r2 r0 \ ["power"]
  0046    | MatchBind l7 r2
  0049    | Jump 49 -> 53
  0052    | MatchFail
  0053    | MatchWindowExit
  0054    | TakeRight 54 -> 69
  0057    | GetConstant 7: const
  0059    | GetConstant 8: Is.LessThan
  0061    | GetLocal l4
  0063    | GetLocal l6
  0065    | CallFunction 2
  0067    | CallFunction 1
  0069    | ConditionalThen 69 -> 120
  0072    | GetConstant 3: _with_precedence_rest
  0074    | GetLocalMove l0
  0076    | GetLocalMove l1
  0078    | GetLocalMove l2
  0080    | GetLocalMove l3
  0082    | GetLocalMove l4
  0084    | PushEmptyObject
  0085    | JumpIfFailure 85 -> 91
  0088    | GetLocal l7
  0090    | Merge
  0091    | JumpIfFailure 91 -> 115
  0094    | GetConstantMutable 9: {_0_}
  0096    | PushString "postfixed"
  0098    | GetLocal l5
  0100    | InsertKeyVal 0
  0102    | JumpIfFailure 102 -> 114
  0105    | GetConstant 5: _MergePos
  0107    | GetLocalMove l5
  0109    | GetLocalMove l7
  0111    | CallFunction 2
  0113    | Merge
  0114    | Merge
  0115    | CallTailFunction 6
  0117    | Jump 117 -> 288
  0120    | SetInputMark
  0121    | CallFunctionLocal l2
  0123    | JumpIfFailure 123 -> 188
  0126    | MatchWindowEnter 5
  0128    | MatchScrutinee r0
  0130    | MatchType r0 object fail->186
  0135    | MatchCount r0 >=1 fail->186
  0141    | MatchKey r1 r0["power"] fail->186
  0148    | MatchType r1 array fail->186
  0153    | MatchCount r1 ==2 fail->186
  0159    | MatchElem r2 r1[0]
  0164    | MatchBind l6 r2
  0167    | MatchElem r3 r1[1]
  0172    | MatchBind l8 r3
  0175    | MatchObjectRest r4 r0 \ ["power"]
  0180    | MatchBind l9 r4
  0183    | Jump 183 -> 187
  0186    | MatchFail
  0187    | MatchWindowExit
  0188    | TakeRight 188 -> 203
  0191    | GetConstant 7: const
  0193    | GetConstant 8: Is.LessThan
  0195    | GetLocal l4
  0197    | GetLocalMove l6
  0199    | CallFunction 2
  0201    | CallFunction 1
  0203    | ConditionalThen 203 -> 282
  0206    | GetConstant 0: _with_precedence_start
  0208    | GetLocal l0
  0210    | GetLocal l1
  0212    | GetLocal l2
  0214    | GetLocal l3
  0216    | GetLocalMove l8
  0218    | CallFunction 5
  0220    | JumpIfFailure 220 -> 225
  0223    | BindLocal l10
  0225    | TakeRight 225 -> 279
  0228    | GetConstant 3: _with_precedence_rest
  0230    | GetLocalMove l0
  0232    | GetLocalMove l1
  0234    | GetLocalMove l2
  0236    | GetLocalMove l3
  0238    | GetLocalMove l4
  0240    | PushEmptyObject
  0241    | JumpIfFailure 241 -> 247
  0244    | GetLocalMove l9
  0246    | Merge
  0247    | JumpIfFailure 247 -> 277
  0250    | GetConstantMutable 11: {_0_, _1_}
  0252    | PushString "left"
  0254    | GetLocal l5
  0256    | InsertKeyVal 0
  0258    | PushString "right"
  0260    | GetLocal l10
  0262    | InsertKeyVal 1
  0264    | JumpIfFailure 264 -> 276
  0267    | GetConstant 5: _MergePos
  0269    | GetLocalMove l5
  0271    | GetLocalMove l10
  0273    | CallFunction 2
  0275    | Merge
  0276    | Merge
  0277    | CallTailFunction 6
  0279    | Jump 279 -> 288
  0282    | GetConstant 7: const
  0284    | GetLocalMove l5
  0286    | CallTailFunction 1
  0288    | End
  ========================================
  
  =================1:node=================
  node(value, Type) =
    value -> Value $ {"type": Type, "value": Value}
  ========================================
  0000    | PushVar2 Value
  0003    | CallFunctionLocal l0
  0005    | JumpIfFailure 5 -> 10
  0008    | BindLocal l2
  0010    | TakeRight 10 -> 29
  0013    | GetConstantMutable 16: {_0_, _1_}
  0015    | PushString2 "type"
  0018    | GetLocalMove l1
  0020    | InsertKeyVal 0
  0022    | PushString2 "value"
  0025    | GetLocalMove l2
  0027    | InsertKeyVal 1
  0029    | End
  ========================================
  
  =============1:prefix_node==============
  prefix_node(op, Type, BindingPower) =
    op $ {"type": Type, "power": BindingPower}
  ========================================
  0000    | CallFunctionLocal l0
  0002    | TakeRight 2 -> 20
  0005    | GetConstantMutable 17: {_0_, _1_}
  0007    | PushString2 "type"
  0010    | GetLocalMove l1
  0012    | InsertKeyVal 0
  0014    | PushString "power"
  0016    | GetLocalMove l2
  0018    | InsertKeyVal 1
  0020    | End
  ========================================
  
  ==============1:infix_node==============
  infix_node(op, Type, LeftBindingPower, RightBindingPower) =
    op $ {"type": Type, "power": [LeftBindingPower, RightBindingPower]}
  ========================================
  0000    | CallFunctionLocal l0
  0002    | TakeRight 2 -> 28
  0005    | GetConstantMutable 18: {_0_, _1_}
  0007    | PushString2 "type"
  0010    | GetLocalMove l1
  0012    | InsertKeyVal 0
  0014    | PushString "power"
  0016    | GetConstantMutable 19: [_, _]
  0018    | GetLocalMove l2
  0020    | InsertAtIndex 0
  0022    | GetLocalMove l3
  0024    | InsertAtIndex 1
  0026    | InsertKeyVal 1
  0028    | End
  ========================================
  
  =============1:postfix_node=============
  postfix_node(op, Type, BindingPower) =
    op $ {"type": Type, "power": BindingPower}
  ========================================
  0000    | CallFunctionLocal l0
  0002    | TakeRight 2 -> 20
  0005    | GetConstantMutable 20: {_0_, _1_}
  0007    | PushString2 "type"
  0010    | GetLocalMove l1
  0012    | InsertKeyVal 0
  0014    | PushString "power"
  0016    | GetLocalMove l2
  0018    | InsertKeyVal 1
  0020    | End
  ========================================
  
  ===========1:with_offset_pos============
  with_offset_pos(node) =
    @input.offset -> StartOffset &
    node -> Node &
    @input.offset -> EndOffset $
    {...Node, "startpos": StartOffset, "endpos": EndOffset}
  ========================================
  0000    | PushVar2 StartOffset
  0003    | PushVar Node
  0005    | PushVar2 EndOffset
  0008    | CallFunctionConstant 21: @input.offset
  0010    | JumpIfFailure 10 -> 15
  0013    | BindLocal l1
  0015    | TakeRight 15 -> 25
  0018    | CallFunctionLocal l0
  0020    | JumpIfFailure 20 -> 25
  0023    | BindLocal l2
  0025    | TakeRight 25 -> 65
  0028    | CallFunctionConstant 21: @input.offset
  0030    | JumpIfFailure 30 -> 35
  0033    | BindLocal l3
  0035    | TakeRight 35 -> 65
  0038    | PushEmptyObject
  0039    | JumpIfFailure 39 -> 45
  0042    | GetLocalMove l2
  0044    | Merge
  0045    | JumpIfFailure 45 -> 65
  0048    | GetConstantMutable 22: {_0_, _1_}
  0050    | PushString2 "startpos"
  0053    | GetLocalMove l1
  0055    | InsertKeyVal 0
  0057    | PushString2 "endpos"
  0060    | GetLocalMove l3
  0062    | InsertKeyVal 1
  0064    | Merge
  0065    | End
  ========================================
  
  ============1:with_line_pos=============
  with_line_pos(node) =
    @input.line -> StartLine &
    @input.line_offset -> StartLineOffset &
    node -> Node &
    @input.line -> EndLine &
    @input.line_offset -> EndLineOffset $
    {
      ...Node,
      "startpos": {"line": StartLine, "offset": StartLineOffset},
      "endpos": {"line": EndLine, "offset": EndLineOffset},
    }
  ========================================
  0000    | PushVar2 StartLine
  0003    | PushVar2 StartLineOffset
  0006    | PushVar Node
  0008    | PushVar2 EndLine
  0011    | PushVar2 EndLineOffset
  0014    | CallFunctionConstant 23: @input.line
  0016    | JumpIfFailure 16 -> 21
  0019    | BindLocal l1
  0021    | TakeRight 21 -> 31
  0024    | CallFunctionConstant 24: @input.line_offset
  0026    | JumpIfFailure 26 -> 31
  0029    | BindLocal l2
  0031    | TakeRight 31 -> 41
  0034    | CallFunctionLocal l0
  0036    | JumpIfFailure 36 -> 41
  0039    | BindLocal l3
  0041    | TakeRight 41 -> 51
  0044    | CallFunctionConstant 23: @input.line
  0046    | JumpIfFailure 46 -> 51
  0049    | BindLocal l4
  0051    | TakeRight 51 -> 119
  0054    | CallFunctionConstant 24: @input.line_offset
  0056    | JumpIfFailure 56 -> 61
  0059    | BindLocal l5
  0061    | TakeRight 61 -> 119
  0064    | PushEmptyObject
  0065    | JumpIfFailure 65 -> 71
  0068    | GetLocalMove l3
  0070    | Merge
  0071    | JumpIfFailure 71 -> 119
  0074    | GetConstantMutable 25: {_0_, _1_}
  0076    | PushString2 "startpos"
  0079    | GetConstantMutable 26: {_0_, _1_}
  0081    | PushString2 "line"
  0084    | GetLocalMove l1
  0086    | InsertKeyVal 0
  0088    | PushString2 "offset"
  0091    | GetLocalMove l2
  0093    | InsertKeyVal 1
  0095    | InsertKeyVal 0
  0097    | PushString2 "endpos"
  0100    | GetConstantMutable 27: {_0_, _1_}
  0102    | PushString2 "line"
  0105    | GetLocalMove l4
  0107    | InsertKeyVal 0
  0109    | PushString2 "offset"
  0112    | GetLocalMove l5
  0114    | InsertKeyVal 1
  0116    | InsertKeyVal 1
  0118    | Merge
  0119    | End
  ========================================
  
  ==============1:_MergePos===============
  _MergePos(Left, Right) = {
    ...(Left -> {"startpos": StartPos, ..._} ? {"startpos": StartPos} : {}),
    ...(Right -> {"endpos": EndPos, ..._} ? {"endpos": EndPos} : {}),
  }
  ========================================
  0000    | PushVar2 StartPos
  0003    | PushVar2 EndPos
  0006    | PushEmptyObject
  0007    | JumpIfFailure 7 -> 63
  0010    | SetInputMark
  0011    | GetLocalMove l0
  0013    | JumpIfFailure 13 -> 46
  0016    | MatchWindowEnter 2
  0018    | MatchScrutinee r0
  0020    | MatchType r0 object fail->44
  0025    | MatchCount r0 >=1 fail->44
  0031    | MatchKey r1 r0["startpos"] fail->44
  0038    | MatchBind l2 r1
  0041    | Jump 41 -> 45
  0044    | MatchFail
  0045    | MatchWindowExit
  0046    | ConditionalThen 46 -> 61
  0049    | GetConstantMutable 13: {_0_}
  0051    | PushString2 "startpos"
  0054    | GetLocalMove l2
  0056    | InsertKeyVal 0
  0058    | Jump 58 -> 62
  0061    | PushEmptyObject
  0062    | Merge
  0063    | JumpIfFailure 63 -> 119
  0066    | SetInputMark
  0067    | GetLocalMove l1
  0069    | JumpIfFailure 69 -> 102
  0072    | MatchWindowEnter 2
  0074    | MatchScrutinee r0
  0076    | MatchType r0 object fail->100
  0081    | MatchCount r0 >=1 fail->100
  0087    | MatchKey r1 r0["endpos"] fail->100
  0094    | MatchBind l3 r1
  0097    | Jump 97 -> 101
  0100    | MatchFail
  0101    | MatchWindowExit
  0102    | ConditionalThen 102 -> 117
  0105    | GetConstantMutable 15: {_0_}
  0107    | PushString2 "endpos"
  0110    | GetLocalMove l3
  0112    | InsertKeyVal 0
  0114    | Jump 114 -> 118
  0117    | PushEmptyObject
  0118    | Merge
  0119    | End
  ========================================
  
  ================2:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  =============14:Is.LessThan=============
  Is.LessThan(A, B) = A -> B ? @Fail : A -> ..B
  ========================================
  0000    | SetInputMark
  0001    | GetLocal l0
  0003    | JumpIfFailure 3 -> 22
  0006    | MatchWindowEnter 1
  0008    | MatchScrutinee r0
  0010    | MatchCmp r0 == l1 fail->20
  0017    | Jump 17 -> 21
  0020    | MatchFail
  0021    | MatchWindowExit
  0022    | ConditionalThen 22 -> 30
  0025    | CallTailFunctionConstant 0: @Fail
  0027    | Jump 27 -> 57
  0030    | GetLocalMove l0
  0032    | JumpIfFailure 32 -> 57
  0035    | MatchWindowEnter 1
  0037    | MatchScrutinee r0
  0039    | MatchType r0 num_or_codepoint fail->55
  0044    | MatchBound r0 hi s1 fail->55
  0052    | Jump 52 -> 56
  0055    | MatchFail
  0056    | MatchWindowExit
  0057    | End
  ========================================
