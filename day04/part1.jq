# we're looking for the smallest prefix of the input string which, when
# treated as a repeated pattern, matches the entire input string. we do
# this by counting up until we find a pattern length for which this is
# true, and we "apply" each candidate pattern by grouping characters by
# their index modulo the pattern length so we can check whether each
# group has only a single character (ignoring question marks).

def parse:
  . | trim
    | split("\n")
    | map(split(""))
    ;

def nths(n):
  . as $in
    | range(0; n + 1)
    | [$in[.:] as $sub | range(0; $in | length; n) | $sub.[.] // "?"]
    | map(select(. != "?"))
    ;

def smallest_pattern:
  . as $in
    | [range(1; ($in | length) + 1) as $n | {n: $n, seqs: [$in | nths($n)]}]
    | map(select(.seqs | all(unique | length <= 1)))
    | first
    ;

. | parse
  | map(smallest_pattern | .n)
  | add
