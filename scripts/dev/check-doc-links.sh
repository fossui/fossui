#!/usr/bin/env sh
# Resolve every fossui.org and play.fossui.org link in the dartdoc under lib/
# against local checkouts of the doc site and the playground, and fail on any
# that would 404. Published dartdoc is frozen, so a broken link has to be caught
# before release.
set -eu

usage() {
  cat <<'EOF'
Usage: scripts/dev/check-doc-links.sh <site-dir> <playground-dir>

Collects every https://fossui.org/... and https://play.fossui.org/... URL in
lib/**/*.dart and checks each against the local checkouts:

  fossui.org/docs/<path>      <site-dir>/content/docs/<path>.mdx or
                              <site-dir>/content/docs/<path>/index.mdx
  fossui.org/<path>           <site-dir>/public/<path>
  play.fossui.org/...?path=X  a use-case route X in
                              <playground-dir>/lib/main.directories.g.dart

Regenerate the playground routes first (build_runner) so new use cases count.
Prints each unresolved URL and exits 1 if there are any.

Options:
  -h, --help   Show this help.

Example:
  scripts/dev/check-doc-links.sh ../site ../playground
EOF
}

case "${1:-}" in
  -h | --help) usage; exit 0 ;;
esac
[ $# -eq 2 ] || { usage >&2; exit 2; }

# Absolute before the cd below, so relative arguments still resolve.
site=$(cd "$1" && pwd)
playground=$(cd "$2" && pwd)
routes_file="$playground/lib/main.directories.g.dart"
[ -d "$site/public" ] || { echo "No public/ under $site" >&2; exit 2; }
[ -f "$routes_file" ] || { echo "No $routes_file" >&2; exit 2; }

cd "$(dirname "$0")/../.."

# Widgetbook builds a route from the node names on the way down, joined by
# slashes, lowercased, spaces as hyphens. The generated tree is formatted, so a
# node's depth is the indent of its constructor line.
routes=$(awk '
  /_widgetbook\.Widgetbook(Folder|Component|UseCase)\(/ {
    match($0, /^ */); indent = RLENGTH
    leaf = ($0 ~ /WidgetbookUseCase\(/)
  }
  /name: '\''/ && indent != "" {
    name = $0
    sub(/.*name: '\''/, "", name); sub(/'\''.*/, "", name)
    while (depth > 0 && indents[depth] >= indent) depth--
    depth++; indents[depth] = indent; names[depth] = name
    if (leaf) {
      path = names[1]
      for (i = 2; i <= depth; i++) path = path "/" names[i]
      gsub(/ /, "-", path)
      print tolower(path)
    }
    indent = ""
  }
' "$routes_file")

urls=$(grep -rhoE "https://(play\.)?fossui\.org[^][:space:]()<>\"'\`]*" \
  --include='*.dart' lib | sed 's/[.,;:]*$//' | sort -u)

missing=0
for url in $urls; do
  case "$url" in
    https://play.fossui.org*'path='*)
      route=${url#*path=}
      printf '%s\n' "$routes" | grep -qxF "$route" && continue
      ;;
    https://play.fossui.org*) continue ;;
    https://fossui.org/docs/*)
      doc=${url#https://fossui.org/docs/}
      doc=${doc%/}
      [ -f "$site/content/docs/$doc.mdx" ] && continue
      [ -f "$site/content/docs/$doc/index.mdx" ] && continue
      ;;
    https://fossui.org | https://fossui.org/) continue ;;
    https://fossui.org/*)
      [ -f "$site/public/${url#https://fossui.org/}" ] && continue
      ;;
  esac
  echo "unresolved: $url"
  missing=$((missing + 1))
done

count=$(printf '%s\n' "$urls" | grep -c . || true)
if [ "$missing" -gt 0 ]; then
  echo "$missing of $count doc links unresolved." >&2
  exit 1
fi
echo "All $count doc links resolve."
