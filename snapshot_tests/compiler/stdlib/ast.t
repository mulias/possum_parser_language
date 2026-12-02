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
  0006    | MatchReserve 3
  0008    | SetInputMark
  0009    | CallFunctionLocal l1
  0011    | JumpIfFailure 11 -> 52
  0014    | MatchWindowEnter 3
  0016    | MatchScrutinee r0
  0018    | MatchType r0 object fail->50
  0023    | MatchCount r0 >=1 fail->50
  0029    | MatchKey r1 r0["power"] fail->50
  0036    | MatchBind l5 r1
  0039    | MatchObjectRest r2 r0 \ ["power"]
  0044    | MatchBind l6 r2
  0047    | Jump 47 -> 51
  0050    | MatchFail
  0051    | MatchWindowExit
  0052    | ConditionalThen 52 -> 125
  0055    | GetConstant 0: _with_precedence_start
  0057    | GetLocal l0
  0059    | GetLocal l1
  0061    | GetLocal l2
  0063    | GetLocal l3
  0065    | GetLocalMove l5
  0067    | CallFunction 5
  0069    | JumpIfFailure 69 -> 74
  0072    | BindLocal l7
  0074    | TakeRight 74 -> 122
  0077    | GetConstant 3: _with_precedence_rest
  0079    | GetLocalMove l0
  0081    | GetLocalMove l1
  0083    | GetLocalMove l2
  0085    | GetLocalMove l3
  0087    | GetLocalMove l4
  0089    | PushEmptyObject
  0090    | JumpIfFailure 90 -> 96
  0093    | GetLocal l6
  0095    | Merge
  0096    | JumpIfFailure 96 -> 120
  0099    | GetConstantMutable 4: {_0_}
  0101    | PushString "prefixed"
  0103    | GetLocal l7
  0105    | InsertKeyVal 0
  0107    | JumpIfFailure 107 -> 119
  0110    | GetConstant 5: _MergePos
  0112    | GetLocalMove l6
  0114    | GetLocalMove l7
  0116    | CallFunction 2
  0118    | Merge
  0119    | Merge
  0120    | CallTailFunction 6
  0122    | Jump 122 -> 151
  0125    | CallFunctionLocal l0
  0127    | JumpIfFailure 127 -> 132
  0130    | BindLocal l7
  0132    | TakeRight 132 -> 151
  0135    | GetConstant 3: _with_precedence_rest
  0137    | GetLocalMove l0
  0139    | GetLocalMove l1
  0141    | GetLocalMove l2
  0143    | GetLocalMove l3
  0145    | GetLocalMove l4
  0147    | GetLocalMove l7
  0149    | CallTailFunction 6
  0151    | End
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
  0010    | MatchReserve 5
  0012    | SetInputMark
  0013    | CallFunctionLocal l3
  0015    | JumpIfFailure 15 -> 56
  0018    | MatchWindowEnter 3
  0020    | MatchScrutinee r0
  0022    | MatchType r0 object fail->54
  0027    | MatchCount r0 >=1 fail->54
  0033    | MatchKey r1 r0["power"] fail->54
  0040    | MatchBind l6 r1
  0043    | MatchObjectRest r2 r0 \ ["power"]
  0048    | MatchBind l7 r2
  0051    | Jump 51 -> 55
  0054    | MatchFail
  0055    | MatchWindowExit
  0056    | TakeRight 56 -> 71
  0059    | GetConstant 7: const
  0061    | GetConstant 8: Is.LessThan
  0063    | GetLocal l4
  0065    | GetLocal l6
  0067    | CallFunction 2
  0069    | CallFunction 1
  0071    | ConditionalThen 71 -> 122
  0074    | GetConstant 3: _with_precedence_rest
  0076    | GetLocalMove l0
  0078    | GetLocalMove l1
  0080    | GetLocalMove l2
  0082    | GetLocalMove l3
  0084    | GetLocalMove l4
  0086    | PushEmptyObject
  0087    | JumpIfFailure 87 -> 93
  0090    | GetLocal l7
  0092    | Merge
  0093    | JumpIfFailure 93 -> 117
  0096    | GetConstantMutable 9: {_0_}
  0098    | PushString "postfixed"
  0100    | GetLocal l5
  0102    | InsertKeyVal 0
  0104    | JumpIfFailure 104 -> 116
  0107    | GetConstant 5: _MergePos
  0109    | GetLocalMove l5
  0111    | GetLocalMove l7
  0113    | CallFunction 2
  0115    | Merge
  0116    | Merge
  0117    | CallTailFunction 6
  0119    | Jump 119 -> 290
  0122    | SetInputMark
  0123    | CallFunctionLocal l2
  0125    | JumpIfFailure 125 -> 190
  0128    | MatchWindowEnter 5
  0130    | MatchScrutinee r0
  0132    | MatchType r0 object fail->188
  0137    | MatchCount r0 >=1 fail->188
  0143    | MatchKey r1 r0["power"] fail->188
  0150    | MatchType r1 array fail->188
  0155    | MatchCount r1 ==2 fail->188
  0161    | MatchElem r2 r1[0]
  0166    | MatchBind l6 r2
  0169    | MatchElem r3 r1[1]
  0174    | MatchBind l8 r3
  0177    | MatchObjectRest r4 r0 \ ["power"]
  0182    | MatchBind l9 r4
  0185    | Jump 185 -> 189
  0188    | MatchFail
  0189    | MatchWindowExit
  0190    | TakeRight 190 -> 205
  0193    | GetConstant 7: const
  0195    | GetConstant 8: Is.LessThan
  0197    | GetLocal l4
  0199    | GetLocalMove l6
  0201    | CallFunction 2
  0203    | CallFunction 1
  0205    | ConditionalThen 205 -> 284
  0208    | GetConstant 0: _with_precedence_start
  0210    | GetLocal l0
  0212    | GetLocal l1
  0214    | GetLocal l2
  0216    | GetLocal l3
  0218    | GetLocalMove l8
  0220    | CallFunction 5
  0222    | JumpIfFailure 222 -> 227
  0225    | BindLocal l10
  0227    | TakeRight 227 -> 281
  0230    | GetConstant 3: _with_precedence_rest
  0232    | GetLocalMove l0
  0234    | GetLocalMove l1
  0236    | GetLocalMove l2
  0238    | GetLocalMove l3
  0240    | GetLocalMove l4
  0242    | PushEmptyObject
  0243    | JumpIfFailure 243 -> 249
  0246    | GetLocalMove l9
  0248    | Merge
  0249    | JumpIfFailure 249 -> 279
  0252    | GetConstantMutable 11: {_0_, _1_}
  0254    | PushString "left"
  0256    | GetLocal l5
  0258    | InsertKeyVal 0
  0260    | PushString "right"
  0262    | GetLocal l10
  0264    | InsertKeyVal 1
  0266    | JumpIfFailure 266 -> 278
  0269    | GetConstant 5: _MergePos
  0271    | GetLocalMove l5
  0273    | GetLocalMove l10
  0275    | CallFunction 2
  0277    | Merge
  0278    | Merge
  0279    | CallTailFunction 6
  0281    | Jump 281 -> 290
  0284    | GetConstant 7: const
  0286    | GetLocalMove l5
  0288    | CallTailFunction 1
  0290    | End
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
  0006    | MatchReserve 2
  0008    | PushEmptyObject
  0009    | JumpIfFailure 9 -> 65
  0012    | SetInputMark
  0013    | GetLocalMove l0
  0015    | JumpIfFailure 15 -> 48
  0018    | MatchWindowEnter 2
  0020    | MatchScrutinee r0
  0022    | MatchType r0 object fail->46
  0027    | MatchCount r0 >=1 fail->46
  0033    | MatchKey r1 r0["startpos"] fail->46
  0040    | MatchBind l2 r1
  0043    | Jump 43 -> 47
  0046    | MatchFail
  0047    | MatchWindowExit
  0048    | ConditionalThen 48 -> 63
  0051    | GetConstantMutable 13: {_0_}
  0053    | PushString2 "startpos"
  0056    | GetLocalMove l2
  0058    | InsertKeyVal 0
  0060    | Jump 60 -> 64
  0063    | PushEmptyObject
  0064    | Merge
  0065    | JumpIfFailure 65 -> 121
  0068    | SetInputMark
  0069    | GetLocalMove l1
  0071    | JumpIfFailure 71 -> 104
  0074    | MatchWindowEnter 2
  0076    | MatchScrutinee r0
  0078    | MatchType r0 object fail->102
  0083    | MatchCount r0 >=1 fail->102
  0089    | MatchKey r1 r0["endpos"] fail->102
  0096    | MatchBind l3 r1
  0099    | Jump 99 -> 103
  0102    | MatchFail
  0103    | MatchWindowExit
  0104    | ConditionalThen 104 -> 119
  0107    | GetConstantMutable 15: {_0_}
  0109    | PushString2 "endpos"
  0112    | GetLocalMove l3
  0114    | InsertKeyVal 0
  0116    | Jump 116 -> 120
  0119    | PushEmptyObject
  0120    | Merge
  0121    | End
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
  0000    | MatchReserve 1
  0002    | SetInputMark
  0003    | GetLocal l0
  0005    | JumpIfFailure 5 -> 24
  0008    | MatchWindowEnter 1
  0010    | MatchScrutinee r0
  0012    | MatchCmp r0 == l1 fail->22
  0019    | Jump 19 -> 23
  0022    | MatchFail
  0023    | MatchWindowExit
  0024    | ConditionalThen 24 -> 32
  0027    | CallTailFunctionConstant 0: @Fail
  0029    | Jump 29 -> 59
  0032    | GetLocalMove l0
  0034    | JumpIfFailure 34 -> 59
  0037    | MatchWindowEnter 1
  0039    | MatchScrutinee r0
  0041    | MatchType r0 num_or_codepoint fail->57
  0046    | MatchBound r0 hi s1 fail->57
  0054    | Jump 54 -> 58
  0057    | MatchFail
  0058    | MatchWindowExit
  0059    | End
  ========================================
