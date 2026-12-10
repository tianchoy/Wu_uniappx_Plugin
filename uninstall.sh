#!/usr/bin/env bash
# Wu / uni-app x 插件卸载脚本（macOS）
set -euo pipefail

PLUGIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WU_EXT_DIR="${WU_EXTENSIONS_DIR:-$HOME/Library/Application Support/Wu/extensions/installed}"
DEST="$WU_EXT_DIR/uniappx"

if [ "${1:-}" = "--no-settings" ] || [ "${WU_NO_SETTINGS:-}" = "1" ]; then
  echo "已跳过 settings.json 还原。"
elif [ -f "$PLUGIN_DIR/tools/patch_settings.py" ]; then
  python3 "$PLUGIN_DIR/tools/patch_settings.py" uninstall
fi

if [ -L "$DEST" ]; then
  rm "$DEST"
  echo "已移除旧版扩展软链: $DEST"
elif [ -d "$DEST" ]; then
  # 若从安装目录内部执行卸载，先切出去再删
  HERE="$(pwd -P)"
  TARGET_REAL="$(cd "$DEST" && pwd -P)"
  if [ "$HERE" = "$TARGET_REAL" ] || [[ "$HERE" == "$TARGET_REAL"/* ]]; then
    cd "$HOME"
  fi
  rm -rf "$DEST"
  echo "已移除扩展目录: $DEST"
else
  echo "未找到已安装的扩展，跳过。"
fi

echo "卸载完成，重启 Wu 后生效。"
