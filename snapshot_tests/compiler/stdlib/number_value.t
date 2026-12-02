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
  0004    | PushInteger 1
  0006    | CallTailFunction 2
  0008    | End
  ========================================
  
  ===============1:Num.Dec================
  Num.Dec(N) = @Subtract(N, 1)
  ========================================
  0000    | GetConstant 1: @Subtract
  0002    | GetLocalMove l0
  0004    | PushInteger 1
  0006    | CallTailFunction 2
  0008    | End
  ========================================
  
  ===============1:Num.Abs================
  Num.Abs(N) = N -> 0.. | -N
  ========================================
  0000    | MatchReserve 1
  0002    | SetInputMark
  0003    | GetLocal l0
  0005    | JumpIfFailure 5 -> 30
  0008    | MatchWindowEnter 1
  0010    | MatchScrutinee r0
  0012    | MatchType r0 num_or_codepoint fail->28
  0017    | MatchBound r0 lo 0 fail->28
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchWindowExit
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
  0008    | MatchWindowEnter 1
  0010    | MatchScrutinee r0
  0012    | MatchType r0 num_or_codepoint fail->28
  0017    | MatchBound r0 lo s1 fail->28
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchWindowExit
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
  0008    | MatchWindowEnter 1
  0010    | MatchScrutinee r0
  0012    | MatchType r0 num_or_codepoint fail->28
  0017    | MatchBound r0 hi s1 fail->28
  0025    | Jump 25 -> 29
  0028    | MatchFail
  0029    | MatchWindowExit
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
  0000    | PushVar Len
  0002    | GetConstant 3: Array.Length
  0004    | GetLocal l0
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 13
  0011    | BindLocal l1
  0013    | TakeRight 13 -> 32
  0016    | GetConstant 4: _Num.FromBinaryDigits
  0018    | GetLocalMove l0
  0020    | GetLocalMove l1
  0022    | JumpIfFailure 22 -> 28
  0025    | PushNegInteger -1
  0027    | Merge
  0028    | PushInteger 0
  0030    | CallTailFunction 3
  0032    | End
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
  0000    | PushVar B
  0002    | PushVar Rest
  0004    | MatchReserve 3
  0006    | SetInputMark
  0007    | GetLocalMove l0
  0009    | JumpIfFailure 9 -> 48
  0012    | MatchWindowEnter 3
  0014    | MatchScrutinee r0
  0016    | MatchType r0 array fail->46
  0021    | MatchCount r0 >=1 fail->46
  0027    | MatchElem r1 r0[0]
  0032    | MatchBind l3 r1
  0035    | MatchSlice r2 r0[1..^0]
  0040    | MatchBind l4 r2
  0043    | Jump 43 -> 47
  0046    | MatchFail
  0047    | MatchWindowExit
  0048    | ConditionalThen 48 -> 126
  0051    | GetLocal l3
  0053    | JumpIfFailure 53 -> 86
  0056    | MatchWindowEnter 1
  0058    | MatchScrutinee r0
  0060    | MatchType r0 num_or_codepoint fail->84
  0065    | MatchBound r0 lo 0 fail->84
  0073    | MatchBound r0 hi 1 fail->84
  0081    | Jump 81 -> 85
  0084    | MatchFail
  0085    | MatchWindowExit
  0086    | TakeRight 86 -> 123
  0089    | GetConstant 4: _Num.FromBinaryDigits
  0091    | GetLocalMove l4
  0093    | GetLocal l1
  0095    | JumpIfFailure 95 -> 101
  0098    | PushNegInteger -1
  0100    | Merge
  0101    | GetLocalMove l2
  0103    | JumpIfFailure 103 -> 121
  0106    | GetConstant 6: @Multiply
  0108    | GetLocalMove l3
  0110    | GetConstant 7: @Power
  0112    | PushInteger 2
  0114    | GetLocalMove l1
  0116    | CallFunction 2
  0118    | CallFunction 2
  0120    | Merge
  0121    | CallTailFunction 3
  0123    | Jump 123 -> 128
  0126    | GetLocalMove l2
  0128    | End
  ========================================
  
  =========1:Num.FromOctalDigits==========
  Num.FromOctalDigits(Os) =
    Array.Length(Os) -> Len &
    _Num.FromOctalDigits(Os, Len - 1, 0)
  ========================================
  0000    | PushVar Len
  0002    | GetConstant 3: Array.Length
  0004    | GetLocal l0
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 13
  0011    | BindLocal l1
  0013    | TakeRight 13 -> 32
  0016    | GetConstant 8: _Num.FromOctalDigits
  0018    | GetLocalMove l0
  0020    | GetLocalMove l1
  0022    | JumpIfFailure 22 -> 28
  0025    | PushNegInteger -1
  0027    | Merge
  0028    | PushInteger 0
  0030    | CallTailFunction 3
  0032    | End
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
  0000    | PushVar O
  0002    | PushVar Rest
  0004    | MatchReserve 3
  0006    | SetInputMark
  0007    | GetLocalMove l0
  0009    | JumpIfFailure 9 -> 48
  0012    | MatchWindowEnter 3
  0014    | MatchScrutinee r0
  0016    | MatchType r0 array fail->46
  0021    | MatchCount r0 >=1 fail->46
  0027    | MatchElem r1 r0[0]
  0032    | MatchBind l3 r1
  0035    | MatchSlice r2 r0[1..^0]
  0040    | MatchBind l4 r2
  0043    | Jump 43 -> 47
  0046    | MatchFail
  0047    | MatchWindowExit
  0048    | ConditionalThen 48 -> 126
  0051    | GetLocal l3
  0053    | JumpIfFailure 53 -> 86
  0056    | MatchWindowEnter 1
  0058    | MatchScrutinee r0
  0060    | MatchType r0 num_or_codepoint fail->84
  0065    | MatchBound r0 lo 0 fail->84
  0073    | MatchBound r0 hi 7 fail->84
  0081    | Jump 81 -> 85
  0084    | MatchFail
  0085    | MatchWindowExit
  0086    | TakeRight 86 -> 123
  0089    | GetConstant 8: _Num.FromOctalDigits
  0091    | GetLocalMove l4
  0093    | GetLocal l1
  0095    | JumpIfFailure 95 -> 101
  0098    | PushNegInteger -1
  0100    | Merge
  0101    | GetLocalMove l2
  0103    | JumpIfFailure 103 -> 121
  0106    | GetConstant 6: @Multiply
  0108    | GetLocalMove l3
  0110    | GetConstant 7: @Power
  0112    | PushInteger 8
  0114    | GetLocalMove l1
  0116    | CallFunction 2
  0118    | CallFunction 2
  0120    | Merge
  0121    | CallTailFunction 3
  0123    | Jump 123 -> 128
  0126    | GetLocalMove l2
  0128    | End
  ========================================
  
  ==========1:Num.FromHexDigits===========
  Num.FromHexDigits(Hs) =
    Array.Length(Hs) -> Len &
    _Num.FromHexDigits(Hs, Len - 1, 0)
  ========================================
  0000    | PushVar Len
  0002    | GetConstant 3: Array.Length
  0004    | GetLocal l0
  0006    | CallFunction 1
  0008    | JumpIfFailure 8 -> 13
  0011    | BindLocal l1
  0013    | TakeRight 13 -> 32
  0016    | GetConstant 10: _Num.FromHexDigits
  0018    | GetLocalMove l0
  0020    | GetLocalMove l1
  0022    | JumpIfFailure 22 -> 28
  0025    | PushNegInteger -1
  0027    | Merge
  0028    | PushInteger 0
  0030    | CallTailFunction 3
  0032    | End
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
  0000    | PushVar2 H
  0003    | PushVar Rest
  0005    | MatchReserve 3
  0007    | SetInputMark
  0008    | GetLocalMove l0
  0010    | JumpIfFailure 10 -> 49
  0013    | MatchWindowEnter 3
  0015    | MatchScrutinee r0
  0017    | MatchType r0 array fail->47
  0022    | MatchCount r0 >=1 fail->47
  0028    | MatchElem r1 r0[0]
  0033    | MatchBind l3 r1
  0036    | MatchSlice r2 r0[1..^0]
  0041    | MatchBind l4 r2
  0044    | Jump 44 -> 48
  0047    | MatchFail
  0048    | MatchWindowExit
  0049    | ConditionalThen 49 -> 127
  0052    | GetLocal l3
  0054    | JumpIfFailure 54 -> 87
  0057    | MatchWindowEnter 1
  0059    | MatchScrutinee r0
  0061    | MatchType r0 num_or_codepoint fail->85
  0066    | MatchBound r0 lo 0 fail->85
  0074    | MatchBound r0 hi 15 fail->85
  0082    | Jump 82 -> 86
  0085    | MatchFail
  0086    | MatchWindowExit
  0087    | TakeRight 87 -> 124
  0090    | GetConstant 10: _Num.FromHexDigits
  0092    | GetLocalMove l4
  0094    | GetLocal l1
  0096    | JumpIfFailure 96 -> 102
  0099    | PushNegInteger -1
  0101    | Merge
  0102    | GetLocalMove l2
  0104    | JumpIfFailure 104 -> 122
  0107    | GetConstant 6: @Multiply
  0109    | GetLocalMove l3
  0111    | GetConstant 7: @Power
  0113    | PushInteger 16
  0115    | GetLocalMove l1
  0117    | CallFunction 2
  0119    | CallFunction 2
  0121    | Merge
  0122    | CallTailFunction 3
  0124    | Jump 124 -> 129
  0127    | GetLocalMove l2
  0129    | End
  ========================================
  
  =============2:Array.Length=============
  Array.Length(A) = A -> ([_] * L) & L
  ========================================
  0000    | PushVar L
  0002    | MatchReserve 3
  0004    | GetLocalMove l0
  0006    | JumpIfFailure 6 -> 33
  0009    | MatchWindowEnter 3
  0011    | MatchScrutinee r0
  0013    | MatchType r0 array fail->31
  0018    | MatchRepeatInit r0 /1 n=r1 base=r2 fail->31
  0025    | MatchBind l1 r1
  0028    | Jump 28 -> 32
  0031    | MatchFail
  0032    | MatchWindowExit
  0033    | TakeRight 33 -> 38
  0036    | GetLocalMove l1
  0038    | End
  ========================================
