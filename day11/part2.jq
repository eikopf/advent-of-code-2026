# seems like the best solution is to work backwards, starting with S = {2026}
# and at each step finding all valid inputs for which that step would yield an
# element of S. for unconditional steps, we simply invert the operation; for
# conditional steps we have to consider two potential inputs (either the
# condition was satisfied or it was not).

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

# this has reversed inputs from part 1 because passing the acc value as the
# implicit parameter and the expression as a variable is more natural for
# the rest of the program
def eval_cond($expr):
  . | if $expr.op == "<" and $expr.lhs == "acc" then . < $expr.rhs
    elif $expr.op == "<" and $expr.rhs == "acc" then $expr.lhs < .
    elif $expr.op == ">" and $expr.lhs == "acc" then . > $expr.rhs
    elif $expr.op == ">" and $expr.rhs == "acc" then $expr.lhs > .
    else error("invalid condition: \($expr | @json)")
    end
    ;

# y = x + a   -->   x = y - a
# y = a + x   -->   x = y - a
# y = x - a   -->   x = y + a
# y = a - x   -->   x = a - y
def invert($expr):
  . | if $expr.op == "+" and $expr.lhs == "acc" then . - $expr.rhs
    elif $expr.op == "+" and $expr.rhs == "acc" then . - $expr.lhs
    elif $expr.op == "-" and $expr.lhs == "acc" then . + $expr.rhs
    elif $expr.op == "-" and $expr.rhs == "acc" then $expr.lhs - .
    else error("cannot invert expression: \($expr | @json)")
    end
    ;

def inputs($cmd):
  . | if $cmd.cond == null then invert($cmd.arith)
    else 
      if . | eval_cond($cmd.cond) then empty else . end,
      if invert($cmd.arith) | eval_cond($cmd.cond) then invert($cmd.arith) else empty end
    end
    ;

. | [parse]
  | reverse
  | reduce .[] as $cmd ([2026]; debug("\(length)") | [.[] | inputs($cmd)] | unique)
  | length
