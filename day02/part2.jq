# it always makes sense to pack the same letter together for maximum distance,
# and it always make sense for the first instruction to be `r` since we start
# on `r`. so we just need to know how many of each letter we have, and then
# choose the best ordering among the 6 letters (a substring of `rvbgyo`)

. | split("")
  | reduce .[] as $it ({}; setpath([$it]; .[$it] + 1 // 1))
  | map_values((. - 1) * 6)
  | to_entries
  | { 
      base: map(.value) | add,
      chars: . | map(.key)
               | sort_by(. as $c | "rvbgyo" | index($c))
               | map({"r": 0, "o": 1, "y": 2, "g": 3, "b": 4, "v": 5}.[.])
               | reduce .[] as $it (0; if $it > . % 6 then . += $it else . += $it + 6 - . % 6 end)
    }
  | .base + .chars
