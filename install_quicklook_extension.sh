#!/bin/bash
# 安装并启用 QuickLookDemo 的 Quick Look 扩展，使 Finder 按空格预览 JSON 时使用本扩展。
# 使用前请先在 Xcode 中 Build (⌘B)，然后运行此脚本。

set -e
APP_NAME="QuickLookDemo"
BUNDLE_ID_EXT="com.example.quicklookdemo.quicklookextension"
APPLICATIONS="/Applications"

# 1) 查找已构建的 app
if [[ -n "$1" ]]; then
    APP_PATH="$1"
else
    DERIVED="$HOME/Library/Developer/Xcode/DerivedData"
    # 匹配 QuickLookDemo- 开头的构建目录
    BUILD_DIR=$(find "$DERIVED" -maxdepth 1 -type d -name "QuickLookDemo-*" 2>/dev/null | head -1)
    if [[ -z "$BUILD_DIR" ]]; then
        echo "未找到 DerivedData 中的 QuickLookDemo 构建。"
        echo "请先在 Xcode 中执行 Build (⌘B)，或手动指定 app 路径："
        echo "  $0 /path/to/QuickLookDemo.app"
        exit 1
    fi
    APP_PATH="$BUILD_DIR/Build/Products/Debug/$APP_NAME.app"
fi

if [[ ! -d "$APP_PATH" ]]; then
    echo "找不到应用: $APP_PATH"
    exit 1
fi

echo "找到应用: $APP_PATH"
echo "将安装到 $APPLICATIONS 并启用 Quick Look 扩展..."
echo ""

# 2) 复制到 /Applications（系统只有从这里或已打开过的 app 才会注册扩展）
sudo cp -R "$APP_PATH" "$APPLICATIONS/$APP_NAME.app"
echo "已复制到 $APPLICATIONS/$APP_NAME.app"

# 3) 让 Launch Services 登记该 app
/System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/LaunchServices.framework/Versions/A/Support/lsregister -f "$APPLICATIONS/$APP_NAME.app" 2>/dev/null || true
echo "已刷新 Launch Services 登记。"

# 4) 用 pluginkit -a 显式添加扩展（否则系统可能不会发现 .appex）
APPEX_PATH="$APPLICATIONS/$APP_NAME.app/Contents/PlugIns/QuickLookExtension.appex"
if [[ -d "$APPEX_PATH" ]]; then
    pluginkit -a "$APPEX_PATH" 2>/dev/null && echo "已用 pluginkit -a 添加扩展。" || echo "pluginkit -a 未执行或失败，继续尝试启用。"
else
    echo "未找到扩展: $APPEX_PATH"
fi
sleep 2

# 5) 启用扩展
if pluginkit -e use -i "$BUNDLE_ID_EXT" 2>/dev/null; then
    echo "已通过 pluginkit 启用扩展: $BUNDLE_ID_EXT"
else
    echo "若仍无法启用，请在「系统设置 → 通用 → 登录项与扩展 → 扩展 → Quick Look」中打开「QuickLookDemo」相关项。"
fi

# 6) 重置 Quick Look 缓存
qlmanage -r 2>/dev/null || true
qlmanage -r cache 2>/dev/null || true
echo "已重置 Quick Look 缓存。"

echo ""
echo "完成。请用 Finder 选中一个 .json 文件并按空格，应能看到绿色标题「QuickLookDemo Extension Active - JSON Preview」。"
