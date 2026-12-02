Match registers share a function's byte-addressed frame slots with its
locals, and the reservation count is a byte, so the last register slot is
254. Programs are generated to sit at the limit and one past it.

  $ locals() { printf '("" $ 1) -> A%s & ' $(seq 1 $1); printf '("" $ [1]) -> [Z] & ("" $ Z)'; }
  $ elems() { printf '("" $ [1'; for i in $(seq 2 $1); do printf ', 1'; done; printf ']) -> [1'; for i in $(seq 2 $1); do printf ', 1'; done; printf '] $ 1'; }

252 bindings and Z make 253 locals, so the pattern's two registers take
slots 253 and 254. One more local needs slot 255.

  $ possum -p "$(locals 252)" -i ''
  1

  $ possum -p "$(locals 253)" -i '' 2>&1 | head -2
  
  Program Error: Pattern too large to compile.

With no locals, a 254-element array pattern takes 255 registers. One more
element would need a reservation of 256.

  $ possum -p "$(elems 254)" -i ''
  1

  $ possum -p "$(elems 255)" -i '' 2>&1 | head -2
  
  Program Error: Pattern too large to compile.
