  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/number.possum -i '' --no-stdlib
  
  ==============0:@Multiply===============
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 1: multiplyNative
  0006    | End
  ========================================
  
  ================0:@Power================
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 3: powerNative
  0006    | End
  ========================================
  
  ================1:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  ===============1:integer================
  integer = as_number(maybe("-") + _number_integer_part)
  ========================================
  0000    | GetConstant 0: as_number
  0002    | GetConstant 1: @fn0
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ===============1:integer================
  integer = as_number(maybe("-") + _number_integer_part)
  ========================================
  0000    | GetConstant 0: as_number
  0002    | GetConstant 1: @fn0
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =========1:non_negative_integer=========
  non_negative_integer = as_number(_number_integer_part)
  ========================================
  0000    | GetConstant 0: as_number
  0002    | GetConstant 3: _number_integer_part
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ===========1:negative_integer===========
  negative_integer = as_number("-" + _number_integer_part)
  ========================================
  0000    | GetConstant 0: as_number
  0002    | GetConstant 6: @fn1
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================1:float=================
  float = as_number(maybe("-") + _number_integer_part + _number_fraction_part)
  ========================================
  0000    | GetConstant 0: as_number
  0002    | GetConstant 7: @fn2
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ==========1:scientific_integer==========
  scientific_integer = as_number(
    maybe("-") +
    _number_integer_part +
    _number_exponent_part
  )
  ========================================
  0000    | GetConstant 0: as_number
  0002    | GetConstant 9: @fn3
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ===========1:scientific_float===========
  scientific_float = as_number(
    maybe("-") +
    _number_integer_part +
    _number_fraction_part +
    _number_exponent_part
  )
  ========================================
  0000    | GetConstant 0: as_number
  0002    | GetConstant 12: @fn4
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================1:number================
  number = as_number(
    maybe("-") +
    _number_integer_part +
    maybe(_number_fraction_part) +
    maybe(_number_exponent_part)
  )
  ========================================
  0000    | GetConstant 0: as_number
  0002    | GetConstant 13: @fn5
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================1:number================
  number = as_number(
    maybe("-") +
    _number_integer_part +
    maybe(_number_fraction_part) +
    maybe(_number_exponent_part)
  )
  ========================================
  0000    | GetConstant 0: as_number
  0002    | GetConstant 13: @fn5
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =========1:non_negative_number==========
  non_negative_number = as_number(
    _number_integer_part +
    maybe(_number_fraction_part) +
    maybe(_number_exponent_part)
  )
  ========================================
  0000    | GetConstant 0: as_number
  0002    | GetConstant 14: @fn6
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ===========1:negative_number============
  negative_number = as_number(
    "-" +
    _number_integer_part +
    maybe(_number_fraction_part) +
    maybe(_number_exponent_part)
  )
  ========================================
  0000    | GetConstant 0: as_number
  0002    | GetConstant 15: @fn7
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =========1:_number_integer_part=========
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
  
  ========1:_number_fraction_part=========
  _number_fraction_part = "." + numerals
  ========================================
  0000    | ParseChar '.'
  0002    | JumpIfFailure 2 -> 8
  0005    | CallFunctionConstant 4: numerals
  0007    | Merge
  0008    | End
  ========================================
  
  ========1:_number_exponent_part=========
  _number_exponent_part = ("e" | "E") + maybe("-" | "+") + numerals
  ========================================
  0000    | SetInputMark
  0001    | ParseChar 'e'
  0003    | Or 3 -> 8
  0006    | ParseChar 'E'
  0008    | JumpIfFailure 8 -> 18
  0011    | GetConstant 2: maybe
  0013    | GetConstant 11: @fn8
  0015    | CallFunction 1
  0017    | Merge
  0018    | JumpIfFailure 18 -> 24
  0021    | CallFunctionConstant 4: numerals
  0023    | Merge
  0024    | End
  ========================================
  
  =============1:binary_digit=============
  binary_digit = 0..1
  ========================================
  0000    | ParseIntegerRange 0..1
  0003    | End
  ========================================
  
  =============1:octal_digit==============
  octal_digit = 0..7
  ========================================
  0000    | ParseIntegerRange 0..7
  0003    | End
  ========================================
  
  ==============1:hex_digit===============
  hex_digit =
    digit |
    ("a" | "A" $ 10) |
    ("b" | "B" $ 11) |
    ("c" | "C" $ 12) |
    ("d" | "D" $ 13) |
    ("e" | "E" $ 14) |
    ("f" | "F" $ 15)
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 16: digit
  0003    | Or 3 -> 104
  0006    | SetInputMark
  0007    | SetInputMark
  0008    | ParseChar 'a'
  0010    | Or 10 -> 15
  0013    | ParseChar 'A'
  0015    | TakeRight 15 -> 20
  0018    | GetConstant 17: 10
  0020    | Or 20 -> 104
  0023    | SetInputMark
  0024    | SetInputMark
  0025    | ParseChar 'b'
  0027    | Or 27 -> 32
  0030    | ParseChar 'B'
  0032    | TakeRight 32 -> 37
  0035    | GetConstant 18: 11
  0037    | Or 37 -> 104
  0040    | SetInputMark
  0041    | SetInputMark
  0042    | ParseChar 'c'
  0044    | Or 44 -> 49
  0047    | ParseChar 'C'
  0049    | TakeRight 49 -> 54
  0052    | GetConstant 19: 12
  0054    | Or 54 -> 104
  0057    | SetInputMark
  0058    | SetInputMark
  0059    | ParseChar 'd'
  0061    | Or 61 -> 66
  0064    | ParseChar 'D'
  0066    | TakeRight 66 -> 71
  0069    | GetConstant 20: 13
  0071    | Or 71 -> 104
  0074    | SetInputMark
  0075    | SetInputMark
  0076    | ParseChar 'e'
  0078    | Or 78 -> 83
  0081    | ParseChar 'E'
  0083    | TakeRight 83 -> 88
  0086    | GetConstant 21: 14
  0088    | Or 88 -> 104
  0091    | SetInputMark
  0092    | ParseChar 'f'
  0094    | Or 94 -> 99
  0097    | ParseChar 'F'
  0099    | TakeRight 99 -> 104
  0102    | GetConstant 22: 15
  0104    | End
  ========================================
  
  ============1:binary_integer============
  binary_integer = array(binary_digit) -> Digits $ Num.FromBinaryDigits(Digits)
  ========================================
  0000    | PushUnderscoreVar
  0001    | GetConstant 23: array
  0003    | GetConstant 24: binary_digit
  0005    | CallFunction 1
  0007    | JumpIfFailure 7 -> 12
  0010    | BindLocal l0
  0012    | TakeRight 12 -> 21
  0015    | GetConstant 25: Num.FromBinaryDigits
  0017    | GetLocalMove l0
  0019    | CallTailFunction 1
  0021    | End
  ========================================
  
  ============1:octal_integer=============
  octal_integer = array(octal_digit) -> Digits $ Num.FromOctalDigits(Digits)
  ========================================
  0000    | PushUnderscoreVar
  0001    | GetConstant 23: array
  0003    | GetConstant 26: octal_digit
  0005    | CallFunction 1
  0007    | JumpIfFailure 7 -> 12
  0010    | BindLocal l0
  0012    | TakeRight 12 -> 21
  0015    | GetConstant 27: Num.FromOctalDigits
  0017    | GetLocalMove l0
  0019    | CallTailFunction 1
  0021    | End
  ========================================
  
  =============1:hex_integer==============
  hex_integer = array(hex_digit) -> Digits $ Num.FromHexDigits(Digits)
  ========================================
  0000    | PushUnderscoreVar
  0001    | GetConstant 23: array
  0003    | GetConstant 28: hex_digit
  0005    | CallFunction 1
  0007    | JumpIfFailure 7 -> 12
  0010    | BindLocal l0
  0012    | TakeRight 12 -> 21
  0015    | GetConstant 29: Num.FromHexDigits
  0017    | GetLocalMove l0
  0019    | CallTailFunction 1
  0021    | End
  ========================================
  
  =================1:@fn0=================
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
  
  =================1:@fn1=================
  "-" + _number_integer_part
  ========================================
  0000    | ParseChar '-'
  0002    | JumpIfFailure 2 -> 8
  0005    | CallFunctionConstant 3: _number_integer_part
  0007    | Merge
  0008    | End
  ========================================
  
  =================1:@fn2=================
  maybe("-") + _number_integer_part + _number_fraction_part
  ========================================
  0000    | GetConstant 2: maybe
  0002    | PushString "-"
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 12
  0009    | CallFunctionConstant 3: _number_integer_part
  0011    | Merge
  0012    | JumpIfFailure 12 -> 18
  0015    | CallFunctionConstant 8: _number_fraction_part
  0017    | Merge
  0018    | End
  ========================================
  
  =================1:@fn3=================
  maybe("-") +
    _number_integer_part +
    _number_exponent_part
  ========================================
  0000    | GetConstant 2: maybe
  0002    | PushString "-"
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 12
  0009    | CallFunctionConstant 3: _number_integer_part
  0011    | Merge
  0012    | JumpIfFailure 12 -> 18
  0015    | CallFunctionConstant 10: _number_exponent_part
  0017    | Merge
  0018    | End
  ========================================
  
  =================1:@fn4=================
  maybe("-") +
    _number_integer_part +
    _number_fraction_part +
    _number_exponent_part
  ========================================
  0000    | GetConstant 2: maybe
  0002    | PushString "-"
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 12
  0009    | CallFunctionConstant 3: _number_integer_part
  0011    | Merge
  0012    | JumpIfFailure 12 -> 18
  0015    | CallFunctionConstant 8: _number_fraction_part
  0017    | Merge
  0018    | JumpIfFailure 18 -> 24
  0021    | CallFunctionConstant 10: _number_exponent_part
  0023    | Merge
  0024    | End
  ========================================
  
  =================1:@fn5=================
  maybe("-") +
    _number_integer_part +
    maybe(_number_fraction_part) +
    maybe(_number_exponent_part)
  ========================================
  0000    | GetConstant 2: maybe
  0002    | PushString "-"
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 12
  0009    | CallFunctionConstant 3: _number_integer_part
  0011    | Merge
  0012    | JumpIfFailure 12 -> 22
  0015    | GetConstant 2: maybe
  0017    | GetConstant 8: _number_fraction_part
  0019    | CallFunction 1
  0021    | Merge
  0022    | JumpIfFailure 22 -> 32
  0025    | GetConstant 2: maybe
  0027    | GetConstant 10: _number_exponent_part
  0029    | CallFunction 1
  0031    | Merge
  0032    | End
  ========================================
  
  =================1:@fn6=================
  _number_integer_part +
    maybe(_number_fraction_part) +
    maybe(_number_exponent_part)
  ========================================
  0000    | CallFunctionConstant 3: _number_integer_part
  0002    | JumpIfFailure 2 -> 12
  0005    | GetConstant 2: maybe
  0007    | GetConstant 8: _number_fraction_part
  0009    | CallFunction 1
  0011    | Merge
  0012    | JumpIfFailure 12 -> 22
  0015    | GetConstant 2: maybe
  0017    | GetConstant 10: _number_exponent_part
  0019    | CallFunction 1
  0021    | Merge
  0022    | End
  ========================================
  
  =================1:@fn7=================
  "-" +
    _number_integer_part +
    maybe(_number_fraction_part) +
    maybe(_number_exponent_part)
  ========================================
  0000    | ParseChar '-'
  0002    | JumpIfFailure 2 -> 8
  0005    | CallFunctionConstant 3: _number_integer_part
  0007    | Merge
  0008    | JumpIfFailure 8 -> 18
  0011    | GetConstant 2: maybe
  0013    | GetConstant 8: _number_fraction_part
  0015    | CallFunction 1
  0017    | Merge
  0018    | JumpIfFailure 18 -> 28
  0021    | GetConstant 2: maybe
  0023    | GetConstant 10: _number_exponent_part
  0025    | CallFunction 1
  0027    | Merge
  0028    | End
  ========================================
  
  =================1:@fn8=================
  "-" | "+"
  ========================================
  0000    | SetInputMark
  0001    | ParseChar '-'
  0003    | Or 3 -> 8
  0006    | ParseChar '+'
  0008    | End
  ========================================
  
  ===============2:numeral================
  numeral = "0".."9"
  ========================================
  0000    | ParseCodepointRange '0'..'9'
  0003    | End
  ========================================
  
  ===============2:numerals===============
  numerals = many(numeral)
  ========================================
  0000    | GetConstant 0: many
  0002    | GetConstant 1: numeral
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =================3:many=================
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
  
  ================3:maybe=================
  maybe(p) = p | succeed
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionLocal l0
  0003    | Or 3 -> 8
  0006    | CallTailFunctionConstant 0: succeed
  0008    | End
  ========================================
  
  ===============3:succeed================
  succeed = const($null)
  ========================================
  0000    | GetConstant 1: const
  0002    | PushNull
  0003    | CallTailFunction 1
  0005    | End
  ========================================
  
  ================3:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ==============3:as_number===============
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
  
  =============8:Array.Length=============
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
  
  ==============0:@Multiply===============
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 1: multiplyNative
  0006    | End
  ========================================
  
  ================0:@Power================
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 3: powerNative
  0006    | End
  ========================================
  
  =========9:Num.FromBinaryDigits=========
  Num.FromBinaryDigits(Bs) =
    Array.Length(Bs) -> Len &
    _Num.FromBinaryDigits(Bs, Len - 1, 0)
  ========================================
  0000    | PushUnderscoreVar
  0001    | GetConstant 0: Array.Length
  0003    | GetLocal l0
  0005    | CallFunction 1
  0007    | JumpIfFailure 7 -> 12
  0010    | BindLocal l1
  0012    | TakeRight 12 -> 29
  0015    | GetConstant 1: _Num.FromBinaryDigits
  0017    | GetLocalMove l0
  0019    | GetLocalMove l1
  0021    | JumpIfFailure 21 -> 26
  0024    | PushNumberStringNegOne
  0025    | Merge
  0026    | PushNumberStringZero
  0027    | CallTailFunction 3
  0029    | End
  ========================================
  
  ========9:_Num.FromBinaryDigits=========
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
  0087    | GetConstant 1: _Num.FromBinaryDigits
  0089    | GetLocalMove l4
  0091    | GetLocal l1
  0093    | JumpIfFailure 93 -> 98
  0096    | PushNumberStringNegOne
  0097    | Merge
  0098    | GetLocalMove l2
  0100    | JumpIfFailure 100 -> 117
  0103    | GetConstant 4: @Multiply
  0105    | GetLocalMove l3
  0107    | GetConstant 5: @Power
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
  
  =========9:Num.FromOctalDigits==========
  Num.FromOctalDigits(Os) =
    Array.Length(Os) -> Len &
    _Num.FromOctalDigits(Os, Len - 1, 0)
  ========================================
  0000    | PushUnderscoreVar
  0001    | GetConstant 0: Array.Length
  0003    | GetLocal l0
  0005    | CallFunction 1
  0007    | JumpIfFailure 7 -> 12
  0010    | BindLocal l1
  0012    | TakeRight 12 -> 29
  0015    | GetConstant 6: _Num.FromOctalDigits
  0017    | GetLocalMove l0
  0019    | GetLocalMove l1
  0021    | JumpIfFailure 21 -> 26
  0024    | PushNumberStringNegOne
  0025    | Merge
  0026    | PushNumberStringZero
  0027    | CallTailFunction 3
  0029    | End
  ========================================
  
  =========9:_Num.FromOctalDigits=========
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
  0087    | GetConstant 6: _Num.FromOctalDigits
  0089    | GetLocalMove l4
  0091    | GetLocal l1
  0093    | JumpIfFailure 93 -> 98
  0096    | PushNumberStringNegOne
  0097    | Merge
  0098    | GetLocalMove l2
  0100    | JumpIfFailure 100 -> 118
  0103    | GetConstant 4: @Multiply
  0105    | GetLocalMove l3
  0107    | GetConstant 5: @Power
  0109    | GetConstant 8: 8
  0111    | GetLocalMove l1
  0113    | CallFunction 2
  0115    | CallFunction 2
  0117    | Merge
  0118    | CallTailFunction 3
  0120    | Jump 120 -> 125
  0123    | GetLocalMove l2
  0125    | End
  ========================================
  
  ==========9:Num.FromHexDigits===========
  Num.FromHexDigits(Hs) =
    Array.Length(Hs) -> Len &
    _Num.FromHexDigits(Hs, Len - 1, 0)
  ========================================
  0000    | PushUnderscoreVar
  0001    | GetConstant 0: Array.Length
  0003    | GetLocal l0
  0005    | CallFunction 1
  0007    | JumpIfFailure 7 -> 12
  0010    | BindLocal l1
  0012    | TakeRight 12 -> 29
  0015    | GetConstant 9: _Num.FromHexDigits
  0017    | GetLocalMove l0
  0019    | GetLocalMove l1
  0021    | JumpIfFailure 21 -> 26
  0024    | PushNumberStringNegOne
  0025    | Merge
  0026    | PushNumberStringZero
  0027    | CallTailFunction 3
  0029    | End
  ========================================
  
  ==========9:_Num.FromHexDigits==========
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
  0087    | GetConstant 9: _Num.FromHexDigits
  0089    | GetLocalMove l4
  0091    | GetLocal l1
  0093    | JumpIfFailure 93 -> 98
  0096    | PushNumberStringNegOne
  0097    | Merge
  0098    | GetLocalMove l2
  0100    | JumpIfFailure 100 -> 118
  0103    | GetConstant 4: @Multiply
  0105    | GetLocalMove l3
  0107    | GetConstant 5: @Power
  0109    | GetConstant 11: 16
  0111    | GetLocalMove l1
  0113    | CallFunction 2
  0115    | CallFunction 2
  0117    | Merge
  0118    | CallTailFunction 3
  0120    | Jump 120 -> 125
  0123    | GetLocalMove l2
  0125    | End
  ========================================
