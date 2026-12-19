# Mac 快捷键

点一下 Mac 菜单栏的 **⌘**，一屏查看 20 组中文快捷键。点任意一行看用法，按 Esc 收起。每天换一个练习，想检查自己记住了多少，可以点「自测」遮住按键。

[下载离线速查卡](https://github.com/EE-NW-2020/mac-keys-zh/raw/refs/heads/main/skills/mac-keys-zh/assets/MacKeys.html) · [下载 WorkBuddy 技能包](https://github.com/EE-NW-2020/mac-keys-zh/raw/refs/heads/main/mac-keys-zh.zip)

![中文速查卡，展示应用与系统、文字编辑、浏览网页、文件与截屏四组快捷键](preview.png)

## Codex 安装

在 **Mac 本机的 Codex** 中复制并发送下面这一句。根据客户端提示确认安装与运行权限。

```text
请用 $skill-installer 安装 https://github.com/EE-NW-2020/mac-keys-zh/tree/main/skills/mac-keys-zh 然后查看该技能的 SKILL.md 和安装脚本，在本机安装并打开「Mac 快捷键」。如果没有 Swift 编译工具，请直接打开技能里的离线 HTML。
```

若安装后当前对话尚未识别新技能，可以重启 Codex，然后发送「用 $mac-keys-zh 打开速查卡」。

## 腾讯 WorkBuddy

1. 下载 [mac-keys-zh.zip](https://github.com/EE-NW-2020/mac-keys-zh/raw/refs/heads/main/mac-keys-zh.zip)，保持压缩包格式。请使用这个技能包，仓库整体的 ZIP 还包含其他文件。
2. 在 Mac 桌面端打开「技能」→「添加技能」→「上传技能」，选中这个 ZIP。
3. 导入后发送「请用 mac-keys-zh 在我的 Mac 上安装并打开快捷键速查卡」。

## 只想先用一下

下载 [MacKeys.html](https://github.com/EE-NW-2020/mac-keys-zh/raw/refs/heads/main/skills/mac-keys-zh/assets/MacKeys.html) 后双击。浏览器版也有用法提示、今日一练、自测和深浅色主题。它是独立的离线文件，保存在桌面就能随时用。

## 本地安装与移除

原生菜单栏版需要 macOS 14 或以上、Swift 编译器和 macOS 14 或以上 SDK，可使用近期的 Xcode 或 Command Line Tools。安装时在本机编译，支持 Apple 芯片和 Intel 目标。下载本仓库后，也可以在仓库根目录执行：

```sh
/bin/bash skills/mac-keys-zh/scripts/install.sh
```

- 应用安装到 `~/Applications/Mac 快捷键.app`，桌面替身可用 `--no-desktop` 跳过。安装脚本保留同名文件，不需要管理员权限。
- 「···」菜单可退出或选择登录时启动，默认关闭。安装后的应用可离线使用，不会记录全局按键或改动系统键位。
- 退出应用后，可将个人「应用程序」里的应用和桌面替身移到废纸篓。技能可在对应客户端单独移除。
- 原生版快捷键内容在 [Shortcuts.swift](skills/mac-keys-zh/src/Shortcuts.swift)，离线版自带一份数据。实际组合会受输入法、键盘布局、软件和个人设置影响。

## 参考

[Apple 键盘快捷键](https://support.apple.com/zh-cn/102650) · [Mac 截屏](https://support.apple.com/zh-cn/102646) · [Safari](https://support.apple.com/zh-cn/guide/safari/cpsh003/mac) · [Chrome](https://support.google.com/chrome/answer/157179?hl=zh-Hans) · [Codex 技能安装](https://github.com/openai/skills) · [WorkBuddy 技能说明](https://www.codebuddy.cn/docs/workbuddy/From-Beginner-to-Expert-Guide/Function-Description/Skills-Market)
