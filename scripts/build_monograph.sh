#!/bin/sh
set -eu
src="${1:-$HOME/projects/mlx/docs/monograph}"
out="$(cd "$(dirname "$0")/.." && pwd)/monograph"
pandoc_bin="/opt/homebrew/bin/pandoc"
[ -x "$pandoc_bin" ] || pandoc_bin="pandoc"

mkdir -p "$out/images" "$out/finetune" "$out/additive"
cp "$src"/images/*.png "$out/images/"
blob="https://github.com/goodmai/basalt/blob/main"

nav_evo="$(mktemp)"
nav_ft="$(mktemp)"
nav_add="$(mktemp)"
trap 'rm -f "$nav_evo" "$nav_ft" "$nav_add"' EXIT

cat > "$nav_evo" <<'HTML'
<p class="monograph-langs"><a href="../">← basalt</a> · <a href="./">Monograph I</a> · <a href="finetune/">Monograph II</a> · <a href="additive/">Monograph III</a> · <a href="ru.html">Русский</a> · <a href="en.html">English</a> · <a href="fr.html">Français</a> · <a href="es.html">Español</a> · <a href="zh.html">中文</a> · <a href="ar.html">العربية</a> · <a href="ja.html">日本語</a> · <a href="id.html">Bahasa Indonesia</a> · <a href="sw.html">Kiswahili</a></p>
HTML

cat > "$nav_ft" <<'HTML'
<p class="monograph-langs"><a href="../../">← basalt</a> · <a href="../">Monograph I</a> · <a href="./">Monograph II</a> · <a href="../additive/">Monograph III</a> · <a href="ru.html">Русский</a> · <a href="en.html">English</a> · <a href="fr.html">Français</a> · <a href="es.html">Español</a> · <a href="zh.html">中文</a> · <a href="ar.html">العربية</a> · <a href="ja.html">日本語</a> · <a href="id.html">Bahasa Indonesia</a> · <a href="sw.html">Kiswahili</a></p>
HTML

cat > "$nav_add" <<'HTML'
<p class="monograph-langs"><a href="../../">← basalt</a> · <a href="../">Monograph I</a> · <a href="../finetune/">Monograph II</a> · <a href="./">Monograph III</a> · <a href="ru.html">Русский</a> · <a href="en.html">English</a> · <a href="fr.html">Français</a> · <a href="es.html">Español</a> · <a href="zh.html">中文</a> · <a href="ar.html">العربية</a> · <a href="ja.html">日本語</a> · <a href="id.html">Bahasa Indonesia</a> · <a href="sw.html">Kiswahili</a></p>
HTML

for lang in ru en fr es zh ar ja id sw; do
  dir=ltr; [ "$lang" = ar ] && dir=rtl

  title1=$(head -1 "$src/evo.$lang.md" | sed 's/^# //; s/\*//g')
  perl -pe "s{\]\(evo\.(ru|en|fr|es|zh|ar|ja|id|sw)\.md\)}{](\1.html)}g; s{\]\(finetune\.(ru|en|fr|es|zh|ar|ja|id|sw)\.md\)}{](finetune/\1.html)}g; s{\]\(additive\.(ru|en|fr|es|zh|ar|ja|id|sw)\.md\)}{](additive/\1.html)}g; s{\]\(\.\./\.\./}{]($blob/}g; s{\]\(\.\./}{]($blob/docs/}g" "$src/evo.$lang.md" |
    sed '1d' |
    "$pandoc_bin" -f gfm -t html5 -s --toc --toc-depth=2 \
      --metadata title="$title1" --metadata lang="$lang" -V dir="$dir" \
      --css monograph.css -B "$nav_evo" -o "$out/$lang.html"

  title2=$(head -1 "$src/finetune.$lang.md" | sed 's/^# //; s/\*//g')
  perl -pe "s{\]\(finetune\.(ru|en|fr|es|zh|ar|ja|id|sw)\.md\)}{](\1.html)}g; s{\]\(evo\.(ru|en|fr|es|zh|ar|ja|id|sw)\.md\)}{](../\1.html)}g; s{\]\(additive\.(ru|en|fr|es|zh|ar|ja|id|sw)\.md\)}{](../additive/\1.html)}g; s{\]\(\.\./\.\./}{]($blob/}g; s{\]\(\.\./}{]($blob/docs/}g" "$src/finetune.$lang.md" |
    sed '1d' |
    "$pandoc_bin" -f gfm -t html5 -s --toc --toc-depth=2 --mathml \
      --metadata title="$title2" --metadata lang="$lang" -V dir="$dir" \
      --css ../monograph.css -B "$nav_ft" -o "$out/finetune/$lang.html"

  title3=$(head -1 "$src/additive.$lang.md" | sed 's/^# //; s/\*//g')
  perl -pe "s{\]\(additive\.(ru|en|fr|es|zh|ar|ja|id|sw)\.md\)}{](\1.html)}g; s{\]\(evo\.(ru|en|fr|es|zh|ar|ja|id|sw)\.md\)}{](../\1.html)}g; s{\]\(finetune\.(ru|en|fr|es|zh|ar|ja|id|sw)\.md\)}{](../finetune/\1.html)}g; s{\]\(\.\./\.\./}{]($blob/}g; s{\]\(\.\./}{]($blob/docs/}g" "$src/additive.$lang.md" |
    sed '1d' |
    "$pandoc_bin" -f gfm -t html5 -s --toc --toc-depth=2 --mathml \
      --metadata title="$title3" --metadata lang="$lang" -V dir="$dir" \
      --css ../monograph.css -B "$nav_add" -o "$out/additive/$lang.html"
done
echo "built $out"
