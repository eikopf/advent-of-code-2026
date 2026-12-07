# if you naively take the part 1 solution and apply it to X instead of SHOVEL,
# you get an error because we immediately run into GQMHC, a node which never
# appears on the left side of a constraint
#
# we can resolve this by noticing that the offset constraints are symmetric,
# and GQMHC happens to appear on the right side of two different offset
# constraints. however, this forces us to deal with multiple constraints per
# node and consider the semantics of resolving sets of constraints

def parse_line:
  (capture("(?<id>[A-Z]+) is at (?<x>\\d+),(?<y>\\d+)") | .type = "exact" | (.x, .y) |= tonumber)
    // (capture("(?<id>[A-Z]+) is (?<x>[+-]\\d+),(?<y>[+-]\\d+) from (?<source>[A-Z]+)") | .type = "offset" | (.x, .y) |= tonumber)
    // (capture("(?<id>[A-Z]+) is between (?<a>[A-Z]+) and (?<b>[A-Z]+)") | .type = "between")
    // error("invalid line: \(.)")
    ;

def parse:
  . | trim
    | split("\n")
    | map(parse_line | {id, constraint: (. | del(.id))})
    ;

def init_constraints:
  reduce .[] as $line ({};
      . | if $line.constraint.type == "exact" then .[$line.id] = [$line.constraint]
        elif $line.constraint.type == "between" then .[$line.id] = [$line.constraint]
        else . | .[$line.id] = (.[$line.id] // []) + [$line.constraint]
               | .[$line.constraint.source] = (.[$line.constraint.source] // []) + [$line.constraint | (.x, .y) *= -1 | .source = $line.id]
        end
    )
    # exact constraints override everything, and we unwrap singleton constraint sets
    | map_values(first(.[] | select(.type == "exact")) // .)
    | map_values(if type == "array" and length == 1 then first else . end)
    ;

def middle($p; $q):
  . | ([$p.x, $q.x] | [min, max - min]) as [$xmin, $dx]
    | ([$p.y, $q.y] | [min, max - min]) as [$ymin, $dy]
    | {x: $xmin + ($dx / 2 | floor), y: $ymin + ($dy / 2 | floor)}
    ;

def solve($id):
  . | .[$id] as $constraint
    | if $constraint.type == "exact" then {value: ($constraint | {x, y}), state: .}
    elif $constraint.type == "offset" then
      . | solve($constraint.source)
        | (.state.[$id], .value) = {x: .value.x + $constraint.x, y: .value.y + $constraint.y}
        | .state.[$id].type = "exact"
    elif $constraint.type == "between" then
      . | solve($constraint.a) as {value: $a, state: $state}
        | ($state | solve($constraint.b)) as {value: $b, state: $state}
        | middle($a; $b) as $coord
        | {value: $coord, state: ($state | .[$id] = $coord * {type: "exact"})}
    else null
    end
    ;

. | parse
  | init_constraints
  # | solve("X")
  # | .value
