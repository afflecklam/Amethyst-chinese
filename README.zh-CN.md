# Amethyst 中文版（简体中文汉化）

基于上游开源项目 [ianyh/Amethyst](https://github.com/ianyh/Amethyst)（`0.25.0` / build `130`）维护的简体中文国际化版本，采用标准 macOS 本地化方案（`zh-Hans.lproj`），保留英文原文并跟随系统语言自动切换。

[English README](README.md) · [下载最新发布版](https://github.com/afflecklam/Amethyst-chinese/releases)

## 汉化内容

- **菜单栏与主界面**：顶部菜单栏项、版本信息、全局平铺开关、工具栏标签、布局列表动态菜单。
- **偏好设置面板**：通用、布局、浮动、鼠标、调试 5 个设置面板（`Base.lproj` + `zh-Hans.lproj/*.strings`）。
- **布局名称**：全部 18 种内置布局采用“中文为主 + 英文括注”方式，例如 `高栏 (Tall)`、`宽栏 (Wide)`、`二叉空间分割 (BSP)`。
- **快捷键说明**：全部快捷键操作及动态编号（如桌面空间、屏幕切换）完整汉化。
- **弹窗与屏幕提示（HUD）**：配置文件加载错误提示、`.amethyst` 冲突提醒、浮动应用添加弹窗、平铺状态与布局切换 HUD。

## 下载与安装

1. 前往 [Releases 页面](https://github.com/afflecklam/Amethyst-chinese/releases) 下载 `Amethyst-0.25.0-zh.1.zip`。
2. 解压后将 `Amethyst.app` 拖入「应用程序」文件夹。
3. 由于本版本使用本地 ad-hoc 签名（未经过 Apple Developer 公证），首次打开如提示“无法打开”或“已损坏”，在终端执行以下命令即可移除隔离属性：

   ```bash
   xattr -dr com.apple.quarantine /Applications/Amethyst.app
   ```

4. 启动后前往 **系统设置 → 隐私与安全性 → 辅助功能**，开启 **Amethyst** 开关即可生效。

## 常见问题

- **强制使用简体中文**：如果系统是英文环境但想强制以中文显示 Amethyst，可在终端执行：

  ```bash
  defaults write com.amethyst.Amethyst AppleLanguages -array zh-Hans
  ```

  （Amethyst 内置了 `swift-argument-parser`，请勿使用 `--args -AppleLanguages` 传参启动。）

- **刘海屏看不到菜单栏图标**：Amethyst 在已运行时再次双击应用图标（或聚焦搜索打开）即可直接弹出偏好设置窗口；也可以按住 `Command` 拖动菜单栏图标调整位置，或配合 Ice / Hidden Bar 使用。

- **常用快捷键（默认）**：
  - `Option + Shift + Space`：切换下一个布局
  - `Option + Shift + I`：显示当前布局提示
  - `Option + Shift + Z`：强制重新排列窗口
  - `Option + Shift + Control + T`：切换全局平铺开关
