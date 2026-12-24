#!/bin/bash
set -euo pipefail
umask 077
export LC_ALL=C
name='商务物料总文件.sketch'
hash=6e41ab732351bbaeb5ef884b345e66dd19e571c6a0733c99fe9825c7d19c4790
dest="${1:-$HOME/Downloads}"
mkdir -p "$dest"
cd "$dest"
if [[ -e "$name" || -L "$name" ]]; then echo "已有同名文件，请选择其他下载目录。"; exit 1; fi
d=".111-parts-0911"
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
fetch file-0911.sketch.part01 f4b2e9b117a43b0f271449e2385d033a17163b5e1964b8192cb7e1664ce36a51
fetch file-0911.sketch.part02 eb29a4a29c38adc181ca60e10288f7edb202a8e7023f82f50bc3120a8c89fb00
fetch file-0911.sketch.part03 cd0bd6b60dd5a8db27c9949db8e6035ca795516a2a088a8e6b2c89547da5b64d
fetch file-0911.sketch.part04 2fb31e0f5fdce6d867ae223abcc543ec2baff36b829a4d579c1174851223890c
echo "正在合并 $name"
tmp=$(mktemp merged.XXXXXXXX)
cat "${files[@]}" > "$tmp"
if [[ "$(sha "$tmp")" != "$hash" ]]; then echo "合并校验失败。已保留分卷。"; exit 1; fi
mv -n "$tmp" "../$name"
[[ ! -e "$tmp" ]] || exit 1
echo "已完成校验，文件保存在 $(dirname "$PWD")/$name"
echo "分卷保存在 $PWD，确认文件可打开后可自行清理。"
