# the second part is just the first again, but with 100000000000000 added
# to the start value. we obviously can't reuse the previous solution, as
# that would entail holding a massive array of 1e14 characters in memory.
# chopping off the prefix up to N doesn't work either, as in the limit it
# only saves ~1.4e7 characters. so we need some way to obtain the range we
# care about without computing the other characters around it
#
# we could maybe try going in reverse? for a given index, we should be able
# to figure out which part of the string it comes from, i.e. either the seed
# or a reversed segment of some particular length. we can then walk the chain
# of indices until we arrive at an index in the seed, and that will tell us
# the letter at that index
#
#
#   abcde|-|--|---|----|-----|------|-------|--------|---------|----------
#     ^          ^                                          ^
#              i = 11                                     i = 48
#              N = 3                                      N = 9
#              o = 0                                      o = 2
#
# so for a given index, we subtract the length of the seed |s| and then look
# up the choice of N in which it falls. we then calculate the offset o from
# the end of that range, and jump to a new i = N + o to check. this repeats
# recursively until we find an i in the range of the seed, and this gives us
# our letter.
#
# to calculate the value of N in which an index falls, we use the fact that
# the sum of the first n natural numbers is (n^2 + n)/2. our value of N is
# then the largest n such that (n^2 + n)/2 <= i - |s|, for which we have by 
# the quadratic formula N = floor(sqrt(8 * (i - |s| - 1)) / 2); we then also
# have that o = i - |s| - (n^2 + n)/2.

def parse:
  . | trim
    | capture(".+: (?<seed>[a-z]+)\n.+: (?<start>\\d+)\n.+: (?<len>\\d+)")
    | (.start, .len) |= tonumber
    ;

def N($i):
  . | $i - 1
    | . * 8
    | sqrt
    | . / 2
    | floor
    ;

def offset($i):
  . | N($i) as $N
    | $i - (($N * ($N + 1)) / 2)
    ;

# the fiddly bit here is how we pick stopping conditions, and what exactly
# i, N, and o mean once the loop halts

def letter_at($i):
  . | . as $dot
    | $i - ($dot.seed | length)
    | {i: ., N: N(.), o: offset(.)}
    | while(
        .i > 0;
        . | .i = .N + .o - ($dot.seed | length)
          | .N = N(.i)
          | .o = offset(.i)
      )
    # | ($dot.seed | split("")).[.i - 1]
    ;

# . | parse
#   | .start += 100000000000000
#   | letter_at(100000000000060)

# . | parse as $in
#   | [range($in.start; $in.start + $in.len) | . as $i | $in | letter_at($i)]
#   | join("")

. | parse
  | letter_at(63)
