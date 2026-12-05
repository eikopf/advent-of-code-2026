# the rough solution here is to generate all combinations of three or fewer buttons,
# and then to just run through the calculations for each one, take unique results, and
# add them up. by far the most complicated part of this was just figuring out a manual
# implementation of the decimal -> octal conversion since jq can't do this with string
# formatting like most languages would

def parse_button:
  (capture("(?<a>\\d)->(?<b>\\d)") | setpath(["type"]; "arrow"))
    // (capture("\\*(?<a>\\d)") | map_values(tonumber) | setpath(["type"]; "mul"))
    // (capture("\\/(?<a>\\d)") | map_values(tonumber) | setpath(["type"]; "div"))
    // (capture("(?<a>\\d)") | map_values(tonumber) | setpath(["type"]; "digit"))
    // (match("oct") | {type: "oct"})
    // (match("bksp") | {type: "bksp"})
    ;

def parse:
  . | split(" ")
    | map(.[1:-1])
    | map(parse_button)
    ;

def indices3($start; $end):
  (range($start; $end) | [.]),
    ([range($start; $end)] | combinations(2)),
    ([range($start; $end)] | combinations(3))
    ;

def apply_arrow($a; $b):
  . | tostring
    | split("")
    | map(if . == $a then $b else . end)
    | join("")
    | tonumber
    ;

# to calculate the octal rep, we calculate i = floor(log8(n)) and then
# work down from the ith place. at each place, we divide n by 8^i and take
# the floor to find the digit in that place; then we continue on to the next
# place with the remainder. once i = 0, we have our 1s place and terminate
#
# so for 123 we have i = floor(log8(123)) = 2, and then:
#   - i = 2: floor(123/8^2) = 1, 123 - 8^2 * 1 = 59
#   - i = 1: floor( 59/8^1) = 7,  59 - 8^1 * 7 = 3
# hence 123 = 0o173

def octal:
  . as $n
    | ($n | log2 / 3 | floor) as $i
    | {n: $n, i: $i, o: 0}
    | until(.i < 0;
        . | (.n / pow(8; .i) | floor) as $k
          | .n -= pow(8; .i) * $k
          | .o += pow(10; .i) * $k
          | .i -= 1
      )
    | .o
    ;

def apply_button($b):
  . | if $b.type == "digit" then (. * 10 + $b.a)
    elif $b.type == "mul" then (. * $b.a)
    elif $b.type == "div" then (. / $b.a) | floor
    elif $b.type == "bksp" then (. / 10) | floor
    elif $b.type == "arrow" then apply_arrow($b.a; $b.b)
    elif $b.type == "oct" then octal
    end
    ;

. | parse as $buttons
  | [
      indices3(0; $buttons | length)
      | map($buttons.[.])
      | reduce .[] as $button (0; . |= apply_button($button))
    ]
  | unique
  | add
