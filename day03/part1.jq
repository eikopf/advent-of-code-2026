# expect input `{bit: bool, i: number}`
def square_indices(rows; cols):
  .i as $i |
  if .bit | not
  then []
  else . | [range(1; cols - $i % cols)]
         | map([$i, $i + ., $i + (cols * .), $i + (cols * .) + .])
         | map(select(all(. < rows * cols)))
  end;

. | trim
  | split("\n")
  | length as $rows
  | (first | length) as $cols
  | map(split("") | map({"#": true, ".": false}.[.]))
  | flatten
  | [foreach .[] as $bit (-1; . += 1; {bit: $bit, i: .})]
  | . as $bitboard
  | map(square_indices($rows; $cols))
  | add # flatten only one layer
  | map(map($bitboard.[.].bit) | all)
  | indices(true)
  | length
