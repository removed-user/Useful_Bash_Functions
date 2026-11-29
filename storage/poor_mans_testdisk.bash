## Ai gen, no good dont use, I had diff idea

check_5pts() {
  local dev="$1"
  if [[ -z "$dev" || ! -b "$dev" ]]; then
    echo "Usage: check_5pts /dev/sdX"
    return 1
  fi

  local bytes total_mib
  bytes=$(sudo blockdev --getsize64 "$dev")
  total_mib=$(( bytes / 1048576 ))

  # 5 points: Start (0%), 25%, 50%, 75%, and End (last 1 MiB)
  local offsets=(
    0
    $(( total_mib / 4 ))
    $(( total_mib / 2 ))
    $(( total_mib * 3 / 4 ))
    $(( total_mib - 1 ))
  )
  local labels=("Start (0%)" "Point 2 (25%)" "Point 3 (50%)" "Point 4 (75%)" "End (~100%)")

  echo "Scanning $dev (${total_mib} MiB total)..."
  for i in "${!offsets[@]}"; do
    local off="${offsets[$i]}"
    if sudo dd if="$dev" bs=1M skip="$off" count=1 iflag=direct status=none | cmp -s -n 1048576 - /dev/zero; then
      printf "%-14s @ %6d MiB : EMPTY (all zeros)\n" "${labels[$i]}" "$off"
    else
      printf "%-14s @ %6d MiB : DATA FOUND (non-zero)\n" "${labels[$i]}" "$off"
    fi
  done
}
