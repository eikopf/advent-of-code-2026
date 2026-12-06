# the most obvious thing for part 2 is that we have three reference points,
# so we should be able to use them to triangulate the location of any other
# ID. what we need to do this is a way to determine the taxicab distance
# between any two points, and a way to construct taxicab circles for a
# given center and radius. we can then construct the taxicab circle which
# intersects ID 2026 for each of IDs 1, 2, and 3, and find the unique point
# which lies on all three circles
#
# the difficulty here is that we have no sense of the orientation of the
# grid, and trying all possible orientations is not viable. instead, it
# probably makes the most sense to build distance fields for each of the
# initial three points and use those to construct our circles. e.g. in
# the example, we have:
#
#     IDs      D_1      D_2      D_3
#   4--9--2  1--2--3  2--1--0  2--3--4
#   |  |  |  |  |  |  |  |  |  |  |  |
#   1--6--5  0--1--2  3--2--1  1--2--3
#   |  |  |  |  |  |  |  |  |  |  |  |
#   3--8--7  1--2--3  4--3--2  0--1--2
#
# so ID 7 is the unique point given by the intersection of
#
#   p(7) = B(D_1, 3) * B(D_2, 2) * B(D_3, 2),
#
# where we have for p(1) = (11, 20), p(2) = (10, 22), p(3) = (12, 20)
#
#   B(D_1, 3) = {(14, 20), (13, 21), (12, 22), ...},
#   B(D_2, 2) = {(12, 22), (11, 23), (10, 24), ...},
#   B(D_3, 2) = {(14, 20), (13, 21), (12, 22), ...},
#
# and hence p(7) = (12, 22).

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

# the taxicab distance
def distance($a; $b): ($a.x - $b.x | abs) + ($a.y - $b.y | abs);

# a stream of point offsets for a circle of a given radius
def circle_offsets($d):
  . | range(0; $d + 1)
    | [., $d - .], [., -$d + .], [-., $d - .], [-., -$d + .]
    | {x: .[0], y: .[1]}
    ;

# TODO: implement a function to find distance fields

. | parse
  | map(pairs)
  | build_adjacency_list(.[]) as $adj
  | $adj
