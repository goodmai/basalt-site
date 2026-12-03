#!/bin/sh
set -eu
src="${1:-$HOME/projects/mlx/docs/monograph}"
out="$(cd "$(dirname "$0")/.." && pwd)/monograph"
pandoc_bin="/opt/homebrew/bin/pandoc"
[ -x "$pandoc_bin" ] || pandoc_bin="pandoc"

mkdir -p "$out/images" "$out/finetune"
cp "$src"/images/*.png "$out/images/"
blob="https://github.com/goodmai/basalt/blob/main"

nav_ft="$(mktemp)"
trap 'rm -f "$nav_ft"' EXIT
cat > "$nav_ft" <<'HTML'
<p class="monograph-langs"><a href="../../">← basalt</a> · <a href="../">Monograph I</a> · <a href="ru.html">Русский</a> · <a href="en.html">English</a> · <a href="fr.html">Français</a> · <a href="es.html">Español</a> · <a href="zh.html">中文</a> · <a href="ar.html">العربية</a></p>
HTML

for lang in ru en fr es zh ar; do
  dir=ltr; [ "$lang" = ar ] && dir=rtl

  title1=$(head -1 "$src/evo.$lang.md" | sed 's/^# //; s/\*//g')
  perl -pe "s{\]\(evo\.(ru|en|fr|es|zh|ar)\.md\)}{](\1.html)}g; s{\]\(\.\./\.\./}{]($blob/}g; s{\]\(\.\./}{]($blob/docs/}g" "$src/evo.$lang.md" |
    sed '1d' |
    "$pandoc_bin" -f gfm -t html5 -s --toc --toc-depth=2 \
      --metadata title="$title1" --metadata lang="$lang" -V dir="$dir" \
      --css monograph.css -o "$out/$lang.html"

  title2=$(head -1 "$src/finetune.$lang.md" | sed 's/^# //; s/\*//g')
  perl -pe "s{\]\(finetune\.(ru|en|fr|es|zh|ar)\.md\)}{](\1.html)}g; s{\]\(evo\.(ru|en|fr|es|zh|ar)\.md\)}{](../\1.html)}g; s{\]\(\.\./\.\./}{]($blob/}g; s{\]\(\.\./}{]($blob/docs/}g" "$src/finetune.$lang.md" |
    sed '1d' |
    "$pandoc_bin" -f gfm -t html5 -s --toc --toc-depth=2 --mathml \
      --metadata title="$title2" --metadata lang="$lang" -V dir="$dir" \
      --css ../monograph.css -B "$nav_ft" -o "$out/finetune/$lang.html"
done
echo "built $out"
