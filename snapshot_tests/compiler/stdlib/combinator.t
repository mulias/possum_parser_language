  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/combinator.possum -i '' --no-stdlib
  
  ================0:@fail=================
  0000    | PushFail
  0001    | End
  ========================================
  
  ============0:@input.offset=============
  0000    | NativeCode 2: inputOffsetNative
  0002    | End
  ========================================
  
  =================0:@at==================
  0000    | SetInputMark
  0001    | GetLocal l0
  0003    | NativeCode 4: setInputPositionNative
  0005    | JumpIfFailure 5 -> 13
  0008    | GetLocal l1
  0010    | CallFunction 0
  0012    | ResetInput
  0013    | End
  ========================================
  
  =================1:many=================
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
  
  ===============1:many_sep===============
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
  
  ==============1:many_until==============
  many_until(p, stop) = unless(p, stop) * 1.. < peek(stop)
  ========================================
  0000    | PushNull
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 27
  0006    | Swap
  0007    | GetConstant 0: unless
  0009    | GetLocal l0
  0011    | GetLocal l1
  0013    | CallFunction 2
  0015    | Merge
  0016    | JumpIfFailure 16 -> 47
  0019    | Swap
  0020    | Decrement
  0021    | JumpIfZero 21 -> 27
  0024    | JumpBack 24 -> 6
  0027    | Swap
  0028    | SetInputMark
  0029    | GetConstant 0: unless
  0031    | GetLocal l0
  0033    | GetLocal l1
  0035    | CallFunction 2
  0037    | JumpIfFailure 37 -> 45
  0040    | PopInputMark
  0041    | Merge
  0042    | JumpBack 42 -> 28
  0045    | ResetInput
  0046    | Drop
  0047    | Swap
  0048    | Drop
  0049    | JumpIfFailure 49 -> 59
  0052    | GetConstant 1: peek
  0054    | GetLocalMove l1
  0056    | CallFunction 1
  0058    | TakeLeft
  0059    | End
  ========================================
  
  ==============1:maybe_many==============
  maybe_many(p) = p * 0..
  ========================================
  0000    | PushNull
  0001    | PushNumberStringZero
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
  
  ============1:maybe_many_sep============
  maybe_many_sep(p, sep) = many_sep(p, sep) | succeed
  ========================================
  0000    | SetInputMark
  0001    | GetConstant 5: many_sep
  0003    | GetLocalMove l0
  0005    | GetLocalMove l1
  0007    | CallFunction 2
  0009    | Or 9 -> 14
  0012    | CallTailFunctionConstant 6: succeed
  0014    | End
  ========================================
  
  =================1:peek=================
  peek(p) = @input.offset -> Pos & @at(Pos, p)
  ========================================
  0000    | PushUnderscoreVar
  0001    | CallFunctionConstant 3: @input.offset
  0003    | JumpIfFailure 3 -> 8
  0006    | BindLocal l1
  0008    | TakeRight 8 -> 19
  0011    | GetConstant 4: @at
  0013    | GetLocalMove l1
  0015    | GetLocalMove l0
  0017    | CallTailFunction 2
  0019    | End
  ========================================
  
  ================1:maybe=================
  maybe(p) = p | succeed
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionLocal l0
  0003    | Or 3 -> 8
  0006    | CallTailFunctionConstant 6: succeed
  0008    | End
  ========================================
  
  ================1:unless================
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
  
  =================1:skip=================
  skip(p) = null(p)
  ========================================
  0000    | GetConstant 8: null
  0002    | GetLocalMove l0
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =================1:find=================
  find(p) = p | (char > find(p))
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionLocal l0
  0003    | Or 3 -> 17
  0006    | CallFunctionConstant 9: char
  0008    | TakeRight 8 -> 17
  0011    | GetConstant 10: find
  0013    | GetLocalMove l0
  0015    | CallTailFunction 1
  0017    | End
  ========================================
  
  ===============1:find_all===============
  find_all(p) = !stdlib.array(find(p)) < maybe(many(char))
  ========================================
  0000    | GetConstant 11: array
  0002    | GetConstant 12: @fn0
  0004    | CreateClosure 1
  0006    | CaptureLocal l0
  0008    | CallFunction 1
  0010    | JumpIfFailure 10 -> 20
  0013    | GetConstant 13: maybe
  0015    | GetConstant 14: @fn1
  0017    | CallFunction 1
  0019    | TakeLeft
  0020    | End
  ========================================
  
  =============1:find_before==============
  find_before(p, stop) = stop ? @fail : p | (char > find_before(p, stop))
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionLocal l1
  0003    | ConditionalThen 3 -> 11
  0006    | CallTailFunctionConstant 2: @fail
  0008    | Jump 8 -> 30
  0011    | SetInputMark
  0012    | CallFunctionLocal l0
  0014    | Or 14 -> 30
  0017    | CallFunctionConstant 9: char
  0019    | TakeRight 19 -> 30
  0022    | GetConstant 16: find_before
  0024    | GetLocalMove l0
  0026    | GetLocalMove l1
  0028    | CallTailFunction 2
  0030    | End
  ========================================
  
  ===========1:find_all_before============
  find_all_before(p, stop) = !stdlib.array(find_before(p, stop)) < maybe(chars_until(stop))
  ========================================
  0000    | GetConstant 11: array
  0002    | GetConstant 17: @fn2
  0004    | CreateClosure 2
  0006    | CaptureLocal l0
  0008    | CaptureLocal l1
  0010    | CallFunction 1
  0012    | JumpIfFailure 12 -> 26
  0015    | GetConstant 13: maybe
  0017    | GetConstant 18: @fn3
  0019    | CreateClosure 1
  0021    | CaptureLocal l1
  0023    | CallFunction 1
  0025    | TakeLeft
  0026    | End
  ========================================
  
  ===============1:succeed================
  succeed = const($null)
  ========================================
  0000    | GetConstant 7: const
  0002    | PushNull
  0003    | CallTailFunction 1
  0005    | End
  ========================================
  
  ===============1:default================
  default(p, D) = p | const(D)
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionLocal l0
  0003    | Or 3 -> 12
  0006    | GetConstant 7: const
  0008    | GetLocalMove l1
  0010    | CallTailFunction 1
  0012    | End
  ========================================
  
  ================1:const=================
  const(C) = "" $ C
  ========================================
  0000    | GetLocalMove l0
  0002    | End
  ========================================
  
  ==============1:as_number===============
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
  
  ==============1:as_string===============
  as_string(p) = "%(p)"
  ========================================
  0000    | PushEmptyString
  0001    | CallFunctionLocal l0
  0003    | MergeAsString
  0004    | End
  ========================================
  
  ===============1:surround===============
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
  
  =============1:end_of_input=============
  end_of_input = char ? @fail : succeed
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 9: char
  0003    | ConditionalThen 3 -> 11
  0006    | CallTailFunctionConstant 2: @fail
  0008    | Jump 8 -> 13
  0011    | CallTailFunctionConstant 6: succeed
  0013    | End
  ========================================
  
  =============1:end_of_input=============
  end_of_input = char ? @fail : succeed
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 9: char
  0003    | ConditionalThen 3 -> 11
  0006    | CallTailFunctionConstant 2: @fail
  0008    | Jump 8 -> 13
  0011    | CallTailFunctionConstant 6: succeed
  0013    | End
  ========================================
  
  ================1:input=================
  input(p) = surround(p, maybe(whitespace)) < end_of_input
  ========================================
  0000    | GetConstant 20: surround
  0002    | GetLocalMove l0
  0004    | GetConstant 21: @fn4
  0006    | CallFunction 2
  0008    | JumpIfFailure 8 -> 14
  0011    | CallFunctionConstant 22: end_of_input
  0013    | TakeLeft
  0014    | End
  ========================================
  
  =============1:one_or_both==============
  one_or_both(a, b) = (a + maybe(b)) | (maybe(a) + b)
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionLocal l0
  0003    | JumpIfFailure 3 -> 13
  0006    | GetConstant 13: maybe
  0008    | GetLocal l1
  0010    | CallFunction 1
  0012    | Merge
  0013    | Or 13 -> 28
  0016    | GetConstant 13: maybe
  0018    | GetLocalMove l0
  0020    | CallFunction 1
  0022    | JumpIfFailure 22 -> 28
  0025    | CallFunctionLocal l1
  0027    | Merge
  0028    | End
  ========================================
  
  =================1:@fn0=================
  find(p)
  ========================================
  0000    | PushUnderscoreVar
  0001    | SetClosureCaptures
  0002    | GetConstant 10: find
  0004    | GetLocalMove l0
  0006    | CallTailFunction 1
  0008    | End
  ========================================
  
  =================1:@fn1=================
  many(char)
  ========================================
  0000    | GetConstant 15: many
  0002    | GetConstant 9: char
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =================1:@fn2=================
  find_before(p, stop)
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | SetClosureCaptures
  0003    | GetConstant 16: find_before
  0005    | GetLocalMove l0
  0007    | GetLocalMove l1
  0009    | CallTailFunction 2
  0011    | End
  ========================================
  
  =================1:@fn3=================
  chars_until(stop)
  ========================================
  0000    | PushUnderscoreVar
  0001    | SetClosureCaptures
  0002    | GetConstant 19: chars_until
  0004    | GetLocalMove l0
  0006    | CallTailFunction 1
  0008    | End
  ========================================
  
  =================1:@fn4=================
  maybe(whitespace)
  ========================================
  0000    | GetConstant 13: maybe
  0002    | GetConstant 23: whitespace
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =================2:char=================
  char = "\u000000"..
  ========================================
  0000    | ParseCodepoint
  0001    | End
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
  0013    | CallFunctionConstant 6: "\xc2\xa0" (esc)
  0015    | Or 15 -> 43
  0018    | SetInputMark
  0019    | PushString2 "\xe2\x80\x80" (esc)
  0022    | PushString2 "\xe2\x80\x8a" (esc)
  0025    | ParseRange
  0026    | Or 26 -> 43
  0029    | SetInputMark
  0030    | CallFunctionConstant 7: "\xe2\x80\xaf" (esc)
  0032    | Or 32 -> 43
  0035    | SetInputMark
  0036    | CallFunctionConstant 8: "\xe2\x81\x9f" (esc)
  0038    | Or 38 -> 43
  0041    | CallTailFunctionConstant 9: "\xe3\x80\x80" (esc)
  0043    | End
  ========================================
  
  ===============2:newline================
  newline = "\r\n" | "\u00000A".."\u00000D" | "\u000085" | "\u002028" | "\u002029"
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 10: "\r (esc)
  "
  0003    | Or 3 -> 27
  0006    | SetInputMark
  0007    | ParseCodepointRange '
  '..'\r (no-eol) (esc)
  '
  0010    | Or 10 -> 27
  0013    | SetInputMark
  0014    | CallFunctionConstant 11: "\xc2\x85" (esc)
  0016    | Or 16 -> 27
  0019    | SetInputMark
  0020    | CallFunctionConstant 12: "\xe2\x80\xa8" (esc)
  0022    | Or 22 -> 27
  0025    | CallTailFunctionConstant 13: "\xe2\x80\xa9" (esc)
  0027    | End
  ========================================
  
  ==============2:whitespace==============
  whitespace = many(space | newline)
  ========================================
  0000    | GetConstant 2: many
  0002    | GetConstant 3: @fn3
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =============2:chars_until==============
  chars_until(stop) = many_until(char, stop)
  ========================================
  0000    | GetConstant 0: many_until
  0002    | GetConstant 1: char
  0004    | GetLocalMove l0
  0006    | CallTailFunction 2
  0008    | End
  ========================================
  
  =================2:@fn3=================
  space | newline
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 4: space
  0003    | Or 3 -> 8
  0006    | CallTailFunctionConstant 5: newline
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
  
  ==============3:many_until==============
  many_until(p, stop) = unless(p, stop) * 1.. < peek(stop)
  ========================================
  0000    | PushNull
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 27
  0006    | Swap
  0007    | GetConstant 0: unless
  0009    | GetLocal l0
  0011    | GetLocal l1
  0013    | CallFunction 2
  0015    | Merge
  0016    | JumpIfFailure 16 -> 47
  0019    | Swap
  0020    | Decrement
  0021    | JumpIfZero 21 -> 27
  0024    | JumpBack 24 -> 6
  0027    | Swap
  0028    | SetInputMark
  0029    | GetConstant 0: unless
  0031    | GetLocal l0
  0033    | GetLocal l1
  0035    | CallFunction 2
  0037    | JumpIfFailure 37 -> 45
  0040    | PopInputMark
  0041    | Merge
  0042    | JumpBack 42 -> 28
  0045    | ResetInput
  0046    | Drop
  0047    | Swap
  0048    | Drop
  0049    | JumpIfFailure 49 -> 59
  0052    | GetConstant 1: peek
  0054    | GetLocalMove l1
  0056    | CallFunction 1
  0058    | TakeLeft
  0059    | End
  ========================================
  
  =================3:peek=================
  peek(p) = @input.offset -> Pos & @at(Pos, p)
  ========================================
  0000    | PushUnderscoreVar
  0001    | CallFunctionConstant 3: @input.offset
  0003    | JumpIfFailure 3 -> 8
  0006    | BindLocal l1
  0008    | TakeRight 8 -> 19
  0011    | GetConstant 4: @at
  0013    | GetLocalMove l1
  0015    | GetLocalMove l0
  0017    | CallTailFunction 2
  0019    | End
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
  
  =================4:null=================
  null(n) = n $ null
  ========================================
  0000    | CallFunctionLocal l0
  0002    | TakeRight 2 -> 6
  0005    | PushNull
  0006    | End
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
