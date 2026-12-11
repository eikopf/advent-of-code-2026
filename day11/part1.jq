# this first part is a fairly boring problem, and can just be solved
# by defining per-line evaluation and reducing. at least it's a blessing
# that the grammar is so simple, because a hard parsing problem in jq
# seems like a nightmare

def parse_arith:
  . | capture("(?<lhs>(acc|[+-]?\\d+)) (?<op>[+-]) (?<rhs>(acc|[+-]?\\d+))")
    | (.lhs,.rhs) |= if . != "acc" then tonumber else . end
    ;

def parse_cond:
  . | capture("(?<lhs>(acc|[+-]?\\d+)) (?<op>[<>]) (?<rhs>(acc|[+-]?\\d+))")
    | (.lhs,.rhs) |= if . != "acc" then tonumber else . end
    ;

def parse:
  . | trim
    | split("\n").[]
    | ltrimstr("acc = ")
    | split("if ")
    | if length == 2 then {arith: .[0] | parse_arith, cond: .[1] | parse_cond}
    elif length == 1 then {arith: .[0] | parse_arith}
    else error("invalid line: \(. | @json)")
    end
    ;

def eval_cond($acc):
  . | (.lhs, .rhs) |= if . == "acc" then $acc else . end
    | if .op == "<" then .lhs < .rhs
    elif .op == ">" then .lhs > .rhs
    else error("invalid conditional operator: \(.op)")
    end
    ;

def eval_arith($acc):
  . | (.lhs, .rhs) |= if . == "acc" then $acc else . end
    | if .op == "+" then .lhs + .rhs
    elif .op == "-" then .lhs - .rhs
    else error("invalid arithmetic operator: \(.op)")
    end
    ;

def eval($acc):
  . | if (.cond == null) or (.cond | eval_cond($acc)) then .arith | eval_arith($acc)
    else $acc
    end
    ;

reduce parse as $cmd (2026; . as $acc | $cmd | eval($acc))
