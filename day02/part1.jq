. | split("")
  | map({"r": 0, "o": 1, "y": 2, "g": 3, "b": 4, "v": 5}.[.])
  | reduce .[] as $it (0; if $it > . % 6 then . += $it - . % 6 else . += $it + (6 - . % 6) end)
