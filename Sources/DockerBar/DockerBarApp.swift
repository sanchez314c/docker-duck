import SwiftUI
import AppKit

/// Popover dimensions
private let kPopoverWidth: CGFloat = 400
private let kPopoverHeight: CGFloat = 500

@main
struct DockerBarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var popover: NSPopover?
    var contentView: ContentView?
    private let dockerManager = DockerManager()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem?.button {
            // Use text-based icon for better compatibility
            button.title = "🐳"
            button.font = NSFont.systemFont(ofSize: 14)
            button.action = #selector(togglePopover)
            button.target = self
        }

        popover = NSPopover()
        popover?.contentSize = NSSize(width: kPopoverWidth, height: kPopoverHeight)
        popover?.behavior = .transient
        popover?.contentViewController = NSHostingController(rootView: ContentView())

        contentView = ContentView()
    }

    @objc func togglePopover() {
        guard let popover = popover else { return }

        if popover.isShown {
            popover.performClose(nil)
            dockerManager.stopRefreshing()
        } else {
            if let button = statusItem?.button {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                NSApp.activate(ignoringOtherApps: true)
                dockerManager.startRefreshing()
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        dockerManager.stopRefreshing()
        statusItem = nil
    }
}