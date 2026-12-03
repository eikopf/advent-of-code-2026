# a rotated square is a set of four points which have the
# same "connecting offset" in both axes. this offset is
# oriented such that opposing pairs of points have the
# same offset (x_off, y_off) while the pairs on the other
# diagonal have the offset (y_off, x_off).
#
# so our search is as follows:
# 1. for each `#` point, range over possible offsets
# 2. for each offset, calculate the other three points
# 3. filter points to stay within the board
# 4. count the number of sets which have all `#` points

def parse:
  trim
    | split("\n")
    | length as $rows
    | (first | length) as $cols
    | map(split("") | map({"#": true, ".": false}.[.]))
    | flatten
    | [foreach .[] as $bit (-1; . += 1; {bit: $bit, i: .})]
    | {rows: $rows, cols: $cols, bitboard: .}
    ;

# generate offsets in a 90 degree clockwise arc
def offsets(rows; cols):
  .i as $i
    | {
        x: range(1; cols - $i % cols),
        y: range(0; rows - $i / rows)
      }
    | select(.y <= $i % cols)
    ;

# calculate points by walking clockwise
def indices(rows; cols):
  . | .i as $i1
    | .offset as {x: $x, y: $y}
    | $i1 + $x + ($y * rows) as $i2
    | $i2 + ($x * rows) - $y as $i3
    | $i3 - $x - ($y * rows) as $i4
    | [$i1, $i2, $i3, $i4]
    ;

. | parse as {rows: $rows, cols: $cols, bitboard: $bitboard}
  | $bitboard
  | map(
    select(.bit)
      | {i, offset: offsets($rows; $cols)}
      | indices($rows; $cols)
      | select(all($bitboard.[.].bit))
    )
  | length


