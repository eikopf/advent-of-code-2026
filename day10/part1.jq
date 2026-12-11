# this seems like the kind of thing where we just apply A* with the right
# heuristic, maybe partitioning the region into independent cells? this is
# another constraint-shaped problem where we're looking for the right
# assignment of robots to shelters

def parse:
  . | trim
    | split("\n\n").[]
    | split("\n")
    | map(split(""))
    ;

def rows: length;
def cols: first | length;

. | parse
