Lowering choices on the goal ast. PRINT_GOAL_AST=lowered prints the bound
goal with each constraint's lowering beneath it: how the compiler emits
the constraint as match steps, and the facts its emitter reads.

  $ export PRINT_GOAL_AST=lowered RUN_VM=false

Leaf and shape tests are steps. A nested set, here an array repeat's
chunk, is lowered too.

  $ possum -p 'json -> ([A] * N) $ N' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (solve_repeat %0 solvable=0 (empty_unbound ~0)
            pattern: (set
              %0 = scrutinee
              %1 = elem %0 0
              (is_type %0 array)
                lowering: step
              (len_eq %0 1)
                lowering: step
              (bind %1 A~0)
                lowering: step)
            count: (bind N~1))
            lowering: repeat array len=1 loop count=single
          (null_after ~0)))
      N~1)

A template of literals around one binder takes the static layout; any
other template takes the cursor path, with sub-templates spliced and a
cast solvable carrying its cast.

  $ possum -p 'json -> "a%(X)b" $ X' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (match_template %0
            "a"
            (bind X~0)
            "b")
            lowering: template static))
      X~0)

  $ possum -p 'json -> "a%(N + 1)b" $ N' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (match_template %0
            "a"
            (set
              %0 = scrutinee
              (solve_merge %0 ty=number solvable=0
                (bind N~0)
                1)
                lowering: merge number part=0 bind ~0)
            "b")
            lowering: template cursor "a" (merge_cast set=0 number part=0 bind ~0) "b"))
      N~0)

  $ possum -p "json -> \"%(X)-%('a'..'z')\" \$ X" -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (match_template %0
            (bind X~0)
            "-"
            (set
              %0 = scrutinee
              (in_range %0 "a" "z")
                lowering: step))
            lowering: template cursor (solvable (bind X~0)) "-" (char_range "a" "z")))
      X~0)

Merges by type: number and boolean carry their residual step, array and
object merges each part's role, an untyped merge evaluates at match time,
and a string merge of fixed parts takes the cursor path.

  $ possum -p 'json -> (N + 2) $ N' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (solve_merge %0 ty=number solvable=0
            (bind N~0)
            2)
            lowering: merge number part=0 bind ~0))
      N~0)

  $ possum -p 'json -> (B + true) $ B' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (solve_merge %0 ty=boolean solvable=0
            (bind B~0)
            true)
            lowering: merge boolean part=0 bind ~0 static_true))
      B~0)

  $ possum -p 'json -> A & json -> ([1] + A + R) $ R' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (bind %0 A~0)
            lowering: step))
      (seq result=1
        (match
          scrutinee: (call json)
          %0 = scrutinee
          (arm
            (solve_merge %0 ty=array solvable=2
              (set
                %0 = scrutinee
                %1 = elem %0 0
                (is_type %0 array)
                  lowering: step
                (len_eq %0 1)
                  lowering: step
                (eq_const %1 1)
                  lowering: step)
              (read A~0)
              (bind R~1))
              lowering: merge array_span (chunk 1) value solvable))
        R~1))

  $ possum -p 'json -> A & json -> (({_: 1} * 2) + A + R) $ R' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (bind %0 A~0)
            lowering: step))
      (seq result=1
        (match
          scrutinee: (call json)
          %0 = scrutinee
          (arm
            (solve_merge %0 ty=object solvable=2
              (set
                %0 = scrutinee
                (solve_repeat %0
                  pattern: (set
                    %0 = scrutinee
                    (is_type %0 object)
                      lowering: step
                    (keys_exact %0 1)
                      lowering: step
                    (search_key %0
                      key: (set
                        %0 = scrutinee)
                      value: (set
                        %0 = scrutinee
                        (eq_const %0 1)
                          lowering: step))
                      lowering: search scan_any)
                  count: 2)
                  lowering: repeat object_search pair_len=1 count=single)
              (read A~0)
              (bind R~1))
              lowering: merge object_claim (repeat set=2 pair_len=1) value solvable))
        R~1))

  $ possum -p 'json -> X & json -> (X + Y) $ Y' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (bind %0 X~0)
            lowering: step))
      (seq result=1
        (match
          scrutinee: (call json)
          %0 = scrutinee
          (arm
            (solve_merge %0 solvable=1
              (read X~0)
              (bind Y~1))
              lowering: merge eval))
        Y~1))

  $ possum -p 'json -> ("a" + "%(R)") $ R' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (solve_merge %0 ty=string
            "a"
            (set
              %0 = scrutinee
              (match_template %0
                (bind R~0))
                lowering: template static))
            lowering: merge string_cursor (constant "a") (solvable (bind R~0))))
      R~0)

Repeats by pattern shape, each with how its count solves.

  $ possum -p 'json -> ("a" * N) $ N' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (solve_repeat %0 solvable=0
            pattern: "a"
            count: (bind N~0))
            lowering: repeat value count=single))
      N~0)

  $ possum -p 'json -> (C * 3) $ C' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (solve_repeat %0
            pattern: (bind C~0)
            count: 3)
            lowering: repeat chunk))
      C~0)

  $ possum -p 'json -> (C * N) $ C' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (solve_repeat %0 solvable=0
            pattern: (bind C~0)
            count: (bind N~1))
            lowering: repeat identity))
      C~0)

  $ possum -p "json -> ('a'..'z' * N) \$ N" -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (solve_repeat %0 solvable=0
            pattern: (set
              %0 = scrutinee
              (in_range %0 "a" "z")
                lowering: step)
            count: (bind N~0))
            lowering: repeat range "a" "z" count=single))
      N~0)

  $ possum -p 'json -> ({_: _} * N) $ N' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (solve_repeat %0 solvable=0
            pattern: (set
              %0 = scrutinee
              (is_type %0 object)
                lowering: step
              (keys_exact %0 1)
                lowering: step
              (search_key %0
                key: (set
                  %0 = scrutinee)
                value: (set
                  %0 = scrutinee))
                lowering: search scan_any)
            count: (bind N~0))
            lowering: repeat object len=1 count=single))
      N~0)

  $ possum -p 'json -> ({K: V} * (N * 2)) $ N' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (solve_repeat %0 solvable=0 (empty_unbound ~0 ~1)
            pattern: (set
              %0 = scrutinee
              (is_type %0 object)
                lowering: step
              (keys_exact %0 1)
                lowering: step
              (search_key %0
                key: (set
                  %0 = scrutinee
                  (bind %0 K~0)
                    lowering: step)
                value: (set
                  %0 = scrutinee
                  (bind %0 V~1)
                    lowering: step))
                lowering: search scan_bind)
            count: (bind N~2)
            count: 2)
            lowering: repeat object_search pair_len=1 count=product
          (null_after ~0 ~1)))
      N~2)

  $ possum -p 'json -> ("a" * (2..3 * N)) $ N' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        (arm
          (solve_repeat %0 solvable=1
            pattern: "a"
            count: (set
              %0 = scrutinee
              (in_range %0 2 3)
                lowering: step)
            count: (bind N~0))
            lowering: repeat value count=product (range 0 2 3)))
      N~0)

An object merge's repeat part claims member groups. With no rest, the
count solves from the member count.

  $ possum -p 'json -> {"a": 1, ...({_: _} * N)} $ N' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        %1 = key %0 "a"
        (arm
          (is_type %0 object)
            lowering: step
          (keys_min %0 1)
            lowering: step
          (has_key %0 "a")
            lowering: step
          (eq_const %1 1)
            lowering: step
          (claim_members %0 exact solvable=0
            pattern: (set
              %0 = scrutinee
              (is_type %0 object)
                lowering: step
              (keys_exact %0 1)
                lowering: step
              (search_key %0
                key: (set
                  %0 = scrutinee)
                value: (set
                  %0 = scrutinee))
                lowering: search scan_any)
            count: (bind N~0))
            lowering: claim pair_len=1 all_placeholder count=single))
      N~0)

  $ possum -p 'json -> {...({_: 1} * 2), ...R} $ R' -i ''
  main =
    (seq result=1
      (match
        scrutinee: (call json)
        %0 = scrutinee
        %1 = members_rest %0
        (arm
          (is_type %0 object)
            lowering: step
          (claim_members %0
            pattern: (set
              %0 = scrutinee
              (is_type %0 object)
                lowering: step
              (keys_exact %0 1)
                lowering: step
              (search_key %0
                key: (set
                  %0 = scrutinee)
                value: (set
                  %0 = scrutinee
                  (eq_const %0 1)
                    lowering: step))
                lowering: search scan_any)
            count: 2)
            lowering: claim pair_len=1
          (bind %1 R~0)
            lowering: step))
      R~0)

A constraint with no lowering is unsupported; compiling it fails.

  $ possum -p '"0" -> {C: {10: Y} + V}' -i ''
  main =
    (match
      scrutinee: (call "0")
      %0 = scrutinee
      (arm
        (is_type %0 object)
          lowering: step
        (keys_exact %0 1)
          lowering: step
        (search_key %0
          key: (set
            %0 = scrutinee
            (bind %0 C~0)
              lowering: step)
          value: (set
            %0 = scrutinee
            %1 = members_rest %0
            (is_type %0 object)
              lowering: step
            (keys_min %0 1)
              lowering: step
            (search_key %0
              key: (set
                %0 = scrutinee
                (eq_const %0 10)
                  lowering: step)
              value: (set
                %0 = scrutinee
                (bind %0 Y~1)
                  lowering: step))
              lowering: unsupported
            (bind %1 V~2)
              lowering: step))
          lowering: search scan_bind))
  [UnsupportedPattern]
  [1]

A repeat lists the chunk variables it leaves unbound when it matches no
chunk. A later bare occurrence binds or compares (`maybe`), a read is
preceded by `null_before`, and a variable nothing else binds gets
`null_after`.

  $ possum -p 'Inc(X) = X + 1 ; input -> [([A] * N), ([A] * M), Inc(A), ([B] * L)] $ [A, B]' -i ''
  Inc(X) =
    (merge X~0 1)
  
  main =
    (seq result=1
      (match
        scrutinee: (call input)
        %0 = scrutinee
        %1 = elem %0 0
        %2 = elem %0 1
        %3 = elem %0 2
        %4 = elem %0 3
        (arm
          (is_type %0 array)
            lowering: step
          (len_eq %0 4)
            lowering: step
          (solve_repeat %4 solvable=0 (empty_unbound ~3)
            pattern: (set
              %0 = scrutinee
              %1 = elem %0 0
              (is_type %0 array)
                lowering: step
              (len_eq %0 1)
                lowering: step
              (bind %1 B~3)
                lowering: step)
            count: (bind L~4))
            lowering: repeat array len=1 loop count=single
          (solve_repeat %1 solvable=0 (empty_unbound ~0)
            pattern: (set
              %0 = scrutinee
              %1 = elem %0 0
              (is_type %0 array)
                lowering: step
              (len_eq %0 1)
                lowering: step
              (bind %1 A~0)
                lowering: step)
            count: (bind N~1))
            lowering: repeat array len=1 loop count=single
          (solve_repeat %2 solvable=0
            pattern: (set
              %0 = scrutinee
              %1 = elem %0 0
              (is_type %0 array)
                lowering: step
              (len_eq %0 1)
                lowering: step
              (bind %1 A~0 maybe)
                lowering: step)
            count: (bind M~2))
            lowering: repeat array len=1 loop count=single
          (null_before ~0)
          (eval_eq %3 (call Inc [A~0]))
            lowering: step
          (null_after ~3)))
      (array [
        A~0
        B~3
      ]))

A computed key that reads the variable its value binds is tested after the
value, against each candidate member. A bare range limit binds before the
other limit is evaluated, and a count binds before an array chunk compares.

  $ possum -p 'Id(X) = X ; Dec(X) = X - 1 ; input -> [{Id(V): V}, (Dec(A)..A), ([B] * B)] $ [V, A, B]' -i ''
  Id(X) =
    X~0
  
  Dec(X) =
    (merge X~0 -1)
  
  main =
    (seq result=1
      (match
        scrutinee: (call input)
        %0 = scrutinee
        %1 = elem %0 0
        %2 = elem %0 1
        %3 = elem %0 2
        (arm
          (is_type %0 array)
            lowering: step
          (len_eq %0 3)
            lowering: step
          (is_type %1 object)
            lowering: step
          (keys_exact %1 1)
            lowering: step
          (search_key %1 value_first
            key: (set
              %0 = scrutinee
              (eval_eq %0 (call Id [V~0]))
                lowering: step)
            value: (set
              %0 = scrutinee
              (bind %0 V~0)
                lowering: step))
            lowering: search scan_match
          (in_range %2 (call Dec [A~1]) (bind A~1))
            lowering: step
          (solve_repeat %3 solvable=0
            pattern: (set
              %0 = scrutinee
              %1 = elem %0 0
              (is_type %0 array)
                lowering: step
              (len_eq %0 1)
                lowering: step
              (eq_slot %1 B~2)
                lowering: step)
            count: (bind B~2))
            lowering: repeat array len=1 loop count=single))
      (array [
        V~0
        A~1
        B~2
      ]))
