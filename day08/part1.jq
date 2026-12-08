# part 1 today is very easy; implementing the algorithm as described gives
# a solution that runs in about 8ms for the input on my machine

def parse:
  . | trim
    | capture(".+: (?<seed>[a-z]+)\n.+: (?<start>\\d+)\n.+: (?<len>\\d+)")
    | (.start, .len) |= tonumber
    ;

def extend:
  . | .password = (.seed | split(""))
    | .n = 1
    | until(
        (.password | length) >= (.start + .len);
        . | .password = .password + (.password[(.n - 1):(.n + .n - 1)] | reverse)
          | .n += 1
      )
    | .password |= join("")
    ;

. | parse
  | extend as {start: $start, len: $len, password: $password}
  | $password
  | .[($start - 1):($start + $len - 1)]
