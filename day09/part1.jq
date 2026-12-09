# another very constraint-satisfaction-shaped problem today; we should just
# be able to repeatedly replace damaged traces with valid traces until we
# reach a fixed point
#
# for each damaged trace, we can replace it with a valid trace iff there are
# exactly two possible connections of the four cardinal directions around the
# trace. a given connection may be:
# - forced by a trace with an aligned connection
# - blocked by an unaligned trace, an obstruction, or the edge of the grid
# - free otherwise (i.e. due to a damaged trace)

def parse:
  . | trim
    | split("\n")
    | map(split(""))
    | {rows: . | length, cols: (. | first | length), grid: .}
    ;

def flip: {n: "s", e: "w", s: "n", w: "e"}.[.];

def coords($rows; $cols):
  . | range(0; $rows)
    | {x: ., y: range(0; $cols)}
    ;

def adjacent_directions($rows; $cols):
  . | {dir: "n", x: .x - 1, y}
    , {dir: "e", x, y: .y + 1}
    , {dir: "s", x: .x + 1, y}
    , {dir: "w", x, y: .y - 1}
    | select(.x >= 0 and .x < $rows and .y >= 0 and .y < $cols)
    ;

def coord_constraints($rows; $cols):
  . | {
        n: if .x == 0         then "blocked" else "free" end,
        e: if .y == $cols - 1 then "blocked" else "free" end,
        s: if .x == $rows - 1 then "blocked" else "free" end,
        w: if .y == 0         then "blocked" else "free" end,
      }
    ;

def connections:
  . | {
        "#" : ({} | (.n, .e, .s, .w) = "blocked"),
        "." : ({} | (.n, .e, .s, .w) = "free"),
        "-" : ({} | (.n, .s) = "blocked" | (.e, .w) = "forced"),
        "|" : ({} | (.e, .w) = "blocked" | (.n, .s) = "forced"),
        "F" : ({} | (.n, .w) = "blocked" | (.e, .s) = "forced"),
        "7" : ({} | (.n, .e) = "blocked" | (.s, .w) = "forced"),
        "L" : ({} | (.s, .w) = "blocked" | (.n, .e) = "forced"),
        "J" : ({} | (.e, .s) = "blocked" | (.n, .w) = "forced"),
      }.[.]
    ;

def unify_constraint($l; $r):
  . | if $l == "free" then $r
    elif $r == "free" then $l
    elif $l == $r then $l
    else error("cannot unify constraint: \($l) = \($r)")
    end
    ;

def unify($l; $r):
  . | {
        n: unify_constraint($l.n; $r.n),
        e: unify_constraint($l.e; $r.e),
        s: unify_constraint($l.s; $r.s),
        w: unify_constraint($l.w; $r.w),
      }
    ;

def pick_trace($a; $b):
  . | {($a): true, ($b): true}
    | if .e and .w then "-"
    elif .n and .s then "|"
    elif .e and .s then "F"
    elif .s and .w then "7"
    elif .n and .e then "L"
    elif .n and .w then "J"
    else error("unreachable: pick_trace(\($a); \($b))")
    end
    ;

def reverse_constraints:
  . | to_entries
    | group_by(.value)
    | map({key: first | .value, value: map(.key)})
    | from_entries
    ;

def resolve_trace:
  . | reverse_constraints
    | if (.forced | length) == 2 then pick_trace(.forced.[0]; .forced.[1])
    elif (.forced | length) == 1 and (.free | length) == 1 then pick_trace(.forced.[0]; .free.[0])
    elif (.free | length) == 2 then pick_trace(.free.[0]; .free.[1])
    else error("cannot uniquely resolve constraints: \(. | @json)")
    end
    ;

. | parse as {$rows, $cols, $grid}
  | coords($rows; $cols)
  | select($grid.[.x].[.y] == ".")
  | ([adjacent_directions($rows; $cols)] | map({key: .dir, value: ($grid.[.x].[.y] | connections).[.dir | flip]}) | from_entries) as $adj_constraint
  | unify(("#" | connections) * $adj_constraint; unify(coord_constraints($rows; $cols); $grid.[.x].[.y] | connections)) as $constraint
  | {coord: ., trace: $constraint | resolve_trace?}
