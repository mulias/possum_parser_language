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
  0010    | PushNumberStringZero
  0011    | CallTailFunction 5
  0013    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | MatchReserve 3
  0005    | SetInputMark
  0006    | CallFunctionLocal l1
  0008    | JumpIfFailure 8 -> 49
  0011    | MatchScrutinee r8
  0013    | MatchType r8 object fail->45
  0018    | MatchCount r8 >=1 fail->45
  0024    | MatchKey r9 r8["power"] fail->45
  0031    | MatchBind l5 r9
  0034    | MatchObjectRest r10 r8 \ ["power"]
  0039    | MatchBind l6 r10
  0042    | Jump 42 -> 46
  0045    | MatchFail
  0046    | MatchRelease r8 3
  0049    | ConditionalThen 49 -> 122
  0052    | GetConstant 0: _with_precedence_start
  0054    | GetLocal l0
  0056    | GetLocal l1
  0058    | GetLocal l2
  0060    | GetLocal l3
  0062    | GetLocalMove l5
  0064    | CallFunction 5
  0066    | JumpIfFailure 66 -> 71
  0069    | BindLocal l7
  0071    | TakeRight 71 -> 119
  0074    | GetConstant 3: _with_precedence_rest
  0076    | GetLocalMove l0
  0078    | GetLocalMove l1
  0080    | GetLocalMove l2
  0082    | GetLocalMove l3
  0084    | GetLocalMove l4
  0086    | PushEmptyObject
  0087    | JumpIfFailure 87 -> 93
  0090    | GetLocal l6
  0092    | Merge
  0093    | JumpIfFailure 93 -> 117
  0096    | GetConstantMutable 4: {_0_}
  0098    | PushString "prefixed"
  0100    | GetLocal l7
  0102    | InsertKeyVal 0
  0104    | JumpIfFailure 104 -> 116
  0107    | GetConstant 5: _MergePos
  0109    | GetLocalMove l6
  0111    | GetLocalMove l7
  0113    | CallFunction 2
  0115    | Merge
  0116    | Merge
  0117    | CallTailFunction 6
  0119    | Jump 119 -> 148
  0122    | CallFunctionLocal l0
  0124    | JumpIfFailure 124 -> 129
  0127    | BindLocal l7
  0129    | TakeRight 129 -> 148
  0132    | GetConstant 3: _with_precedence_rest
  0134    | GetLocalMove l0
  0136    | GetLocalMove l1
  0138    | GetLocalMove l2
  0140    | GetLocalMove l3
  0142    | GetLocalMove l4
  0144    | GetLocalMove l7
  0146    | CallTailFunction 6
  0148    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | PushUnderscoreVar
  0004    | PushUnderscoreVar
  0005    | MatchReserve 5
  0007    | SetInputMark
  0008    | CallFunctionLocal l3
  0010    | JumpIfFailure 10 -> 51
  0013    | MatchScrutinee r11
  0015    | MatchType r11 object fail->47
  0020    | MatchCount r11 >=1 fail->47
  0026    | MatchKey r12 r11["power"] fail->47
  0033    | MatchBind l6 r12
  0036    | MatchObjectRest r13 r11 \ ["power"]
  0041    | MatchBind l7 r13
  0044    | Jump 44 -> 48
  0047    | MatchFail
  0048    | MatchRelease r11 3
  0051    | TakeRight 51 -> 66
  0054    | GetConstant 7: const
  0056    | GetConstant 8: Is.LessThan
  0058    | GetLocal l4
  0060    | GetLocal l6
  0062    | CallFunction 2
  0064    | CallFunction 1
  0066    | ConditionalThen 66 -> 117
  0069    | GetConstant 3: _with_precedence_rest
  0071    | GetLocalMove l0
  0073    | GetLocalMove l1
  0075    | GetLocalMove l2
  0077    | GetLocalMove l3
  0079    | GetLocalMove l4
  0081    | PushEmptyObject
  0082    | JumpIfFailure 82 -> 88
  0085    | GetLocal l7
  0087    | Merge
  0088    | JumpIfFailure 88 -> 112
  0091    | GetConstantMutable 9: {_0_}
  0093    | PushString "postfixed"
  0095    | GetLocal l5
  0097    | InsertKeyVal 0
  0099    | JumpIfFailure 99 -> 111
  0102    | GetConstant 5: _MergePos
  0104    | GetLocalMove l5
  0106    | GetLocalMove l7
  0108    | CallFunction 2
  0110    | Merge
  0111    | Merge
  0112    | CallTailFunction 6
  0114    | Jump 114 -> 285
  0117    | SetInputMark
  0118    | CallFunctionLocal l2
  0120    | JumpIfFailure 120 -> 185
  0123    | MatchScrutinee r11
  0125    | MatchType r11 object fail->181
  0130    | MatchCount r11 >=1 fail->181
  0136    | MatchKey r12 r11["power"] fail->181
  0143    | MatchType r12 array fail->181
  0148    | MatchCount r12 ==2 fail->181
  0154    | MatchElem r13 r12[0]
  0159    | MatchBind l6 r13
  0162    | MatchElem r14 r12[1]
  0167    | MatchBind l8 r14
  0170    | MatchObjectRest r15 r11 \ ["power"]
  0175    | MatchBind l9 r15
  0178    | Jump 178 -> 182
  0181    | MatchFail
  0182    | MatchRelease r11 5
  0185    | TakeRight 185 -> 200
  0188    | GetConstant 7: const
  0190    | GetConstant 8: Is.LessThan
  0192    | GetLocal l4
  0194    | GetLocalMove l6
  0196    | CallFunction 2
  0198    | CallFunction 1
  0200    | ConditionalThen 200 -> 279
  0203    | GetConstant 0: _with_precedence_start
  0205    | GetLocal l0
  0207    | GetLocal l1
  0209    | GetLocal l2
  0211    | GetLocal l3
  0213    | GetLocalMove l8
  0215    | CallFunction 5
  0217    | JumpIfFailure 217 -> 222
  0220    | BindLocal l10
  0222    | TakeRight 222 -> 276
  0225    | GetConstant 3: _with_precedence_rest
  0227    | GetLocalMove l0
  0229    | GetLocalMove l1
  0231    | GetLocalMove l2
  0233    | GetLocalMove l3
  0235    | GetLocalMove l4
  0237    | PushEmptyObject
  0238    | JumpIfFailure 238 -> 244
  0241    | GetLocalMove l9
  0243    | Merge
  0244    | JumpIfFailure 244 -> 274
  0247    | GetConstantMutable 11: {_0_, _1_}
  0249    | PushString "left"
  0251    | GetLocal l5
  0253    | InsertKeyVal 0
  0255    | PushString "right"
  0257    | GetLocal l10
  0259    | InsertKeyVal 1
  0261    | JumpIfFailure 261 -> 273
  0264    | GetConstant 5: _MergePos
  0266    | GetLocalMove l5
  0268    | GetLocalMove l10
  0270    | CallFunction 2
  0272    | Merge
  0273    | Merge
  0274    | CallTailFunction 6
  0276    | Jump 276 -> 285
  0279    | GetConstant 7: const
  0281    | GetLocalMove l5
  0283    | CallTailFunction 1
  0285    | End
  ========================================
  
  =================1:node=================
  node(value, Type) =
    value -> Value $ {"type": Type, "value": Value}
  ========================================
  0000    | PushUnderscoreVar
  0001    | CallFunctionLocal l0
  0003    | JumpIfFailure 3 -> 8
  0006    | BindLocal l2
  0008    | TakeRight 8 -> 25
  0011    | GetConstantMutable 16: {_0_, _1_}
  0013    | PushString "type"
  0015    | GetLocalMove l1
  0017    | InsertKeyVal 0
  0019    | PushString "value"
  0021    | GetLocalMove l2
  0023    | InsertKeyVal 1
  0025    | End
  ========================================
  
  =============1:prefix_node==============
  prefix_node(op, Type, BindingPower) =
    op $ {"type": Type, "power": BindingPower}
  ========================================
  0000    | CallFunctionLocal l0
  0002    | TakeRight 2 -> 19
  0005    | GetConstantMutable 17: {_0_, _1_}
  0007    | PushString "type"
  0009    | GetLocalMove l1
  0011    | InsertKeyVal 0
  0013    | PushString "power"
  0015    | GetLocalMove l2
  0017    | InsertKeyVal 1
  0019    | End
  ========================================
  
  ==============1:infix_node==============
  infix_node(op, Type, LeftBindingPower, RightBindingPower) =
    op $ {"type": Type, "power": [LeftBindingPower, RightBindingPower]}
  ========================================
  0000    | CallFunctionLocal l0
  0002    | TakeRight 2 -> 27
  0005    | GetConstantMutable 18: {_0_, _1_}
  0007    | PushString "type"
  0009    | GetLocalMove l1
  0011    | InsertKeyVal 0
  0013    | PushString "power"
  0015    | GetConstantMutable 19: [_, _]
  0017    | GetLocalMove l2
  0019    | InsertAtIndex 0
  0021    | GetLocalMove l3
  0023    | InsertAtIndex 1
  0025    | InsertKeyVal 1
  0027    | End
  ========================================
  
  =============1:postfix_node=============
  postfix_node(op, Type, BindingPower) =
    op $ {"type": Type, "power": BindingPower}
  ========================================
  0000    | CallFunctionLocal l0
  0002    | TakeRight 2 -> 19
  0005    | GetConstantMutable 20: {_0_, _1_}
  0007    | PushString "type"
  0009    | GetLocalMove l1
  0011    | InsertKeyVal 0
  0013    | PushString "power"
  0015    | GetLocalMove l2
  0017    | InsertKeyVal 1
  0019    | End
  ========================================
  
  ===========1:with_offset_pos============
  with_offset_pos(node) =
    @input.offset -> StartOffset &
    node -> Node &
    @input.offset -> EndOffset $
    {...Node, "startpos": StartOffset, "endpos": EndOffset}
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | CallFunctionConstant 21: @input.offset
  0005    | JumpIfFailure 5 -> 10
  0008    | BindLocal l1
  0010    | TakeRight 10 -> 20
  0013    | CallFunctionLocal l0
  0015    | JumpIfFailure 15 -> 20
  0018    | BindLocal l2
  0020    | TakeRight 20 -> 58
  0023    | CallFunctionConstant 21: @input.offset
  0025    | JumpIfFailure 25 -> 30
  0028    | BindLocal l3
  0030    | TakeRight 30 -> 58
  0033    | PushEmptyObject
  0034    | JumpIfFailure 34 -> 40
  0037    | GetLocalMove l2
  0039    | Merge
  0040    | JumpIfFailure 40 -> 58
  0043    | GetConstantMutable 22: {_0_, _1_}
  0045    | PushString "startpos"
  0047    | GetLocalMove l1
  0049    | InsertKeyVal 0
  0051    | PushString "endpos"
  0053    | GetLocalMove l3
  0055    | InsertKeyVal 1
  0057    | Merge
  0058    | End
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
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | PushUnderscoreVar
  0004    | PushUnderscoreVar
  0005    | CallFunctionConstant 23: @input.line
  0007    | JumpIfFailure 7 -> 12
  0010    | BindLocal l1
  0012    | TakeRight 12 -> 22
  0015    | CallFunctionConstant 24: @input.line_offset
  0017    | JumpIfFailure 17 -> 22
  0020    | BindLocal l2
  0022    | TakeRight 22 -> 32
  0025    | CallFunctionLocal l0
  0027    | JumpIfFailure 27 -> 32
  0030    | BindLocal l3
  0032    | TakeRight 32 -> 42
  0035    | CallFunctionConstant 23: @input.line
  0037    | JumpIfFailure 37 -> 42
  0040    | BindLocal l4
  0042    | TakeRight 42 -> 108
  0045    | CallFunctionConstant 24: @input.line_offset
  0047    | JumpIfFailure 47 -> 52
  0050    | BindLocal l5
  0052    | TakeRight 52 -> 108
  0055    | PushEmptyObject
  0056    | JumpIfFailure 56 -> 62
  0059    | GetLocalMove l3
  0061    | Merge
  0062    | JumpIfFailure 62 -> 108
  0065    | GetConstantMutable 25: {_0_, _1_}
  0067    | PushString "startpos"
  0069    | GetConstantMutable 26: {_0_, _1_}
  0071    | PushString2 "line"
  0074    | GetLocalMove l1
  0076    | InsertKeyVal 0
  0078    | PushString2 "offset"
  0081    | GetLocalMove l2
  0083    | InsertKeyVal 1
  0085    | InsertKeyVal 0
  0087    | PushString "endpos"
  0089    | GetConstantMutable 27: {_0_, _1_}
  0091    | PushString2 "line"
  0094    | GetLocalMove l4
  0096    | InsertKeyVal 0
  0098    | PushString2 "offset"
  0101    | GetLocalMove l5
  0103    | InsertKeyVal 1
  0105    | InsertKeyVal 1
  0107    | Merge
  0108    | End
  ========================================
  
  ==============1:_MergePos===============
  _MergePos(Left, Right) = {
    ...(Left -> {"startpos": StartPos, ..._} ? {"startpos": StartPos} : {}),
    ...(Right -> {"endpos": EndPos, ..._} ? {"endpos": EndPos} : {}),
  }
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 2
  0004    | PushEmptyObject
  0005    | JumpIfFailure 5 -> 60
  0008    | SetInputMark
  0009    | GetLocalMove l0
  0011    | JumpIfFailure 11 -> 44
  0014    | MatchScrutinee r4
  0016    | MatchType r4 object fail->40
  0021    | MatchCount r4 >=1 fail->40
  0027    | MatchKey r5 r4["startpos"] fail->40
  0034    | MatchBind l2 r5
  0037    | Jump 37 -> 41
  0040    | MatchFail
  0041    | MatchRelease r4 2
  0044    | ConditionalThen 44 -> 58
  0047    | GetConstantMutable 13: {_0_}
  0049    | PushString "startpos"
  0051    | GetLocalMove l2
  0053    | InsertKeyVal 0
  0055    | Jump 55 -> 59
  0058    | PushEmptyObject
  0059    | Merge
  0060    | JumpIfFailure 60 -> 115
  0063    | SetInputMark
  0064    | GetLocalMove l1
  0066    | JumpIfFailure 66 -> 99
  0069    | MatchScrutinee r4
  0071    | MatchType r4 object fail->95
  0076    | MatchCount r4 >=1 fail->95
  0082    | MatchKey r5 r4["endpos"] fail->95
  0089    | MatchBind l3 r5
  0092    | Jump 92 -> 96
  0095    | MatchFail
  0096    | MatchRelease r4 2
  0099    | ConditionalThen 99 -> 113
  0102    | GetConstantMutable 15: {_0_}
  0104    | PushString "endpos"
  0106    | GetLocalMove l3
  0108    | InsertKeyVal 0
  0110    | Jump 110 -> 114
  0113    | PushEmptyObject
  0114    | Merge
  0115    | End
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
  0008    | MatchScrutinee r2
  0010    | MatchCmp r2 == l1 fail->20
  0017    | Jump 17 -> 21
  0020    | MatchFail
  0021    | MatchRelease r2 1
  0024    | ConditionalThen 24 -> 32
  0027    | CallTailFunctionConstant 0: @Fail
  0029    | Jump 29 -> 59
  0032    | GetLocalMove l0
  0034    | JumpIfFailure 34 -> 59
  0037    | MatchScrutinee r2
  0039    | MatchType r2 num_or_codepoint fail->55
  0044    | MatchBound r2 hi s1 fail->55
  0052    | Jump 52 -> 56
  0055    | MatchFail
  0056    | MatchRelease r2 1
  0059    | End
  ========================================
