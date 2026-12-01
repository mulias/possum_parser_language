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
  0009    | JumpIfFailure 9 -> 46
  0012    | MatchWindowEnter 3 fail->44
  0016    | MatchScrutinee r0
  0018    | MatchType r0 object
  0021    | MatchCount r0 >=1
  0025    | MatchKey r1 r0["power"]
  0030    | MatchBind l5 r1
  0033    | MatchObjectRest r2 r0 \ ["power"]
  0038    | MatchBind l6 r2
  0041    | Jump 41 -> 45
  0044    | MatchFail
  0045    | MatchWindowExit
  0046    | ConditionalThen 46 -> 119
  0049    | GetConstant 0: _with_precedence_start
  0051    | GetLocal l0
  0053    | GetLocal l1
  0055    | GetLocal l2
  0057    | GetLocal l3
  0059    | GetLocalMove l5
  0061    | CallFunction 5
  0063    | JumpIfFailure 63 -> 68
  0066    | BindLocal l7
  0068    | TakeRight 68 -> 116
  0071    | GetConstant 3: _with_precedence_rest
  0073    | GetLocalMove l0
  0075    | GetLocalMove l1
  0077    | GetLocalMove l2
  0079    | GetLocalMove l3
  0081    | GetLocalMove l4
  0083    | PushEmptyObject
  0084    | JumpIfFailure 84 -> 90
  0087    | GetLocal l6
  0089    | Merge
  0090    | JumpIfFailure 90 -> 114
  0093    | GetConstantMutable 4: {_0_}
  0095    | PushString "prefixed"
  0097    | GetLocal l7
  0099    | InsertKeyVal 0
  0101    | JumpIfFailure 101 -> 113
  0104    | GetConstant 5: _MergePos
  0106    | GetLocalMove l6
  0108    | GetLocalMove l7
  0110    | CallFunction 2
  0112    | Merge
  0113    | Merge
  0114    | CallTailFunction 6
  0116    | Jump 116 -> 145
  0119    | CallFunctionLocal l0
  0121    | JumpIfFailure 121 -> 126
  0124    | BindLocal l7
  0126    | TakeRight 126 -> 145
  0129    | GetConstant 3: _with_precedence_rest
  0131    | GetLocalMove l0
  0133    | GetLocalMove l1
  0135    | GetLocalMove l2
  0137    | GetLocalMove l3
  0139    | GetLocalMove l4
  0141    | GetLocalMove l7
  0143    | CallTailFunction 6
  0145    | End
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
  0013    | JumpIfFailure 13 -> 50
  0016    | MatchWindowEnter 3 fail->48
  0020    | MatchScrutinee r0
  0022    | MatchType r0 object
  0025    | MatchCount r0 >=1
  0029    | MatchKey r1 r0["power"]
  0034    | MatchBind l6 r1
  0037    | MatchObjectRest r2 r0 \ ["power"]
  0042    | MatchBind l7 r2
  0045    | Jump 45 -> 49
  0048    | MatchFail
  0049    | MatchWindowExit
  0050    | TakeRight 50 -> 65
  0053    | GetConstant 7: const
  0055    | GetConstant 8: Is.LessThan
  0057    | GetLocal l4
  0059    | GetLocal l6
  0061    | CallFunction 2
  0063    | CallFunction 1
  0065    | ConditionalThen 65 -> 116
  0068    | GetConstant 3: _with_precedence_rest
  0070    | GetLocalMove l0
  0072    | GetLocalMove l1
  0074    | GetLocalMove l2
  0076    | GetLocalMove l3
  0078    | GetLocalMove l4
  0080    | PushEmptyObject
  0081    | JumpIfFailure 81 -> 87
  0084    | GetLocal l7
  0086    | Merge
  0087    | JumpIfFailure 87 -> 111
  0090    | GetConstantMutable 9: {_0_}
  0092    | PushString "postfixed"
  0094    | GetLocal l5
  0096    | InsertKeyVal 0
  0098    | JumpIfFailure 98 -> 110
  0101    | GetConstant 5: _MergePos
  0103    | GetLocalMove l5
  0105    | GetLocalMove l7
  0107    | CallFunction 2
  0109    | Merge
  0110    | Merge
  0111    | CallTailFunction 6
  0113    | Jump 113 -> 276
  0116    | SetInputMark
  0117    | CallFunctionLocal l2
  0119    | JumpIfFailure 119 -> 176
  0122    | MatchWindowEnter 5 fail->174
  0126    | MatchScrutinee r0
  0128    | MatchType r0 object
  0131    | MatchCount r0 >=1
  0135    | MatchKey r1 r0["power"]
  0140    | MatchType r1 array
  0143    | MatchCount r1 ==2
  0147    | MatchElem r2 r1[0]
  0152    | MatchBind l6 r2
  0155    | MatchElem r3 r1[1]
  0160    | MatchBind l8 r3
  0163    | MatchObjectRest r4 r0 \ ["power"]
  0168    | MatchBind l9 r4
  0171    | Jump 171 -> 175
  0174    | MatchFail
  0175    | MatchWindowExit
  0176    | TakeRight 176 -> 191
  0179    | GetConstant 7: const
  0181    | GetConstant 8: Is.LessThan
  0183    | GetLocal l4
  0185    | GetLocalMove l6
  0187    | CallFunction 2
  0189    | CallFunction 1
  0191    | ConditionalThen 191 -> 270
  0194    | GetConstant 0: _with_precedence_start
  0196    | GetLocal l0
  0198    | GetLocal l1
  0200    | GetLocal l2
  0202    | GetLocal l3
  0204    | GetLocalMove l8
  0206    | CallFunction 5
  0208    | JumpIfFailure 208 -> 213
  0211    | BindLocal l10
  0213    | TakeRight 213 -> 267
  0216    | GetConstant 3: _with_precedence_rest
  0218    | GetLocalMove l0
  0220    | GetLocalMove l1
  0222    | GetLocalMove l2
  0224    | GetLocalMove l3
  0226    | GetLocalMove l4
  0228    | PushEmptyObject
  0229    | JumpIfFailure 229 -> 235
  0232    | GetLocalMove l9
  0234    | Merge
  0235    | JumpIfFailure 235 -> 265
  0238    | GetConstantMutable 11: {_0_, _1_}
  0240    | PushString "left"
  0242    | GetLocal l5
  0244    | InsertKeyVal 0
  0246    | PushString "right"
  0248    | GetLocal l10
  0250    | InsertKeyVal 1
  0252    | JumpIfFailure 252 -> 264
  0255    | GetConstant 5: _MergePos
  0257    | GetLocalMove l5
  0259    | GetLocalMove l10
  0261    | CallFunction 2
  0263    | Merge
  0264    | Merge
  0265    | CallTailFunction 6
  0267    | Jump 267 -> 276
  0270    | GetConstant 7: const
  0272    | GetLocalMove l5
  0274    | CallTailFunction 1
  0276    | End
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
  0007    | JumpIfFailure 7 -> 59
  0010    | SetInputMark
  0011    | GetLocalMove l0
  0013    | JumpIfFailure 13 -> 42
  0016    | MatchWindowEnter 2 fail->40
  0020    | MatchScrutinee r0
  0022    | MatchType r0 object
  0025    | MatchCount r0 >=1
  0029    | MatchKey r1 r0["startpos"]
  0034    | MatchBind l2 r1
  0037    | Jump 37 -> 41
  0040    | MatchFail
  0041    | MatchWindowExit
  0042    | ConditionalThen 42 -> 57
  0045    | GetConstantMutable 13: {_0_}
  0047    | PushString2 "startpos"
  0050    | GetLocalMove l2
  0052    | InsertKeyVal 0
  0054    | Jump 54 -> 58
  0057    | PushEmptyObject
  0058    | Merge
  0059    | JumpIfFailure 59 -> 111
  0062    | SetInputMark
  0063    | GetLocalMove l1
  0065    | JumpIfFailure 65 -> 94
  0068    | MatchWindowEnter 2 fail->92
  0072    | MatchScrutinee r0
  0074    | MatchType r0 object
  0077    | MatchCount r0 >=1
  0081    | MatchKey r1 r0["endpos"]
  0086    | MatchBind l3 r1
  0089    | Jump 89 -> 93
  0092    | MatchFail
  0093    | MatchWindowExit
  0094    | ConditionalThen 94 -> 109
  0097    | GetConstantMutable 15: {_0_}
  0099    | PushString2 "endpos"
  0102    | GetLocalMove l3
  0104    | InsertKeyVal 0
  0106    | Jump 106 -> 110
  0109    | PushEmptyObject
  0110    | Merge
  0111    | End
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
  0006    | MatchWindowEnter 1 fail->20
  0010    | MatchScrutinee r0
  0012    | MatchCmp r0 == l1
  0017    | Jump 17 -> 21
  0020    | MatchFail
  0021    | MatchWindowExit
  0022    | ConditionalThen 22 -> 30
  0025    | CallTailFunctionConstant 0: @Fail
  0027    | Jump 27 -> 55
  0030    | GetLocalMove l0
  0032    | JumpIfFailure 32 -> 55
  0035    | MatchWindowEnter 1 fail->53
  0039    | MatchScrutinee r0
  0041    | MatchType r0 num_or_codepoint
  0044    | MatchBound r0 hi s1
  0050    | Jump 50 -> 54
  0053    | MatchFail
  0054    | MatchWindowExit
  0055    | End
  ========================================
