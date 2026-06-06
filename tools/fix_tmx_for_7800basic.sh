#!/usr/bin/env bash
set -euo pipefail

# Converts a Tiled TMX file to a legacy 7800basic-friendly format:
# - map version="1.0" + minimal map attributes
# - inline tileset/image metadata
# - layer data as explicit <tile gid="..."/> entries

usage() {
  echo "Usage: $0 <path-to-map.tmx>"
  echo "Example: $0 src/graphics/title.tmx"
}

if [[ ${1:-} == "-h" || ${1:-} == "--help" ]]; then
  usage
  exit 0
fi

if [[ $# -ne 1 ]]; then
  usage
  exit 1
fi

input_tmx="$1"
if [[ ! -f "$input_tmx" ]]; then
  echo "Error: TMX file not found: $input_tmx" >&2
  exit 1
fi

map_line="$(grep -m1 '<map ' "$input_tmx" || true)"
tileset_line="$(grep -m1 '<tileset ' "$input_tmx" || true)"
image_line="$(grep -m1 '<image ' "$input_tmx" || true)"

if [[ -z "$map_line" || -z "$tileset_line" || -z "$image_line" ]]; then
  echo "Error: TMX is missing required <map>, <tileset>, or <image> tags." >&2
  exit 1
fi

extract_attr() {
  local line="$1"
  local attr="$2"
  echo "$line" | sed -n "s/.* ${attr}=\"\([^\"]*\)\".*/\1/p"
}

map_width="$(extract_attr "$map_line" "width")"
map_height="$(extract_attr "$map_line" "height")"
tile_width="$(extract_attr "$map_line" "tilewidth")"
tile_height="$(extract_attr "$map_line" "tileheight")"

tileset_name="$(extract_attr "$tileset_line" "name")"
first_gid="$(extract_attr "$tileset_line" "firstgid")"
tileset_tile_width="$(extract_attr "$tileset_line" "tilewidth")"
tileset_tile_height="$(extract_attr "$tileset_line" "tileheight")"

image_source="$(extract_attr "$image_line" "source")"
image_width="$(extract_attr "$image_line" "width")"
image_height="$(extract_attr "$image_line" "height")"

for required in map_width map_height tile_width tile_height tileset_name first_gid tileset_tile_width tileset_tile_height image_source image_width image_height; do
  if [[ -z "${!required}" ]]; then
    echo "Error: Failed to parse required TMX attribute: $required" >&2
    exit 1
  fi
done

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

gid_file="$tmp_dir/gids.txt"

awk '
BEGIN { in_data=0 }
{
  if ($0 ~ /<data[ >]/) { in_data=1; next }
  if ($0 ~ /<\/data>/) { in_data=0; next }

  if (in_data) {
    line=$0

    # XML tile form: <tile gid="123"/>
    if (line ~ /gid="[0-9]+"/) {
      while (match(line, /gid="[0-9]+"/)) {
        token = substr(line, RSTART, RLENGTH)
        gsub(/gid="/, "", token)
        gsub(/"/, "", token)
        print token
        line = substr(line, RSTART + RLENGTH)
      }
      next
    }

    # CSV form: 0,1,2,...
    gsub(/[^0-9,]/, "", line)
    n = split(line, parts, ",")
    for (i = 1; i <= n; i++) {
      if (parts[i] != "") {
        print parts[i]
      }
    }
  }
}
' "$input_tmx" > "$gid_file"

gid_count="$(wc -l < "$gid_file" | tr -d ' ')"
expected_count="$((map_width * map_height))"

if [[ "$gid_count" -ne "$expected_count" ]]; then
  echo "Error: Parsed $gid_count tile entries, expected $expected_count (${map_width}x${map_height})." >&2
  echo "Tip: Ensure the TMX has exactly one ${map_width}x${map_height} tile layer for this map." >&2
  exit 1
fi

backup_file="${input_tmx}.bak"
cp "$input_tmx" "$backup_file"

new_file="$tmp_dir/new.tmx"
{
  echo '<?xml version="1.0" encoding="UTF-8"?>'
  echo "<map version=\"1.0\" orientation=\"orthogonal\" width=\"${map_width}\" height=\"${map_height}\" tilewidth=\"${tile_width}\" tileheight=\"${tile_height}\">"
  echo " <tileset firstgid=\"${first_gid}\" name=\"${tileset_name}\" tilewidth=\"${tileset_tile_width}\" tileheight=\"${tileset_tile_height}\">"
  echo "  <image source=\"${image_source}\" width=\"${image_width}\" height=\"${image_height}\"/>"
  echo ' </tileset>'
  echo " <layer name=\"Tile Layer 1\" width=\"${map_width}\" height=\"${map_height}\">"
  echo '  <data>'
  while IFS= read -r gid; do
    echo "   <tile gid=\"${gid}\"/>"
  done < "$gid_file"
  echo '  </data>'
  echo ' </layer>'
  echo '</map>'
} > "$new_file"

mv "$new_file" "$input_tmx"

echo "Updated: $input_tmx"
echo "Backup:  $backup_file"
