. | trim 
  | split("\n") 
  | reduce .[] as $it ({}; setpath([$it]; .[$it] + 1 // 1))
  | map_values(. * -1) 
  | to_entries 
  | sort_by(.value)
  | [.[0], .[1], .[2]]
  | map(.key | tonumber)
  | reduce .[] as $it (1; . * $it)
