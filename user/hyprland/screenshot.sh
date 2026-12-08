dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d-%H%M%S).png"

hyprpicker -r -z &
picker=$!
trap 'kill "$picker" 2>/dev/null' EXIT
sleep 0.2

case "${1:-}" in
  region)
    geom=$(slurp -d) || exit 0
    ;;
  window)
    workspaces=$(hyprctl -j monitors | jq '[.[].activeWorkspace.id]')
    geom=$(hyprctl -j clients | jq -r --argjson ws "$workspaces" \
      '.[] | select(.mapped and (.hidden | not) and (.workspace.id as $w | $ws | index($w)))
           | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"' | slurp -r) || exit 0
    ;;
  output)
    geom=$(slurp -o -r) || exit 0
    ;;
  *)
    echo "usage: screenshot region|window|output" >&2
    exit 1
    ;;
esac

grim -g "$geom" "$file"
wl-copy --type image/png < "$file"
notify-send -i "$file" "Screenshot saved" "$file"
