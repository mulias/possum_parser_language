  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/number_value.possum -i '' --no-stdlib
  
  =================0:@Add=================
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 1: addNative
  0006    | End
  ========================================
  
  ==============0:@Subtract===============
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 3: subtractNative
  0006    | End
  ========================================
  
  ==============0:@Multiply===============
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 5: multiplyNative
  0006    | End
  ========================================
  
  ===============0:@Divide================
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 7: divideNative
  0006    | End
  ========================================
  
  ================0:@Power================
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 9: powerNative
  0006    | End
  ========================================
  
  ===============0:@Modulus===============
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 11: modulusNative
  0006    | End
  ========================================
  
  ================0:@Floor================
  0000    | GetLocal l0
  0002    | NativeCode 13: floorNative
  0004    | End
  ========================================
  
  ===============0:@Ceiling===============
  0000    | GetLocal l0
  0002    | NativeCode 15: ceilingNative
  0004    | End
  ========================================
  
  =================0:@Add=================
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 1: addNative
  0006    | End
  ========================================
  
  ==============0:@Subtract===============
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 3: subtractNative
  0006    | End
  ========================================
  
  ==============0:@Multiply===============
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 5: multiplyNative
  0006    | End
  ========================================
  
  ===============0:@Divide================
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 7: divideNative
  0006    | End
  ========================================
  
  ================0:@Power================
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 9: powerNative
  0006    | End
  ========================================
  
  ===============0:@Modulus===============
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 11: modulusNative
  0006    | End
  ========================================
  
  ================0:@Floor================
  0000    | GetLocal l0
  0002    | NativeCode 13: floorNative
  0004    | End
  ========================================
  
  ===============0:@Ceiling===============
  0000    | GetLocal l0
  0002    | NativeCode 15: ceilingNative
  0004    | End
  ========================================
  
  ===============1:Num.Inc================
  Num.Inc(N) = @Add(N, 1)
  ========================================
  0000    | GetConstant 0: @Add
  0002    | GetLocalMove l0
  0004    | PushNumberStringOne
  0005    | CallTailFunction 2
  0007    | End
  ========================================
  
  ===============1:Num.Dec================
  Num.Dec(N) = @Subtract(N, 1)
  ========================================
  0000    | GetConstant 1: @Subtract
  0002    | GetLocalMove l0
  0004    | PushNumberStringOne
  0005    | CallTailFunction 2
  0007    | End
  ========================================
  
  ===============1:Num.Abs================
  Num.Abs(N) = N -> 0.. | -N
  ========================================
  0000    | MatchReserve 1
  0002    | SetInputMark
  0003    | GetLocal l0
  0005    | JumpIfFailure 5 -> 30
  0008    | MatchScrutinee r1
  0010    | MatchType r1 num_or_codepoint fail->26
  0015    | MatchBound r1 lo 0 fail->26
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchRelease r1 1
  0030    | Or 30 -> 36
  0033    | GetLocalMove l0
  0035    | NegateNumber
  0036    | End
  ========================================
  
  ===============1:Num.Max================
  Num.Max(A, B) = A -> B.. ? A : B
  ========================================
  0000    | MatchReserve 1
  0002    | SetInputMark
  0003    | GetLocal l0
  0005    | JumpIfFailure 5 -> 30
  0008    | MatchScrutinee r2
  0010    | MatchType r2 num_or_codepoint fail->26
  0015    | MatchBound r2 lo s1 fail->26
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchRelease r2 1
  0030    | ConditionalThen 30 -> 38
  0033    | GetLocalMove l0
  0035    | Jump 35 -> 40
  0038    | GetLocalMove l1
  0040    | End
  ========================================
  
  ===============1:Num.Min================
  Num.Min(A, B) = A -> ..B ? A : B
  ========================================
  0000    | MatchReserve 1
  0002    | SetInputMark
  0003    | GetLocal l0
  0005    | JumpIfFailure 5 -> 30
  0008    | MatchScrutinee r2
  0010    | MatchType r2 num_or_codepoint fail->26
  0015    | MatchBound r2 hi s1 fail->26
  0023    | Jump 23 -> 27
  0026    | MatchFail
  0027    | MatchRelease r2 1
  0030    | ConditionalThen 30 -> 38
  0033    | GetLocalMove l0
  0035    | Jump 35 -> 40
  0038    | GetLocalMove l1
  0040    | End
  ========================================
  
  =========1:Num.FromBinaryDigits=========
  Num.FromBinaryDigits(Bs) =
    Array.Length(Bs) -> Len &
    _Num.FromBinaryDigits(Bs, Len - 1, 0)
  ========================================
  0000    | PushUnderscoreVar
  0001    | GetConstant 3: Array.Length
  0003    | GetLocal l0
  0005    | CallFunction 1
  0007    | JumpIfFailure 7 -> 12
  0010    | BindLocal l1
  0012    | TakeRight 12 -> 29
  0015    | GetConstant 4: _Num.FromBinaryDigits
  0017    | GetLocalMove l0
  0019    | GetLocalMove l1
  0021    | JumpIfFailure 21 -> 26
  0024    | PushNumberStringNegOne
  0025    | Merge
  0026    | PushNumberStringZero
  0027    | CallTailFunction 3
  0029    | End
  ========================================
  
  ========1:_Num.FromBinaryDigits=========
  _Num.FromBinaryDigits(Bs, Pos, Acc) =
    Bs -> [B, ...Rest] ? (
      B -> 0..1 &
      _Num.FromBinaryDigits(
        Rest,
        Pos - 1,
        Acc + Num.Mul(B, Num.Pow(2, Pos)),
      )
    ) :
    Acc
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 3
  0004    | SetInputMark
  0005    | GetLocalMove l0
  0007    | JumpIfFailure 7 -> 46
  0010    | MatchScrutinee r5
  0012    | MatchType r5 array fail->42
  0017    | MatchCount r5 >=1 fail->42
  0023    | MatchElem r6 r5[0]
  0028    | MatchBind l3 r6
  0031    | MatchSlice r7 r5[1..^0]
  0036    | MatchBind l4 r7
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchRelease r5 3
  0046    | ConditionalThen 46 -> 122
  0049    | GetLocal l3
  0051    | JumpIfFailure 51 -> 84
  0054    | MatchScrutinee r5
  0056    | MatchType r5 num_or_codepoint fail->80
  0061    | MatchBound r5 lo 0 fail->80
  0069    | MatchBound r5 hi 1 fail->80
  0077    | Jump 77 -> 81
  0080    | MatchFail
  0081    | MatchRelease r5 1
  0084    | TakeRight 84 -> 119
  0087    | GetConstant 4: _Num.FromBinaryDigits
  0089    | GetLocalMove l4
  0091    | GetLocal l1
  0093    | JumpIfFailure 93 -> 98
  0096    | PushNumberStringNegOne
  0097    | Merge
  0098    | GetLocalMove l2
  0100    | JumpIfFailure 100 -> 117
  0103    | GetConstant 6: @Multiply
  0105    | GetLocalMove l3
  0107    | GetConstant 7: @Power
  0109    | PushNumberStringTwo
  0110    | GetLocalMove l1
  0112    | CallFunction 2
  0114    | CallFunction 2
  0116    | Merge
  0117    | CallTailFunction 3
  0119    | Jump 119 -> 124
  0122    | GetLocalMove l2
  0124    | End
  ========================================
  
  =========1:Num.FromOctalDigits==========
  Num.FromOctalDigits(Os) =
    Array.Length(Os) -> Len &
    _Num.FromOctalDigits(Os, Len - 1, 0)
  ========================================
  0000    | PushUnderscoreVar
  0001    | GetConstant 3: Array.Length
  0003    | GetLocal l0
  0005    | CallFunction 1
  0007    | JumpIfFailure 7 -> 12
  0010    | BindLocal l1
  0012    | TakeRight 12 -> 29
  0015    | GetConstant 8: _Num.FromOctalDigits
  0017    | GetLocalMove l0
  0019    | GetLocalMove l1
  0021    | JumpIfFailure 21 -> 26
  0024    | PushNumberStringNegOne
  0025    | Merge
  0026    | PushNumberStringZero
  0027    | CallTailFunction 3
  0029    | End
  ========================================
  
  =========1:_Num.FromOctalDigits=========
  _Num.FromOctalDigits(Os, Pos, Acc) =
    Os -> [O, ...Rest] ? (
      O -> 0..7 &
      _Num.FromOctalDigits(
        Rest,
        Pos - 1,
        Acc + Num.Mul(O, Num.Pow(8, Pos)),
      )
    ) :
    Acc
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 3
  0004    | SetInputMark
  0005    | GetLocalMove l0
  0007    | JumpIfFailure 7 -> 46
  0010    | MatchScrutinee r5
  0012    | MatchType r5 array fail->42
  0017    | MatchCount r5 >=1 fail->42
  0023    | MatchElem r6 r5[0]
  0028    | MatchBind l3 r6
  0031    | MatchSlice r7 r5[1..^0]
  0036    | MatchBind l4 r7
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchRelease r5 3
  0046    | ConditionalThen 46 -> 123
  0049    | GetLocal l3
  0051    | JumpIfFailure 51 -> 84
  0054    | MatchScrutinee r5
  0056    | MatchType r5 num_or_codepoint fail->80
  0061    | MatchBound r5 lo 0 fail->80
  0069    | MatchBound r5 hi 7 fail->80
  0077    | Jump 77 -> 81
  0080    | MatchFail
  0081    | MatchRelease r5 1
  0084    | TakeRight 84 -> 120
  0087    | GetConstant 8: _Num.FromOctalDigits
  0089    | GetLocalMove l4
  0091    | GetLocal l1
  0093    | JumpIfFailure 93 -> 98
  0096    | PushNumberStringNegOne
  0097    | Merge
  0098    | GetLocalMove l2
  0100    | JumpIfFailure 100 -> 118
  0103    | GetConstant 6: @Multiply
  0105    | GetLocalMove l3
  0107    | GetConstant 7: @Power
  0109    | GetConstant 10: 8
  0111    | GetLocalMove l1
  0113    | CallFunction 2
  0115    | CallFunction 2
  0117    | Merge
  0118    | CallTailFunction 3
  0120    | Jump 120 -> 125
  0123    | GetLocalMove l2
  0125    | End
  ========================================
  
  ==========1:Num.FromHexDigits===========
  Num.FromHexDigits(Hs) =
    Array.Length(Hs) -> Len &
    _Num.FromHexDigits(Hs, Len - 1, 0)
  ========================================
  0000    | PushUnderscoreVar
  0001    | GetConstant 3: Array.Length
  0003    | GetLocal l0
  0005    | CallFunction 1
  0007    | JumpIfFailure 7 -> 12
  0010    | BindLocal l1
  0012    | TakeRight 12 -> 29
  0015    | GetConstant 11: _Num.FromHexDigits
  0017    | GetLocalMove l0
  0019    | GetLocalMove l1
  0021    | JumpIfFailure 21 -> 26
  0024    | PushNumberStringNegOne
  0025    | Merge
  0026    | PushNumberStringZero
  0027    | CallTailFunction 3
  0029    | End
  ========================================
  
  ==========1:_Num.FromHexDigits==========
  _Num.FromHexDigits(Hs, Pos, Acc) =
    Hs -> [H, ...Rest] ? (
      H -> 0..15 &
      _Num.FromHexDigits(
        Rest,
        Pos - 1,
        Acc + Num.Mul(H, Num.Pow(16, Pos)),
      )
    ) :
    Acc
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 3
  0004    | SetInputMark
  0005    | GetLocalMove l0
  0007    | JumpIfFailure 7 -> 46
  0010    | MatchScrutinee r5
  0012    | MatchType r5 array fail->42
  0017    | MatchCount r5 >=1 fail->42
  0023    | MatchElem r6 r5[0]
  0028    | MatchBind l3 r6
  0031    | MatchSlice r7 r5[1..^0]
  0036    | MatchBind l4 r7
  0039    | Jump 39 -> 43
  0042    | MatchFail
  0043    | MatchRelease r5 3
  0046    | ConditionalThen 46 -> 123
  0049    | GetLocal l3
  0051    | JumpIfFailure 51 -> 84
  0054    | MatchScrutinee r5
  0056    | MatchType r5 num_or_codepoint fail->80
  0061    | MatchBound r5 lo 0 fail->80
  0069    | MatchBound r5 hi 15 fail->80
  0077    | Jump 77 -> 81
  0080    | MatchFail
  0081    | MatchRelease r5 1
  0084    | TakeRight 84 -> 120
  0087    | GetConstant 11: _Num.FromHexDigits
  0089    | GetLocalMove l4
  0091    | GetLocal l1
  0093    | JumpIfFailure 93 -> 98
  0096    | PushNumberStringNegOne
  0097    | Merge
  0098    | GetLocalMove l2
  0100    | JumpIfFailure 100 -> 118
  0103    | GetConstant 6: @Multiply
  0105    | GetLocalMove l3
  0107    | GetConstant 7: @Power
  0109    | GetConstant 13: 16
  0111    | GetLocalMove l1
  0113    | CallFunction 2
  0115    | CallFunction 2
  0117    | Merge
  0118    | CallTailFunction 3
  0120    | Jump 120 -> 125
  0123    | GetLocalMove l2
  0125    | End
  ========================================
  
  =============2:Array.Length=============
  Array.Length(A) = A -> ([_] * L) & L
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 3
  0003    | GetLocalMove l0
  0005    | JumpIfFailure 5 -> 32
  0008    | MatchScrutinee r2
  0010    | MatchType r2 array fail->28
  0015    | MatchRepeatInit r2 /1 n=r3 base=r4 fail->28
  0022    | MatchBind l1 r3
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchRelease r2 3
  0032    | TakeRight 32 -> 37
  0035    | GetLocalMove l1
  0037    | End
  ========================================
