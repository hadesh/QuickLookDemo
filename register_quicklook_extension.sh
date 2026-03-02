#!/bin/bash
# 仅「登记」已安装在 /Applications 的 QuickLookDemo 的 Quick Look 扩展，不复制 app。
# 适用：app 已在 /Applications，但 pluginkit -m 里看不到 com.example.quicklookdemo 时。

set -e
APP_NAME="QuickLookDemo"
BUNDLE_ID_EXT="com.example.quicklookdemo.quicklookextension"
APPLICATIONS="/Applications"
APPEX_PATH="$APPLICATIONS/$APP_NAME.app/Contents/PlugIns/QuickLookExtension.appex"

if [[ ! -d "$APPEX_PATH" ]]; then
    echo "未找到: $APPEX_PATH"
    echo "请先将 QuickLookDemo.app 放到「应用程序」文件夹（例如从 Xcode Products 里拖过去），再运行此脚本。"
    exit 1
fi

echo "找到扩展: $APPEX_PATH"
echo "正在用 pluginkit -a 添加..."
pluginkit -a "$APPEX_PATH"
echo "已添加。正在启用..."
pluginkit -e use -i "$BUNDLE_ID_EXT"
echo "已启用。正在重置 Quick Look 缓存..."
qlmanage -r 2>/dev/null || true
qlmanage -r cache 2>/dev/null || true
echo ""
echo "验证: pluginkit -m -p com.apple.quicklook.preview | grep -i example"
pluginkit -m -p com.apple.quicklook.preview 2>/dev/null | grep -i example || true
echo "完成。请对 .json 文件按空格测试预览。"
