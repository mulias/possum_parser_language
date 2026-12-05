  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/json.possum -i '' --no-stdlib
  
  ================0:@fail=================
  0000    | PushFail
  0001    | End
  ========================================
  
  ==============0:@Codepoint==============
  0000    | GetLocal l0
  0002    | NativeCode 3: stringToCodepointNative
  0004    | End
  ========================================
  
  =======0:@SurrogatePairCodepoint========
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 1: stringsToSurrogateCodepointNative
  0006    | End
  ========================================
  
  ================1:value=================
  value =
    boolean |
    null |
    number |
    string |
    array(value) |
    object(value)
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 0: boolean
  0003    | Or 3 -> 40
  0006    | SetInputMark
  0007    | CallFunctionConstant 1: null
  0009    | Or 9 -> 40
  0012    | SetInputMark
  0013    | CallFunctionConstant 2: number
  0015    | Or 15 -> 40
  0018    | SetInputMark
  0019    | CallFunctionConstant 3: string
  0021    | Or 21 -> 40
  0024    | SetInputMark
  0025    | GetConstant 4: array
  0027    | GetConstant 5: value
  0029    | CallFunction 1
  0031    | Or 31 -> 40
  0034    | GetConstant 6: object
  0036    | GetConstant 5: value
  0038    | CallTailFunction 1
  0040    | End
  ========================================
  
  ===============1:boolean================
  boolean = !stdlib.boolean("true", "false")
  ========================================
  0000    | GetConstant 7: boolean
  0002    | PushString "true"
  0004    | PushString "false"
  0006    | CallTailFunction 2
  0008    | End
  ========================================
  
  =================1:null=================
  null = !stdlib.null("null")
  ========================================
  0000    | GetConstant 8: null
  0002    | PushString "null"
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================1:string================
  string = '"' > _string_body < '"'
  ========================================
  0000    | ParseChar '"'
  0002    | TakeRight 2 -> 7
  0005    | CallFunctionConstant 9: _string_body
  0007    | JumpIfFailure 7 -> 13
  0010    | ParseChar '"'
  0012    | TakeLeft
  0013    | End
  ========================================
  
  =============1:_string_body=============
  _string_body =
    many(
      _escaped_ctrl_char |
      _escaped_unicode |
      unless(char, ctrl_char | `\` | '"')
    ) | const($"")
  ========================================
  0000    | SetInputMark
  0001    | GetConstant 10: many
  0003    | GetConstant 11: @fn0
  0005    | CallFunction 1
  0007    | Or 7 -> 15
  0010    | GetConstant 12: const
  0012    | PushEmptyString
  0013    | CallTailFunction 1
  0015    | End
  ========================================
  
  ==========1:_escaped_ctrl_char==========
  _escaped_ctrl_char =
    (`\"` $ `"`) |
    (`\\` $ `\`) |
    (`\/` $ `/`) |
    (`\b` $ "\b") |
    (`\f` $ "\f") |
    (`\n` $ "\n") |
    (`\r` $ "\r") |
    (`\t` $ "\t")
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 18: "\""
  0003    | TakeRight 3 -> 9
  0006    | PushString2 """
  0009    | Or 9 -> 92
  0012    | SetInputMark
  0013    | CallFunctionConstant 19: "\\"
  0015    | TakeRight 15 -> 21
  0018    | PushString2 "\"
  0021    | Or 21 -> 92
  0024    | SetInputMark
  0025    | CallFunctionConstant 20: "\/"
  0027    | TakeRight 27 -> 33
  0030    | PushString2 "/"
  0033    | Or 33 -> 92
  0036    | SetInputMark
  0037    | CallFunctionConstant 21: "\b"
  0039    | TakeRight 39 -> 45
  0042    | PushString2 "\x08" (esc)
  0045    | Or 45 -> 92
  0048    | SetInputMark
  0049    | CallFunctionConstant 22: "\f"
  0051    | TakeRight 51 -> 57
  0054    | PushString2 "\x0c" (esc)
  0057    | Or 57 -> 92
  0060    | SetInputMark
  0061    | CallFunctionConstant 23: "\n"
  0063    | TakeRight 63 -> 69
  0066    | PushString2 "
  "
  0069    | Or 69 -> 92
  0072    | SetInputMark
  0073    | CallFunctionConstant 24: "\r"
  0075    | TakeRight 75 -> 81
  0078    | PushString2 "\r (no-eol) (esc)
  "
  0081    | Or 81 -> 92
  0084    | CallFunctionConstant 25: "\t"
  0086    | TakeRight 86 -> 92
  0089    | PushString2 "\t" (esc)
  0092    | End
  ========================================
  
  ===========1:_escaped_unicode===========
  _escaped_unicode = _escaped_surrogate_pair | _escaped_codepoint
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 26: _escaped_surrogate_pair
  0003    | Or 3 -> 8
  0006    | CallTailFunctionConstant 27: _escaped_codepoint
  0008    | End
  ========================================
  
  =======1:_escaped_surrogate_pair========
  _escaped_surrogate_pair = _valid_surrogate_pair | _invalid_surrogate_pair
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 28: _valid_surrogate_pair
  0003    | Or 3 -> 8
  0006    | CallTailFunctionConstant 29: _invalid_surrogate_pair
  0008    | End
  ========================================
  
  ========1:_valid_surrogate_pair=========
  _valid_surrogate_pair =
    _high_surrogate -> H & _low_surrogate -> L $ @SurrogatePairCodepoint(H, L)
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | CallFunctionConstant 30: _high_surrogate
  0004    | JumpIfFailure 4 -> 9
  0007    | BindLocal l0
  0009    | TakeRight 9 -> 30
  0012    | CallFunctionConstant 31: _low_surrogate
  0014    | JumpIfFailure 14 -> 19
  0017    | BindLocal l1
  0019    | TakeRight 19 -> 30
  0022    | GetConstant 32: @SurrogatePairCodepoint
  0024    | GetLocalMove l0
  0026    | GetLocalMove l1
  0028    | CallTailFunction 2
  0030    | End
  ========================================
  
  =======1:_invalid_surrogate_pair========
  _invalid_surrogate_pair = _low_surrogate | _high_surrogate $ "\u00FFFD"
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 31: _low_surrogate
  0003    | Or 3 -> 8
  0006    | CallFunctionConstant 30: _high_surrogate
  0008    | TakeRight 8 -> 14
  0011    | PushString2 "\xef\xbf\xbd" (esc)
  0014    | End
  ========================================
  
  ===========1:_high_surrogate============
  _high_surrogate =
    `\u` > ("D" | "d") + ("8" | "9" | "A" | "B" | "a" | "b") + hex_numeral + hex_numeral
  ========================================
  0000    | CallFunctionConstant 33: "\u"
  0002    | TakeRight 2 -> 13
  0005    | SetInputMark
  0006    | ParseChar 'D'
  0008    | Or 8 -> 13
  0011    | ParseChar 'd'
  0013    | JumpIfFailure 13 -> 49
  0016    | SetInputMark
  0017    | ParseChar '8'
  0019    | Or 19 -> 48
  0022    | SetInputMark
  0023    | ParseChar '9'
  0025    | Or 25 -> 48
  0028    | SetInputMark
  0029    | ParseChar 'A'
  0031    | Or 31 -> 48
  0034    | SetInputMark
  0035    | ParseChar 'B'
  0037    | Or 37 -> 48
  0040    | SetInputMark
  0041    | ParseChar 'a'
  0043    | Or 43 -> 48
  0046    | ParseChar 'b'
  0048    | Merge
  0049    | JumpIfFailure 49 -> 55
  0052    | CallFunctionConstant 34: hex_numeral
  0054    | Merge
  0055    | JumpIfFailure 55 -> 61
  0058    | CallFunctionConstant 34: hex_numeral
  0060    | Merge
  0061    | End
  ========================================
  
  ============1:_low_surrogate============
  _low_surrogate =
    `\u` > ("D" | "d") + ("C".."F" | "c".."f") + hex_numeral + hex_numeral
  ========================================
  0000    | CallFunctionConstant 33: "\u"
  0002    | TakeRight 2 -> 13
  0005    | SetInputMark
  0006    | ParseChar 'D'
  0008    | Or 8 -> 13
  0011    | ParseChar 'd'
  0013    | JumpIfFailure 13 -> 27
  0016    | SetInputMark
  0017    | ParseCodepointRange 'C'..'F'
  0020    | Or 20 -> 26
  0023    | ParseCodepointRange 'c'..'f'
  0026    | Merge
  0027    | JumpIfFailure 27 -> 33
  0030    | CallFunctionConstant 34: hex_numeral
  0032    | Merge
  0033    | JumpIfFailure 33 -> 39
  0036    | CallFunctionConstant 34: hex_numeral
  0038    | Merge
  0039    | End
  ========================================
  
  ==========1:_escaped_codepoint==========
  _escaped_codepoint = `\u` > (hex_numeral * 4) -> U $ @Codepoint(U)
  ========================================
  0000    | PushUnderscoreVar
  0001    | CallFunctionConstant 33: "\u"
  0003    | TakeRight 3 -> 30
  0006    | PushNull
  0007    | GetConstant 35: 4
  0009    | ValidateRepeatPattern
  0010    | JumpIfZero 10 -> 29
  0013    | Swap
  0014    | CallFunctionConstant 34: hex_numeral
  0016    | Merge
  0017    | JumpIfFailure 17 -> 28
  0020    | Swap
  0021    | Decrement
  0022    | JumpIfZero 22 -> 29
  0025    | JumpBack 25 -> 13
  0028    | Swap
  0029    | Drop
  0030    | JumpIfFailure 30 -> 35
  0033    | BindLocal l0
  0035    | TakeRight 35 -> 44
  0038    | GetConstant 36: @Codepoint
  0040    | GetLocalMove l0
  0042    | CallTailFunction 1
  0044    | End
  ========================================
  
  ================1:array=================
  array(elem) = "[" > !stdlib.maybe_array_sep( surround(elem, maybe(ws)), ",") < "]"
  ========================================
  0000    | ParseChar '['
  0002    | TakeRight 2 -> 18
  0005    | GetConstant 38: maybe_array_sep
  0007    | GetConstant 39: @fn2
  0009    | CreateClosure 1
  0011    | CaptureLocal l0
  0013    | PushString2 ","
  0016    | CallFunction 2
  0018    | JumpIfFailure 18 -> 24
  0021    | ParseChar ']'
  0023    | TakeLeft
  0024    | End
  ========================================
  
  ================1:object================
  object(value) =
    "{" >
    !stdlib.maybe_object_sep(
      surround(string, maybe(ws)), ":",
      surround(value, maybe(ws)), ","
    )
    < "}"
  ========================================
  0000    | ParseChar '{'
  0002    | TakeRight 2 -> 23
  0005    | GetConstant 44: maybe_object_sep
  0007    | GetConstant 45: @fn4
  0009    | PushString2 ":"
  0012    | GetConstant 46: @fn6
  0014    | CreateClosure 1
  0016    | CaptureLocal l0
  0018    | PushString2 ","
  0021    | CallFunction 4
  0023    | JumpIfFailure 23 -> 29
  0026    | ParseChar '}'
  0028    | TakeLeft
  0029    | End
  ========================================
  
  ================1:@main=================
  value
  ========================================
  0000    | CallTailFunctionConstant 5: value
  0002    | End
  ========================================
  
  =================1:@fn1=================
  ctrl_char | `\` | '"'
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 37: ctrl_char
  0003    | Or 3 -> 14
  0006    | SetInputMark
  0007    | ParseChar '\'
  0009    | Or 9 -> 14
  0012    | ParseChar '"'
  0014    | End
  ========================================
  
  =================1:@fn0=================
  _escaped_ctrl_char |
      _escaped_unicode |
      unless(char, ctrl_char | `\` | '"')
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 13: _escaped_ctrl_char
  0003    | Or 3 -> 20
  0006    | SetInputMark
  0007    | CallFunctionConstant 14: _escaped_unicode
  0009    | Or 9 -> 20
  0012    | GetConstant 15: unless
  0014    | GetConstant 16: char
  0016    | GetConstant 17: @fn1
  0018    | CallTailFunction 2
  0020    | End
  ========================================
  
  =================1:@fn3=================
  maybe(ws)
  ========================================
  0000    | GetConstant 42: maybe
  0002    | GetConstant 43: whitespace
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =================1:@fn2=================
  surround(elem, maybe(ws))
  ========================================
  0000    | PushUnderscoreVar
  0001    | SetClosureCaptures
  0002    | GetConstant 40: surround
  0004    | GetLocalMove l0
  0006    | GetConstant 41: @fn3
  0008    | CallTailFunction 2
  0010    | End
  ========================================
  
  =================1:@fn5=================
  maybe(ws)
  ========================================
  0000    | GetConstant 42: maybe
  0002    | GetConstant 43: whitespace
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =================1:@fn4=================
  surround(string, maybe(ws))
  ========================================
  0000    | GetConstant 40: surround
  0002    | GetConstant 3: string
  0004    | GetConstant 47: @fn5
  0006    | CallTailFunction 2
  0008    | End
  ========================================
  
  =================1:@fn7=================
  maybe(ws)
  ========================================
  0000    | GetConstant 42: maybe
  0002    | GetConstant 43: whitespace
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =================1:@fn6=================
  surround(value, maybe(ws))
  ========================================
  0000    | PushUnderscoreVar
  0001    | SetClosureCaptures
  0002    | GetConstant 40: surround
  0004    | GetLocalMove l0
  0006    | GetConstant 48: @fn7
  0008    | CallTailFunction 2
  0010    | End
  ========================================
  
  =================2:char=================
  char = "\u000000"..
  ========================================
  0000    | ParseCodepoint
  0001    | End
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
  
  =============2:hex_numeral==============
  hex_numeral = numeral | "a".."f" | "A".."F"
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 1: numeral
  0003    | Or 3 -> 16
  0006    | SetInputMark
  0007    | ParseCodepointRange 'a'..'f'
  0010    | Or 10 -> 16
  0013    | ParseCodepointRange 'A'..'F'
  0016    | End
  ========================================
  
  ================2:space=================
  space =
    " " | "\t" | "\u0000A0" | "\u002000".."\u00200A" | "\u00202F" | "\u00205F" | "\u003000"
  ========================================
  0000    | SetInputMark
  0001    | ParseChar ' '
  0003    | Or 3 -> 43
  0006    | SetInputMark
  0007    | ParseChar '\t' (esc)
  0009    | Or 9 -> 43
  0012    | SetInputMark
  0013    | CallFunctionConstant 5: "\xc2\xa0" (esc)
  0015    | Or 15 -> 43
  0018    | SetInputMark
  0019    | PushString2 "\xe2\x80\x80" (esc)
  0022    | PushString2 "\xe2\x80\x8a" (esc)
  0025    | ParseRange
  0026    | Or 26 -> 43
  0029    | SetInputMark
  0030    | CallFunctionConstant 6: "\xe2\x80\xaf" (esc)
  0032    | Or 32 -> 43
  0035    | SetInputMark
  0036    | CallFunctionConstant 7: "\xe2\x81\x9f" (esc)
  0038    | Or 38 -> 43
  0041    | CallTailFunctionConstant 8: "\xe3\x80\x80" (esc)
  0043    | End
  ========================================
  
  ===============2:newline================
  newline = "\r\n" | "\u00000A".."\u00000D" | "\u000085" | "\u002028" | "\u002029"
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 9: "\r (esc)
  "
  0003    | Or 3 -> 27
  0006    | SetInputMark
  0007    | ParseCodepointRange '
  '..'\r (no-eol) (esc)
  '
  0010    | Or 10 -> 27
  0013    | SetInputMark
  0014    | CallFunctionConstant 10: "\xc2\x85" (esc)
  0016    | Or 16 -> 27
  0019    | SetInputMark
  0020    | CallFunctionConstant 11: "\xe2\x80\xa8" (esc)
  0022    | Or 22 -> 27
  0025    | CallTailFunctionConstant 12: "\xe2\x80\xa9" (esc)
  0027    | End
  ========================================
  
  ==============2:whitespace==============
  whitespace = many(space | newline)
  ========================================
  0000    | GetConstant 0: many
  0002    | GetConstant 2: @fn3
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ==============2:whitespace==============
  whitespace = many(space | newline)
  ========================================
  0000    | GetConstant 0: many
  0002    | GetConstant 2: @fn3
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ==============2:ctrl_char===============
  ctrl_char = "\u000000".."\u00001F"
  ========================================
  0000    | ParseCodepointRange '\x00'..'\x1f' (esc)
  0003    | End
  ========================================
  
  =================2:@fn3=================
  space | newline
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 3: space
  0003    | Or 3 -> 8
  0006    | CallTailFunctionConstant 4: newline
  0008    | End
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
  
  ================3:unless================
  unless(p, excluded) = excluded ? @fail : p
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionLocal l1
  0003    | ConditionalThen 3 -> 11
  0006    | CallTailFunctionConstant 2: @fail
  0008    | Jump 8 -> 13
  0011    | CallTailFunctionLocal l0
  0013    | End
  ========================================
  
  ===============3:succeed================
  succeed = const($null)
  ========================================
  0000    | GetConstant 1: const
  0002    | PushNull
  0003    | CallTailFunction 1
  0005    | End
  ========================================
  
  ===============3:default================
  default(p, D) = p | const(D)
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionLocal l0
  0003    | Or 3 -> 12
  0006    | GetConstant 1: const
  0008    | GetLocalMove l1
  0010    | CallTailFunction 1
  0012    | End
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
  
  ===============3:surround===============
  surround(p, fill) = fill > p < fill
  ========================================
  0000    | CallFunctionLocal l1
  0002    | TakeRight 2 -> 7
  0005    | CallFunctionLocal l0
  0007    | JumpIfFailure 7 -> 13
  0010    | CallFunctionLocal l1
  0012    | TakeLeft
  0013    | End
  ========================================
  
  =================4:true=================
  true(t) = t $ true
  ========================================
  0000    | CallFunctionLocal l0
  0002    | TakeRight 2 -> 6
  0005    | PushTrue
  0006    | End
  ========================================
  
  ================4:false=================
  false(f) = f $ false
  ========================================
  0000    | CallFunctionLocal l0
  0002    | TakeRight 2 -> 6
  0005    | PushFalse
  0006    | End
  ========================================
  
  ===============4:boolean================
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
  
  =================4:null=================
  null(n) = n $ null
  ========================================
  0000    | CallFunctionLocal l0
  0002    | TakeRight 2 -> 6
  0005    | PushNull
  0006    | End
  ========================================
  
  ================6:number================
  number = as_number(
    maybe("-") +
    _number_integer_part +
    maybe(_number_fraction_part) +
    maybe(_number_exponent_part)
  )
  ========================================
  0000    | GetConstant 0: as_number
  0002    | GetConstant 1: @fn5
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =========6:_number_integer_part=========
  _number_integer_part = ("1".."9" + numerals) | numeral
  ========================================
  0000    | SetInputMark
  0001    | ParseCodepointRange '1'..'9'
  0004    | JumpIfFailure 4 -> 10
  0007    | CallFunctionConstant 6: numerals
  0009    | Merge
  0010    | Or 10 -> 15
  0013    | CallTailFunctionConstant 7: numeral
  0015    | End
  ========================================
  
  ========6:_number_fraction_part=========
  _number_fraction_part = "." + numerals
  ========================================
  0000    | ParseChar '.'
  0002    | JumpIfFailure 2 -> 8
  0005    | CallFunctionConstant 6: numerals
  0007    | Merge
  0008    | End
  ========================================
  
  ========6:_number_exponent_part=========
  _number_exponent_part = ("e" | "E") + maybe("-" | "+") + numerals
  ========================================
  0000    | SetInputMark
  0001    | ParseChar 'e'
  0003    | Or 3 -> 8
  0006    | ParseChar 'E'
  0008    | JumpIfFailure 8 -> 18
  0011    | GetConstant 2: maybe
  0013    | GetConstant 8: @fn8
  0015    | CallFunction 1
  0017    | Merge
  0018    | JumpIfFailure 18 -> 24
  0021    | CallFunctionConstant 6: numerals
  0023    | Merge
  0024    | End
  ========================================
  
  =================6:@fn5=================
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
  0017    | GetConstant 4: _number_fraction_part
  0019    | CallFunction 1
  0021    | Merge
  0022    | JumpIfFailure 22 -> 32
  0025    | GetConstant 2: maybe
  0027    | GetConstant 5: _number_exponent_part
  0029    | CallFunction 1
  0031    | Merge
  0032    | End
  ========================================
  
  =================6:@fn8=================
  "-" | "+"
  ========================================
  0000    | SetInputMark
  0001    | ParseChar '-'
  0003    | Or 3 -> 8
  0006    | ParseChar '+'
  0008    | End
  ========================================
  
  ==============7:array_sep===============
  array_sep(elem, sep) = tuple1(elem) + (tuple1(sep > elem) * 0..)
  ========================================
  0000    | GetConstant 3: tuple1
  0002    | GetLocal l0
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 67
  0009    | PushNull
  0010    | PushNumberStringZero
  0011    | ValidateRepeatPattern
  0012    | JumpIfZero 12 -> 40
  0015    | Swap
  0016    | GetConstant 3: tuple1
  0018    | GetConstant 4: @fn0
  0020    | CreateClosure 2
  0022    | CaptureLocal l1
  0024    | CaptureLocal l0
  0026    | CallFunction 1
  0028    | Merge
  0029    | JumpIfFailure 29 -> 64
  0032    | Swap
  0033    | Decrement
  0034    | JumpIfZero 34 -> 40
  0037    | JumpBack 37 -> 15
  0040    | Swap
  0041    | SetInputMark
  0042    | GetConstant 3: tuple1
  0044    | GetConstant 4: @fn0
  0046    | CreateClosure 2
  0048    | CaptureLocal l1
  0050    | CaptureLocal l0
  0052    | CallFunction 1
  0054    | JumpIfFailure 54 -> 62
  0057    | PopInputMark
  0058    | Merge
  0059    | JumpBack 59 -> 41
  0062    | ResetInput
  0063    | Drop
  0064    | Swap
  0065    | Drop
  0066    | Merge
  0067    | End
  ========================================
  
  ===========7:maybe_array_sep============
  maybe_array_sep(elem, sep) = default(array_sep(elem, sep), [])
  ========================================
  0000    | GetConstant 0: default
  0002    | GetConstant 1: @fn3
  0004    | CreateClosure 2
  0006    | CaptureLocal l0
  0008    | CaptureLocal l1
  0010    | PushEmptyArray
  0011    | CallTailFunction 2
  0013    | End
  ========================================
  
  ================7:tuple1================
  tuple1(elem) =  elem -> Elem $ [Elem]
  ========================================
  0000    | PushUnderscoreVar
  0001    | CallFunctionLocal l0
  0003    | JumpIfFailure 3 -> 8
  0006    | BindLocal l1
  0008    | TakeRight 8 -> 17
  0011    | GetConstantMutable 5: [_]
  0013    | GetLocalMove l1
  0015    | InsertAtIndex 0
  0017    | End
  ========================================
  
  =================7:@fn0=================
  sep > elem
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | SetClosureCaptures
  0003    | CallFunctionLocal l0
  0005    | TakeRight 5 -> 10
  0008    | CallTailFunctionLocal l1
  0010    | End
  ========================================
  
  =================7:@fn3=================
  array_sep(elem, sep)
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | SetClosureCaptures
  0003    | GetConstant 2: array_sep
  0005    | GetLocalMove l0
  0007    | GetLocalMove l1
  0009    | CallTailFunction 2
  0011    | End
  ========================================
  
  =============10:object_sep==============
  object_sep(key, kv_sep, value, sep) =
    pair_sep(key, kv_sep, value) +
    ((sep > pair_sep(key, kv_sep, value)) * 0..)
  ========================================
  0000    | GetConstant 3: pair_sep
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
  0025    | GetConstant 3: pair_sep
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
  0054    | GetConstant 3: pair_sep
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
  
  ==========10:maybe_object_sep===========
  maybe_object_sep(key, pair_sep, value, sep) =
    default(object_sep(key, pair_sep, value, sep), {})
  ========================================
  0000    | GetConstant 0: default
  0002    | GetConstant 1: @fn2
  0004    | CreateClosure 4
  0006    | CaptureLocal l0
  0008    | CaptureLocal l1
  0010    | CaptureLocal l2
  0012    | CaptureLocal l3
  0014    | PushEmptyObject
  0015    | CallTailFunction 2
  0017    | End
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
  0027    | GetConstantMutable 4: {_0_}
  0029    | GetLocalMove l3
  0031    | GetLocalMove l4
  0033    | InsertKeyVal 0
  0035    | End
  ========================================
  
  ================10:@fn2=================
  object_sep(key, pair_sep, value, sep)
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | PushUnderscoreVar
  0004    | SetClosureCaptures
  0005    | GetConstant 2: object_sep
  0007    | GetLocalMove l0
  0009    | GetLocalMove l1
  0011    | GetLocalMove l2
  0013    | GetLocalMove l3
  0015    | CallTailFunction 4
  0017    | End
  ========================================
