# another iterative solution today: we construct an adjacency list for the
# graph and remove nodes which have less than four edges until only one such
# edge remains. this takes about two seconds on my machine; i'm sure there
# must be a faster solution
#
# the only jq weirdness is that we have to subtract 1 from all the ids while
# we're working, because otherwise our adjacency list would awkwardly have
# an id 0 which doesn't exist in the input data

def parse:
  . | trim
    | split("\n")
    | map(capture("(?<source>\\d+)-(?<targets>\\d+(,\\d+)*)"))
    | map(setpath(["source"]; .source | tonumber))
    | map(setpath(["targets"]; .targets | split(",") | map(tonumber)))
    ;

# map {source, target} to a stream of zero-indexed edges
def pairs:
  . | .source as $source
    | .targets.[]
    | [$source - 1, . - 1]
    ;

# construct an adjacency list from a stream of edges
def build_adjacency_list(edges):
  . | reduce edges as [$a, $b] ([]; (.[$a] = (.[$a] // []) + [$b]) | (.[$b] = (.[$b] // []) + [$a]))
    ;

# return a stream of indices at which `f` is true in the input stream
def select_indices(f; in): foreach in as $item (0; . += 1; if $item | f then . - 1 else empty end);

# return a stream of indices at which `f` is true in the input array
def select_indices(f): select_indices(f; .[]);

. | parse
  | map(pairs)
  | build_adjacency_list(.[]) as $adj
  | $adj
  | until(
      ([select_indices(length == 4)] | length) == 1;
      . | [select_indices(length < 4)] as $outer
        | map(if type == "array" then . - $outer end)
    )
  | first(select_indices(length == 4)) + 1
