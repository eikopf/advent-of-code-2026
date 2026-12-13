# though we can define recursive expansion fairly easily, trying to expand
# through eight steps naively consumes too much memory and is not viable.
# unfortunately, we're going to have to try and be clever here.
#
# the most obvious thing to do is to only expand the grid on demand. we just
# need to expand the left column to find the starting points, and then we can
# just expand adjacent points as we need during the search. a nice property
# here is that, given coordinates for the full grid, we can immediately figure
# out what the corresponding coodinates are in any of the unexpanded parent
# rooms.
#
# so assuming we can navigate by loading coodinates on demand, the other part
# of this problem is the search itself. we're looking for the longest shortest
# path between two sets of coordinates, which is apparently called the diameter
# if we treat this as a graph problem. for the sake of the search, we can treat
# empty cells on the sides of rooms as additional edges and precompute interior
# distances between them.
#
# computing the entire distance matrix at this scale is still not viable, as
# cuts memory use down by less than a single expansion. so we have to rely on
# an extra assumption: the shortest path never requires moving back and forth
# between two adjacent unexpanded rooms (e.g. around and through the border of
# two rooms in the same column). if this is true, then we can compute shortest
# paths through individual rooms and string those together to find the shortest
# paths at lower levels of expansion until we find the shortest path at the
# very lowest level.
#
# that is to say that the procedure looks like calculating the distances for
# each room with one expansion, then using that information to calculate the
# distances for each room with two expansions, then with three expansions, up
# until the specified number of expansions is reached. in essence, we are
# iteratively updating the weights of passing through a room starting with the
# weights defined by the "mundane" room. each room has four open cells on its
# borders, so there are up to six weighted paths per room.
#
# actually calculating interior distances is just a matter of BFS; there's no
# point in something like floyd-warshall given that our paths are only ever a
# single edge

# _ -> object<{rec: [[string]], mun: [[string]]}>
def parse:
  . | trim
    | split("\n\n\n")
    | map(capture("Room \\\"(?<key>.)\\\":(?<value>.*)"; "m"))
    | from_entries
    | map_values(
        . | ltrimstr("\n\n")
          | split("\n\n")
          | map(split("\n"))
          | map(map(split("")))
          | {rec: .[0], mun: .[1]}
      )
    ;

# ($p: point) -> _ -> generator<point>
def adjacent_cells($p):
  . | {x: $p.x - 1, y: $p.y + 0}
    , {x: $p.x + 1, y: $p.y + 0}
    , {x: $p.x + 0, y: $p.y - 1}
    , {x: $p.x + 0, y: $p.y + 1}
    ;

# we start by computing the unweighted distance on mundane grids using BFS;
# if no path exists we return `infinite`.

# ($grid: [[string]]; $target: point, $seen: [point]) -> point -> number
def dist_rec($grid; $target; $seen):
  . | ([adjacent_cells(.) | select($grid[.x][.y]? == ".")] - $seen)
    | if . == [] then infinite
    elif any(. == $target) then 1
    else 1 + (map(dist_rec($grid; $target; $seen + [.])) | min)
    end
    ;

# ($grid: [[string]]) -> {start: point, end: point} -> number
def distance_on($grid):
  . | . as {$start, $end}
    | $start
    | dist_rec($grid; $end; [$start])
    ;

# we then calculate the initial room weights; each room has up to six weights
# for the six possible paths through it

# TODO: init room weights

# the weighted case is more complicated, since the weight of a room depends
# on the path taken through it.

# TODO: weighted distances

. | parse as $rooms
  | $rooms.T.mun as $grid
  | {start: {x: 2, y: 0}, end: {x: 0, y: 2}}
  | distance_on($grid)
