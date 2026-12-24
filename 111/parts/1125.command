#!/bin/bash
set -euo pipefail
umask 077
export LC_ALL=C
name=EUV_Keyart_Paintover_FINAL-001.psb
hash=8195a34701ef074a9a5a877ec3e3db569261f45fa49926381e5a1a22b7b92cc5
dest="${1:-$HOME/Downloads}"
mkdir -p "$dest"
cd "$dest"
if [[ -e "$name" || -L "$name" ]]; then echo "已有同名文件，请选择其他下载目录。"; exit 1; fi
d=".111-parts-1125"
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
fetch file-1125.psb.part01 83f3d84fcdae0b681c28ea077973c110c442fcf8e2e7f564e7fbd9bd0eaf07e3
fetch file-1125.psb.part02 179bc4e8a475c51559faa8f0d56ea8cf2ef539799f8f37e67138c5ab9014349a
fetch file-1125.psb.part03 a13c47cd70dff41c93b3da6c635274f467075ee527058abf58c58dd00bea6767
fetch file-1125.psb.part04 517e1197044df2a060949bfa12b1166de8bdb972dc2f11a7fa094f6dd6bba2c1
echo "正在合并 $name"
tmp=$(mktemp merged.XXXXXXXX)
cat "${files[@]}" > "$tmp"
if [[ "$(sha "$tmp")" != "$hash" ]]; then echo "合并校验失败。已保留分卷。"; exit 1; fi
mv -n "$tmp" "../$name"
[[ ! -e "$tmp" ]] || exit 1
echo "已完成校验，文件保存在 $(dirname "$PWD")/$name"
echo "分卷保存在 $PWD，确认文件可打开后可自行清理。"
