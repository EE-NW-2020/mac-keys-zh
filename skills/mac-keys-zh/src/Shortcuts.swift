import Foundation

struct Shortcut: Identifiable {
    let id: String
    let name: String
    let keys: [String]
    let tip: String
    init(_ id: String, _ name: String, _ keys: [String], _ tip: String) {
        self.id = id
        self.name = name
        self.keys = keys
        self.tip = tip
    }
    var spoken: String {
        keys.map { key in
            switch key {
            case "⌘": return "Command"
            case "⇧": return "Shift"
            case "⌃": return "Control"
            case "⌥": return "Option"
            case "`": return "重音符，数字 1 左边的键"
            default: return key
            }
        }.joined(separator: " 加 ")
    }
}

struct SectionInfo: Identifiable {
    let id: String
    let icon: String
    let entries: [Shortcut]
}

let sections: [SectionInfo] = [
    SectionInfo(id: "应用与系统", icon: "macwindow.on.rectangle", entries: [
        Shortcut("search", "搜索应用和文件", ["⌘","空格"], "输入应用名或文件名，按回车打开。也可以输入算式直接算。"),
        Shortcut("language", "切换输入法", ["⌃","空格"], "切回上次用的输入法。按住 Control 连按空格可挑选其他输入法。"),
        Shortcut("switch", "切换应用", ["⌘","Tab"], "切回上一个应用。按住 Command 连按 Tab，选到想用的再松手。"),
        Shortcut("windows", "切换同一应用的窗口", ["⌘","`"], "比如在两个访达窗口之间切换。重音符键在数字 1 左边、Tab 上方。"),
        Shortcut("lock", "锁定屏幕", ["⌃","⌘","Q"], "离开座位前按一下，回来解锁后可以接着工作。")
    ]),
    SectionInfo(id: "文字编辑", icon: "text.cursor", entries: [
        Shortcut("select", "全选", ["⌘","A"], "先点进输入框再全选，就能一次替换框里的全部文字。"),
        Shortcut("copy", "复制", ["⌘","C"], "选中文字再复制。访达里的文件也可以这样复制。"),
        Shortcut("paste", "粘贴", ["⌘","V"], "把光标放到要插入的位置，再粘贴文字、链接或截图。"),
        Shortcut("undo", "撤销上一步", ["⌘","Z"], "误删文字就按一下。撤销多了，多数应用里加按 Shift 就能重做。"),
        Shortcut("find", "查找文字", ["⌘","F"], "在长文档或网页里输入关键词，按回车跳到下一处。")
    ]),
    SectionInfo(id: "浏览网页", icon: "safari", entries: [
        Shortcut("address", "选中地址栏", ["⌘","L"], "直接输入关键词搜索，或再按 ⌘ C 复制当前网址。"),
        Shortcut("newtab", "新建标签页", ["⌘","T"], "开一个空白标签页，直接输入要搜的内容，原来的页面还在。"),
        Shortcut("nexttab", "切到下个标签页", ["⌃","Tab"], "按住 Control 连按 Tab 依次切换。加按 Shift 就能往回切。"),
        Shortcut("close", "关闭当前标签页", ["⌘","W"], "只关当前页。其他应用里通常是关窗口，退出整个应用用 ⌘ Q。"),
        Shortcut("recover", "恢复刚关的标签页", ["⇧","⌘","T"], "在 Safari 或 Chrome 里按一次，就能找回刚关的网页。")
    ]),
    SectionInfo(id: "文件与截屏", icon: "folder", entries: [
        Shortcut("preview", "快速预览文件", ["空格"], "在访达里选中图片或 PDF，按空格预览，再按一次收起。"),
        Shortcut("folder", "新建文件夹", ["⇧","⌘","N"], "在访达或桌面新建文件夹，直接输入名称，按回车确认。"),
        Shortcut("move", "移动已复制的文件", ["⌥","⌘","V"], "访达里先按 ⌘ C，再到目标文件夹按这组键移动文件。"),
        Shortcut("capture", "选区截屏", ["⇧","⌘","4"], "拖动框选。按住 Control 再框选，截完就能用 ⌘ V 粘贴。"),
        Shortcut("record", "打开截屏与录屏工具", ["⇧","⌘","5"], "可录制全屏或选定区域。结束时点菜单栏的停止按钮。")
    ])
]
let allShortcuts = sections.flatMap(\.entries)
let rotation = ["search","recover","preview","switch","capture","address","windows","move","find","language","lock","nexttab","folder","undo","record","newtab","close","select","copy","paste"]

func todaysIndex(_ date: Date = Date()) -> Int {
    let calendar = Calendar(identifier: .gregorian)
    let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 1
    return (day + 15) % rotation.count
}
