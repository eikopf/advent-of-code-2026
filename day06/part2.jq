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

# a stream of point offsets for a circle of a given radius
def circle_offsets($d):
  . | range(0; $d + 1)
    | [., $d - .], [., -$d + .], [-., $d - .], [-., -$d + .]
    | {x: .[0], y: .[1]}
    ;

# converts an adjacency list into a distance field for the given origin
def distance_field($origin):
  . | . as $adj
    | {field: ([] | .[$origin] = 0), frontier: .[$origin], seen: [$origin], d: 0}
    | until(
        .frontier == [];
        . as $dot
          | $dot
          | .d += 1
          | .field = reduce $dot.frontier.[] as $i ($dot.field; .[$i] = $dot.d + 1)
          | .seen = ($dot.seen + $dot.frontier | unique)
          | .frontier |= (map($adj.[.]) | flatten | unique - $dot.seen)
      )
    | .field
    ;

def intersect($A; $B):
  [$A.[] | select(. as $dot | $B | index($dot) != null)]
    ;

# it is at this point in the process that i have discovered we have 19
# intersections instead of 1. what's interesting is that these points
# are all collinear, starting from (29, 38) and lying on y = x + 9, and
# uniformly separated by a taxicab distance of 2, i.e. (29, 38), (30, 39),
# (31, 40), ..., (46, 55), (47, 46).
#
#

. | parse
  | map(pairs)
  | build_adjacency_list(.[]) as $adj
  | $adj
  | {d1: distance_field(0), d2: distance_field(1), d3: distance_field(2))}
  | map_values(.[2025])
  | {
      b1: [circle_offsets(.d1) | {x: 47 + .x, y: 30 + .y}] | unique,
      b2: [circle_offsets(.d2) | {x: 29 + .x, y: 59 + .y}] | unique,
      b3: [circle_offsets(.d3) | {x: 56 + .x, y: 35 + .y}] | unique,
    }
  | intersect(.b1; intersect(.b2; .b3))
