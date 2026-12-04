# for part 2, the input is 20,000 characters, so the part 1 solution is
# not viable. but this is more specifically an issue of streaming; the
# old implementation of `smallest_pattern` had to construct the entire
# array of candidate solutions in memory before it could start looking
# through them. by switching to the streamed version of `first` and
# avoiding array construction, we can keep memory usage fairly constant
# and get an answer within a few seconds.
#
# we could make this faster by avoiding the array constructions in nths
# as well, but that's not worth the time now that i already have the
# answer.

def parse:
  . | trim
    | split("\n")
    | map(split(""))
    | flatten
    ;

def nths(n):
  . as $in
    | range(0; n + 1)
    | [$in[.:] as $sub | range(0; $in | length; n) | $sub.[.] // "?"]
    | map(select(. != "?"))
    ;

def smallest_pattern:
  . as $in
    | first(
        . | range(1; ($in | length) + 1) as $n 
          | {n: $n, seqs: [$in | nths($n)]}
          | select(.seqs | all(unique | length <= 1))
      )
    ;

. | parse | smallest_pattern | .n
