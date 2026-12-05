  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/part_1.possum $TESTDIR/input.txt
  
  ================0:@fail=================
  0000    | PushFail
  0001    | End
  ========================================
  
  =================3:char=================
  char = "\u000000"..
  ========================================
  0000    | ParseCodepoint
  0001    | End
  ========================================
  
  ================3:alpha=================
  alpha = "a".."z" | "A".."Z"
  ========================================
  0000    | SetInputMark
  0001    | ParseCodepointRange 'a'..'z'
  0004    | Or 4 -> 10
  0007    | ParseCodepointRange 'A'..'Z'
  0010    | End
  ========================================
  
  ================3:alphas================
  alphas = many(alpha)
  ========================================
  0000    | GetConstant 0: many
  0002    | GetConstant 1: alpha
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================3:token=================
  token = many(unless(char, whitespace))
  ========================================
  0000    | GetConstant 0: many
  0002    | GetConstant 2: @fn0
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================3:space=================
  space =
    " " | "\t" | "\u0000A0" | "\u002000".."\u00200A" | "\u00202F" | "\u00205F" | "\u003000"
  ========================================
  0000    | SetInputMark
  0001    | ParseChar ' '
  0003    | Or 3 -> 41
  0006    | SetInputMark
  0007    | ParseChar '\t' (esc)
  0009    | Or 9 -> 41
  0012    | SetInputMark
  0013    | CallFunctionConstant 9: "\xc2\xa0" (esc)
  0015    | Or 15 -> 41
  0018    | SetInputMark
  0019    | PushString "\xe2\x80\x80" (esc)
  0021    | PushString "\xe2\x80\x8a" (esc)
  0023    | ParseRange
  0024    | Or 24 -> 41
  0027    | SetInputMark
  0028    | CallFunctionConstant 10: "\xe2\x80\xaf" (esc)
  0030    | Or 30 -> 41
  0033    | SetInputMark
  0034    | CallFunctionConstant 11: "\xe2\x81\x9f" (esc)
  0036    | Or 36 -> 41
  0039    | CallTailFunctionConstant 12: "\xe3\x80\x80" (esc)
  0041    | End
  ========================================
  
  ===============3:newline================
  newline = "\r\n" | "\u00000A".."\u00000D" | "\u000085" | "\u002028" | "\u002029"
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 13: "\r (esc)
  "
  0003    | Or 3 -> 27
  0006    | SetInputMark
  0007    | ParseCodepointRange '
  '..'\r (no-eol) (esc)
  '
  0010    | Or 10 -> 27
  0013    | SetInputMark
  0014    | CallFunctionConstant 14: "\xc2\x85" (esc)
  0016    | Or 16 -> 27
  0019    | SetInputMark
  0020    | CallFunctionConstant 15: "\xe2\x80\xa8" (esc)
  0022    | Or 22 -> 27
  0025    | CallTailFunctionConstant 16: "\xe2\x80\xa9" (esc)
  0027    | End
  ========================================
  
  ===============3:newline================
  newline = "\r\n" | "\u00000A".."\u00000D" | "\u000085" | "\u002028" | "\u002029"
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 13: "\r (esc)
  "
  0003    | Or 3 -> 27
  0006    | SetInputMark
  0007    | ParseCodepointRange '
  '..'\r (no-eol) (esc)
  '
  0010    | Or 10 -> 27
  0013    | SetInputMark
  0014    | CallFunctionConstant 14: "\xc2\x85" (esc)
  0016    | Or 16 -> 27
  0019    | SetInputMark
  0020    | CallFunctionConstant 15: "\xe2\x80\xa8" (esc)
  0022    | Or 22 -> 27
  0025    | CallTailFunctionConstant 16: "\xe2\x80\xa9" (esc)
  0027    | End
  ========================================
  
  ==============3:whitespace==============
  whitespace = many(space | newline)
  ========================================
  0000    | GetConstant 0: many
  0002    | GetConstant 6: @fn3
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =================3:@fn0=================
  unless(char, whitespace)
  ========================================
  0000    | GetConstant 3: unless
  0002    | GetConstant 4: char
  0004    | GetConstant 5: whitespace
  0006    | CallTailFunction 2
  0008    | End
  ========================================
  
  =================3:@fn3=================
  space | newline
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 7: space
  0003    | Or 3 -> 8
  0006    | CallTailFunctionConstant 8: newline
  0008    | End
  ========================================
  
  =================4:many=================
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
  
  ===============4:many_sep===============
  many_sep(p, sep) = p + ((sep > p) * 0..)
  ========================================
  0000    | CallFunctionLocal l0
  0002    | JumpIfFailure 2 -> 53
  0005    | PushNull
  0006    | PushNumberStringZero
  0007    | ValidateRepeatPattern
  0008    | JumpIfZero 8 -> 31
  0011    | Swap
  0012    | CallFunctionLocal l1
  0014    | TakeRight 14 -> 19
  0017    | CallFunctionLocal l0
  0019    | Merge
  0020    | JumpIfFailure 20 -> 50
  0023    | Swap
  0024    | Decrement
  0025    | JumpIfZero 25 -> 31
  0028    | JumpBack 28 -> 11
  0031    | Swap
  0032    | SetInputMark
  0033    | CallFunctionLocal l1
  0035    | TakeRight 35 -> 40
  0038    | CallFunctionLocal l0
  0040    | JumpIfFailure 40 -> 48
  0043    | PopInputMark
  0044    | Merge
  0045    | JumpBack 45 -> 32
  0048    | ResetInput
  0049    | Drop
  0050    | Swap
  0051    | Drop
  0052    | Merge
  0053    | End
  ========================================
  
  ================4:unless================
  unless(p, excluded) = excluded ? @fail : p
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionLocal l1
  0003    | ConditionalThen 3 -> 11
  0006    | CallTailFunctionConstant 0: @fail
  0008    | Jump 8 -> 13
  0011    | CallTailFunctionLocal l0
  0013    | End
  ========================================
  
  =============10:object_sep==============
  object_sep(key, kv_sep, value, sep) =
    pair_sep(key, kv_sep, value) +
    ((sep > pair_sep(key, kv_sep, value)) * 0..)
  ========================================
  0000    | GetConstant 0: pair_sep
  0002    | GetLocal l0
  0004    | GetLocal l1
  0006    | GetLocal l2
  0008    | CallFunction 3
  0010    | JumpIfFailure 10 -> 77
  0013    | PushNull
  0014    | PushNumberStringZero
  0015    | ValidateRepeatPattern
  0016    | JumpIfZero 16 -> 47
  0019    | Swap
  0020    | CallFunctionLocal l3
  0022    | TakeRight 22 -> 35
  0025    | GetConstant 0: pair_sep
  0027    | GetLocal l0
  0029    | GetLocal l1
  0031    | GetLocal l2
  0033    | CallFunction 3
  0035    | Merge
  0036    | JumpIfFailure 36 -> 74
  0039    | Swap
  0040    | Decrement
  0041    | JumpIfZero 41 -> 47
  0044    | JumpBack 44 -> 19
  0047    | Swap
  0048    | SetInputMark
  0049    | CallFunctionLocal l3
  0051    | TakeRight 51 -> 64
  0054    | GetConstant 0: pair_sep
  0056    | GetLocal l0
  0058    | GetLocal l1
  0060    | GetLocal l2
  0062    | CallFunction 3
  0064    | JumpIfFailure 64 -> 72
  0067    | PopInputMark
  0068    | Merge
  0069    | JumpBack 69 -> 48
  0072    | ResetInput
  0073    | Drop
  0074    | Swap
  0075    | Drop
  0076    | Merge
  0077    | End
  ========================================
  
  ==============10:pair_sep===============
  pair_sep(key, sep, value) = key -> K & sep & value -> V $ {K: V}
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | CallFunctionLocal l0
  0004    | JumpIfFailure 4 -> 9
  0007    | BindLocal l3
  0009    | TakeRight 9 -> 14
  0012    | CallFunctionLocal l1
  0014    | TakeRight 14 -> 35
  0017    | CallFunctionLocal l2
  0019    | JumpIfFailure 19 -> 24
  0022    | BindLocal l4
  0024    | TakeRight 24 -> 35
  0027    | GetConstantMutable 1: {_0_}
  0029    | GetLocalMove l3
  0031    | GetLocalMove l4
  0033    | InsertKeyVal 0
  0035    | End
  ========================================
  
  ===============2:passport===============
  passport = object_sep(alphas, ":", token, space | nl)
  ========================================
  0000    | GetConstant 0: object_sep
  0002    | GetConstant 1: alphas
  0004    | PushString ":"
  0006    | GetConstant 2: token
  0008    | GetConstant 3: @fn0
  0010    | CallTailFunction 4
  0012    | End
  ========================================
  
  ============2:valid_passport============
  valid_passport =
    passport -> {
      "byr": _, "iyr": _, "eyr": _, "hgt": _,
      "hcl": _, "ecl": _, "pid": _, ..._,
    }
  ========================================
  0000    | MatchReserve 2
  0002    | CallFunctionConstant 6: passport
  0004    | JumpIfFailure 4 -> 76
  0007    | MatchScrutinee r0
  0009    | MatchType r0 object fail->72
  0014    | MatchCount r0 >=7 fail->72
  0020    | MatchKey r1 r0["byr"] fail->72
  0027    | MatchKey r1 r0["iyr"] fail->72
  0034    | MatchKey r1 r0["eyr"] fail->72
  0041    | MatchKey r1 r0["hgt"] fail->72
  0048    | MatchKey r1 r0["hcl"] fail->72
  0055    | MatchKey r1 r0["ecl"] fail->72
  0062    | MatchKey r1 r0["pid"] fail->72
  0069    | Jump 69 -> 73
  0072    | MatchFail
  0073    | MatchRelease r0 2
  0076    | End
  ========================================
  
  =========2:count_valid_passport=========
  count_valid_passport = (valid_passport $ 1) | (passport $ 0)
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 14: valid_passport
  0003    | TakeRight 3 -> 7
  0006    | PushNumberStringOne
  0007    | Or 7 -> 16
  0010    | CallFunctionConstant 6: passport
  0012    | TakeRight 12 -> 16
  0015    | PushNumberStringZero
  0016    | End
  ========================================
  
  =================2:@fn0=================
  space | nl
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 4: space
  0003    | Or 3 -> 8
  0006    | CallTailFunctionConstant 5: newline
  0008    | End
  ========================================
  
  =================2:@fn1=================
  nl+nl
  ========================================
  0000    | CallFunctionConstant 5: newline
  0002    | JumpIfFailure 2 -> 8
  0005    | CallFunctionConstant 5: newline
  0007    | Merge
  0008    | End
  ========================================
  
  ================2:@main=================
  many_sep(count_valid_passport, nl+nl)
  ========================================
  0000    | GetConstant 15: many_sep
  0002    | GetConstant 16: count_valid_passport
  0004    | GetConstant 17: @fn1
  0006    | CallTailFunction 2
  0008    | End
  ========================================
