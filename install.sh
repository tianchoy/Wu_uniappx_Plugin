#!/usr/bin/env bash
# Wu / uni-app x 插件安装脚本（macOS）
# 把插件复制为 Wu 数据目录中的实体目录，安装后与源码目录完全解耦。
set -euo pipefail

PLUGIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WU_EXT_DIR="${WU_EXTENSIONS_DIR:-$HOME/Library/Application Support/Wu/extensions/installed}"
DEST="$WU_EXT_DIR/uniappx"

echo "插件目录: $PLUGIN_DIR"

if [ ! -f "$PLUGIN_DIR/extension.toml" ]; then
  echo "错误：未找到 extension.toml，请确认仓库已完整克隆。" >&2
  exit 1
fi

if [ -z "${WU_EXTENSIONS_DIR:-}" ] && [ ! -d "$HOME/Library/Application Support/Wu" ]; then
  echo "错误：未找到 Wu 数据目录，请先启动一次 Wu 再安装。" >&2
  exit 1
fi

mkdir -p "$WU_EXT_DIR"

# 老版本是软链，先移除；实体目录则原地更新
if [ -L "$DEST" ]; then
  rm "$DEST"
  echo "已移除旧版软链: $DEST"
fi

# 防止把目标目录自身作为复制源
SRC_REAL="$(cd "$PLUGIN_DIR" && pwd -P)"
DEST_REAL="$(cd "$WU_EXT_DIR" && pwd -P)/uniappx"
if [ "$SRC_REAL" = "$DEST_REAL" ]; then
  echo "源码已在安装目录，无需复制。"
else
  if command -v rsync >/dev/null 2>&1; then
    rsync -a --delete --exclude='.git' "$PLUGIN_DIR/" "$DEST/"
  else
    rm -rf "$DEST"
    cp -a "$PLUGIN_DIR" "$DEST"
    rm -rf "$DEST/.git"
  fi
  echo "已安装插件到: $DEST"
fi

if [ "${1:-}" = "--no-settings" ] || [ "${WU_NO_SETTINGS:-}" = "1" ]; then
  echo "已跳过 settings.json；.uts 高亮需按 README 手动配置。"
else
  python3 "$PLUGIN_DIR/tools/patch_settings.py" install
fi

echo ""
echo "安装完成。若 .uvue 仍无高亮，请完全退出 Wu（Cmd+Q）后重新打开。"
