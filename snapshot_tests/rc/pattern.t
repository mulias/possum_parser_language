A pattern holds its parts in match registers until it ends. Releasing them
leaves the bound local as the only handle, so B merges in place once the
scrutinee is dropped.

  $ PRINT_MEMORY_REPORT=true possum -p '(("a" $ [1]) * 2) -> A & ("" $ [A, 0]) -> [B, _] & ("" $ (B + [2]))' -i 'aa'
  [1, 1, 2]
  ===== memory report =====
  dyns created:      6
  dyns live:         4 (string 0, array 4, object 0, function 0, native 0, closure 0)
  live ref counts:   unique 1, shared 0, immortal 3
  merges:            1 in place, 1 copied
  inserts:           1 in place, 0 copied
  husks:             1 parked, 0 reused
  strings interned:  7
  strings size:      21 chars
  bytes in use:      800
