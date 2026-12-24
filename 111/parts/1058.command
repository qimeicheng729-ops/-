#!/bin/bash
set -euo pipefail
umask 077
export LC_ALL=C
name='星穹铁道嘉年华尺寸延展 (1).psb'
hash=2432300b43a42515240976381e92d6e8178aa55223390a42f2ed3b080614df22
dest="${1:-$HOME/Downloads}"
mkdir -p "$dest"
cd "$dest"
if [[ -e "$name" || -L "$name" ]]; then echo "已有同名文件，请选择其他下载目录。"; exit 1; fi
d=".111-parts-1058"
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
fetch file-1058.psb.part01 3ac614879f863d20e03b6b33141d2bec84d20488a15542dfdf75b59dfe445f5f
fetch file-1058.psb.part02 4329c9a841cfef2a4a8d8b1efd2976f57e43b820ddd1460347295e316655c847
fetch file-1058.psb.part03 e2aaa5eeb38979bc0f42f75306a90aeb93bd585906be535db8faf6df65074c38
fetch file-1058.psb.part04 4f8e6a0269f00d4fb2d153285f9165f0a5647ed0e6719adae84b1591847d340f
fetch file-1058.psb.part05 06b26773f0d9449f49e4ce28b56c7b7daee950a2d5fa4131ac5bd6468c428429
fetch file-1058.psb.part06 6caa3a0b3343b4300378fc5a04bbe2efa3d7206c62e4706fc271ec8941fbf784
fetch file-1058.psb.part07 dd7aa953934b2ff41d86317bb158a93b417fe7acc2867d4fbee6b99287fc0fd4
fetch file-1058.psb.part08 a6f5d7c50cf6fdfbea06c1a889ab103c16499fb094a4123c3dec544678ddc61d
fetch file-1058.psb.part09 79a65237f5446f0ed2bcdadd4d5daea9df7e2959409435f0cb3fe444edfc70eb
fetch file-1058.psb.part10 2f94f222fb0a79cce56c7147f12b0e6f8d636cdd4eb42214228843d4477dcf83
echo "正在合并 $name"
tmp=$(mktemp merged.XXXXXXXX)
cat "${files[@]}" > "$tmp"
if [[ "$(sha "$tmp")" != "$hash" ]]; then echo "合并校验失败。已保留分卷。"; exit 1; fi
mv -n "$tmp" "../$name"
[[ ! -e "$tmp" ]] || exit 1
echo "已完成校验，文件保存在 $(dirname "$PWD")/$name"
echo "分卷保存在 $PWD，确认文件可打开后可自行清理。"
