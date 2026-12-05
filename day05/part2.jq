# there's probably a smarter approach to this, but i'm going with the brute
# force solution: just iteratively apply all the buttons starting with the
# singleton set {0} until no more progress is made.
#
# my guess is that this would be much more efficient if we only iterated the
# new elements each time, but it's good enough to get the final answer in a
# few seconds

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

def apply_arrow($a; $b):
  . | tostring
    | split("")
    | map(if . == $a then $b else . end)
    | join("")
    | tonumber
    ;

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

# iterate a button on some input until no more progress can be made
def iterate_button($start; $b):
  . | if $b.type == "arrow" then $start, ($start | apply_button($b))
    elif $b.type == "digit" and $b.a > 0 then $start | while(. < 10000; apply_button($b))
    elif $b.type == "mul" and $start > 0 and $b.a > 1 then $start | while(. < 10000; apply_button($b))
    elif $b.type == "oct" and $start > 9 then $start | while(. < 10000; apply_button($b))
    elif $b.type == "oct" or $b.type == "mul" then $start
    elif $b.type == "div" and $start == 0 then 0
    elif $b.type == "div" and $b.a > 0 then $start | while(. > 0; apply_button($b))
    elif $b.type == "bksp" and $start == 0 then 0
    elif $b.type == "bksp" then $start | while(. > 0; apply_button($b))
    else empty
    end
    ;

def iterate_buttons($start; $buttons):
  $buttons.[] | iterate_button($start; .)
    ;

def fixed_point($buttons):
  . | . as $in
    | $in
    | map(iterate_buttons(.; $buttons))
    | unique
    | if length == ($in | length) then . else fixed_point($buttons) end
    ;

. | parse as $buttons
  | [0]
  | fixed_point($buttons)
  | {len: length, sum: add}
