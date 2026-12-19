import AppKit
import SwiftUI
import ServiceManagement

@main
@MainActor
final class MacKeys: NSObject, NSApplicationDelegate, NSPopoverDelegate {
    private let study = Study()
    private var item: NSStatusItem!
    private let popover = NSPopover()
    private var fallback: NSPanel?
    private var waitingForLaunch = true
    private var activeMenu: NSMenu?

    static func main() {
        let app = NSApplication.shared
        let delegate = MacKeys()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        withExtendedLifetime(delegate) { app.run() }
    }

    func applicationDidFinishLaunching(_ note: Notification) {
        let login = NSAppleEventManager.shared().currentAppleEvent?.paramDescriptor(forKeyword: AEKeyword(keyAEPropData))?.enumCodeValue == AEKeyword(keyAELaunchedAsLogInItem)
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.autosaveName = "MacKeysMenu"
        if let button = item.button {
            let icon = NSImage(systemSymbolName: "command", accessibilityDescription: "Mac 快捷键")?
                .withSymbolConfiguration(.init(pointSize:15, weight:.semibold))
            icon?.isTemplate = true
            button.image = icon
            button.toolTip = "Mac 快捷键"
            button.setAccessibilityLabel("Mac 快捷键")
            button.action = #selector(toggle)
            button.target = self
            button.sendAction(on:[.leftMouseDown,.rightMouseDown])
        }
        popover.behavior = .transient
        popover.delegate = self
        popover.animates = false
        DispatchQueue.main.asyncAfter(deadline:.now() + 0.24) { [weak self] in
            guard let self, self.waitingForLaunch else { return }
            self.waitingForLaunch = false
            if !login { self.show() }
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        waitingForLaunch = false
        show()
        return true
    }

    @objc private func toggle() {
        waitingForLaunch = false
        if NSApp.currentEvent?.type == .rightMouseDown {
            close()
            options()
        } else if popover.isShown || fallback?.isVisible == true {
            close()
        } else {
            show()
        }
    }

    private func show() {
        guard let button = item.button else { return }
        if popover.isShown {
            popover.contentViewController?.view.window?.makeKey()
            return
        }
        if let window = fallback, window.isVisible {
            window.makeKeyAndOrderFront(nil)
            return
        }
        study.refresh()
        let screen = button.window?.screen ?? NSScreen.main
        let frame = screen?.visibleFrame ?? NSRect(x:0,y:0,width:1024,height:768)
        let scale = min(1,(frame.height - 38)/ShortcutSheet.height, (frame.width - 30)/ShortcutSheet.width)
        let size = NSSize(width:(ShortcutSheet.width * scale).rounded(.up),height:(ShortcutSheet.height * scale).rounded(.up))
        let view = ShortcutSheet(study:study, menu:{ [weak self] in self?.options() },close:{ [weak self] in self?.close() })
            .scaleEffect(scale).frame(width:size.width,height:size.height)
            .onExitCommand { [weak self] in self?.close() }
        let host = NSHostingController(rootView:view)
        host.sizingOptions = []
        host.preferredContentSize = size
        host.view.frame = NSRect(origin:.zero,size:size)
        // Keep the desktop entry usable when the menu bar is full.
        if let window = button.window, let screen = window.screen, screen.frame.intersects(window.frame), item.isVisible {
            popover.contentViewController = host
            popover.contentSize = size
            popover.show(relativeTo:button.bounds,of:button,preferredEdge:.minY)
            if popover.isShown, let popup = host.view.window {
                popup.title = "Mac 快捷键"
                popup.makeKey()
                return
            }
        }
        let panel = NSPanel(contentRect:NSRect(origin:.zero,size:size),styleMask:[.titled,.closable,.fullSizeContentView],backing:.buffered,defer:false)
        panel.isFloatingPanel = true
        panel.isReleasedWhenClosed = false
        panel.title = "Mac 快捷键"
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isMovableByWindowBackground = true
        panel.standardWindowButton(.closeButton)?.isHidden = true
        panel.standardWindowButton(.zoomButton)?.isHidden = true
        panel.standardWindowButton(.miniaturizeButton)?.isHidden = true
        panel.contentViewController = host
        panel.collectionBehavior = [.moveToActiveSpace,.fullScreenAuxiliary]
        panel.center()
        panel.delegate = self
        fallback = panel
        NSApp.activate()
        panel.makeKeyAndOrderFront(nil)
    }

    @objc private func close() {
        if popover.isShown { popover.performClose(nil) }
        fallback?.orderOut(nil)
        fallback = nil
    }

    func popoverDidClose(_ note:Notification) {
        if !popover.isShown { popover.contentViewController = nil }
    }

    private func options() {
        let menu = NSMenu()
        let loginItem = NSMenuItem(title:"登录时启动",action:#selector(toggleLogin),keyEquivalent:"")
        loginItem.state = SMAppService.mainApp.status == .enabled ? .on : .off
        loginItem.target = self
        menu.addItem(loginItem)
        menu.addItem(.separator())
        let quitItem = NSMenuItem(title:"退出 Mac 快捷键",action:#selector(quit),keyEquivalent:"q")
        quitItem.target = self
        menu.addItem(quitItem)
        let mouse = NSEvent.mouseLocation
        activeMenu = menu
        menu.popUp(positioning:nil, at:NSPoint(x:mouse.x - 14,y:mouse.y - 10),in:nil)
        activeMenu = nil
    }

    @objc private func toggleLogin() {
        let service = SMAppService.mainApp
        do {
            switch service.status {
            case .enabled: try service.unregister()
            case .requiresApproval: SMAppService.openSystemSettingsLoginItems()
            default:
                try service.register()
                if service.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
            }
        } catch {
            let alert = NSAlert()
            alert.messageText = "未能更改登录项"
            alert.informativeText = "可在「系统设置」的「通用」中打开「登录项与扩展」，手动添加或移除 Mac 快捷键。"
            alert.addButton(withTitle:"知道了")
            alert.addButton(withTitle:"打开设置")
            if alert.runModal() == .alertSecondButtonReturn {
                SMAppService.openSystemSettingsLoginItems()
            }
        }
    }

    @objc private func quit() {
        close()
        NSApp.terminate(nil)
    }
}

extension MacKeys: NSWindowDelegate {
    func windowDidResignKey(_ notification: Notification) {
        if activeMenu == nil && fallback?.isVisible == true { close() }
    }
}
