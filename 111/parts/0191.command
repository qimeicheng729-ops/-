#!/bin/bash
set -euo pipefail
umask 077
export LC_ALL=C
name='商务物料总文件.sketch'
hash=5761bd9cb67515e2c0cb3b36304ff7ebc53e83003cdb07d0d1ec056dcc274531
dest="${1:-$HOME/Downloads}"
mkdir -p "$dest"
cd "$dest"
if [[ -e "$name" || -L "$name" ]]; then echo "已有同名文件，请选择其他下载目录。"; exit 1; fi
d=".111-parts-0191"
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
fetch file-0191.sketch.part01 2509a102e438e548d60fd9bd437f4f053d9d2dc221ca8f236b9faf3764520788
fetch file-0191.sketch.part02 af417cd98e402dbbbf813a51adfe6c5f13b1a46b9dd4f559f6bd37b108e81500
fetch file-0191.sketch.part03 9e417473e92139d3356996876d359fdfa3cf3e3fb16145a08f5528584f4bf216
fetch file-0191.sketch.part04 ee7837252333d2225ee3e0d75ab36877904ff44fdfda0ffafad1c294672dfc49
echo "正在合并 $name"
tmp=$(mktemp merged.XXXXXXXX)
cat "${files[@]}" > "$tmp"
if [[ "$(sha "$tmp")" != "$hash" ]]; then echo "合并校验失败。已保留分卷。"; exit 1; fi
mv -n "$tmp" "../$name"
[[ ! -e "$tmp" ]] || exit 1
echo "已完成校验，文件保存在 $(dirname "$PWD")/$name"
echo "分卷保存在 $PWD，确认文件可打开后可自行清理。"
