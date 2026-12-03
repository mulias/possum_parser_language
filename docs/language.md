# Possum Language Documentation

Possum is a programming language centered on parsing text into JSON. A Possum program is made up of parsers, functions that define both what text inputs are valid and how to transform valid inputs into structured data. The Possum runtime takes a program and an input string and either successfully parses the input into a JSON encoded value, or fails if the input does not meet the parser requirements.

## Literal Parsers

The simplest parsers are for strings, numbers, and contiguous ranges of codepoints or integers.

| Parser      | Name            | Match Behavior              | Value Returned |
| ----------- | --------------- | --------------------------- | -------------- |
| `"abc"`     | String literal  | Characters of string, with escapes | Matched string |
| `'xyz'`     | String literal  | Characters of string, with escapes | Matched string |
| `` `\n` ``  | Backtick string literal | Exact characters of string | Matched string |
| `123`       | Integer literal | Exact characters of integer | Matched number |
| `-1.334e23` | Number literal  | Exact characters of number  | Matched number |
| `"a".."z"`  | Character Range | One unicode codepoint within range | Matched string |
| `1..9`      | Integer Range   | One integer within range    | Matched number |
| `"~"..`     | Lower bounded range | One codepoint or integer greater than or equal to the lower bound | Matched string/number |
| `..100`     | Upper bounded range | One codepoint or integer less than or equal to the upper bound | Matched string/number |

String literals using single and double quotes support the following escape characters.

| Escape Character | Substitution               |
| ---------------- | -------------------------- |
| `\0`             | Null character             |
| `\b`             | Backspace                  |
| `\t`             | Tab                        |
| `\n`             | New line                   |
| `\v`             | Vertical tab               |
| `\f`             | Form feed                  |
| `\r`             | Carriage return            |
| `\'`             | Single quote               |
| `\"`             | Double quote               |
| `\\`             | Backslash                  |
| `\u000000` to `\u10FFFF` | unicode code-point |

## Infix Operators

Infix operators compose parsers to create more complex parsers.

| Operator       | Name        | Precedence | Associativity | Description      |
| -------------- | ----------- | ---------- | ------------- | -----------------|
| `p1 > p2`      | Take Right  | 3          | Left          | Match `p1` and then `p2`, return the result of `p2` |
| `p1 < p2`      | Take Left   | 3          | Left          | Match `p1` and then `p2`, return the result of `p1` |
| `p1 \| p2`     | Or          | 3          | Right         | Match `p1`, if no match is found try `p2` instead |
| `p1 + p2`      | Merge       | 3          | Left          | Match `p1` and then `p2`, return a merged result |
| `p $ V`        | Return      | 3          | Left          | Match `p` and then return the value `V` |
| `p -> P`       | Destructure | 3          | Left          | Match `p`, compare the resulting value against the pattern `P` |
| `p * P`        | Repeat      | 3          | Left          | Match `p` a number of times determined by the pattern `P`, merge all results |
| `p1 & p2`      | Sequence    | 2          | Left          | Match `p1` and then `p2`, returning the result of `p2` |
| `p1 ? p2 : p3` | Conditional | 1          | Right         | Match `p1`, if successful then match `p2` next. If `p1` fails then try `p3` instead |

Operators with a higher precedence are evaluated first, and parsers with the same precedence are generally evaluated left to right.

### Merge

The merge operator `p1 + p2` combines parsed values of the same type. If the two values have different types then the operation will throw a runtime error. The one exception is `null`, which can merge with any other type and acts as the identity of that type.

| `p1` and `p2` both return | `p1 + p2` Behavior  |
| ------------------------- | ------------------- |
| Strings                   | Concatenate strings |
| Arrays                    | Concatenate arrays  |
| Objects                   | Combine objects, overwriting existing `V1` values with `V2` values |
| Numbers                   | Sum numbers         |
| Booleans                  | Logical or          |
| null                      | null                |

### Return

When a parser successfully matches against the input it returns a JSON value. In many cases the return value is implicit, for example we know that the parser `123 | 456` will either return the value `123`, `456`, or fail. In contrast, the return operator `p $ V` first matches `p`, and then on success returns an explicitly constructed value `V`.

Constructed values can be any valid JSON data, including arrays, objects, `true`, `false`, and `null`. Values can also reference variables, call value functions, be interpolated into strings, numbers can be modified with arithmetic, and arrays and objects can be combined with `...` spread syntax.

| Constructed Value          | Description                            |
| -------------------------- | -------------------------------------- |
| `Var`                      | Variable for a value                   |
| `"string"`                 | String literal                         |
| `"Hello %(Name)"`          | String interpolation                   |
| `123`                      | Integer literal                        |
| `-1.334e23`                | Number literal                         |
| `1 + 2e-4`                 | Number arithmetic                      |
| `999 - 12`                 | Number arithmetic                      |
| `3 * 2`                    | Number arithmetic                      |
| `true`                     | Constant value `true`                  |
| `false`                    | Constant value `false`                 |
| `null`                     | Constant value `null`                  |
| `["a", 0, true, Var]`      | Array of values                        |
| `[1, 2, ...Nums]`          | Array including all elements from `Nums` array |
| `{"foo": 0, "bar": Var}`   | Object of key/value pairs              |
| `{"foo": 0, Var: null}`    | Object with the string value of variable `Var` as a key  |
| `{...Stuff, "things": 1 }` | Object including all entries from `Stuff` object |
| `Array.Reverse([1, 2, 3])` | Value function                         |
| `Is.Number(N) ? N + 1 : 0` | Control flow                           |
| `MyArray -> [A, B, C]`     | Destructure                            |

In a value context all of the infix operators have similar behaviors, but do not match against the input.

| Operator       | Description                             |
| -------------- | --------------------------------------- |
| `V1 > V2`      | Compute `V1` then `V2`, return `V2`      |
| `V1 < V2`      | Compute `V1` then `V2`, return `V1`      |
| `V1 \| V2`     | Compute `V1`, on failure try `V2` instead |
| `V1 ! V2`      | Same as `>`                             |
| `V1 + V2`      | Compute `V1` then `V2`, return a merged result |
| `V1 $ V2`      | Same as `>`                             |
| `V -> P`       | Compute `V`, destructure against the pattern `P` |
| `V1 * V2`      | Compute `V1`, merge with self `V2` number of times |
| `V1 & V2`      | Same as `>`
| `V1 ? V2 : V3` | Compute `V1`, if successful then compute `V2`. If `V1` fails then try `V3` instead |

Repeating a value zero times gives the empty value of its type: `""`, `[]`, `{}`, `false`, or `0`. `null * 0` is `null`. A repeated parser differs: it returns `null` when it matches zero times. A count that is not a number, or is negative or fractional, is a runtime error unless both operands are numbers.

Despite not interacting with the parsing state, values still have a concept of failure which is used in control flow. Values can fail by either calling the `@Fail` builtin function, or by failing to destructure against a pattern.

### Destructure

The `p -> P` destructure operator asserts that a parsed value matches the structure of a pattern and optionally binds the value or a substructure of the value to local variables. After `p` successfully parses part of the input the resulting value is destructured against the pattern. If the value and pattern match structurally then parsing succeeds. If the value and pattern do not match structurally then the destructure fails.

Patterns can contain variables that are both bound and unbound. Variables must be `UpperCamelCase`. Variable scope is resolved at compile time: at every use a variable is either definitely bound, in which case the use matches the bound value by equality, or definitely unbound, in which case the pattern binds it. Variables cannot be re-bound within a parser, so once the variable is set any subsequent references will use the bound value instead of re-binding.

A binding made inside a parser that fails is out of scope afterward:
  - The right side of `|` and the else branch of `?:` run only after the left side or condition failed, so they do not see its bindings and may bind the same variable fresh.
  - A variable bound in every branch of an alternation is bound afterward. A variable bound in only some branches is neither bound nor unbound on the paths that follow; using it there is a compile error.
  - Reading a variable that has no binding in scope — never bound, bound only in a failed alternative, bound only inside a repeat body, or bound only inside a function call argument — is a compile error.

A destructure inside a value binds left to right: a variable bound in one operand of an array, object, merge, template, or `*` is bound in later operands and after the value. When the destructure fails, the value fails and its later operands do not run. A function call argument is a scope instead. A failed argument is still passed to the function, so a variable bound inside an argument is out of scope in later arguments and after the call: `K([2] -> [B]) $ B` is a compile error, while `([2] -> [B]) $ K(B)` is not.

| Destructured Value      | Description                                               |
| ----------------------- | --------------------------------------------------------- |
| `p -> V`                | Match a value `V`, or if unbound set `V` to the parsed value |
| `p -> "abc"`            | Match a string exactly                                    |
| `` p -> `\nfoo` ``       | Match the exact string `"\nfoo"`, no escapes             |
| `p -> "%('a'..'z')%(_)"` | Match a string that starts with a character between "a" and "z", inclusive |
| `p -> ("\u000000".. * 10)` | Match any string of length 10                            |
| `p -> true`             | Match a constant exactly                                  |
| `p -> 5`                | Match a number exactly                                    |
| `p -> 2..7`             | Match a number between 2 and 7, inclusive                 |
| `p -> (0 + N)`          | Match the exact number `N`, or if unbound match any number and bind the value to `N` |
| `p -> (N + 100)`        | Match the exact number, or if `N` is unbound match any number and bind such that `N + 100` is equal to the parsed value |
| `p -> [1, 2, 3]`        | Match an array exactly                                    |
| `p -> [A, ..._]`        | Match an array with at least one element, match or bind the first element to `A` |
| `p -> ([A] * 5)`        | Match an array of 5 identical elements, match or bind the repeated element to `A` |
| `p -> [A, ..._, Z]`     | Match an array with at least two elements, match or bind the first element to `A` and last to `Z` |
| `p -> [1, B, _]`        | Match an array of length 3 starting with `1`, match or bind the second element to `B` |
| `p -> {"a": 1, "b": 2}` | Match an object exactly                                   |
| `p -> {"a": 1, ..._}`   | Match an object where the key `"a"` has the value `1`     |
| `p -> {_: 1, ..._}`     | Match an object where one of the keys has the value `1`   |
| `p -> {"a": A, ..._}`   | Match an object with the key `"a"`, match or bind the value to `A` |
| `p -> {..._, "a": A}`   | As above, object patterns are not position dependent      |
| `p -> {"a": _, "b": B}` | Match an object with exactly the keys `"a"` and `"b"`, match or bind the value of `"b"` to `B` |
| `p -> [...A]`           | Match the array `A`, or if unbound bind the value to `A`  |
| `p -> {...O}`           | Match the object `O`, or if unbound bind the value to `O` |
| `p -> "%(S)"`           | Match the string `S`, or if unbound bind the value to `S` |
| `p -> "%(null)"`        | Match a string encoding a constant                        |
| `p -> "%(0 + N)"`       | Match a string encoding a number, match or bind the number to `N` |
| `p -> "%(N + 1)"`       | Match a string encoding a number, match or bind the calculated value of `N`  |
| `p -> "%([...A])"`      | Match a string encoding an array, match or bind the array to `A` |
| `p -> "%({..._})"`      | Match a string encoding any object                        |

This list is not exhaustive. Pattern matching in Possum is intended to be maximally flexible, but with some notable limitations:
  - No control flow operators (`|`, `>`, `<`, `!`, `&`, `?:`)
  - No nested destructuring
  - Only one value may be an unknown subset of a larger structure, guaranteeing that there is only one way to interpret the pattern. Since variable scope is static this is checked at compile time: a merge or string template with a second unbound part is a compile error.
    - `foo -> [[A, B], C, ...D, {...E}, F]` is fine, since despite having many potentially unbound variables only `D` is a subset of the outer array pattern with unknown length, and only `E` is a subset of the second to last array pattern element, which must be an object.
    - `foo -> [1, ...A, 5, ...B, 10]` is not valid, since both `A` and `B` are subsets of the array. In this case there are some values that have a single solution, such as `[1, 2, 3, 4, 5, 6, 7, 8, 9, 10]`, while other values could bind `A` and `B` in multiple ways, such as `[1, 5, 5, 5, 5, 5, 10]`.
  - Function calls in patterns are evaluated, not solved: the callee and every argument must be bound values when the call runs, and cannot contain a destructure (`->`). A function variable with no binding occurrence anywhere in the pattern is a compile error.

### Repeat

The repeat operator `p * P` runs the parser `p` multiple times in a row, merging the results together into one value. The right-side pattern determines the number of repeats, and must be an integer, integer range, or contain unbound variables which will be bound to concrete integer values.

| Destructured Value      | Description                                               |
| ----------------------- | --------------------------------------------------------- |
| `p * 5`                 | `p` exactly 5 times                                       |
| `p * (9 + 2)`           | `p` exactly 11 times                                      |
| `p * (3 - 3)`           | `p` zero times, always succeeds with `null`               |
| `p * (2 * 3)`           | `p` exactly 6 times                                       |
| `p * 0..`               | `p` zero or more times                                    |
| `p * ..3`               | `p` zero to 3 times                                       |
| `p * 1..100`            | `p` one to 100 times                                      |
| `p * N`                 | `p` exactly `N` times, or if `N` is unbound parse `p` zero or more times and bind the number of repeats to `N` |
| `p * (N + 2)`           | `p` exactly `N + 2` times, or zero or more times and bind the calculated value of `N` |

The pattern may not contain more than one unbound variable.

Variables bound inside the repeated parser are scoped to a single iteration: each iteration binds them fresh, and they are out of scope after the loop.

If the repeated parser succeeds after zero matches the resulting value is `null`. The repeated merging behavior depends on the type of the parsed value, as defined by the `+` merge operator. For example `1..9 * 3` parses the input `123` as `1 + 2 + 3 = 6`, while `"1".."9" * 3` parses the same input as `"1" + "2" + "3" = "123"`.

#### Repeat patterns

A repeat in a destructure, `p -> (P * C)`, matches a value that equals `P` merged with itself `n` times (`P + P + ...`, `n` copies), for some `n` matching the count pattern `C`. It inverts the `*` operator: any value produced by repetition destructures back to its parts, without ever building the repeated value.

| Destructured Value      | Description                                               |
| ----------------------- | --------------------------------------------------------- |
| `p -> ("ab" * 3)`       | Match the string `"ababab"`                               |
| `p -> ("ab" * N)`       | Match `"ab"` repeated any number of times, bind the count to `N` |
| `p -> (A * 2)`          | Match a string or array that halves into two equal chunks, match or bind one chunk to `A` |
| `p -> ([A] * 5)`        | Match an array of 5 identical elements, match or bind the repeated element to `A` |
| `p -> ([A, B] * N)`     | Match an array of identical `[A, B]` chunks, bind `N` to the chunk count |
| `p -> (("a".."z") * N)` | Match a string of codepoints in the range, bind `N` to the codepoint count |
| `p -> (5 * N)`          | Match a number, bind `N` to the parsed value divided by 5. |

Identity edge cases: `"" * C` and `0 * C` match only their own identity value, with canonical count 1. A count of 0 matches only the type's empty value (`""`, `[]`, `{}`, `false`); a bare variable pattern binds that empty value. A repeat that matches zero chunks does not bind the variables in its chunk; if nothing else in the pattern binds them, they are `null`. `[A] * N` on `[]` binds `N` to 0 and `A` to `null`; `{"x": A, "y": ([A] * N)}` on `{"x": 7, "y": []}` binds `A` to 7. In a parser or a value, a count that is not a number is a runtime error; so is a negative or fractional count, unless the repeated value is a number. In a pattern such a count fails the match, and a count written as a negative or fractional number is a compile error when the chunk cannot be a number (`[A] * -1`).

## Parser Programs

A program consists of one main parser statement and zero, one, or many parsers, value functions, and imports. Statements may be separated by newlines or semicolons and can be defined in any order. Named parsers and values may be functions that specify parameters, and can reference each other and themselves recursively.

```
parser_1(param1, param2, param3) = parser_body_1
parser_2 = parser_body_2 ; parser_3 = parser_body_3
main_parser
Value1 = ValueBody1
Value2(Param1) = ValueBody2
_private_parser = private_parser_body
!"imported_file.possum"
```

## Named Parsers

A named parser can be an alias for an existing parser, or a new parser function that may be parametrized by other parsers and values. All parser names must be `snake_case`.

```
# Alias for an existing parser
my_array = array

# Zero-arg parser
foo_or_array_of_foo = "foo" | my_array("foo")

# Parser with recursive reference
foo_foo_foo_bar = "foo" + ("bar" | foo_foo_foo_bar)

# Parametrized parser
quadruple(p) = p -> A & p -> B & p -> C & p -> D $ [A,B,C,D]

# Parser with a value param
merge_const(p, C) = p + const(C)

# Public parser referencing a private parser
many(p) = p -> First & _many(p, First)

# Private parser
_many(p, Acc) = p -> Next ? _many(p, Acc + Next) : const(Acc)
```

## Value Functions

A value function can be an alias for an existing value function, or a new function that may be parametrized by other values. All value function names must be `UpperCamelCase`.

Unlike parsers, value functions don't consume input and can only manipulate and return concrete values. Value functions may use the same infix operators as parsers, but in this context the operators only act as control flow.

```
# Alias for an existing value function
MyReverse = Reverse

# Zero-arg value function
MyArray = [1, 2, 3]

# Zero-arg value function
MyArrayReversedAndDoubled = MyReverse(MyArray()) -> RA & RA + RA

# Value function
IsArray(A) = A -> [..._]

# Public function referencing a private function
Reverse(V) =
  IsArray(V) > _ReverseArray(V, []) |
  IsString(V) > _ReverseString(V, "")

# Private value function
_ReverseArray(A, Acc) =
  A -> [First, ...Rest] ?
  _ReverseArray(Rest, [...Acc, First]) :
  Acc
```

Value functions are, in practice, syntactic sugar for parsers that never consume input and always return a desired value. We can de-sugar the previous example by replacing every instance of a value `V` in a parser-only position with a constant parser `"" $ V`.
```
my_reverse = my_reverse

my_array = "" $ [1, 2, 3]

my_array_reversed_and_doubled = reverse(my_array) -> RA & "" $ RA + RA

is_array(A) = "" $ (A -> [..._])

reverse(V) =
  is_array(V) > _reverese_array(V, []) |
  is_string(V) > _reverse_string_rec(V, "")

_reverse_array(A, Acc) =
  "" $ A -> [First, ...Rest] ?
  _reverse_array(Rest, [...Acc, First]) :
  "" $ Acc
```

## Imports

A program can span multiple files. The `!` prefix imports a module: its operand is either a string literal naming a file on disk or a bare `stdlib` path naming an embedded standard library module. Imports are static — the path is resolved at compile time, so it must be a literal with no string template. No whitespace is allowed between `!` and the path, or between the path and a `.member` selector.

| Form | Meaning |
| ---- | ------- |
| `!"lib.possum"` | Import the file's named parsers and value functions into the current module |
| `lib = !"lib.possum"` | Bind the file's parsers as the namespace `lib` |
| `Lib = !"lib.possum"` | Bind the file's value functions as the namespace `Lib` |
| `sep = !"lib.possum".array_sep` | Bind one export under a local name |
| `!"lib.possum".array_sep` | Inline expression referencing one export |
| `!stdlib/json` | Import an embedded standard library module |

The unqualified form `!"lib.possum"` is a declaration, not an expression: it binds names into the module and cannot be an operand to other operators. The selector form `!"lib.possum".member` is an ordinary expression, usable anywhere a named parser or value is, including calls (`!"lib.possum".array_sep(int, ",")`) and patterns.

### Namespaces

An alias declaration binds the imported module as a namespace, exactly as if the dotted definitions had been written locally. The case of the alias selects which kind of export it binds: a `snake_case` alias binds the module's parsers, an `UpperCamelCase` alias binds its value functions. Binding a member whose case does not match the alias is a compile error.

A module's main parser — its one bare parser statement — lands at the root of the namespace: after `json = !"json.possum"`, `json` is the main parser of the file and `json.bool` its named parser `bool`. Only a `snake_case` alias binds a root, since the main parser is a parser. An unqualified import discards the main parser: named exports bind bare, but there is no name for the root to land on.

### Re-export and privacy

Imports are re-exported: a module's exports are its own named declarations, its aliases, and everything imported by its unqualified `!` imports. The exception is declarations and imports with a leading underscore. Aliases and function declarations with a leading underscore are private to the module. An unqualified `_!"lib.possum"` import binds the module's exports bare in the importing module without adding them to its own exports. An alias with a leading underscore (`_lib = !"lib.possum"`) does the same for a namespace.

### Resolution

A name is looked up first among locals and params, then the module's own declarations and aliases, then its unqualified imports — later imports shadowing earlier ones. The standard library is imported before all user imports, so any user definition or import shadows it. Repeating an alias name is a duplicate declaration error, like any other name.

Relative paths resolve against the importing file's directory; for `-p` and stdin programs they resolve against the working directory. Absolute paths and `~/` work. The same file imported through different spellings compiles once. Import cycles are allowed as long as the definitions ground out somewhere; definitions that only refer to each other in a cycle are an error.

Bare `stdlib` paths never touch the disk: they name modules embedded in the possum binary, listed in the [standard library reference](stdlib.md). `!stdlib` imports the whole library, which is useful under the `--no-stdlib` flag; individual modules like `!stdlib/json` can be imported either way.

## Builtins

The `@` symbol is reserved as a prefix for builtin parsers and value functions. These functions can't be defined at the program level.

| Function          | Behavior                                              | Returns               |
| ----------------- | ----------------------------------------------------- | --------------------- |
| `@fail`           | Fail, attribute the failure to parent parser          | N/A                   |
| `@Fail`           | Fail, attribute the failure to parent parser or value | N/A                   |
| `@Crash(Message)` | Halt the program and report the error with `Message`  | N/A                   |
| `@dbg(p)`         | Parses `p`, prints the parser and its result to stderr | Result of `p`        |
| `@Dbg(V)`         | Prints the value to stderr                            | Value `V`             |
| `@Codepoint(Hex)` | Decode a string of hex digits as a unicode code point, fail if it is not one | Single-character string |
| `@SurrogatePairCodepoint(High, Low)` | Decode two hex strings encoding a UTF-16 surrogate pair, fail if they are not one | Single-character string |
| `@Add(A, B)`      | Sum                                                   | Number                |
| `@Subtract(A, B)` | Difference                                            | Number                |
| `@Multiply(A, B)` | Product                                               | Number                |
| `@Divide(A, B)`   | Quotient, runtime error if `B` is `0`                 | Number                |
| `@Power(A, B)`    | `A` raised to the power `B`                           | Number                |
| `@Modulus(A, B)`  | Remainder of `A / B`, runtime error if `B` is `0` or negative | Number        |
| `@Floor(N)`       | Round down to an integer                              | Number                |
| `@Ceiling(N)`     | Round up to an integer                                | Number                |
| `@input.offset`   | Succeeds with no match                                | Parsing position as a character offset |
| `@input.line`     | Succeeds with no match                                | Parsing line position |
| `@input.line_offset` | Succeeds with no match                             | Parsing col position  |
| `@at(Pos, p)`     | Parse `p` at absolute character offset `Pos` without changing the current parsing position; fail if `Pos` is out of bounds | Result of `p` |

The arithmetic builtins treat a `null` argument in an identity position like the merge operator does: the other argument passes through unchanged, so an all-`null` call returns `null`. Identity positions are both arguments of `@Add` and `@Multiply` and the second argument of `@Subtract`, `@Divide`, and `@Power`; `@Floor` and `@Ceiling` pass `null` through. A `null` anywhere else — either argument of `@Modulus`, or the first argument of `@Subtract`, `@Divide`, and `@Power` — is a runtime error. A failed argument makes the call fail; any other non-number is a runtime error.
