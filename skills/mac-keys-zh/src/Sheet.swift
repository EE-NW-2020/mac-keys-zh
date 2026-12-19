import AppKit
import SwiftUI

extension Color {
    init(_ hex: Int) {
        self.init(red: Double((hex >> 16) & 255)/255, green: Double((hex >> 8) & 255)/255, blue: Double(hex & 255)/255)
    }
}

let brand = LinearGradient(colors: [Color(0x508EFA), Color(0x3959DF), Color(0x4844C5)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)

struct Mark: View {
    var size: CGFloat
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.235, style: .continuous)
        ZStack {
            shape.fill(brand)
            shape.strokeBorder(LinearGradient(colors:[Color.white.opacity(0.5),.white.opacity(0.07)],
                    startPoint: .top, endPoint: .bottom), lineWidth: max(0.7, size * 0.009))
            Image(systemName: "command")
                .font(.system(size: size * 0.54, weight: .semibold))
                .foregroundStyle(.white)
                .shadow(color:Color(0x142E9F).opacity(0.4), radius:size * 0.012, y:size * 0.022)
        }.frame(width: size, height: size)
    }
}

final class Study: ObservableObject {
    @Published var selection = rotation[todaysIndex()]
    @Published var quiz = false
    @Published var seen = Set<String>()
    @Published var day = todaysIndex()
    var current: Shortcut { allShortcuts.first { $0.id == selection } ?? allShortcuts[0] }
    var isDaily: Bool { selection == rotation[day] }
    var concealed: Bool { quiz && !seen.contains(selection) }
    func refresh() {
        day = todaysIndex()
        selection = rotation[day]
        quiz = false
        seen.removeAll()
    }
    func toggleTest() {
        quiz.toggle()
        seen.removeAll()
    }
    func choose(_ key: String) {
        selection = key
        if quiz { seen.insert(key) }
    }
    func advance() {
        if quiz && seen.count == rotation.count { seen.removeAll() }
        let i = rotation.firstIndex(of: selection) ?? 0
        for offset in 1...rotation.count {
            let next = rotation[(i + offset) % rotation.count]
            if !quiz || !seen.contains(next) { selection = next; break }
        }
    }
}

struct Caps: View {
    let keys: [String]
    var large = false
    var highlighted = false
    @Environment(\.colorScheme) var mode
    var dark: Bool { mode == .dark }
    var body: some View {
        HStack(spacing: large ? 6 : 4) {
            ForEach(keys, id: \.self) { key in
                let sym = ["⌘","⌃","⌥","⇧"].contains(key)
                let shape = RoundedRectangle(cornerRadius: large ? 9 : 5.5, style: .continuous)
                Text(verbatim: key)
                    .font(.system(size: key.count > 1 ? (large ? 17 : 12.5) : (sym ? (large ? 21 : 14) : (large ? 20 : 13.5)), weight: sym ? .medium : .semibold, design: .rounded))
                    .foregroundStyle(large ? Color(0x263F9B) : (highlighted ? Color(dark ? 0xB5CEFF : 0x234BB5) : Color(dark ? 0xEEF1F7 : 0x344258)))
                    .frame(width:key.count > 1 ? (large ? 65 : 43) : (large ? 40 : 26),height:large ? 38 : 23)
                    .background(shape.fill(large ? Color.white : Color(dark ? 0x383B44 : (highlighted ? 0xFFFFFF : 0xF7F8FB))))
                    .overlay(shape.strokeBorder(large ? .white.opacity(0.6) : (dark ? .white.opacity(0.16) : Color(0xDCE1E9)), lineWidth:0.8))
                    .background(shape.fill(large ? Color(0xC2CEFB) : Color(dark ? 0x171A20 : 0xCBD2DF)).offset(y: large ? 2.6 : 1.1))
                    .shadow(color: .black.opacity(large ? 0.12 : 0.035), radius: large ? 2 : 0.6, y:large ? 3 : 1)
            }
        }.accessibilityHidden(true)
    }
}

struct ShortcutRow: View {
    let entry: Shortcut
    @ObservedObject var study: Study
    @Environment(\.colorScheme) var mode
    @State private var hover = false
    var active: Bool { study.selection == entry.id }
    var hidden: Bool { study.quiz && !study.seen.contains(entry.id) }
    var ink: Color { Color(mode == .dark ? 0xABC7FF : 0x244EBE) }
    var body: some View {
        Button(action: { study.choose(entry.id) }) {
            HStack(spacing: 4) {
                Text(entry.name)
                    .font(.system(size: 14.5, weight: active ? .semibold : .regular))
                    .lineLimit(1).minimumScaleFactor(0.9)
                    .foregroundStyle(active ? ink : Color(mode == .dark ? 0xF3F5FC : 0x1D283B))
                Spacer(minLength: 0)
                if hidden {
                    if hover || active {
                        Text("看答案").font(.system(size:12, weight:.medium)).foregroundStyle(ink)
                    } else {
                        Image(systemName: "ellipsis").font(.system(size:13, weight:.medium))
                            .foregroundStyle(.secondary)
                            .frame(width:42,height:21)
                            .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 6))
                    }
                } else {
                    Caps(keys:entry.keys, highlighted:active)
                }
            }
            .padding(.horizontal, 9).frame(height:35)
            .background(RoundedRectangle(cornerRadius:8,style:.continuous)
                .fill(active ? Color(mode == .dark ? 0x293C60 : 0xEAF1FF) : (hover ? .secondary.opacity(0.09) : .clear)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hover = $0 }
        .accessibilityLabel(hidden ? entry.name + "，查看答案" : entry.name + "，" + entry.spoken)
        .accessibilityHint(hidden ? "显示快捷键" : "查看用法")
    }
}

struct ShortcutGroup: View {
    let index: Int
    @ObservedObject var study: Study
    @Environment(\.colorScheme) var mode
    var section: SectionInfo { sections[index] }
    var dark: Bool { mode == .dark }
    var tint: Color {
        Color((dark ? [0x8CB8FF,0xB8A3FF,0x60D3C3,0xFFB87D] :
                        [0x2B65CE,0x7251D0,0x007F75,0xC16715])[index])
    }
    var body: some View {
        VStack(spacing:0) {
            HStack(spacing:8) {
                Image(systemName:section.icon)
                    .font(.system(size:15,weight:.semibold))
                    .foregroundStyle(tint)
                    .frame(width:27, height:27)
                    .background(tint.opacity(dark ? 0.16 : 0.1), in: RoundedRectangle(cornerRadius:8,style:.continuous))
                Text(section.id).font(.system(size:16,weight:.semibold))
                    .foregroundStyle(Color(dark ? 0xF6F8FC : 0x182135))
                Spacer()
            }.padding(.horizontal,8).padding(.top,4).padding(.bottom,6)
             .accessibilityElement(children: .combine).accessibilityAddTraits(.isHeader)
            ForEach(section.entries) { entry in
                ShortcutRow(entry: entry, study: study)
            }
        }.padding(9).frame(maxWidth:.infinity)
            .background(RoundedRectangle(cornerRadius:16,style:.continuous)
                .fill(Color(dark ? 0x24262D : 0xFFFFFF))
                .shadow(color: .black.opacity(dark ? 0.10 : 0.035), radius:3, y:1.5))
            .overlay(RoundedRectangle(cornerRadius:16,style:.continuous)
                .strokeBorder(dark ? .white.opacity(0.075) : Color(0xE2E6F0), lineWidth:0.75))
    }
}

struct Practice: View {
    @ObservedObject var study: Study
    var title: String {
        if study.quiz { return study.concealed ? "想一想" : "答案" }
        return study.isDaily ? "今日一练" : "用法"
    }
    var body: some View {
        HStack(spacing:14) {
            VStack(alignment:.leading, spacing:8) {
                HStack(spacing:10) {
                    Text(title).font(.system(size:12.5,weight:.semibold))
                        .padding(.horizontal,8).frame(height:23)
                        .background(.white.opacity(0.17), in:RoundedRectangle(cornerRadius:6,style:.continuous))
                    Text(study.current.name).font(.system(size:18,weight:.semibold))
                }
                Text(study.concealed ? "先回想一下要按哪些键，再点「看答案」核对。" : study.current.tip)
                    .font(.system(size:13.5)).lineLimit(2)
                    .fixedSize(horizontal:false, vertical:true)
                    .foregroundStyle(.white.opacity(0.96))
            }.frame(maxWidth:.infinity, alignment:.leading)
            if study.concealed {
                Button { study.choose(study.selection) } label: {
                    Text("看答案").font(.system(size:14,weight:.semibold))
                        .foregroundStyle(Color(0x2247B4))
                        .padding(.horizontal,15).frame(height:34)
                        .background(.white, in:RoundedRectangle(cornerRadius:9))
                }.buttonStyle(.plain)
            } else {
                Caps(keys:study.current.keys,large:true)
            }
            Button { study.advance() } label: {
                VStack(spacing:4) {
                    Image(systemName:"arrow.triangle.2.circlepath").font(.system(size:15,weight:.semibold))
                    Text(study.quiz ? (study.seen.count == rotation.count ? "再练" : "下一题") : "换一个")
                        .font(.system(size:11.5, weight:.medium))
                }.frame(width:47,height:48)
                    .background(.white.opacity(0.13),in:RoundedRectangle(cornerRadius:12,style:.continuous))
                    .contentShape(Rectangle())
            }.buttonStyle(.plain).help(study.quiz ? "切换练习题" : "换一个快捷键")
        }
        .foregroundStyle(.white)
        .padding(.leading,18).padding(.trailing,14)
        .frame(height:86)
        .background(LinearGradient(colors:[Color(0x2359C6),Color(0x3359D4),Color(0x5347CB)],
                                   startPoint:.leading,endPoint:.trailing), in:RoundedRectangle(cornerRadius:16,style:.continuous))
        .accessibilityElement(children:.contain)
        .accessibilityValue(study.concealed ? "" : study.current.spoken)
    }
}

struct ShortcutSheet: View {
    static let width: CGFloat = 672
    static let height: CGFloat = 674
    @ObservedObject var study: Study
    var menu: () -> Void = {}
    var close: () -> Void = {}
    @Environment(\.colorScheme) var mode
    var dark: Bool { mode == .dark }
    var header: some View {
        HStack(spacing: 10) {
            Mark(size:34)
            Text("Mac 快捷键").font(.system(size:21,weight:.bold))
                .foregroundStyle(Color(dark ? 0xF5F6FA : 0x15213A))
            Spacer()
            Button(action:study.toggleTest) {
                HStack(spacing:6) {
                    Image(systemName:study.quiz ? "eye" : "eye.slash")
                    Text(study.quiz ? "退出自测" : "自测")
                }.font(.system(size:13,weight:.medium))
                    .foregroundStyle(study.quiz ? Color.white : Color(dark ? 0xC6D8FF : 0x284BA9))
                    .padding(.horizontal,12).frame(height:29)
                    .background(study.quiz ? Color(0x345BD1) : Color(dark ? 0x293656 : 0xE2EAFC), in:Capsule())
            }.help(study.quiz ? "显示所有快捷键" : "遮住按键，点一行核对答案")
            Button(action: menu) {
                Image(systemName:"ellipsis").font(.system(size:16,weight:.semibold))
                    .frame(width:28,height:28).contentShape(Rectangle())
            }.accessibilityLabel("更多选项").help("登录选项和退出")
            Button(action: close) {
                Image(systemName:"xmark").font(.system(size:12,weight:.bold))
                    .frame(width:26,height:26)
                    .background(.secondary.opacity(0.1), in:Circle())
                    .contentShape(Rectangle())
            }.accessibilityLabel("收起").help("收起速查卡（Esc）")
        }.foregroundStyle(Color(dark ? 0xC2CBDC : 0x56647A))
            .buttonStyle(.plain)
            .padding(.horizontal,2)
    }
    var legend: some View {
        HStack(spacing:15) {
            ForEach(["⌘ Command","⌃ Control","⌥ Option","⇧ Shift"], id:\.self) { key in
                Text(key).font(.system(size:12.5,weight:.medium))
            }
            Spacer()
            if study.quiz {
                Text("已揭晓  \(study.seen.count) / \(allShortcuts.count)")
                    .font(.system(size:12.5)).monospacedDigit()
            } else {
                Text("点任意一行看用法").font(.system(size:12.5))
            }
        }.foregroundStyle(Color(dark ? 0xB6BFCD : 0x56657A)).frame(height:18).padding(.horizontal,4)
    }
    var body: some View {
        VStack(spacing:0) {
            header.padding(.bottom,14)
            Practice(study:study).padding(.bottom,14)
            VStack(spacing:12) {
                HStack(spacing:12) {
                    ShortcutGroup(index:0,study:study)
                    ShortcutGroup(index:1,study:study)
                }
                HStack(spacing:12) {
                    ShortcutGroup(index:2,study:study)
                    ShortcutGroup(index:3,study:study)
                }
            }
            legend.padding(.top,13)
        }.padding(.horizontal,18)
            .frame(width:Self.width,height:Self.height)
            .background(Color(dark ? 0x181A20 : 0xF2F5FA))
            .environment(\.locale,Locale(identifier:"zh_CN"))
    }
}
