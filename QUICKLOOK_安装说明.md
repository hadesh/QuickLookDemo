# Quick Look 扩展：如何让 JSON 预览生效

预览是纯文本、Console 里没有 `preparePreviewOfFile called for`，说明 **系统根本没有加载本工程的 Quick Look 扩展**。  
若 **系统设置 → 扩展 → Quick Look** 里已开启，但 **`pluginkit -m | grep quick` 没有 quicklookdemo**，说明系统从未把本扩展登记进插件列表，需要**用 `pluginkit -a` 手动添加**扩展后再启用。

## 方法一：用脚本安装（推荐）

1. 在 Xcode 里对 **QuickLookDemo** 执行 **Product → Build**（⌘B）。
2. 在终端执行（会要求输入管理员密码）：
   ```bash
   cd /path/to/QuickLookDemo
   chmod +x install_quicklook_extension.sh
   ./install_quicklook_extension.sh
   ```
   脚本会：复制 app 到 /Applications、**用 pluginkit -a 添加扩展**、启用扩展、清 Quick Look 缓存。
3. 用 Finder 选中任意 `.json` 文件，按 **空格**，应出现绿色标题「QuickLookDemo Extension Active - JSON Preview」。

若脚本未找到构建产物，可手动指定 app 路径：
```bash
./install_quicklook_extension.sh ~/Library/Developer/Xcode/DerivedData/QuickLookDemo-xxxx/Build/Products/Debug/QuickLookDemo.app
```

## 方法二：App 已在「应用程序」时只做登记

若 **QuickLookDemo.app 已经在 /Applications**，但 `pluginkit -m` 里仍没有本扩展，只需执行（**无需 sudo**）：

```bash
cd /path/to/QuickLookDemo
chmod +x register_quicklook_extension.sh
./register_quicklook_extension.sh
```

该脚本会：`pluginkit -a` 添加扩展 → `pluginkit -e use` 启用 → 清 Quick Look 缓存。执行后再运行 `pluginkit -m -p com.apple.quicklook.preview | grep -i example` 应能看到 `com.example.quicklookdemo.quicklookextension`。

## 方法三：完全手动

1. **构建**：Xcode 中 ⌘B 编译。
2. **安装**：在 Xcode 左侧 **Products** 里右键 **QuickLookDemo.app** → **Show in Finder**，把 `QuickLookDemo.app` **拖到「应用程序」**。
3. **手动登记扩展**（关键，否则系统设置里可能根本没有本扩展项）：
   ```bash
   pluginkit -a /Applications/QuickLookDemo.app/Contents/PlugIns/QuickLookExtension.appex
   pluginkit -e use -i com.example.quicklookdemo.quicklookextension
   qlmanage -r && qlmanage -r cache
   ```
4. **系统设置**：**系统设置 → 通用 → 登录项与扩展 → 扩展 → Quick Look**，确认 **QuickLookDemo** 相关项已打开。
5. **测试**：在 Finder 里选一个 `.json` 文件，按空格，应看到本扩展的预览（绿色标签）。

## 如何确认扩展已被加载

- **Console.app**：筛选「QuickLookDemo」或「preparePreviewOfFile」，对 JSON 按空格后应出现对应日志。
- **扩展列表**：终端执行  
  `pluginkit -m | grep -i quick`  
  列表中应出现 `com.example.quicklookdemo.quicklookextension`（安装并启用后可能需等几秒或重启 Finder）。
