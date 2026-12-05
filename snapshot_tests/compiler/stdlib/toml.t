  $ export PRINT_COMPILED_BYTECODE=true RUN_VM=false

  $ possum $TESTDIR/../../../stdlib/toml.possum -i '' --no-stdlib
  
  ================0:@fail=================
  0000    | PushFail
  0001    | End
  ========================================
  
  ================0:@Fail=================
  0000    | PushFail
  0001    | End
  ========================================
  
  ==============0:@Codepoint==============
  0000    | GetLocal l0
  0002    | NativeCode 6: stringToCodepointNative
  0004    | End
  ========================================
  
  ==============0:@Multiply===============
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 9: multiplyNative
  0006    | End
  ========================================
  
  ================0:@Power================
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 11: powerNative
  0006    | End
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
  
  ================1:simple================
  simple = custom(simple_value)
  ========================================
  0000    | GetConstant 0: custom
  0002    | GetConstant 1: simple_value
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================1:tagged================
  tagged = custom(tagged_value)
  ========================================
  0000    | GetConstant 0: custom
  0002    | GetConstant 208: tagged_value
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================1:custom================
  custom(value) =
    maybe(_comments + maybe(ws)) &
    _with_root_table(value) | _no_root_table(value) -> Doc &
    maybe(maybe(ws) + _comments) $
    _Doc.Value(Doc)
  ========================================
  0000    | PushUnderscoreVar
  0001    | GetConstant 2: maybe
  0003    | GetConstant 3: @fn0
  0005    | CallFunction 1
  0007    | TakeRight 7 -> 31
  0010    | SetInputMark
  0011    | GetConstant 4: _with_root_table
  0013    | GetLocal l0
  0015    | CallFunction 1
  0017    | Or 17 -> 26
  0020    | GetConstant 5: _no_root_table
  0022    | GetLocalMove l0
  0024    | CallFunction 1
  0026    | JumpIfFailure 26 -> 31
  0029    | BindLocal l1
  0031    | TakeRight 31 -> 49
  0034    | GetConstant 2: maybe
  0036    | GetConstant 6: @fn1
  0038    | CallFunction 1
  0040    | TakeRight 40 -> 49
  0043    | GetConstant 7: _Doc.Value
  0045    | GetLocalMove l1
  0047    | CallTailFunction 1
  0049    | End
  ========================================
  
  ===========1:_with_root_table===========
  _with_root_table(value) =
    _root_table(value, _Doc.Empty) -> RootDoc &
    (_ws > _tables(value, RootDoc)) | const(RootDoc)
  ========================================
  0000    | PushUnderscoreVar
  0001    | GetConstant 13: _root_table
  0003    | GetLocal l0
  0005    | CallFunctionConstant 14: _Doc.Empty
  0007    | CallFunction 2
  0009    | JumpIfFailure 9 -> 14
  0012    | BindLocal l1
  0014    | TakeRight 14 -> 40
  0017    | SetInputMark
  0018    | CallFunctionConstant 15: _ws
  0020    | TakeRight 20 -> 31
  0023    | GetConstant 16: _tables
  0025    | GetLocalMove l0
  0027    | GetLocal l1
  0029    | CallFunction 2
  0031    | Or 31 -> 40
  0034    | GetConstant 17: const
  0036    | GetLocalMove l1
  0038    | CallTailFunction 1
  0040    | End
  ========================================
  
  =============1:_root_table==============
  _root_table(value, Doc) =
    _table_body(value, [], Doc)
  ========================================
  0000    | GetConstant 18: _table_body
  0002    | GetLocalMove l0
  0004    | PushEmptyArray
  0005    | GetLocalMove l1
  0007    | CallTailFunction 3
  0009    | End
  ========================================
  
  ============1:_no_root_table============
  _no_root_table(value) =
    _table(value, _Doc.Empty) | _array_of_tables(value, _Doc.Empty) -> NewDoc &
    _tables(value, NewDoc)
  ========================================
  0000    | PushUnderscoreVar
  0001    | SetInputMark
  0002    | GetConstant 95: _table
  0004    | GetLocal l0
  0006    | CallFunctionConstant 14: _Doc.Empty
  0008    | CallFunction 2
  0010    | Or 10 -> 21
  0013    | GetConstant 96: _array_of_tables
  0015    | GetLocal l0
  0017    | CallFunctionConstant 14: _Doc.Empty
  0019    | CallFunction 2
  0021    | JumpIfFailure 21 -> 26
  0024    | BindLocal l1
  0026    | TakeRight 26 -> 37
  0029    | GetConstant 16: _tables
  0031    | GetLocalMove l0
  0033    | GetLocalMove l1
  0035    | CallTailFunction 2
  0037    | End
  ========================================
  
  ===============1:_tables================
  _tables(value, Doc) =
    _ws >
    _table(value, Doc) | _array_of_tables(value, Doc) -> NewDoc ?
    _tables(value, NewDoc) :
    const(Doc)
  ========================================
  0000    | PushUnderscoreVar
  0001    | SetInputMark
  0002    | SetInputMark
  0003    | CallFunctionConstant 15: _ws
  0005    | TakeRight 5 -> 16
  0008    | GetConstant 95: _table
  0010    | GetLocal l0
  0012    | GetLocal l1
  0014    | CallFunction 2
  0016    | Or 16 -> 27
  0019    | GetConstant 96: _array_of_tables
  0021    | GetLocal l0
  0023    | GetLocal l1
  0025    | CallFunction 2
  0027    | JumpIfFailure 27 -> 32
  0030    | BindLocal l2
  0032    | ConditionalThen 32 -> 46
  0035    | GetConstant 16: _tables
  0037    | GetLocalMove l0
  0039    | GetLocalMove l2
  0041    | CallTailFunction 2
  0043    | Jump 43 -> 52
  0046    | GetConstant 17: const
  0048    | GetLocalMove l1
  0050    | CallTailFunction 1
  0052    | End
  ========================================
  
  ================1:_table================
  _table(value, Doc) =
    _table_header -> HeaderPath & _ws_newline & (
      _table_body(value, HeaderPath, Doc) |
      const(_Doc.EnsureTableAtPath(Doc, HeaderPath))
    )
  ========================================
  0000    | PushUnderscoreVar
  0001    | CallFunctionConstant 97: _table_header
  0003    | JumpIfFailure 3 -> 8
  0006    | BindLocal l2
  0008    | TakeRight 8 -> 13
  0011    | CallFunctionConstant 20: _ws_newline
  0013    | TakeRight 13 -> 42
  0016    | SetInputMark
  0017    | GetConstant 18: _table_body
  0019    | GetLocalMove l0
  0021    | GetLocal l2
  0023    | GetLocal l1
  0025    | CallFunction 3
  0027    | Or 27 -> 42
  0030    | GetConstant 17: const
  0032    | GetConstant 98: _Doc.EnsureTableAtPath
  0034    | GetLocalMove l1
  0036    | GetLocalMove l2
  0038    | CallFunction 2
  0040    | CallTailFunction 1
  0042    | End
  ========================================
  
  ===========1:_array_of_tables===========
  _array_of_tables(value, Doc) =
    _array_of_tables_header -> HeaderPath & _ws_newline &
    default(_table_body(value, [], _Doc.Empty), _Doc.Empty) -> InnerDoc $
    _Doc.AppendAtPath(Doc, HeaderPath, InnerDoc)
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | CallFunctionConstant 101: _array_of_tables_header
  0004    | JumpIfFailure 4 -> 9
  0007    | BindLocal l2
  0009    | TakeRight 9 -> 14
  0012    | CallFunctionConstant 20: _ws_newline
  0014    | TakeRight 14 -> 47
  0017    | GetConstant 55: default
  0019    | GetConstant 102: @fn2
  0021    | CreateClosure 1
  0023    | CaptureLocal l0
  0025    | CallFunctionConstant 14: _Doc.Empty
  0027    | CallFunction 2
  0029    | JumpIfFailure 29 -> 34
  0032    | BindLocal l3
  0034    | TakeRight 34 -> 47
  0037    | GetConstant 103: _Doc.AppendAtPath
  0039    | GetLocalMove l1
  0041    | GetLocalMove l2
  0043    | GetLocalMove l3
  0045    | CallTailFunction 3
  0047    | End
  ========================================
  
  =================1:_ws==================
  _ws = maybe_many(ws | _comment)
  ========================================
  0000    | GetConstant 65: maybe_many
  0002    | GetConstant 67: @fn3
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ===============1:_ws_line===============
  _ws_line = maybe_many(spaces | _comment)
  ========================================
  0000    | GetConstant 65: maybe_many
  0002    | GetConstant 66: @fn4
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =============1:_ws_newline==============
  _ws_newline = _ws_line + (nl | end) + _ws
  ========================================
  0000    | CallFunctionConstant 62: _ws_line
  0002    | JumpIfFailure 2 -> 14
  0005    | SetInputMark
  0006    | CallFunctionConstant 63: newline
  0008    | Or 8 -> 13
  0011    | CallFunctionConstant 64: end_of_input
  0013    | Merge
  0014    | JumpIfFailure 14 -> 20
  0017    | CallFunctionConstant 15: _ws
  0019    | Merge
  0020    | End
  ========================================
  
  ==============1:_comments===============
  _comments = many_sep(_comment, ws)
  ========================================
  0000    | GetConstant 10: many_sep
  0002    | GetConstant 11: _comment
  0004    | GetConstant 9: whitespace
  0006    | CallTailFunction 2
  0008    | End
  ========================================
  
  ============1:_table_header=============
  _table_header = "[" > surround(_path, maybe(ws)) < "]"
  ========================================
  0000    | ParseChar '['
  0002    | TakeRight 2 -> 13
  0005    | GetConstant 58: surround
  0007    | GetConstant 23: _path
  0009    | GetConstant 99: @fn5
  0011    | CallFunction 2
  0013    | JumpIfFailure 13 -> 19
  0016    | ParseChar ']'
  0018    | TakeLeft
  0019    | End
  ========================================
  
  =======1:_array_of_tables_header========
  _array_of_tables_header =
    "[[" > surround(_path, maybe(ws)) < "]]"
  ========================================
  0000    | CallFunctionConstant 104: "[["
  0002    | TakeRight 2 -> 13
  0005    | GetConstant 58: surround
  0007    | GetConstant 23: _path
  0009    | GetConstant 105: @fn6
  0011    | CallFunction 2
  0013    | JumpIfFailure 13 -> 19
  0016    | CallFunctionConstant 106: "]]"
  0018    | TakeLeft
  0019    | End
  ========================================
  
  =============1:_table_body==============
  _table_body(value, HeaderPath, Doc) =
    _table_pair(value) -> [KeyPath, Val] & _ws_newline &
    const(_Doc.InsertPairAtHeaderPath(Doc, HeaderPath, KeyPath, Val)) -> NewDoc &
    _table_body(value, HeaderPath, NewDoc) | const(NewDoc)
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | MatchReserve 3
  0005    | GetConstant 19: _table_pair
  0007    | GetLocal l0
  0009    | CallFunction 1
  0011    | JumpIfFailure 11 -> 50
  0014    | MatchScrutinee r6
  0016    | MatchType r6 array fail->46
  0021    | MatchCount r6 ==2 fail->46
  0027    | MatchElem r7 r6[0]
  0032    | MatchBind l3 r7
  0035    | MatchElem r8 r6[1]
  0040    | MatchBind l4 r8
  0043    | Jump 43 -> 47
  0046    | MatchFail
  0047    | MatchRelease r6 3
  0050    | TakeRight 50 -> 55
  0053    | CallFunctionConstant 20: _ws_newline
  0055    | TakeRight 55 -> 79
  0058    | GetConstant 17: const
  0060    | GetConstant 21: _Doc.InsertPairAtHeaderPath
  0062    | GetLocalMove l2
  0064    | GetLocal l1
  0066    | GetLocalMove l3
  0068    | GetLocalMove l4
  0070    | CallFunction 4
  0072    | CallFunction 1
  0074    | JumpIfFailure 74 -> 79
  0077    | BindLocal l5
  0079    | TakeRight 79 -> 102
  0082    | SetInputMark
  0083    | GetConstant 18: _table_body
  0085    | GetLocalMove l0
  0087    | GetLocalMove l1
  0089    | GetLocal l5
  0091    | CallFunction 3
  0093    | Or 93 -> 102
  0096    | GetConstant 17: const
  0098    | GetLocalMove l5
  0100    | CallTailFunction 1
  0102    | End
  ========================================
  
  =============1:_table_pair==============
  _table_pair(value) =
    tuple2_sep(_path, surround("=", maybe(spaces)), value)
  ========================================
  0000    | GetConstant 22: tuple2_sep
  0002    | GetConstant 23: _path
  0004    | GetConstant 24: @fn7
  0006    | GetLocalMove l0
  0008    | CallTailFunction 3
  0010    | End
  ========================================
  
  ================1:_path=================
  _path = array_sep(_key, surround(".", maybe(ws)))
  ========================================
  0000    | GetConstant 25: array_sep
  0002    | GetConstant 26: _key
  0004    | GetConstant 27: @fn9
  0006    | CallTailFunction 2
  0008    | End
  ========================================
  
  =================1:_key=================
  _key =
    many(alpha | numeral | "_" | "-") |
    string.basic |
    string.literal
  ========================================
  0000    | SetInputMark
  0001    | GetConstant 28: many
  0003    | GetConstant 29: @fn11
  0005    | CallFunction 1
  0007    | Or 7 -> 18
  0010    | SetInputMark
  0011    | CallFunctionConstant 30: string.basic
  0013    | Or 13 -> 18
  0016    | CallTailFunctionConstant 31: string.literal
  0018    | End
  ========================================
  
  ===============1:_comment===============
  _comment = "#" > maybe(line)
  ========================================
  0000    | ParseChar '#'
  0002    | TakeRight 2 -> 11
  0005    | GetConstant 2: maybe
  0007    | GetConstant 12: line
  0009    | CallTailFunction 1
  0011    | End
  ========================================
  
  =============1:simple_value=============
  simple_value =
    string |
    datetime |
    number |
    boolean |
    array(simple_value) |
    inline_table(simple_value)
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 115: string
  0003    | Or 3 -> 40
  0006    | SetInputMark
  0007    | CallFunctionConstant 116: datetime
  0009    | Or 9 -> 40
  0012    | SetInputMark
  0013    | CallFunctionConstant 117: number
  0015    | Or 15 -> 40
  0018    | SetInputMark
  0019    | CallFunctionConstant 118: boolean
  0021    | Or 21 -> 40
  0024    | SetInputMark
  0025    | GetConstant 119: array
  0027    | GetConstant 1: simple_value
  0029    | CallFunction 1
  0031    | Or 31 -> 40
  0034    | GetConstant 120: inline_table
  0036    | GetConstant 1: simple_value
  0038    | CallTailFunction 1
  0040    | End
  ========================================
  
  =============1:tagged_value=============
  tagged_value =
    string |
    _tag($"datetime", $"offset", datetime.offset) |
    _tag($"datetime", $"local", datetime.local) |
    _tag($"datetime", $"date-local", datetime.local_date) |
    _tag($"datetime", $"time-local", datetime.local_time) |
    number.binary_integer |
    number.octal_integer |
    number.hex_integer |
    _tag($"float", $"infinity", number.infinity) |
    _tag($"float", $"not-a-number", number.not_a_number) |
    number.float |
    number.integer |
    boolean |
    array(tagged_value) |
    inline_table(tagged_value)
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 115: string
  0003    | Or 3 -> 154
  0006    | SetInputMark
  0007    | GetConstant 209: _tag
  0009    | PushString2 "datetime"
  0012    | PushString2 "offset"
  0015    | GetConstant 131: datetime.offset
  0017    | CallFunction 3
  0019    | Or 19 -> 154
  0022    | SetInputMark
  0023    | GetConstant 209: _tag
  0025    | PushString2 "datetime"
  0028    | PushString2 "local"
  0031    | GetConstant 132: datetime.local
  0033    | CallFunction 3
  0035    | Or 35 -> 154
  0038    | SetInputMark
  0039    | GetConstant 209: _tag
  0041    | PushString2 "datetime"
  0044    | PushString2 "date-local"
  0047    | GetConstant 133: datetime.local_date
  0049    | CallFunction 3
  0051    | Or 51 -> 154
  0054    | SetInputMark
  0055    | GetConstant 209: _tag
  0057    | PushString2 "datetime"
  0060    | PushString2 "time-local"
  0063    | GetConstant 134: datetime.local_time
  0065    | CallFunction 3
  0067    | Or 67 -> 154
  0070    | SetInputMark
  0071    | CallFunctionConstant 148: number.binary_integer
  0073    | Or 73 -> 154
  0076    | SetInputMark
  0077    | CallFunctionConstant 149: number.octal_integer
  0079    | Or 79 -> 154
  0082    | SetInputMark
  0083    | CallFunctionConstant 150: number.hex_integer
  0085    | Or 85 -> 154
  0088    | SetInputMark
  0089    | GetConstant 209: _tag
  0091    | PushString2 "float"
  0094    | PushString2 "infinity"
  0097    | GetConstant 151: number.infinity
  0099    | CallFunction 3
  0101    | Or 101 -> 154
  0104    | SetInputMark
  0105    | GetConstant 209: _tag
  0107    | PushString2 "float"
  0110    | PushString2 "not-a-number"
  0113    | GetConstant 152: number.not_a_number
  0115    | CallFunction 3
  0117    | Or 117 -> 154
  0120    | SetInputMark
  0121    | CallFunctionConstant 153: number.float
  0123    | Or 123 -> 154
  0126    | SetInputMark
  0127    | CallFunctionConstant 154: number.integer
  0129    | Or 129 -> 154
  0132    | SetInputMark
  0133    | CallFunctionConstant 118: boolean
  0135    | Or 135 -> 154
  0138    | SetInputMark
  0139    | GetConstant 119: array
  0141    | GetConstant 208: tagged_value
  0143    | CallFunction 1
  0145    | Or 145 -> 154
  0148    | GetConstant 120: inline_table
  0150    | GetConstant 208: tagged_value
  0152    | CallTailFunction 1
  0154    | End
  ========================================
  
  =================1:_tag=================
  _tag(Type, Subtype, value) =
    value -> Value $ {"type": Type, "subtype": Subtype, "value": Value}
  ========================================
  0000    | PushUnderscoreVar
  0001    | CallFunctionLocal l2
  0003    | JumpIfFailure 3 -> 8
  0006    | BindLocal l3
  0008    | TakeRight 8 -> 34
  0011    | GetConstantMutable 210: {_0_, _1_, _2_}
  0013    | PushString2 "type"
  0016    | GetLocalMove l0
  0018    | InsertKeyVal 0
  0020    | PushString2 "subtype"
  0023    | GetLocalMove l1
  0025    | InsertKeyVal 1
  0027    | PushString2 "value"
  0030    | GetLocalMove l3
  0032    | InsertKeyVal 2
  0034    | End
  ========================================
  
  ================1:string================
  string =
    string.multi_line_basic |
    string.multi_line_literal |
    string.basic |
    string.literal
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 121: string.multi_line_basic
  0003    | Or 3 -> 20
  0006    | SetInputMark
  0007    | CallFunctionConstant 122: string.multi_line_literal
  0009    | Or 9 -> 20
  0012    | SetInputMark
  0013    | CallFunctionConstant 30: string.basic
  0015    | Or 15 -> 20
  0018    | CallTailFunctionConstant 31: string.literal
  0020    | End
  ========================================
  
  ===============1:datetime===============
  datetime =
    datetime.offset |
    datetime.local |
    datetime.local_date |
    datetime.local_time
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 131: datetime.offset
  0003    | Or 3 -> 20
  0006    | SetInputMark
  0007    | CallFunctionConstant 132: datetime.local
  0009    | Or 9 -> 20
  0012    | SetInputMark
  0013    | CallFunctionConstant 133: datetime.local_date
  0015    | Or 15 -> 20
  0018    | CallTailFunctionConstant 134: datetime.local_time
  0020    | End
  ========================================
  
  ================1:number================
  number =
    number.binary_integer |
    number.octal_integer |
    number.hex_integer |
    number.infinity |
    number.not_a_number |
    number.float |
    number.integer
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 148: number.binary_integer
  0003    | Or 3 -> 38
  0006    | SetInputMark
  0007    | CallFunctionConstant 149: number.octal_integer
  0009    | Or 9 -> 38
  0012    | SetInputMark
  0013    | CallFunctionConstant 150: number.hex_integer
  0015    | Or 15 -> 38
  0018    | SetInputMark
  0019    | CallFunctionConstant 151: number.infinity
  0021    | Or 21 -> 38
  0024    | SetInputMark
  0025    | CallFunctionConstant 152: number.not_a_number
  0027    | Or 27 -> 38
  0030    | SetInputMark
  0031    | CallFunctionConstant 153: number.float
  0033    | Or 33 -> 38
  0036    | CallTailFunctionConstant 154: number.integer
  0038    | End
  ========================================
  
  ===============1:boolean================
  boolean = !stdlib.boolean("true", "false")
  ========================================
  0000    | GetConstant 200: boolean
  0002    | PushString2 "true"
  0005    | PushString2 "false"
  0008    | CallTailFunction 2
  0010    | End
  ========================================
  
  ================1:array=================
  array(elem) =
    "[" > _ws > default(
      array_sep(surround(elem, _ws), ",") < maybe(surround(",", _ws)),
      []
    ) < _ws < "]"
  ========================================
  0000    | ParseChar '['
  0002    | TakeRight 2 -> 7
  0005    | CallFunctionConstant 15: _ws
  0007    | TakeRight 7 -> 21
  0010    | GetConstant 55: default
  0012    | GetConstant 201: @fn12
  0014    | CreateClosure 1
  0016    | CaptureLocal l0
  0018    | PushEmptyArray
  0019    | CallFunction 2
  0021    | JumpIfFailure 21 -> 27
  0024    | CallFunctionConstant 15: _ws
  0026    | TakeLeft
  0027    | JumpIfFailure 27 -> 33
  0030    | ParseChar ']'
  0032    | TakeLeft
  0033    | End
  ========================================
  
  =============1:inline_table=============
  inline_table(value) =
    _empty_inline_table | _nonempty_inline_table(value) -> InlineDoc $
    _Doc.Value(InlineDoc)
  ========================================
  0000    | PushUnderscoreVar
  0001    | SetInputMark
  0002    | CallFunctionConstant 204: _empty_inline_table
  0004    | Or 4 -> 13
  0007    | GetConstant 205: _nonempty_inline_table
  0009    | GetLocalMove l0
  0011    | CallFunction 1
  0013    | JumpIfFailure 13 -> 18
  0016    | BindLocal l1
  0018    | TakeRight 18 -> 27
  0021    | GetConstant 7: _Doc.Value
  0023    | GetLocalMove l1
  0025    | CallTailFunction 1
  0027    | End
  ========================================
  
  =========1:_empty_inline_table==========
  _empty_inline_table = "{" > maybe(spaces) < "}" $ _Doc.Empty
  ========================================
  0000    | ParseChar '{'
  0002    | TakeRight 2 -> 11
  0005    | GetConstant 2: maybe
  0007    | GetConstant 61: spaces
  0009    | CallFunction 1
  0011    | JumpIfFailure 11 -> 17
  0014    | ParseChar '}'
  0016    | TakeLeft
  0017    | TakeRight 17 -> 22
  0020    | CallTailFunctionConstant 14: _Doc.Empty
  0022    | End
  ========================================
  
  ========1:_nonempty_inline_table========
  _nonempty_inline_table(value) =
    "{" > maybe(spaces) >
    _inline_table_pair(value, _Doc.Empty) -> DocWithFirstPair &
    _inline_table_body(value, DocWithFirstPair)
    < maybe(spaces) < "}"
  ========================================
  0000    | PushUnderscoreVar
  0001    | ParseChar '{'
  0003    | TakeRight 3 -> 12
  0006    | GetConstant 2: maybe
  0008    | GetConstant 61: spaces
  0010    | CallFunction 1
  0012    | TakeRight 12 -> 23
  0015    | GetConstant 206: _inline_table_pair
  0017    | GetLocal l0
  0019    | CallFunctionConstant 14: _Doc.Empty
  0021    | CallFunction 2
  0023    | JumpIfFailure 23 -> 28
  0026    | BindLocal l1
  0028    | TakeRight 28 -> 55
  0031    | GetConstant 207: _inline_table_body
  0033    | GetLocalMove l0
  0035    | GetLocalMove l1
  0037    | CallFunction 2
  0039    | JumpIfFailure 39 -> 49
  0042    | GetConstant 2: maybe
  0044    | GetConstant 61: spaces
  0046    | CallFunction 1
  0048    | TakeLeft
  0049    | JumpIfFailure 49 -> 55
  0052    | ParseChar '}'
  0054    | TakeLeft
  0055    | End
  ========================================
  
  ==========1:_inline_table_body==========
  _inline_table_body(value, Doc) =
    "," > _inline_table_pair(value, Doc) -> NewDoc ?
    _inline_table_body(value, NewDoc) :
    const(Doc)
  ========================================
  0000    | PushUnderscoreVar
  0001    | SetInputMark
  0002    | ParseChar ','
  0004    | TakeRight 4 -> 15
  0007    | GetConstant 206: _inline_table_pair
  0009    | GetLocal l0
  0011    | GetLocal l1
  0013    | CallFunction 2
  0015    | JumpIfFailure 15 -> 20
  0018    | BindLocal l2
  0020    | ConditionalThen 20 -> 34
  0023    | GetConstant 207: _inline_table_body
  0025    | GetLocalMove l0
  0027    | GetLocalMove l2
  0029    | CallTailFunction 2
  0031    | Jump 31 -> 40
  0034    | GetConstant 17: const
  0036    | GetLocalMove l1
  0038    | CallTailFunction 1
  0040    | End
  ========================================
  
  ==========1:_inline_table_pair==========
  _inline_table_pair(value, Doc) =
    maybe(spaces) &
    _path -> Key &
    maybe(spaces) & "=" & maybe(spaces) &
    value -> Val &
    maybe(spaces) $
    _Doc.InsertAtPath(Doc, Key, Val)
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | GetConstant 2: maybe
  0004    | GetConstant 61: spaces
  0006    | CallFunction 1
  0008    | TakeRight 8 -> 18
  0011    | CallFunctionConstant 23: _path
  0013    | JumpIfFailure 13 -> 18
  0016    | BindLocal l2
  0018    | TakeRight 18 -> 27
  0021    | GetConstant 2: maybe
  0023    | GetConstant 61: spaces
  0025    | CallFunction 1
  0027    | TakeRight 27 -> 32
  0030    | ParseChar '='
  0032    | TakeRight 32 -> 41
  0035    | GetConstant 2: maybe
  0037    | GetConstant 61: spaces
  0039    | CallFunction 1
  0041    | TakeRight 41 -> 51
  0044    | CallFunctionLocal l0
  0046    | JumpIfFailure 46 -> 51
  0049    | BindLocal l3
  0051    | TakeRight 51 -> 73
  0054    | GetConstant 2: maybe
  0056    | GetConstant 61: spaces
  0058    | CallFunction 1
  0060    | TakeRight 60 -> 73
  0063    | GetConstant 68: _Doc.InsertAtPath
  0065    | GetLocalMove l1
  0067    | GetLocalMove l2
  0069    | GetLocalMove l3
  0071    | CallTailFunction 3
  0073    | End
  ========================================
  
  =======1:string.multi_line_basic========
  string.multi_line_basic =
    skip(`"""`) + skip(maybe(nl)) +
    default(
      many_until(
        _escaped_ctrl_char | _escaped_unicode |
        ws | (`\` + ws > "") | unless(char, ctrl_char | `\`),
        `"""`
      ),
      $""
    )
    + skip(`"""`) + (`"` * 0..2)
  ========================================
  0000    | GetConstant 123: skip
  0002    | PushString2 """""
  0005    | CallFunction 1
  0007    | JumpIfFailure 7 -> 17
  0010    | GetConstant 123: skip
  0012    | GetConstant 124: @fn15
  0014    | CallFunction 1
  0016    | Merge
  0017    | JumpIfFailure 17 -> 28
  0020    | GetConstant 55: default
  0022    | GetConstant 125: @fn16
  0024    | PushEmptyString
  0025    | CallFunction 2
  0027    | Merge
  0028    | JumpIfFailure 28 -> 39
  0031    | GetConstant 123: skip
  0033    | PushString2 """""
  0036    | CallFunction 1
  0038    | Merge
  0039    | JumpIfFailure 39 -> 94
  0042    | PushNull
  0043    | PushNumberStringZero
  0044    | ValidateRepeatPattern
  0045    | JumpIfZero 45 -> 63
  0048    | Swap
  0049    | ParseChar '"'
  0051    | Merge
  0052    | JumpIfFailure 52 -> 91
  0055    | Swap
  0056    | Decrement
  0057    | JumpIfZero 57 -> 63
  0060    | JumpBack 60 -> 48
  0063    | Drop
  0064    | PushNumberStringTwo
  0065    | PushNumberStringZero
  0066    | NegateNumber
  0067    | Merge
  0068    | ValidateRepeatPattern
  0069    | JumpIfZero 69 -> 92
  0072    | Swap
  0073    | SetInputMark
  0074    | ParseChar '"'
  0076    | JumpIfFailure 76 -> 89
  0079    | PopInputMark
  0080    | Merge
  0081    | Swap
  0082    | Decrement
  0083    | JumpIfZero 83 -> 92
  0086    | JumpBack 86 -> 72
  0089    | ResetInput
  0090    | Drop
  0091    | Swap
  0092    | Drop
  0093    | Merge
  0094    | End
  ========================================
  
  ======1:string.multi_line_literal=======
  string.multi_line_literal =
    skip(`'''`) + skip(maybe(nl)) +
    default(many_until(char, `'''`), $"")
    + skip(`'''`) + (`'` * 0..2)
  ========================================
  0000    | GetConstant 123: skip
  0002    | PushString2 "'''"
  0005    | CallFunction 1
  0007    | JumpIfFailure 7 -> 17
  0010    | GetConstant 123: skip
  0012    | GetConstant 129: @fn19
  0014    | CallFunction 1
  0016    | Merge
  0017    | JumpIfFailure 17 -> 28
  0020    | GetConstant 55: default
  0022    | GetConstant 130: @fn20
  0024    | PushEmptyString
  0025    | CallFunction 2
  0027    | Merge
  0028    | JumpIfFailure 28 -> 39
  0031    | GetConstant 123: skip
  0033    | PushString2 "'''"
  0036    | CallFunction 1
  0038    | Merge
  0039    | JumpIfFailure 39 -> 94
  0042    | PushNull
  0043    | PushNumberStringZero
  0044    | ValidateRepeatPattern
  0045    | JumpIfZero 45 -> 63
  0048    | Swap
  0049    | ParseChar '''
  0051    | Merge
  0052    | JumpIfFailure 52 -> 91
  0055    | Swap
  0056    | Decrement
  0057    | JumpIfZero 57 -> 63
  0060    | JumpBack 60 -> 48
  0063    | Drop
  0064    | PushNumberStringTwo
  0065    | PushNumberStringZero
  0066    | NegateNumber
  0067    | Merge
  0068    | ValidateRepeatPattern
  0069    | JumpIfZero 69 -> 92
  0072    | Swap
  0073    | SetInputMark
  0074    | ParseChar '''
  0076    | JumpIfFailure 76 -> 89
  0079    | PopInputMark
  0080    | Merge
  0081    | Swap
  0082    | Decrement
  0083    | JumpIfZero 83 -> 92
  0086    | JumpBack 86 -> 72
  0089    | ResetInput
  0090    | Drop
  0091    | Swap
  0092    | Drop
  0093    | Merge
  0094    | End
  ========================================
  
  =============1:string.basic=============
  string.basic = '"' > _string.basic_body < '"'
  ========================================
  0000    | ParseChar '"'
  0002    | TakeRight 2 -> 7
  0005    | CallFunctionConstant 34: _string.basic_body
  0007    | JumpIfFailure 7 -> 13
  0010    | ParseChar '"'
  0012    | TakeLeft
  0013    | End
  ========================================
  
  ==========1:_string.basic_body==========
  _string.basic_body =
    many(
      _escaped_ctrl_char |
      _escaped_unicode |
      unless(char, ctrl_char | `\` | '"')
    ) | const($"")
  ========================================
  0000    | SetInputMark
  0001    | GetConstant 28: many
  0003    | GetConstant 35: @fn21
  0005    | CallFunction 1
  0007    | Or 7 -> 15
  0010    | GetConstant 17: const
  0012    | PushEmptyString
  0013    | CallTailFunction 1
  0015    | End
  ========================================
  
  ============1:string.literal============
  string.literal = "'" > default(chars_until("'"), $"") < "'"
  ========================================
  0000    | ParseChar '''
  0002    | TakeRight 2 -> 12
  0005    | GetConstant 55: default
  0007    | GetConstant 56: @fn23
  0009    | PushEmptyString
  0010    | CallFunction 2
  0012    | JumpIfFailure 12 -> 18
  0015    | ParseChar '''
  0017    | TakeLeft
  0018    | End
  ========================================
  
  ==========1:_escaped_ctrl_char==========
  _escaped_ctrl_char =
    (`\"` $ `"`) |
    (`\\` $ `\`) |
    (`\b` $ "\b") |
    (`\f` $ "\f") |
    (`\n` $ "\n") |
    (`\r` $ "\r") |
    (`\t` $ "\t")
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 41: "\""
  0003    | TakeRight 3 -> 9
  0006    | PushString2 """
  0009    | Or 9 -> 80
  0012    | SetInputMark
  0013    | CallFunctionConstant 42: "\\"
  0015    | TakeRight 15 -> 21
  0018    | PushString2 "\"
  0021    | Or 21 -> 80
  0024    | SetInputMark
  0025    | CallFunctionConstant 43: "\b"
  0027    | TakeRight 27 -> 33
  0030    | PushString2 "\x08" (esc)
  0033    | Or 33 -> 80
  0036    | SetInputMark
  0037    | CallFunctionConstant 44: "\f"
  0039    | TakeRight 39 -> 45
  0042    | PushString2 "\x0c" (esc)
  0045    | Or 45 -> 80
  0048    | SetInputMark
  0049    | CallFunctionConstant 45: "\n"
  0051    | TakeRight 51 -> 57
  0054    | PushString2 "
  "
  0057    | Or 57 -> 80
  0060    | SetInputMark
  0061    | CallFunctionConstant 46: "\r"
  0063    | TakeRight 63 -> 69
  0066    | PushString2 "\r (no-eol) (esc)
  "
  0069    | Or 69 -> 80
  0072    | CallFunctionConstant 47: "\t"
  0074    | TakeRight 74 -> 80
  0077    | PushString2 "\t" (esc)
  0080    | End
  ========================================
  
  ===========1:_escaped_unicode===========
  _escaped_unicode =
    (`\u` > (hex_numeral * 4) -> U $ @Codepoint(U)) |
    (`\U` > (hex_numeral * 8) -> U $ @Codepoint(U))
  ========================================
  0000    | PushUnderscoreVar
  0001    | SetInputMark
  0002    | CallFunctionConstant 48: "\u"
  0004    | TakeRight 4 -> 31
  0007    | PushNull
  0008    | GetConstant 49: 4
  0010    | ValidateRepeatPattern
  0011    | JumpIfZero 11 -> 30
  0014    | Swap
  0015    | CallFunctionConstant 50: hex_numeral
  0017    | Merge
  0018    | JumpIfFailure 18 -> 29
  0021    | Swap
  0022    | Decrement
  0023    | JumpIfZero 23 -> 30
  0026    | JumpBack 26 -> 14
  0029    | Swap
  0030    | Drop
  0031    | JumpIfFailure 31 -> 36
  0034    | BindLocal l0
  0036    | TakeRight 36 -> 45
  0039    | GetConstant 51: @Codepoint
  0041    | GetLocal l0
  0043    | CallFunction 1
  0045    | Or 45 -> 91
  0048    | CallFunctionConstant 52: "\U"
  0050    | TakeRight 50 -> 77
  0053    | PushNull
  0054    | GetConstant 53: 8
  0056    | ValidateRepeatPattern
  0057    | JumpIfZero 57 -> 76
  0060    | Swap
  0061    | CallFunctionConstant 50: hex_numeral
  0063    | Merge
  0064    | JumpIfFailure 64 -> 75
  0067    | Swap
  0068    | Decrement
  0069    | JumpIfZero 69 -> 76
  0072    | JumpBack 72 -> 60
  0075    | Swap
  0076    | Drop
  0077    | JumpIfFailure 77 -> 82
  0080    | BindLocal l0
  0082    | TakeRight 82 -> 91
  0085    | GetConstant 51: @Codepoint
  0087    | GetLocalMove l0
  0089    | CallTailFunction 1
  0091    | End
  ========================================
  
  ===========1:datetime.offset============
  datetime.offset = datetime.local_date + ("T" | "t" | " ") + _datetime.time_offset
  ========================================
  0000    | CallFunctionConstant 133: datetime.local_date
  0002    | JumpIfFailure 2 -> 20
  0005    | SetInputMark
  0006    | ParseChar 'T'
  0008    | Or 8 -> 19
  0011    | SetInputMark
  0012    | ParseChar 't'
  0014    | Or 14 -> 19
  0017    | ParseChar ' '
  0019    | Merge
  0020    | JumpIfFailure 20 -> 26
  0023    | CallFunctionConstant 135: _datetime.time_offset
  0025    | Merge
  0026    | End
  ========================================
  
  ============1:datetime.local============
  datetime.local = datetime.local_date + ("T" | "t" | " ") + datetime.local_time
  ========================================
  0000    | CallFunctionConstant 133: datetime.local_date
  0002    | JumpIfFailure 2 -> 20
  0005    | SetInputMark
  0006    | ParseChar 'T'
  0008    | Or 8 -> 19
  0011    | SetInputMark
  0012    | ParseChar 't'
  0014    | Or 14 -> 19
  0017    | ParseChar ' '
  0019    | Merge
  0020    | JumpIfFailure 20 -> 26
  0023    | CallFunctionConstant 134: datetime.local_time
  0025    | Merge
  0026    | End
  ========================================
  
  =========1:datetime.local_date==========
  datetime.local_date =
    _datetime.year + "-" + _datetime.month + "-" + _datetime.mday
  ========================================
  0000    | CallFunctionConstant 136: _datetime.year
  0002    | JumpIfFailure 2 -> 8
  0005    | ParseChar '-'
  0007    | Merge
  0008    | JumpIfFailure 8 -> 14
  0011    | CallFunctionConstant 137: _datetime.month
  0013    | Merge
  0014    | JumpIfFailure 14 -> 20
  0017    | ParseChar '-'
  0019    | Merge
  0020    | JumpIfFailure 20 -> 26
  0023    | CallFunctionConstant 138: _datetime.mday
  0025    | Merge
  0026    | End
  ========================================
  
  ============1:_datetime.year============
  _datetime.year = numeral * 4
  ========================================
  0000    | PushNull
  0001    | GetConstant 49: 4
  0003    | ValidateRepeatPattern
  0004    | JumpIfZero 4 -> 23
  0007    | Swap
  0008    | CallFunctionConstant 33: numeral
  0010    | Merge
  0011    | JumpIfFailure 11 -> 22
  0014    | Swap
  0015    | Decrement
  0016    | JumpIfZero 16 -> 23
  0019    | JumpBack 19 -> 7
  0022    | Swap
  0023    | Drop
  0024    | End
  ========================================
  
  ===========1:_datetime.month============
  _datetime.month = ("0" + "1".."9") | ("1" + "0".."2")
  ========================================
  0000    | SetInputMark
  0001    | ParseChar '0'
  0003    | JumpIfFailure 3 -> 10
  0006    | ParseCodepointRange '1'..'9'
  0009    | Merge
  0010    | Or 10 -> 22
  0013    | ParseChar '1'
  0015    | JumpIfFailure 15 -> 22
  0018    | ParseCodepointRange '0'..'2'
  0021    | Merge
  0022    | End
  ========================================
  
  ============1:_datetime.mday============
  _datetime.mday = ("0" + "1".."9") | ("1".."2" + "0".."9") | "30" | "31"
  ========================================
  0000    | SetInputMark
  0001    | ParseChar '0'
  0003    | JumpIfFailure 3 -> 10
  0006    | ParseCodepointRange '1'..'9'
  0009    | Merge
  0010    | Or 10 -> 35
  0013    | SetInputMark
  0014    | ParseCodepointRange '1'..'2'
  0017    | JumpIfFailure 17 -> 24
  0020    | ParseCodepointRange '0'..'9'
  0023    | Merge
  0024    | Or 24 -> 35
  0027    | SetInputMark
  0028    | CallFunctionConstant 139: "30"
  0030    | Or 30 -> 35
  0033    | CallTailFunctionConstant 140: "31"
  0035    | End
  ========================================
  
  =========1:datetime.local_time==========
  datetime.local_time =
    _datetime.hours + ":" +
    _datetime.minutes + ":" +
    _datetime.seconds +
    maybe("." + (numeral * 1..9))
  ========================================
  0000    | CallFunctionConstant 142: _datetime.hours
  0002    | JumpIfFailure 2 -> 8
  0005    | ParseChar ':'
  0007    | Merge
  0008    | JumpIfFailure 8 -> 14
  0011    | CallFunctionConstant 143: _datetime.minutes
  0013    | Merge
  0014    | JumpIfFailure 14 -> 20
  0017    | ParseChar ':'
  0019    | Merge
  0020    | JumpIfFailure 20 -> 26
  0023    | CallFunctionConstant 144: _datetime.seconds
  0025    | Merge
  0026    | JumpIfFailure 26 -> 36
  0029    | GetConstant 2: maybe
  0031    | GetConstant 145: @fn24
  0033    | CallFunction 1
  0035    | Merge
  0036    | End
  ========================================
  
  ========1:_datetime.time_offset=========
  _datetime.time_offset = datetime.local_time + ("Z" | "z" | _datetime.time_numoffset)
  ========================================
  0000    | CallFunctionConstant 134: datetime.local_time
  0002    | JumpIfFailure 2 -> 20
  0005    | SetInputMark
  0006    | ParseChar 'Z'
  0008    | Or 8 -> 19
  0011    | SetInputMark
  0012    | ParseChar 'z'
  0014    | Or 14 -> 19
  0017    | CallFunctionConstant 141: _datetime.time_numoffset
  0019    | Merge
  0020    | End
  ========================================
  
  =======1:_datetime.time_numoffset=======
  _datetime.time_numoffset = ("+" | "-") + _datetime.hours + ":" + _datetime.minutes
  ========================================
  0000    | SetInputMark
  0001    | ParseChar '+'
  0003    | Or 3 -> 8
  0006    | ParseChar '-'
  0008    | JumpIfFailure 8 -> 14
  0011    | CallFunctionConstant 142: _datetime.hours
  0013    | Merge
  0014    | JumpIfFailure 14 -> 20
  0017    | ParseChar ':'
  0019    | Merge
  0020    | JumpIfFailure 20 -> 26
  0023    | CallFunctionConstant 143: _datetime.minutes
  0025    | Merge
  0026    | End
  ========================================
  
  ===========1:_datetime.hours============
  _datetime.hours = ("0".."1" + "0".."9") | ("2" + "0".."3")
  ========================================
  0000    | SetInputMark
  0001    | ParseCodepointRange '0'..'1'
  0004    | JumpIfFailure 4 -> 11
  0007    | ParseCodepointRange '0'..'9'
  0010    | Merge
  0011    | Or 11 -> 23
  0014    | ParseChar '2'
  0016    | JumpIfFailure 16 -> 23
  0019    | ParseCodepointRange '0'..'3'
  0022    | Merge
  0023    | End
  ========================================
  
  ==========1:_datetime.minutes===========
  _datetime.minutes = "0".."5" + "0".."9"
  ========================================
  0000    | ParseCodepointRange '0'..'5'
  0003    | JumpIfFailure 3 -> 10
  0006    | ParseCodepointRange '0'..'9'
  0009    | Merge
  0010    | End
  ========================================
  
  ==========1:_datetime.seconds===========
  _datetime.seconds = ("0".."5" + "0".."9") | "60"
  ========================================
  0000    | SetInputMark
  0001    | ParseCodepointRange '0'..'5'
  0004    | JumpIfFailure 4 -> 11
  0007    | ParseCodepointRange '0'..'9'
  0010    | Merge
  0011    | Or 11 -> 16
  0014    | CallTailFunctionConstant 146: "60"
  0016    | End
  ========================================
  
  ============1:number.integer============
  number.integer = as_number(
    _number.sign +
    _number.integer_part
  )
  ========================================
  0000    | GetConstant 187: as_number
  0002    | GetConstant 199: @fn25
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =============1:_number.sign=============
  _number.sign = maybe("-" | skip("+"))
  ========================================
  0000    | GetConstant 2: maybe
  0002    | GetConstant 193: @fn26
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =========1:_number.integer_part=========
  _number.integer_part =
    ("1".."9" + many(maybe("_") > numeral)) | numeral
  ========================================
  0000    | SetInputMark
  0001    | ParseCodepointRange '1'..'9'
  0004    | JumpIfFailure 4 -> 14
  0007    | GetConstant 28: many
  0009    | GetConstant 194: @fn27
  0011    | CallFunction 1
  0013    | Merge
  0014    | Or 14 -> 19
  0017    | CallTailFunctionConstant 33: numeral
  0019    | End
  ========================================
  
  =============1:number.float=============
  number.float = as_number(
    _number.sign +
    _number.integer_part + (
      (_number.fraction_part + maybe(_number.exponent_part)) |
      _number.exponent_part
    )
  )
  ========================================
  0000    | GetConstant 187: as_number
  0002    | GetConstant 188: @fn28
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ========1:_number.fraction_part=========
  _number.fraction_part = "." + many_sep(numerals, maybe("_"))
  ========================================
  0000    | ParseChar '.'
  0002    | JumpIfFailure 2 -> 14
  0005    | GetConstant 10: many_sep
  0007    | GetConstant 195: numerals
  0009    | GetConstant 196: @fn29
  0011    | CallFunction 2
  0013    | Merge
  0014    | End
  ========================================
  
  ========1:_number.exponent_part=========
  _number.exponent_part =
    ("e" | "E") + maybe("-" | "+") + many_sep(numerals, maybe("_"))
  ========================================
  0000    | SetInputMark
  0001    | ParseChar 'e'
  0003    | Or 3 -> 8
  0006    | ParseChar 'E'
  0008    | JumpIfFailure 8 -> 18
  0011    | GetConstant 2: maybe
  0013    | GetConstant 197: @fn30
  0015    | CallFunction 1
  0017    | Merge
  0018    | JumpIfFailure 18 -> 30
  0021    | GetConstant 10: many_sep
  0023    | GetConstant 195: numerals
  0025    | GetConstant 198: @fn31
  0027    | CallFunction 2
  0029    | Merge
  0030    | End
  ========================================
  
  ===========1:number.infinity============
  number.infinity = maybe("+" | "-") + "inf"
  ========================================
  0000    | GetConstant 2: maybe
  0002    | GetConstant 183: @fn32
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 12
  0009    | CallFunctionConstant 184: "inf"
  0011    | Merge
  0012    | End
  ========================================
  
  =========1:number.not_a_number==========
  number.not_a_number = maybe("+" | "-") + "nan"
  ========================================
  0000    | GetConstant 2: maybe
  0002    | GetConstant 185: @fn33
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 12
  0009    | CallFunctionConstant 186: "nan"
  0011    | Merge
  0012    | End
  ========================================
  
  ========1:number.binary_integer=========
  number.binary_integer =
    "0b" & one_or_both(
      array_sep(0, maybe("_")) + maybe(skip("_") < peek(binary_numeral)),
      array_sep(binary_digit, maybe("_"))
    ) -> Digits $
    Num.FromBinaryDigits(Digits)
  ========================================
  0000    | PushUnderscoreVar
  0001    | CallFunctionConstant 155: "0b"
  0003    | TakeRight 3 -> 28
  0006    | GetConstant 156: one_or_both
  0008    | GetConstant 157: @fn34
  0010    | GetConstant 158: @fn37
  0012    | CallFunction 2
  0014    | JumpIfFailure 14 -> 19
  0017    | BindLocal l0
  0019    | TakeRight 19 -> 28
  0022    | GetConstant 159: Num.FromBinaryDigits
  0024    | GetLocalMove l0
  0026    | CallTailFunction 1
  0028    | End
  ========================================
  
  =========1:number.octal_integer=========
  number.octal_integer =
    "0o" & one_or_both(
      array_sep(0, maybe("_")) + maybe(skip("_") < peek(octal_numeral)),
      array_sep(octal_digit, maybe("_"))
    ) -> Digits $
    Num.FromOctalDigits(Digits)
  ========================================
  0000    | PushUnderscoreVar
  0001    | CallFunctionConstant 166: "0o"
  0003    | TakeRight 3 -> 28
  0006    | GetConstant 156: one_or_both
  0008    | GetConstant 167: @fn39
  0010    | GetConstant 168: @fn42
  0012    | CallFunction 2
  0014    | JumpIfFailure 14 -> 19
  0017    | BindLocal l0
  0019    | TakeRight 19 -> 28
  0022    | GetConstant 169: Num.FromOctalDigits
  0024    | GetLocalMove l0
  0026    | CallTailFunction 1
  0028    | End
  ========================================
  
  ==========1:number.hex_integer==========
  number.hex_integer =
    "0x" & one_or_both(
      array_sep(0, maybe("_")) + maybe(skip("_") < peek(hex_numeral)),
      array_sep(hex_digit, maybe("_"))
    ) -> Digits $
    Num.FromHexDigits(Digits)
  ========================================
  0000    | PushUnderscoreVar
  0001    | CallFunctionConstant 175: "0x"
  0003    | TakeRight 3 -> 28
  0006    | GetConstant 156: one_or_both
  0008    | GetConstant 176: @fn44
  0010    | GetConstant 177: @fn47
  0012    | CallFunction 2
  0014    | JumpIfFailure 14 -> 19
  0017    | BindLocal l0
  0019    | TakeRight 19 -> 28
  0022    | GetConstant 178: Num.FromHexDigits
  0024    | GetLocalMove l0
  0026    | CallTailFunction 1
  0028    | End
  ========================================
  
  ==============1:_Doc.Empty==============
  _Doc.Empty = {"value": {}, "type": {}}
  ========================================
  0000    | GetConstant 83: {"value": {}, "type": {}}
  0002    | End
  ========================================
  
  ==============1:_Doc.Value==============
  _Doc.Value(Doc) = Obj.Get(Doc, "value")
  ========================================
  0000    | GetConstant 80: Obj.Get
  0002    | GetLocalMove l0
  0004    | PushString2 "value"
  0007    | CallTailFunction 2
  0009    | End
  ========================================
  
  ==============1:_Doc.Type===============
  _Doc.Type(Doc) = Obj.Get(Doc, "type")
  ========================================
  0000    | GetConstant 80: Obj.Get
  0002    | GetLocalMove l0
  0004    | PushString2 "type"
  0007    | CallTailFunction 2
  0009    | End
  ========================================
  
  ===============1:_Doc.Has===============
  _Doc.Has(Doc, Key) = Obj.Has(_Doc.Type(Doc), Key)
  ========================================
  0000    | GetConstant 79: Obj.Has
  0002    | GetConstant 78: _Doc.Type
  0004    | GetLocalMove l0
  0006    | CallFunction 1
  0008    | GetLocalMove l1
  0010    | CallTailFunction 2
  0012    | End
  ========================================
  
  ===============1:_Doc.Get===============
  _Doc.Get(Doc, Key) = {
    "value": Obj.Get(_Doc.Value(Doc), Key),
    "type": Obj.Get(_Doc.Type(Doc), Key),
  }
  ========================================
  0000    | GetConstantMutable 82: {_0_, _1_}
  0002    | PushString2 "value"
  0005    | GetConstant 80: Obj.Get
  0007    | GetConstant 7: _Doc.Value
  0009    | GetLocal l0
  0011    | CallFunction 1
  0013    | GetLocal l1
  0015    | CallFunction 2
  0017    | InsertKeyVal 0
  0019    | PushString2 "type"
  0022    | GetConstant 80: Obj.Get
  0024    | GetConstant 78: _Doc.Type
  0026    | GetLocalMove l0
  0028    | CallFunction 1
  0030    | GetLocalMove l1
  0032    | CallFunction 2
  0034    | InsertKeyVal 1
  0036    | End
  ========================================
  
  =============1:_Doc.IsTable=============
  _Doc.IsTable(Doc) = Is.Object(_Doc.Type(Doc))
  ========================================
  0000    | GetConstant 81: Is.Object
  0002    | GetConstant 78: _Doc.Type
  0004    | GetLocalMove l0
  0006    | CallFunction 1
  0008    | CallTailFunction 1
  0010    | End
  ========================================
  
  =============1:_Doc.Insert==============
  _Doc.Insert(Doc, Key, Val, Type) =
    _Doc.IsTable(Doc) &
    {
      "value": Obj.Put(_Doc.Value(Doc), Key, Val),
      "type": Obj.Put(_Doc.Type(Doc), Key, Type),
    }
  ========================================
  0000    | GetConstant 75: _Doc.IsTable
  0002    | GetLocal l0
  0004    | CallFunction 1
  0006    | TakeRight 6 -> 49
  0009    | GetConstantMutable 84: {_0_, _1_}
  0011    | PushString2 "value"
  0014    | GetConstant 85: Obj.Put
  0016    | GetConstant 7: _Doc.Value
  0018    | GetLocal l0
  0020    | CallFunction 1
  0022    | GetLocal l1
  0024    | GetLocalMove l2
  0026    | CallFunction 3
  0028    | InsertKeyVal 0
  0030    | PushString2 "type"
  0033    | GetConstant 85: Obj.Put
  0035    | GetConstant 78: _Doc.Type
  0037    | GetLocalMove l0
  0039    | CallFunction 1
  0041    | GetLocalMove l1
  0043    | GetLocalMove l3
  0045    | CallFunction 3
  0047    | InsertKeyVal 1
  0049    | End
  ========================================
  
  ======1:_Doc.AppendToArrayOfTables======
  _Doc.AppendToArrayOfTables(Doc, Key, ElementDoc) =
    _Doc.Get(Doc, Key) -> {"value": Vs, "type": ["array_of_tables", Ts]} &
    _Doc.Insert(
      Doc,
      Key,
      [...Vs, _Doc.Value(ElementDoc)],
      ["array_of_tables", [...Ts, _Doc.Type(ElementDoc)]],
    )
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 5
  0004    | GetConstant 76: _Doc.Get
  0006    | GetLocal l0
  0008    | GetLocal l1
  0010    | CallFunction 2
  0012    | JumpIfFailure 12 -> 83
  0015    | MatchScrutinee r5
  0017    | MatchType r5 object fail->79
  0022    | MatchCount r5 ==2 fail->79
  0028    | MatchKey r6 r5["value"] fail->79
  0035    | MatchBind l3 r6
  0038    | MatchKey r7 r5["type"] fail->79
  0045    | MatchType r7 array fail->79
  0050    | MatchCount r7 ==2 fail->79
  0056    | MatchElem r8 r7[0]
  0061    | MatchCmp r8 == "array_of_tables" fail->79
  0068    | MatchElem r9 r7[1]
  0073    | MatchBind l4 r9
  0076    | Jump 76 -> 80
  0079    | MatchFail
  0080    | MatchRelease r5 5
  0083    | TakeRight 83 -> 140
  0086    | GetConstant 77: _Doc.Insert
  0088    | GetLocalMove l0
  0090    | GetLocalMove l1
  0092    | PushEmptyArray
  0093    | JumpIfFailure 93 -> 99
  0096    | GetLocalMove l3
  0098    | Merge
  0099    | JumpIfFailure 99 -> 113
  0102    | GetConstantMutable 112: [_]
  0104    | GetConstant 7: _Doc.Value
  0106    | GetLocal l2
  0108    | CallFunction 1
  0110    | InsertAtIndex 0
  0112    | Merge
  0113    | GetConstantMutable 113: ["array_of_tables", _]
  0115    | PushEmptyArray
  0116    | JumpIfFailure 116 -> 122
  0119    | GetLocalMove l4
  0121    | Merge
  0122    | JumpIfFailure 122 -> 136
  0125    | GetConstantMutable 114: [_]
  0127    | GetConstant 78: _Doc.Type
  0129    | GetLocalMove l2
  0131    | CallFunction 1
  0133    | InsertAtIndex 0
  0135    | Merge
  0136    | InsertAtIndex 1
  0138    | CallTailFunction 4
  0140    | End
  ========================================
  
  ==========1:_Doc.InsertAtPath===========
  _Doc.InsertAtPath(Doc, Path, Val) =
    _Doc.UpdateAtPath(Doc, Path, Val, _Doc.ValueUpdater)
  ========================================
  0000    | GetConstant 72: _Doc.UpdateAtPath
  0002    | GetLocalMove l0
  0004    | GetLocalMove l1
  0006    | GetLocalMove l2
  0008    | GetConstant 73: _Doc.ValueUpdater
  0010    | CallTailFunction 4
  0012    | End
  ========================================
  
  ========1:_Doc.EnsureTableAtPath========
  _Doc.EnsureTableAtPath(Doc, Path) =
    _Doc.UpdateAtHeaderPath(Doc, Path, {}, _Doc.MissingTableUpdater)
  ========================================
  0000    | GetConstant 69: _Doc.UpdateAtHeaderPath
  0002    | GetLocalMove l0
  0004    | GetLocalMove l1
  0006    | PushEmptyObject
  0007    | GetConstant 100: _Doc.MissingTableUpdater
  0009    | CallTailFunction 4
  0011    | End
  ========================================
  
  ==========1:_Doc.AppendAtPath===========
  _Doc.AppendAtPath(Doc, Path, ElementDoc) =
    _Doc.UpdateAtHeaderPath(Doc, Path, ElementDoc, _Doc.AppendUpdater)
  ========================================
  0000    | GetConstant 69: _Doc.UpdateAtHeaderPath
  0002    | GetLocalMove l0
  0004    | GetLocalMove l1
  0006    | GetLocalMove l2
  0008    | GetConstant 107: _Doc.AppendUpdater
  0010    | CallTailFunction 4
  0012    | End
  ========================================
  
  ==========1:_Doc.UpdateAtPath===========
  _Doc.UpdateAtPath(Doc, Path, Val, Updater) =
    Path -> [Key] ? Updater(Doc, Key, Val) :
    Path -> [Key, ...PathRest] ? (
      (
        _Doc.Has(Doc, Key) ? (
          _Doc.IsTable(_Doc.Get(Doc, Key)) &
          _Doc.UpdateAtPath(_Doc.Get(Doc, Key), PathRest, Val, Updater)
        ) :
        _Doc.UpdateAtPath(_Doc.Empty, PathRest, Val, Updater)
      ) -> InnerDoc &
      _Doc.Insert(Doc, Key, _Doc.Value(InnerDoc), _Doc.Type(InnerDoc))
    ) :
    Doc
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | MatchReserve 3
  0005    | SetInputMark
  0006    | GetLocal l1
  0008    | JumpIfFailure 8 -> 39
  0011    | MatchScrutinee r7
  0013    | MatchType r7 array fail->35
  0018    | MatchCount r7 ==1 fail->35
  0024    | MatchElem r8 r7[0]
  0029    | MatchBind l4 r8
  0032    | Jump 32 -> 36
  0035    | MatchFail
  0036    | MatchRelease r7 2
  0039    | ConditionalThen 39 -> 55
  0042    | GetLocalMove l3
  0044    | GetLocalMove l0
  0046    | GetLocalMove l4
  0048    | GetLocalMove l2
  0050    | CallTailFunction 3
  0052    | Jump 52 -> 193
  0055    | SetInputMark
  0056    | GetLocalMove l1
  0058    | JumpIfFailure 58 -> 97
  0061    | MatchScrutinee r7
  0063    | MatchType r7 array fail->93
  0068    | MatchCount r7 >=1 fail->93
  0074    | MatchElem r8 r7[0]
  0079    | MatchBind l4 r8
  0082    | MatchSlice r9 r7[1..^0]
  0087    | MatchBind l5 r9
  0090    | Jump 90 -> 94
  0093    | MatchFail
  0094    | MatchRelease r7 3
  0097    | ConditionalThen 97 -> 191
  0100    | SetInputMark
  0101    | GetConstant 74: _Doc.Has
  0103    | GetLocal l0
  0105    | GetLocal l4
  0107    | CallFunction 2
  0109    | ConditionalThen 109 -> 148
  0112    | GetConstant 75: _Doc.IsTable
  0114    | GetConstant 76: _Doc.Get
  0116    | GetLocal l0
  0118    | GetLocal l4
  0120    | CallFunction 2
  0122    | CallFunction 1
  0124    | TakeRight 124 -> 145
  0127    | GetConstant 72: _Doc.UpdateAtPath
  0129    | GetConstant 76: _Doc.Get
  0131    | GetLocal l0
  0133    | GetLocal l4
  0135    | CallFunction 2
  0137    | GetLocalMove l5
  0139    | GetLocalMove l2
  0141    | GetLocalMove l3
  0143    | CallFunction 4
  0145    | Jump 145 -> 160
  0148    | GetConstant 72: _Doc.UpdateAtPath
  0150    | CallFunctionConstant 14: _Doc.Empty
  0152    | GetLocalMove l5
  0154    | GetLocalMove l2
  0156    | GetLocalMove l3
  0158    | CallFunction 4
  0160    | JumpIfFailure 160 -> 165
  0163    | BindLocal l6
  0165    | TakeRight 165 -> 188
  0168    | GetConstant 77: _Doc.Insert
  0170    | GetLocalMove l0
  0172    | GetLocalMove l4
  0174    | GetConstant 7: _Doc.Value
  0176    | GetLocal l6
  0178    | CallFunction 1
  0180    | GetConstant 78: _Doc.Type
  0182    | GetLocalMove l6
  0184    | CallFunction 1
  0186    | CallTailFunction 4
  0188    | Jump 188 -> 193
  0191    | GetLocalMove l0
  0193    | End
  ========================================
  
  ==========1:_Doc.ValueUpdater===========
  _Doc.ValueUpdater(Doc, Key, Val) =
    _Doc.Has(Doc, Key) ? @Fail : _Doc.Insert(Doc, Key, Val, "value")
  ========================================
  0000    | SetInputMark
  0001    | GetConstant 74: _Doc.Has
  0003    | GetLocal l0
  0005    | GetLocal l1
  0007    | CallFunction 2
  0009    | ConditionalThen 9 -> 17
  0012    | CallTailFunctionConstant 86: @Fail
  0014    | Jump 14 -> 30
  0017    | GetConstant 77: _Doc.Insert
  0019    | GetLocalMove l0
  0021    | GetLocalMove l1
  0023    | GetLocalMove l2
  0025    | PushString2 "value"
  0028    | CallTailFunction 4
  0030    | End
  ========================================
  
  =======1:_Doc.MissingTableUpdater=======
  _Doc.MissingTableUpdater(Doc, Key, _Val) =
    _Doc.Has(Doc, Key) ?
    (_Doc.IsTable(_Doc.Get(Doc, Key)) & Doc) :
    _Doc.Insert(Doc, Key, {}, {})
  ========================================
  0000    | SetInputMark
  0001    | GetConstant 74: _Doc.Has
  0003    | GetLocal l0
  0005    | GetLocal l1
  0007    | CallFunction 2
  0009    | ConditionalThen 9 -> 32
  0012    | GetConstant 75: _Doc.IsTable
  0014    | GetConstant 76: _Doc.Get
  0016    | GetLocal l0
  0018    | GetLocalMove l1
  0020    | CallFunction 2
  0022    | CallFunction 1
  0024    | TakeRight 24 -> 29
  0027    | GetLocalMove l0
  0029    | Jump 29 -> 42
  0032    | GetConstant 77: _Doc.Insert
  0034    | GetLocalMove l0
  0036    | GetLocalMove l1
  0038    | PushEmptyObject
  0039    | PushEmptyObject
  0040    | CallTailFunction 4
  0042    | End
  ========================================
  
  ==========1:_Doc.AppendUpdater==========
  _Doc.AppendUpdater(Doc, Key, ElementDoc) =
    (
      _Doc.Has(Doc, Key) ? Doc :
      _Doc.Insert(Doc, Key, [], ["array_of_tables", []])
    ) -> DocWithKey &
    _Doc.AppendToArrayOfTables(DocWithKey, Key, ElementDoc)
  ========================================
  0000    | PushUnderscoreVar
  0001    | SetInputMark
  0002    | GetConstant 74: _Doc.Has
  0004    | GetLocal l0
  0006    | GetLocal l1
  0008    | CallFunction 2
  0010    | ConditionalThen 10 -> 18
  0013    | GetLocalMove l0
  0015    | Jump 15 -> 29
  0018    | GetConstant 77: _Doc.Insert
  0020    | GetLocalMove l0
  0022    | GetLocal l1
  0024    | PushEmptyArray
  0025    | GetConstant 108: ["array_of_tables", []]
  0027    | CallFunction 4
  0029    | JumpIfFailure 29 -> 34
  0032    | BindLocal l3
  0034    | TakeRight 34 -> 47
  0037    | GetConstant 109: _Doc.AppendToArrayOfTables
  0039    | GetLocalMove l3
  0041    | GetLocalMove l1
  0043    | GetLocalMove l2
  0045    | CallTailFunction 3
  0047    | End
  ========================================
  
  =====1:_Doc.InsertPairAtHeaderPath======
  _Doc.InsertPairAtHeaderPath(Doc, HeaderPath, KeyPath, Val) =
    HeaderPath -> [] ? _Doc.InsertAtPath(Doc, KeyPath, Val) :
    _Doc.UpdateAtHeaderPath(Doc, HeaderPath, [KeyPath, Val], _Doc.PairUpdater)
  ========================================
  0000    | MatchReserve 1
  0002    | SetInputMark
  0003    | GetLocal l1
  0005    | JumpIfFailure 5 -> 28
  0008    | MatchScrutinee r4
  0010    | MatchType r4 array fail->24
  0015    | MatchCount r4 ==0 fail->24
  0021    | Jump 21 -> 25
  0024    | MatchFail
  0025    | MatchRelease r4 1
  0028    | ConditionalThen 28 -> 44
  0031    | GetConstant 68: _Doc.InsertAtPath
  0033    | GetLocalMove l0
  0035    | GetLocalMove l2
  0037    | GetLocalMove l3
  0039    | CallTailFunction 3
  0041    | Jump 41 -> 64
  0044    | GetConstant 69: _Doc.UpdateAtHeaderPath
  0046    | GetLocalMove l0
  0048    | GetLocalMove l1
  0050    | GetConstantMutable 70: [_, _]
  0052    | GetLocalMove l2
  0054    | InsertAtIndex 0
  0056    | GetLocalMove l3
  0058    | InsertAtIndex 1
  0060    | GetConstant 71: _Doc.PairUpdater
  0062    | CallTailFunction 4
  0064    | End
  ========================================
  
  ===========1:_Doc.PairUpdater===========
  _Doc.PairUpdater(Doc, Key, KeyPathAndVal) =
    KeyPathAndVal -> [KeyPath, Val] &
    (_Doc.Has(Doc, Key) ? _Doc.Get(Doc, Key) : _Doc.Empty) -> SubDoc &
    _Doc.IsTable(SubDoc) &
    _Doc.InsertAtPath(SubDoc, KeyPath, Val) -> NewSubDoc &
    _Doc.Insert(Doc, Key, _Doc.Value(NewSubDoc), _Doc.Type(NewSubDoc))
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | PushUnderscoreVar
  0004    | MatchReserve 3
  0006    | GetLocalMove l2
  0008    | JumpIfFailure 8 -> 47
  0011    | MatchScrutinee r7
  0013    | MatchType r7 array fail->43
  0018    | MatchCount r7 ==2 fail->43
  0024    | MatchElem r8 r7[0]
  0029    | MatchBind l3 r8
  0032    | MatchElem r9 r7[1]
  0037    | MatchBind l4 r9
  0040    | Jump 40 -> 44
  0043    | MatchFail
  0044    | MatchRelease r7 3
  0047    | TakeRight 47 -> 80
  0050    | SetInputMark
  0051    | GetConstant 74: _Doc.Has
  0053    | GetLocal l0
  0055    | GetLocal l1
  0057    | CallFunction 2
  0059    | ConditionalThen 59 -> 73
  0062    | GetConstant 76: _Doc.Get
  0064    | GetLocal l0
  0066    | GetLocal l1
  0068    | CallFunction 2
  0070    | Jump 70 -> 75
  0073    | CallFunctionConstant 14: _Doc.Empty
  0075    | JumpIfFailure 75 -> 80
  0078    | BindLocal l5
  0080    | TakeRight 80 -> 89
  0083    | GetConstant 75: _Doc.IsTable
  0085    | GetLocal l5
  0087    | CallFunction 1
  0089    | TakeRight 89 -> 107
  0092    | GetConstant 68: _Doc.InsertAtPath
  0094    | GetLocalMove l5
  0096    | GetLocalMove l3
  0098    | GetLocalMove l4
  0100    | CallFunction 3
  0102    | JumpIfFailure 102 -> 107
  0105    | BindLocal l6
  0107    | TakeRight 107 -> 130
  0110    | GetConstant 77: _Doc.Insert
  0112    | GetLocalMove l0
  0114    | GetLocalMove l1
  0116    | GetConstant 7: _Doc.Value
  0118    | GetLocal l6
  0120    | CallFunction 1
  0122    | GetConstant 78: _Doc.Type
  0124    | GetLocalMove l6
  0126    | CallFunction 1
  0128    | CallTailFunction 4
  0130    | End
  ========================================
  
  =======1:_Doc.UpdateAtHeaderPath========
  _Doc.UpdateAtHeaderPath(Doc, Path, Val, Updater) =
    Path -> [Key] ? Updater(Doc, Key, Val) :
    Path -> [Key, ...PathRest] ?
    _Doc.DescendHeaderKey(Doc, Key, PathRest, Val, Updater) :
    Doc
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | MatchReserve 3
  0004    | SetInputMark
  0005    | GetLocal l1
  0007    | JumpIfFailure 7 -> 38
  0010    | MatchScrutinee r6
  0012    | MatchType r6 array fail->34
  0017    | MatchCount r6 ==1 fail->34
  0023    | MatchElem r7 r6[0]
  0028    | MatchBind l4 r7
  0031    | Jump 31 -> 35
  0034    | MatchFail
  0035    | MatchRelease r6 2
  0038    | ConditionalThen 38 -> 54
  0041    | GetLocalMove l3
  0043    | GetLocalMove l0
  0045    | GetLocalMove l4
  0047    | GetLocalMove l2
  0049    | CallTailFunction 3
  0051    | Jump 51 -> 118
  0054    | SetInputMark
  0055    | GetLocalMove l1
  0057    | JumpIfFailure 57 -> 96
  0060    | MatchScrutinee r6
  0062    | MatchType r6 array fail->92
  0067    | MatchCount r6 >=1 fail->92
  0073    | MatchElem r7 r6[0]
  0078    | MatchBind l4 r7
  0081    | MatchSlice r8 r6[1..^0]
  0086    | MatchBind l5 r8
  0089    | Jump 89 -> 93
  0092    | MatchFail
  0093    | MatchRelease r6 3
  0096    | ConditionalThen 96 -> 116
  0099    | GetConstant 87: _Doc.DescendHeaderKey
  0101    | GetLocalMove l0
  0103    | GetLocalMove l4
  0105    | GetLocalMove l5
  0107    | GetLocalMove l2
  0109    | GetLocalMove l3
  0111    | CallTailFunction 5
  0113    | Jump 113 -> 118
  0116    | GetLocalMove l0
  0118    | End
  ========================================
  
  ========1:_Doc.DescendHeaderKey=========
  _Doc.DescendHeaderKey(Doc, Key, PathRest, Val, Updater) =
    _Doc.Has(Doc, Key) ? (
      _Doc.Get(Doc, Key) -> Current &
      (
        _Doc.Type(Current) -> ["array_of_tables", ..._] ?
        _Doc.UpdateAtLastAoTElement(Current, PathRest, Val, Updater) :
        _Doc.IsTable(Current) &
        _Doc.UpdateAtHeaderPath(Current, PathRest, Val, Updater)
      ) -> Updated &
      _Doc.Insert(Doc, Key, _Doc.Value(Updated), _Doc.Type(Updated))
    ) : (
      _Doc.UpdateAtHeaderPath(_Doc.Empty, PathRest, Val, Updater) -> InnerDoc &
      _Doc.Insert(Doc, Key, _Doc.Value(InnerDoc), _Doc.Type(InnerDoc))
    )
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | MatchReserve 2
  0005    | SetInputMark
  0006    | GetConstant 74: _Doc.Has
  0008    | GetLocal l0
  0010    | GetLocal l1
  0012    | CallFunction 2
  0014    | ConditionalThen 14 -> 145
  0017    | GetConstant 76: _Doc.Get
  0019    | GetLocal l0
  0021    | GetLocal l1
  0023    | CallFunction 2
  0025    | JumpIfFailure 25 -> 30
  0028    | BindLocal l5
  0030    | TakeRight 30 -> 119
  0033    | SetInputMark
  0034    | GetConstant 78: _Doc.Type
  0036    | GetLocal l5
  0038    | CallFunction 1
  0040    | JumpIfFailure 40 -> 75
  0043    | MatchScrutinee r8
  0045    | MatchType r8 array fail->71
  0050    | MatchCount r8 >=1 fail->71
  0056    | MatchElem r9 r8[0]
  0061    | MatchCmp r9 == "array_of_tables" fail->71
  0068    | Jump 68 -> 72
  0071    | MatchFail
  0072    | MatchRelease r8 2
  0075    | ConditionalThen 75 -> 93
  0078    | GetConstant 89: _Doc.UpdateAtLastAoTElement
  0080    | GetLocalMove l5
  0082    | GetLocalMove l2
  0084    | GetLocalMove l3
  0086    | GetLocalMove l4
  0088    | CallFunction 4
  0090    | Jump 90 -> 114
  0093    | GetConstant 75: _Doc.IsTable
  0095    | GetLocal l5
  0097    | CallFunction 1
  0099    | TakeRight 99 -> 114
  0102    | GetConstant 69: _Doc.UpdateAtHeaderPath
  0104    | GetLocalMove l5
  0106    | GetLocalMove l2
  0108    | GetLocalMove l3
  0110    | GetLocalMove l4
  0112    | CallFunction 4
  0114    | JumpIfFailure 114 -> 119
  0117    | BindLocal l6
  0119    | TakeRight 119 -> 142
  0122    | GetConstant 77: _Doc.Insert
  0124    | GetLocalMove l0
  0126    | GetLocalMove l1
  0128    | GetConstant 7: _Doc.Value
  0130    | GetLocal l6
  0132    | CallFunction 1
  0134    | GetConstant 78: _Doc.Type
  0136    | GetLocalMove l6
  0138    | CallFunction 1
  0140    | CallTailFunction 4
  0142    | Jump 142 -> 185
  0145    | GetConstant 69: _Doc.UpdateAtHeaderPath
  0147    | CallFunctionConstant 14: _Doc.Empty
  0149    | GetLocalMove l2
  0151    | GetLocalMove l3
  0153    | GetLocalMove l4
  0155    | CallFunction 4
  0157    | JumpIfFailure 157 -> 162
  0160    | BindLocal l7
  0162    | TakeRight 162 -> 185
  0165    | GetConstant 77: _Doc.Insert
  0167    | GetLocalMove l0
  0169    | GetLocalMove l1
  0171    | GetConstant 7: _Doc.Value
  0173    | GetLocal l7
  0175    | CallFunction 1
  0177    | GetConstant 78: _Doc.Type
  0179    | GetLocalMove l7
  0181    | CallFunction 1
  0183    | CallTailFunction 4
  0185    | End
  ========================================
  
  =====1:_Doc.UpdateAtLastAoTElement======
  _Doc.UpdateAtLastAoTElement(AoTDoc, PathRest, Val, Updater) =
    _Doc.Value(AoTDoc) -> [...VsInit, VLast] &
    _Doc.Type(AoTDoc) -> ["array_of_tables", [...TsInit, TLast]] &
    _Doc.UpdateAtHeaderPath(
      {"value": VLast, "type": TLast}, PathRest, Val, Updater
    ) -> UpdatedLast &
    {
      "value": [...VsInit, _Doc.Value(UpdatedLast)],
      "type": ["array_of_tables", [...TsInit, _Doc.Type(UpdatedLast)]],
    }
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | PushUnderscoreVar
  0003    | PushUnderscoreVar
  0004    | PushUnderscoreVar
  0005    | MatchReserve 5
  0007    | GetConstant 7: _Doc.Value
  0009    | GetLocal l0
  0011    | CallFunction 1
  0013    | JumpIfFailure 13 -> 52
  0016    | MatchScrutinee r9
  0018    | MatchType r9 array fail->48
  0023    | MatchCount r9 >=1 fail->48
  0029    | MatchSlice r10 r9[0..^1]
  0034    | MatchBind l4 r10
  0037    | MatchElem r11 r9[^0]
  0042    | MatchBind l5 r11
  0045    | Jump 45 -> 49
  0048    | MatchFail
  0049    | MatchRelease r9 3
  0052    | TakeRight 52 -> 128
  0055    | GetConstant 78: _Doc.Type
  0057    | GetLocalMove l0
  0059    | CallFunction 1
  0061    | JumpIfFailure 61 -> 128
  0064    | MatchScrutinee r9
  0066    | MatchType r9 array fail->124
  0071    | MatchCount r9 ==2 fail->124
  0077    | MatchElem r10 r9[0]
  0082    | MatchCmp r10 == "array_of_tables" fail->124
  0089    | MatchElem r11 r9[1]
  0094    | MatchType r11 array fail->124
  0099    | MatchCount r11 >=1 fail->124
  0105    | MatchSlice r12 r11[0..^1]
  0110    | MatchBind l6 r12
  0113    | MatchElem r13 r11[^0]
  0118    | MatchBind l7 r13
  0121    | Jump 121 -> 125
  0124    | MatchFail
  0125    | MatchRelease r9 5
  0128    | TakeRight 128 -> 162
  0131    | GetConstant 69: _Doc.UpdateAtHeaderPath
  0133    | GetConstantMutable 90: {_0_, _1_}
  0135    | PushString2 "value"
  0138    | GetLocalMove l5
  0140    | InsertKeyVal 0
  0142    | PushString2 "type"
  0145    | GetLocalMove l7
  0147    | InsertKeyVal 1
  0149    | GetLocalMove l1
  0151    | GetLocalMove l2
  0153    | GetLocalMove l3
  0155    | CallFunction 4
  0157    | JumpIfFailure 157 -> 162
  0160    | BindLocal l8
  0162    | TakeRight 162 -> 223
  0165    | GetConstantMutable 91: {_0_, _1_}
  0167    | PushString2 "value"
  0170    | PushEmptyArray
  0171    | JumpIfFailure 171 -> 177
  0174    | GetLocalMove l4
  0176    | Merge
  0177    | JumpIfFailure 177 -> 191
  0180    | GetConstantMutable 92: [_]
  0182    | GetConstant 7: _Doc.Value
  0184    | GetLocal l8
  0186    | CallFunction 1
  0188    | InsertAtIndex 0
  0190    | Merge
  0191    | InsertKeyVal 0
  0193    | PushString2 "type"
  0196    | GetConstantMutable 93: ["array_of_tables", _]
  0198    | PushEmptyArray
  0199    | JumpIfFailure 199 -> 205
  0202    | GetLocalMove l6
  0204    | Merge
  0205    | JumpIfFailure 205 -> 219
  0208    | GetConstantMutable 94: [_]
  0210    | GetConstant 78: _Doc.Type
  0212    | GetLocalMove l8
  0214    | CallFunction 1
  0216    | InsertAtIndex 0
  0218    | Merge
  0219    | InsertAtIndex 1
  0221    | InsertKeyVal 1
  0223    | End
  ========================================
  
  ================1:@main=================
  simple
  ========================================
  0000    | CallTailFunctionConstant 211: simple
  0002    | End
  ========================================
  
  =================1:@fn0=================
  _comments + maybe(ws)
  ========================================
  0000    | CallFunctionConstant 8: _comments
  0002    | JumpIfFailure 2 -> 12
  0005    | GetConstant 2: maybe
  0007    | GetConstant 9: whitespace
  0009    | CallFunction 1
  0011    | Merge
  0012    | End
  ========================================
  
  =================1:@fn1=================
  maybe(ws) + _comments
  ========================================
  0000    | GetConstant 2: maybe
  0002    | GetConstant 9: whitespace
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 12
  0009    | CallFunctionConstant 8: _comments
  0011    | Merge
  0012    | End
  ========================================
  
  =================1:@fn2=================
  _table_body(value, [], _Doc.Empty)
  ========================================
  0000    | PushUnderscoreVar
  0001    | SetClosureCaptures
  0002    | GetConstant 18: _table_body
  0004    | GetLocalMove l0
  0006    | PushEmptyArray
  0007    | CallFunctionConstant 14: _Doc.Empty
  0009    | CallTailFunction 3
  0011    | End
  ========================================
  
  =================1:@fn3=================
  ws | _comment
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 9: whitespace
  0003    | Or 3 -> 8
  0006    | CallTailFunctionConstant 11: _comment
  0008    | End
  ========================================
  
  =================1:@fn4=================
  spaces | _comment
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 61: spaces
  0003    | Or 3 -> 8
  0006    | CallTailFunctionConstant 11: _comment
  0008    | End
  ========================================
  
  =================1:@fn5=================
  maybe(ws)
  ========================================
  0000    | GetConstant 2: maybe
  0002    | GetConstant 9: whitespace
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =================1:@fn6=================
  maybe(ws)
  ========================================
  0000    | GetConstant 2: maybe
  0002    | GetConstant 9: whitespace
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =================1:@fn8=================
  maybe(spaces)
  ========================================
  0000    | GetConstant 2: maybe
  0002    | GetConstant 61: spaces
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =================1:@fn7=================
  surround("=", maybe(spaces))
  ========================================
  0000    | GetConstant 58: surround
  0002    | PushString2 "="
  0005    | GetConstant 60: @fn8
  0007    | CallTailFunction 2
  0009    | End
  ========================================
  
  ================1:@fn10=================
  maybe(ws)
  ========================================
  0000    | GetConstant 2: maybe
  0002    | GetConstant 9: whitespace
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =================1:@fn9=================
  surround(".", maybe(ws))
  ========================================
  0000    | GetConstant 58: surround
  0002    | PushString2 "."
  0005    | GetConstant 59: @fn10
  0007    | CallTailFunction 2
  0009    | End
  ========================================
  
  ================1:@fn11=================
  alpha | numeral | "_" | "-"
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 32: alpha
  0003    | Or 3 -> 20
  0006    | SetInputMark
  0007    | CallFunctionConstant 33: numeral
  0009    | Or 9 -> 20
  0012    | SetInputMark
  0013    | ParseChar '_'
  0015    | Or 15 -> 20
  0018    | ParseChar '-'
  0020    | End
  ========================================
  
  ================1:@fn13=================
  surround(elem, _ws)
  ========================================
  0000    | PushUnderscoreVar
  0001    | SetClosureCaptures
  0002    | GetConstant 58: surround
  0004    | GetLocalMove l0
  0006    | GetConstant 15: _ws
  0008    | CallTailFunction 2
  0010    | End
  ========================================
  
  ================1:@fn14=================
  surround(",", _ws)
  ========================================
  0000    | GetConstant 58: surround
  0002    | PushString2 ","
  0005    | GetConstant 15: _ws
  0007    | CallTailFunction 2
  0009    | End
  ========================================
  
  ================1:@fn12=================
  array_sep(surround(elem, _ws), ",") < maybe(surround(",", _ws))
  ========================================
  0000    | PushUnderscoreVar
  0001    | SetClosureCaptures
  0002    | GetConstant 25: array_sep
  0004    | GetConstant 202: @fn13
  0006    | CreateClosure 1
  0008    | CaptureLocal l0
  0010    | PushString2 ","
  0013    | CallFunction 2
  0015    | JumpIfFailure 15 -> 25
  0018    | GetConstant 2: maybe
  0020    | GetConstant 203: @fn14
  0022    | CallFunction 1
  0024    | TakeLeft
  0025    | End
  ========================================
  
  ================1:@fn15=================
  maybe(nl)
  ========================================
  0000    | GetConstant 2: maybe
  0002    | GetConstant 63: newline
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================1:@fn18=================
  ctrl_char | `\`
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 54: ctrl_char
  0003    | Or 3 -> 8
  0006    | ParseChar '\'
  0008    | End
  ========================================
  
  ================1:@fn17=================
  _escaped_ctrl_char | _escaped_unicode |
        ws | (`\` + ws > "") | unless(char, ctrl_char | `\`)
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 36: _escaped_ctrl_char
  0003    | Or 3 -> 42
  0006    | SetInputMark
  0007    | CallFunctionConstant 37: _escaped_unicode
  0009    | Or 9 -> 42
  0012    | SetInputMark
  0013    | CallFunctionConstant 9: whitespace
  0015    | Or 15 -> 42
  0018    | SetInputMark
  0019    | ParseChar '\'
  0021    | JumpIfFailure 21 -> 27
  0024    | CallFunctionConstant 9: whitespace
  0026    | Merge
  0027    | TakeRight 27 -> 31
  0030    | PushEmptyString
  0031    | Or 31 -> 42
  0034    | GetConstant 38: unless
  0036    | GetConstant 39: char
  0038    | GetConstant 128: @fn18
  0040    | CallTailFunction 2
  0042    | End
  ========================================
  
  ================1:@fn16=================
  many_until(
        _escaped_ctrl_char | _escaped_unicode |
        ws | (`\` + ws > "") | unless(char, ctrl_char | `\`),
        `"""`
      )
  ========================================
  0000    | GetConstant 126: many_until
  0002    | GetConstant 127: @fn17
  0004    | PushString2 """""
  0007    | CallTailFunction 2
  0009    | End
  ========================================
  
  ================1:@fn19=================
  maybe(nl)
  ========================================
  0000    | GetConstant 2: maybe
  0002    | GetConstant 63: newline
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================1:@fn20=================
  many_until(char, `'''`)
  ========================================
  0000    | GetConstant 126: many_until
  0002    | GetConstant 39: char
  0004    | PushString2 "'''"
  0007    | CallTailFunction 2
  0009    | End
  ========================================
  
  ================1:@fn22=================
  ctrl_char | `\` | '"'
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 54: ctrl_char
  0003    | Or 3 -> 14
  0006    | SetInputMark
  0007    | ParseChar '\'
  0009    | Or 9 -> 14
  0012    | ParseChar '"'
  0014    | End
  ========================================
  
  ================1:@fn21=================
  _escaped_ctrl_char |
      _escaped_unicode |
      unless(char, ctrl_char | `\` | '"')
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 36: _escaped_ctrl_char
  0003    | Or 3 -> 20
  0006    | SetInputMark
  0007    | CallFunctionConstant 37: _escaped_unicode
  0009    | Or 9 -> 20
  0012    | GetConstant 38: unless
  0014    | GetConstant 39: char
  0016    | GetConstant 40: @fn22
  0018    | CallTailFunction 2
  0020    | End
  ========================================
  
  ================1:@fn23=================
  chars_until("'")
  ========================================
  0000    | GetConstant 57: chars_until
  0002    | PushString2 "'"
  0005    | CallTailFunction 1
  0007    | End
  ========================================
  
  ================1:@fn24=================
  "." + (numeral * 1..9)
  ========================================
  0000    | ParseChar '.'
  0002    | JumpIfFailure 2 -> 58
  0005    | PushNull
  0006    | PushNumberStringOne
  0007    | ValidateRepeatPattern
  0008    | JumpIfZero 8 -> 26
  0011    | Swap
  0012    | CallFunctionConstant 33: numeral
  0014    | Merge
  0015    | JumpIfFailure 15 -> 55
  0018    | Swap
  0019    | Decrement
  0020    | JumpIfZero 20 -> 26
  0023    | JumpBack 23 -> 11
  0026    | Drop
  0027    | GetConstant 147: 9
  0029    | PushNumberStringOne
  0030    | NegateNumber
  0031    | Merge
  0032    | ValidateRepeatPattern
  0033    | JumpIfZero 33 -> 56
  0036    | Swap
  0037    | SetInputMark
  0038    | CallFunctionConstant 33: numeral
  0040    | JumpIfFailure 40 -> 53
  0043    | PopInputMark
  0044    | Merge
  0045    | Swap
  0046    | Decrement
  0047    | JumpIfZero 47 -> 56
  0050    | JumpBack 50 -> 36
  0053    | ResetInput
  0054    | Drop
  0055    | Swap
  0056    | Drop
  0057    | Merge
  0058    | End
  ========================================
  
  ================1:@fn25=================
  _number.sign +
    _number.integer_part
  ========================================
  0000    | CallFunctionConstant 189: _number.sign
  0002    | JumpIfFailure 2 -> 8
  0005    | CallFunctionConstant 190: _number.integer_part
  0007    | Merge
  0008    | End
  ========================================
  
  ================1:@fn26=================
  "-" | skip("+")
  ========================================
  0000    | SetInputMark
  0001    | ParseChar '-'
  0003    | Or 3 -> 13
  0006    | GetConstant 123: skip
  0008    | PushString2 "+"
  0011    | CallTailFunction 1
  0013    | End
  ========================================
  
  ================1:@fn27=================
  maybe("_") > numeral
  ========================================
  0000    | GetConstant 2: maybe
  0002    | PushString "_"
  0004    | CallFunction 1
  0006    | TakeRight 6 -> 11
  0009    | CallTailFunctionConstant 33: numeral
  0011    | End
  ========================================
  
  ================1:@fn28=================
  _number.sign +
    _number.integer_part + (
      (_number.fraction_part + maybe(_number.exponent_part)) |
      _number.exponent_part
    )
  ========================================
  0000    | CallFunctionConstant 189: _number.sign
  0002    | JumpIfFailure 2 -> 8
  0005    | CallFunctionConstant 190: _number.integer_part
  0007    | Merge
  0008    | JumpIfFailure 8 -> 30
  0011    | SetInputMark
  0012    | CallFunctionConstant 191: _number.fraction_part
  0014    | JumpIfFailure 14 -> 24
  0017    | GetConstant 2: maybe
  0019    | GetConstant 192: _number.exponent_part
  0021    | CallFunction 1
  0023    | Merge
  0024    | Or 24 -> 29
  0027    | CallFunctionConstant 192: _number.exponent_part
  0029    | Merge
  0030    | End
  ========================================
  
  ================1:@fn29=================
  maybe("_")
  ========================================
  0000    | GetConstant 2: maybe
  0002    | PushString "_"
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================1:@fn30=================
  "-" | "+"
  ========================================
  0000    | SetInputMark
  0001    | ParseChar '-'
  0003    | Or 3 -> 8
  0006    | ParseChar '+'
  0008    | End
  ========================================
  
  ================1:@fn31=================
  maybe("_")
  ========================================
  0000    | GetConstant 2: maybe
  0002    | PushString "_"
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================1:@fn32=================
  "+" | "-"
  ========================================
  0000    | SetInputMark
  0001    | ParseChar '+'
  0003    | Or 3 -> 8
  0006    | ParseChar '-'
  0008    | End
  ========================================
  
  ================1:@fn33=================
  "+" | "-"
  ========================================
  0000    | SetInputMark
  0001    | ParseChar '+'
  0003    | Or 3 -> 8
  0006    | ParseChar '-'
  0008    | End
  ========================================
  
  ================1:@fn35=================
  maybe("_")
  ========================================
  0000    | GetConstant 2: maybe
  0002    | PushString "_"
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================1:@fn36=================
  skip("_") < peek(binary_numeral)
  ========================================
  0000    | GetConstant 123: skip
  0002    | PushString "_"
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 16
  0009    | GetConstant 162: peek
  0011    | GetConstant 163: binary_numeral
  0013    | CallFunction 1
  0015    | TakeLeft
  0016    | End
  ========================================
  
  ================1:@fn34=================
  array_sep(0, maybe("_")) + maybe(skip("_") < peek(binary_numeral))
  ========================================
  0000    | GetConstant 25: array_sep
  0002    | PushNumberStringZero
  0003    | GetConstant 160: @fn35
  0005    | CallFunction 2
  0007    | JumpIfFailure 7 -> 17
  0010    | GetConstant 2: maybe
  0012    | GetConstant 161: @fn36
  0014    | CallFunction 1
  0016    | Merge
  0017    | End
  ========================================
  
  ================1:@fn38=================
  maybe("_")
  ========================================
  0000    | GetConstant 2: maybe
  0002    | PushString "_"
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================1:@fn37=================
  array_sep(binary_digit, maybe("_"))
  ========================================
  0000    | GetConstant 25: array_sep
  0002    | GetConstant 164: binary_digit
  0004    | GetConstant 165: @fn38
  0006    | CallTailFunction 2
  0008    | End
  ========================================
  
  ================1:@fn40=================
  maybe("_")
  ========================================
  0000    | GetConstant 2: maybe
  0002    | PushString "_"
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================1:@fn41=================
  skip("_") < peek(octal_numeral)
  ========================================
  0000    | GetConstant 123: skip
  0002    | PushString "_"
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 16
  0009    | GetConstant 162: peek
  0011    | GetConstant 172: octal_numeral
  0013    | CallFunction 1
  0015    | TakeLeft
  0016    | End
  ========================================
  
  ================1:@fn39=================
  array_sep(0, maybe("_")) + maybe(skip("_") < peek(octal_numeral))
  ========================================
  0000    | GetConstant 25: array_sep
  0002    | PushNumberStringZero
  0003    | GetConstant 170: @fn40
  0005    | CallFunction 2
  0007    | JumpIfFailure 7 -> 17
  0010    | GetConstant 2: maybe
  0012    | GetConstant 171: @fn41
  0014    | CallFunction 1
  0016    | Merge
  0017    | End
  ========================================
  
  ================1:@fn43=================
  maybe("_")
  ========================================
  0000    | GetConstant 2: maybe
  0002    | PushString "_"
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================1:@fn42=================
  array_sep(octal_digit, maybe("_"))
  ========================================
  0000    | GetConstant 25: array_sep
  0002    | GetConstant 173: octal_digit
  0004    | GetConstant 174: @fn43
  0006    | CallTailFunction 2
  0008    | End
  ========================================
  
  ================1:@fn45=================
  maybe("_")
  ========================================
  0000    | GetConstant 2: maybe
  0002    | PushString "_"
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================1:@fn46=================
  skip("_") < peek(hex_numeral)
  ========================================
  0000    | GetConstant 123: skip
  0002    | PushString "_"
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 16
  0009    | GetConstant 162: peek
  0011    | GetConstant 50: hex_numeral
  0013    | CallFunction 1
  0015    | TakeLeft
  0016    | End
  ========================================
  
  ================1:@fn44=================
  array_sep(0, maybe("_")) + maybe(skip("_") < peek(hex_numeral))
  ========================================
  0000    | GetConstant 25: array_sep
  0002    | PushNumberStringZero
  0003    | GetConstant 179: @fn45
  0005    | CallFunction 2
  0007    | JumpIfFailure 7 -> 17
  0010    | GetConstant 2: maybe
  0012    | GetConstant 180: @fn46
  0014    | CallFunction 1
  0016    | Merge
  0017    | End
  ========================================
  
  ================1:@fn48=================
  maybe("_")
  ========================================
  0000    | GetConstant 2: maybe
  0002    | PushString "_"
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ================1:@fn47=================
  array_sep(hex_digit, maybe("_"))
  ========================================
  0000    | GetConstant 25: array_sep
  0002    | GetConstant 181: hex_digit
  0004    | GetConstant 182: @fn48
  0006    | CallTailFunction 2
  0008    | End
  ========================================
  
  =================2:char=================
  char = "\u000000"..
  ========================================
  0000    | ParseCodepoint
  0001    | End
  ========================================
  
  ================2:alpha=================
  alpha = "a".."z" | "A".."Z"
  ========================================
  0000    | SetInputMark
  0001    | ParseCodepointRange 'a'..'z'
  0004    | Or 4 -> 10
  0007    | ParseCodepointRange 'A'..'Z'
  0010    | End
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
  0000    | GetConstant 10: many
  0002    | GetConstant 17: numeral
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ============2:binary_numeral============
  binary_numeral = "0" | "1"
  ========================================
  0000    | SetInputMark
  0001    | ParseChar '0'
  0003    | Or 3 -> 8
  0006    | ParseChar '1'
  0008    | End
  ========================================
  
  ============2:octal_numeral=============
  octal_numeral = "0".."7"
  ========================================
  0000    | ParseCodepointRange '0'..'7'
  0003    | End
  ========================================
  
  =============2:hex_numeral==============
  hex_numeral = numeral | "a".."f" | "A".."F"
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 17: numeral
  0003    | Or 3 -> 16
  0006    | SetInputMark
  0007    | ParseCodepointRange 'a'..'f'
  0010    | Or 10 -> 16
  0013    | ParseCodepointRange 'A'..'F'
  0016    | End
  ========================================
  
  =================2:line=================
  line = chars_until(newline | end_of_input)
  ========================================
  0000    | GetConstant 0: chars_until
  0002    | GetConstant 1: @fn2
  0004    | CallTailFunction 1
  0006    | End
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
  0013    | CallFunctionConstant 13: "\xc2\xa0" (esc)
  0015    | Or 15 -> 43
  0018    | SetInputMark
  0019    | PushString2 "\xe2\x80\x80" (esc)
  0022    | PushString2 "\xe2\x80\x8a" (esc)
  0025    | ParseRange
  0026    | Or 26 -> 43
  0029    | SetInputMark
  0030    | CallFunctionConstant 14: "\xe2\x80\xaf" (esc)
  0032    | Or 32 -> 43
  0035    | SetInputMark
  0036    | CallFunctionConstant 15: "\xe2\x81\x9f" (esc)
  0038    | Or 38 -> 43
  0041    | CallTailFunctionConstant 16: "\xe3\x80\x80" (esc)
  0043    | End
  ========================================
  
  ================2:spaces================
  spaces = many(space)
  ========================================
  0000    | GetConstant 10: many
  0002    | GetConstant 12: space
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ===============2:newline================
  newline = "\r\n" | "\u00000A".."\u00000D" | "\u000085" | "\u002028" | "\u002029"
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 6: "\r (esc)
  "
  0003    | Or 3 -> 27
  0006    | SetInputMark
  0007    | ParseCodepointRange '
  '..'\r (no-eol) (esc)
  '
  0010    | Or 10 -> 27
  0013    | SetInputMark
  0014    | CallFunctionConstant 7: "\xc2\x85" (esc)
  0016    | Or 16 -> 27
  0019    | SetInputMark
  0020    | CallFunctionConstant 8: "\xe2\x80\xa8" (esc)
  0022    | Or 22 -> 27
  0025    | CallTailFunctionConstant 9: "\xe2\x80\xa9" (esc)
  0027    | End
  ========================================
  
  ===============2:newline================
  newline = "\r\n" | "\u00000A".."\u00000D" | "\u000085" | "\u002028" | "\u002029"
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 6: "\r (esc)
  "
  0003    | Or 3 -> 27
  0006    | SetInputMark
  0007    | ParseCodepointRange '
  '..'\r (no-eol) (esc)
  '
  0010    | Or 10 -> 27
  0013    | SetInputMark
  0014    | CallFunctionConstant 7: "\xc2\x85" (esc)
  0016    | Or 16 -> 27
  0019    | SetInputMark
  0020    | CallFunctionConstant 8: "\xe2\x80\xa8" (esc)
  0022    | Or 22 -> 27
  0025    | CallTailFunctionConstant 9: "\xe2\x80\xa9" (esc)
  0027    | End
  ========================================
  
  ==============2:whitespace==============
  whitespace = many(space | newline)
  ========================================
  0000    | GetConstant 10: many
  0002    | GetConstant 11: @fn3
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  ==============2:whitespace==============
  whitespace = many(space | newline)
  ========================================
  0000    | GetConstant 10: many
  0002    | GetConstant 11: @fn3
  0004    | CallTailFunction 1
  0006    | End
  ========================================
  
  =============2:chars_until==============
  chars_until(stop) = many_until(char, stop)
  ========================================
  0000    | GetConstant 2: many_until
  0002    | GetConstant 3: char
  0004    | GetLocalMove l0
  0006    | CallTailFunction 2
  0008    | End
  ========================================
  
  ==============2:ctrl_char===============
  ctrl_char = "\u000000".."\u00001F"
  ========================================
  0000    | ParseCodepointRange '\x00'..'\x1f' (esc)
  0003    | End
  ========================================
  
  =================2:@fn2=================
  newline | end_of_input
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 4: newline
  0003    | Or 3 -> 8
  0006    | CallTailFunctionConstant 5: end_of_input
  0008    | End
  ========================================
  
  =================2:@fn3=================
  space | newline
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 12: space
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
  
  ===============3:many_sep===============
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
  
  ==============3:many_until==============
  many_until(p, stop) = unless(p, stop) * 1.. < peek(stop)
  ========================================
  0000    | PushNull
  0001    | PushNumberStringOne
  0002    | ValidateRepeatPattern
  0003    | JumpIfZero 3 -> 27
  0006    | Swap
  0007    | GetConstant 2: unless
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
  0029    | GetConstant 2: unless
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
  0052    | GetConstant 3: peek
  0054    | GetLocalMove l1
  0056    | CallFunction 1
  0058    | TakeLeft
  0059    | End
  ========================================
  
  ==============3:maybe_many==============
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
  
  =================3:peek=================
  peek(p) = @input.offset -> Pos & @at(Pos, p)
  ========================================
  0000    | PushUnderscoreVar
  0001    | CallFunctionConstant 5: @input.offset
  0003    | JumpIfFailure 3 -> 8
  0006    | BindLocal l1
  0008    | TakeRight 8 -> 19
  0011    | GetConstant 6: @at
  0013    | GetLocalMove l1
  0015    | GetLocalMove l0
  0017    | CallTailFunction 2
  0019    | End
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
  0006    | CallTailFunctionConstant 4: @fail
  0008    | Jump 8 -> 13
  0011    | CallTailFunctionLocal l0
  0013    | End
  ========================================
  
  =================3:skip=================
  skip(p) = null(p)
  ========================================
  0000    | GetConstant 8: null
  0002    | GetLocalMove l0
  0004    | CallTailFunction 1
  0006    | End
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
  
  =============3:end_of_input=============
  end_of_input = char ? @fail : succeed
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 7: char
  0003    | ConditionalThen 3 -> 11
  0006    | CallTailFunctionConstant 4: @fail
  0008    | Jump 8 -> 13
  0011    | CallTailFunctionConstant 0: succeed
  0013    | End
  ========================================
  
  =============3:end_of_input=============
  end_of_input = char ? @fail : succeed
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionConstant 7: char
  0003    | ConditionalThen 3 -> 11
  0006    | CallTailFunctionConstant 4: @fail
  0008    | Jump 8 -> 13
  0011    | CallTailFunctionConstant 0: succeed
  0013    | End
  ========================================
  
  =============3:one_or_both==============
  one_or_both(a, b) = (a + maybe(b)) | (maybe(a) + b)
  ========================================
  0000    | SetInputMark
  0001    | CallFunctionLocal l0
  0003    | JumpIfFailure 3 -> 13
  0006    | GetConstant 9: maybe
  0008    | GetLocal l1
  0010    | CallFunction 1
  0012    | Merge
  0013    | Or 13 -> 28
  0016    | GetConstant 9: maybe
  0018    | GetLocalMove l0
  0020    | CallFunction 1
  0022    | JumpIfFailure 22 -> 28
  0025    | CallFunctionLocal l1
  0027    | Merge
  0028    | End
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
  
  ================6:digit=================
  digit = 0..9
  ========================================
  0000    | ParseIntegerRange 0..9
  0003    | End
  ========================================
  
  =============6:binary_digit=============
  binary_digit = 0..1
  ========================================
  0000    | ParseIntegerRange 0..1
  0003    | End
  ========================================
  
  =============6:octal_digit==============
  octal_digit = 0..7
  ========================================
  0000    | ParseIntegerRange 0..7
  0003    | End
  ========================================
  
  ==============6:hex_digit===============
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
  0001    | CallFunctionConstant 0: digit
  0003    | Or 3 -> 104
  0006    | SetInputMark
  0007    | SetInputMark
  0008    | ParseChar 'a'
  0010    | Or 10 -> 15
  0013    | ParseChar 'A'
  0015    | TakeRight 15 -> 20
  0018    | GetConstant 1: 10
  0020    | Or 20 -> 104
  0023    | SetInputMark
  0024    | SetInputMark
  0025    | ParseChar 'b'
  0027    | Or 27 -> 32
  0030    | ParseChar 'B'
  0032    | TakeRight 32 -> 37
  0035    | GetConstant 2: 11
  0037    | Or 37 -> 104
  0040    | SetInputMark
  0041    | SetInputMark
  0042    | ParseChar 'c'
  0044    | Or 44 -> 49
  0047    | ParseChar 'C'
  0049    | TakeRight 49 -> 54
  0052    | GetConstant 3: 12
  0054    | Or 54 -> 104
  0057    | SetInputMark
  0058    | SetInputMark
  0059    | ParseChar 'd'
  0061    | Or 61 -> 66
  0064    | ParseChar 'D'
  0066    | TakeRight 66 -> 71
  0069    | GetConstant 4: 13
  0071    | Or 71 -> 104
  0074    | SetInputMark
  0075    | SetInputMark
  0076    | ParseChar 'e'
  0078    | Or 78 -> 83
  0081    | ParseChar 'E'
  0083    | TakeRight 83 -> 88
  0086    | GetConstant 5: 14
  0088    | Or 88 -> 104
  0091    | SetInputMark
  0092    | ParseChar 'f'
  0094    | Or 94 -> 99
  0097    | ParseChar 'F'
  0099    | TakeRight 99 -> 104
  0102    | GetConstant 6: 15
  0104    | End
  ========================================
  
  ==============7:array_sep===============
  array_sep(elem, sep) = tuple1(elem) + (tuple1(sep > elem) * 0..)
  ========================================
  0000    | GetConstant 1: tuple1
  0002    | GetLocal l0
  0004    | CallFunction 1
  0006    | JumpIfFailure 6 -> 67
  0009    | PushNull
  0010    | PushNumberStringZero
  0011    | ValidateRepeatPattern
  0012    | JumpIfZero 12 -> 40
  0015    | Swap
  0016    | GetConstant 1: tuple1
  0018    | GetConstant 2: @fn0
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
  0042    | GetConstant 1: tuple1
  0044    | GetConstant 2: @fn0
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
  
  ================7:tuple1================
  tuple1(elem) =  elem -> Elem $ [Elem]
  ========================================
  0000    | PushUnderscoreVar
  0001    | CallFunctionLocal l0
  0003    | JumpIfFailure 3 -> 8
  0006    | BindLocal l1
  0008    | TakeRight 8 -> 17
  0011    | GetConstantMutable 3: [_]
  0013    | GetLocalMove l1
  0015    | InsertAtIndex 0
  0017    | End
  ========================================
  
  ==============7:tuple2_sep==============
  tuple2_sep(elem1, sep, elem2) = elem1 -> E1 & sep & elem2 -> E2 $ [E1, E2]
  ========================================
  0000    | PushUnderscoreVar
  0001    | PushUnderscoreVar
  0002    | CallFunctionLocal l0
  0004    | JumpIfFailure 4 -> 9
  0007    | BindLocal l3
  0009    | TakeRight 9 -> 14
  0012    | CallFunctionLocal l1
  0014    | TakeRight 14 -> 37
  0017    | CallFunctionLocal l2
  0019    | JumpIfFailure 19 -> 24
  0022    | BindLocal l4
  0024    | TakeRight 24 -> 37
  0027    | GetConstantMutable 0: [_, _]
  0029    | GetLocalMove l3
  0031    | InsertAtIndex 0
  0033    | GetLocalMove l4
  0035    | InsertAtIndex 1
  0037    | End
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
  0004    | NativeCode 9: multiplyNative
  0006    | End
  ========================================
  
  ================0:@Power================
  0000    | GetLocal l0
  0002    | GetLocal l1
  0004    | NativeCode 11: powerNative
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
  
  ===============13:Obj.Has===============
  Obj.Has(O, K) = O -> {K: _, ..._}
  ========================================
  0000    | MatchReserve 5
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 49
  0007    | MatchScrutinee r2
  0009    | MatchClaimSeed r3 <- []
  0013    | MatchType r2 object fail->45
  0018    | MatchCount r2 >=1 fail->45
  0024    | GetLocalMove l1
  0026    | MatchClaimKey key=r4 val=r5 src=r2 claims=r3 fail->45
  0033    | MatchSubScrutinee r6 ^r5
  0036    | MatchRelease r6 1
  0039    | MatchClaimAdd r3 r4
  0042    | Jump 42 -> 46
  0045    | MatchFail
  0046    | MatchRelease r2 4
  0049    | End
  ========================================
  
  ===============13:Obj.Get===============
  Obj.Get(O, K) = O -> {K: V, ..._} & V
  ========================================
  0000    | PushUnderscoreVar
  0001    | MatchReserve 5
  0003    | GetLocalMove l0
  0005    | JumpIfFailure 5 -> 53
  0008    | MatchScrutinee r3
  0010    | MatchClaimSeed r4 <- []
  0014    | MatchType r3 object fail->49
  0019    | MatchCount r3 >=1 fail->49
  0025    | GetLocalMove l1
  0027    | MatchClaimKey key=r5 val=r6 src=r3 claims=r4 fail->49
  0034    | MatchSubScrutinee r7 ^r6
  0037    | MatchBind l2 r7
  0040    | MatchRelease r7 1
  0043    | MatchClaimAdd r4 r5
  0046    | Jump 46 -> 50
  0049    | MatchFail
  0050    | MatchRelease r3 4
  0053    | TakeRight 53 -> 58
  0056    | GetLocalMove l2
  0058    | End
  ========================================
  
  ===============13:Obj.Put===============
  Obj.Put(O, K, V) = {...O, K: V}
  ========================================
  0000    | PushEmptyObject
  0001    | JumpIfFailure 1 -> 7
  0004    | GetLocalMove l0
  0006    | Merge
  0007    | JumpIfFailure 7 -> 19
  0010    | GetConstantMutable 2: {_0_}
  0012    | GetLocalMove l1
  0014    | GetLocalMove l2
  0016    | InsertKeyVal 0
  0018    | Merge
  0019    | End
  ========================================
  
  ==============14:Is.Object==============
  Is.Object(V) = V -> {..._}
  ========================================
  0000    | MatchReserve 1
  0002    | GetLocalMove l0
  0004    | JumpIfFailure 4 -> 21
  0007    | MatchScrutinee r1
  0009    | MatchType r1 object fail->17
  0014    | Jump 14 -> 18
  0017    | MatchFail
  0018    | MatchRelease r1 1
  0021    | End
  ========================================
