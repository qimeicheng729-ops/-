#!/bin/bash
set -euo pipefail
umask 077
export LC_ALL=C
name='商务物料总文件 3.sketch.zip'
hash=bbe70d2c526d53a701c8ab4b32b18a12ce3c9dbbd89828889a1f89663c652516
dest="${1:-$HOME/Downloads}"
mkdir -p "$dest"
cd "$dest"
if [[ -e "$name" || -L "$name" ]]; then echo "已有同名文件，请选择其他下载目录。"; exit 1; fi
d=".111-parts-0190"
[[ ! -L "$d" ]] || exit 1
mkdir -p "$d"
cd "$d"
sha() { if command -v shasum >/dev/null; then shasum -a 256 "$1" | cut -d ' ' -f 1; else sha256sum "$1" | cut -d ' ' -f 1; fi; }
files=()
fetch() {
  local file="$1" expected="$2"
  [[ ! -L "$file" && ! -L "$file.partial" ]] || exit 1
  if [[ ! -f "$file" ]]; then
    echo "正在下载 $file"
    if ! curl -q --proto '=https' --proto-redir '=https' -fL --connect-timeout 30 --retry 4 -C - -o "$file.partial" "https://github.com/qimeicheng729-ops/-/releases/download/111/$file"; then
      if [[ ! -f "$file.partial" || "$(sha "$file.partial")" != "$expected" ]]; then
        echo '下载中断，请稍后重新运行。'; exit 1
      fi
    fi
    mv "$file.partial" "$file"
  fi
  if [[ "$(sha "$file")" != "$expected" ]]; then echo "$file 校验失败，请移走这一分卷再试。"; exit 1; fi
  files+=("$file")
}
fetch file-0190.zip.part01 506f703d988b84fce065765b910a3092a766ce5d2c2c5875e41425ebfeb56ba9
fetch file-0190.zip.part02 f714748de5c2bb0d88024e4afdc1cecde70ca66544cf844f57407d17cca273e0
fetch file-0190.zip.part03 44f809ac991111a6150d54433c1484ba9d2efdf9bcf440b4bd9b42b601d1a53d
fetch file-0190.zip.part04 e0df82401c00b59b7540f9f99a48557b6d96353a25b232cd1dad41be318b0561
echo "正在合并 $name"
tmp=$(mktemp merged.XXXXXXXX)
cat "${files[@]}" > "$tmp"
if [[ "$(sha "$tmp")" != "$hash" ]]; then echo "合并校验失败。已保留分卷。"; exit 1; fi
mv -n "$tmp" "../$name"
[[ ! -e "$tmp" ]] || exit 1
echo "已完成校验，文件保存在 $(dirname "$PWD")/$name"
echo "分卷保存在 $PWD，确认文件可打开后可自行清理。"
