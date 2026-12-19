#!/bin/bash
# Build locally. No network requests, package manager or administrator required.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
base="$HOME/Applications"
desktop="$HOME/Desktop"
start=1
link=1
test_mode=0
while [ "$#" -gt 0 ]; do
    case "$1" in
        --no-desktop) link=0 ;;
        --no-open) start=0 ;;
        --test-dir)
            test_mode=1
            start=0
            dest="${2:?Please provide a test directory}"
            base="$dest/Applications"
            desktop="$dest/Desktop"
            shift ;;
        *) printf '未知参数 %s\n' "$1" >&2; exit 2 ;;
    esac
    shift
done
app="$base/Mac 快捷键.app"
alias_path="$desktop/Mac 快捷键"
exists() { [ -e "$1" ] || [ -L "$1" ]; }
web() {
    printf '%s\n' "$1" "可直接打开离线版 $root/assets/MacKeys.html"
    if [ "$start" = 1 ] && [ "$(/usr/bin/uname -s)" = Darwin ]; then
        /usr/bin/open "$root/assets/MacKeys.html"
    fi
    exit 0
}
if [ "$(/usr/bin/uname -s)" != Darwin ]; then web '菜单栏应用仅适用于 macOS。'; fi
if exists "$app"; then
    if [ ! -L "$app" ] && [ "$(/usr/bin/plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist" 2>/dev/null || :)" = app.mackeyszh.menubar ] &&
       /usr/bin/codesign --verify --strict "$app" 2>/dev/null; then
        printf '保留已安装的版本 %s\n' "$app"
        if [ "$start" = 1 ]; then /usr/bin/open "$app"; fi
        exit 0
    fi
    printf '已存在同名项目，未覆盖或启动。%s\n' "$app" >&2
    exit 3
fi
version=$(/usr/bin/sw_vers -productVersion)
if [ "${version%%.*}" -lt 14 ]; then web '原生版需要 macOS 14 或更高版本。'; fi
if ! /usr/bin/xcode-select -p >/dev/null 2>&1 || ! /usr/bin/xcrun --find swiftc >/dev/null 2>&1; then
    web '这台 Mac 尚未配置 Swift 编译工具。'
fi
arch=$(/usr/bin/uname -m)
if [ "$(/usr/sbin/sysctl -in hw.optional.arm64 2>/dev/null || :)" = 1 ]; then arch=arm64; fi
/bin/mkdir -p "$base"
temp=$(/usr/bin/mktemp -d "$base/.mac-keys-build.XXXXXXXX")
trap '/bin/rm -rf "$temp"' EXIT
build="$temp/Mac 快捷键.app"
/bin/mkdir -p "$build/Contents/MacOS" "$build/Contents/Resources"
/bin/cp "$root/src/Info.plist" "$build/Contents/Info.plist"
/bin/cp "$root/assets/AppIcon.icns" "$build/Contents/Resources/"
if ! /usr/bin/xcrun swiftc -swift-version 5 -O -target "$arch-apple-macos14" "$root"/src/*.swift -o "$build/Contents/MacOS/MacKeys"; then
    web 'Swift 编译失败，未安装应用。'
fi
/usr/bin/codesign --force --sign - --timestamp=none "$build"
/usr/bin/codesign --verify --strict "$build"
/bin/mv -n "$build" "$app"
if exists "$build"; then echo '安装目录发生变化，已停止。' >&2; exit 4; fi
printf '已安装 %s (%s)\n' "$app" "$arch"
if [ "$link" = 1 ]; then
    if [ "$test_mode" = 1 ]; then /bin/mkdir -p "$desktop"; fi
    if exists "$alias_path" || exists "$alias_path.app"; then
        echo '桌面已有同名项目，已保留。'
    elif /usr/bin/xcrun swift "$root/scripts/alias.swift" "$app" "$alias_path"; then
        printf '已创建桌面替身 %s\n' "$alias_path"
    else
        echo '未能创建桌面替身，可从个人应用程序文件夹打开。' >&2
    fi
fi
if [ "$start" = 1 ]; then /usr/bin/open "$app"; fi
