# this is a very constraint-satisfaction-shaped problem, where we're trying to
# get a specific coordinate pair for SHOVEL based on facts we know about related
# IDs. we should be able to do this recursively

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
  . | map({key: .id, value: .constraint})
    | from_entries
    ;

def middle($p; $q):
  . | ([$p.x, $q.x] | [min, max - min]) as [$xmin, $dx]
    | ([$p.y, $q.y] | [min, max - min]) as [$ymin, $dy]
    | {x: $xmin + ($dx / 2 | floor), y: $ymin + ($dy / 2 | floor)}
    ;

# to implement recursion with memoisation, we have to essentially implement
# the standard state monad (where State s a = s -> (a, s)). we'll use an
# object {value: a, state: s} instead of a tuple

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
    else error("no known constraint for \($id)")
    end
    ;

. | parse
  | init_constraints
  | solve("SHOVEL")
  | .value
