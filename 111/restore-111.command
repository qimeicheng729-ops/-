#!/bin/bash
# macOS / Linux • GitHub Release 111
set -euo pipefail
umask 077
export LC_ALL=C
base='https://github.com/qimeicheng729-ops/-/releases/download/111'
manifest_hash='08128410cbae8d22822f15c36933516475a306c59bdf72994513c4636a68fe32'
archive_bytes=83396309665
raw_bytes=119453291342
count=161
mode=all
case "${1:-}" in
  --download-only) mode=download; shift ;;
  --restore-only) mode=restore; shift ;;
  -h|--help) echo "bash restore-111.command [--download-only | --restore-only] [工作目录]"; exit 0 ;;
esac
fail() { echo "错误：$*" >&2; exit 1; }
[[ $# -le 1 && "${1:-}" != -* ]] || fail "请运行 bash restore-111.command --help"
root="${1:-$HOME/Downloads/111-restore}"
mkdir -p "$root"
cd "$root"
root="$PWD"
echo "工作目录：$root"
[[ "$mode" == download || ( ! -e 111 && ! -L 111 ) ]] || fail "已存在 111，请使用其他工作目录，避免覆盖。"
[[ ! -L parts ]] || fail "请使用普通目录存放分卷。"
mkdir -p parts
cd parts
if command -v shasum >/dev/null; then
  digest() { shasum -a 256 "$1" | awk '{print $1}'; }
else
  digest() { sha256sum "$1" | awk '{print $1}'; }
fi
get_file() {
  local name="$1" expected="$2" i
  [[ ! -L "$name" && ! -L "$name.partial" ]] || fail "检测到符号链接：$name"
  if [[ -f "$name" ]]; then
    [[ "$(digest "$name")" == "$expected" ]] && return 0
    fail "$name 校验失败，请先移走该文件再重试。"
  fi
  [[ "$mode" != restore ]] || fail "缺少 $name，请先下载。"
  for i in 1 2 3 4 5; do
    if curl -q -fLsS --proto '=https' --proto-redir '=https' --connect-timeout 30 \
        --speed-limit 1024 --speed-time 120 -C - -o "$name.partial" "$base/$name"; then
      if [[ "$(digest "$name.partial")" == "$expected" ]]; then
        mv "$name.partial" "$name"
        return 0
      fi
      : > "$name.partial"
    else
      rc=$?
      if [[ -f "$name.partial" && "$(digest "$name.partial")" == "$expected" ]]; then
        mv "$name.partial" "$name"
        return 0
      fi
      if [[ "$rc" == 33 || "$rc" == 22 ]]; then : > "$name.partial"; fi
    fi
    echo "$name 下载中断，重试 $i/5" >&2
    sleep $((i * 3))
  done
  fail "未能下载 $name，请检查网络后重新运行。已校验的分卷会保留。"
}
get_file SHA256SUMS "$manifest_hash"
files=()
while read -r hash name; do
  printf -v next '111.tar.gz.part%04d' "$((${#files[@]}+1))"
  [[ "$name" == "$next" ]] || fail "分卷顺序错误。"
  files+=("$name")
done < SHA256SUMS
[[ "${#files[@]}" == "$count" ]] || fail "分卷数量错误。"
free_kib=$(df -Pk . | awk 'END{print $4}')
needed=0
if [[ "$mode" != restore ]]; then
  have=0
  for name in "${files[@]}"; do
    if [[ -f "$name" ]]; then have=$((have + $(wc -c < "$name"))); fi
  done
  needed=$((archive_bytes - have))
fi
if [[ "$mode" != download ]]; then needed=$((needed+raw_bytes)); fi
if ((free_kib*1024 < needed+1073741824)); then
  fail "空间不足。请选用可用空间至少 $((needed/1073741824 + 2)) GiB 的磁盘。"
fi
i=0
while read -r hash name; do
  i=$((i+1))
  echo "[$i/$count] $name"
  get_file "$name" "$hash"
done < SHA256SUMS
echo "全部分卷已通过 SHA-256 校验。"
if [[ "$mode" == download ]]; then exit 0; fi
tmp=$(mktemp -d "$root/.extract-111.XXXXXXXX")
echo "正在解压至 $tmp"
cat "${files[@]}" | tar -xzf - -C "$tmp"
[[ -d "$tmp/111" && ! -e "$root/111" && ! -L "$root/111" ]] || fail "请检查临时目录 $tmp"
mv -n "$tmp/111" "$root/111"
rmdir "$tmp"
echo "还原完成：$root/111"
