import AppKit
import CoreGraphics
import Darwin
import SwiftUI

private final class TokiAmbientDesktopPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    var onRightClickMenu: ((NSEvent) -> Void)?

    init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        isMovableByWindowBackground = true
        // Sit right above desktop icons so normal application windows float cleanly over the widget
        let desktopLevel = Int(CGWindowLevelForKey(.desktopIconWindow)) + 1
        level = NSWindow.Level(rawValue: desktopLevel)
        collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenNone]
    }

    override func rightMouseDown(with event: NSEvent) {
        onRightClickMenu?(event)
    }
}

private struct LiveDesktopWidgetContainerView: View {
    @Bindable var store: AppStore
    let onOpenMainPanel: () -> Void

    var body: some View {
        TokiDesktopWidgetView(
            data: TokiWidgetSnapshotData.from(store: store),
            size: store.settings.desktopWidgetSize,
            includeCardChrome: true,
            settings: store.settings,
            onOpenMainPanel: onOpenMainPanel,
            onJoinMeeting: { meeting in
                store.joinMeeting(meeting)
            }
        )
    }
}

@MainActor
public final class DesktopWidgetController: NSObject, NSWindowDelegate {
    private let store: AppStore
    private let onOpenMainPanel: () -> Void
    private var panel: TokiAmbientDesktopPanel?
    private var hostingView: NSHostingView<LiveDesktopWidgetContainerView>?
    private var isApplyingProgrammaticFrame = false

    public init(store: AppStore, onOpenMainPanel: @escaping () -> Void) {
        self.store = store
        self.onOpenMainPanel = onOpenMainPanel
        super.init()
    }

    public func syncWithSettings() {
        if store.settings.showDesktopWidget {
            showOrUpdateWidget()
        } else {
            teardownWidget()
        }
        store.restartClockLoop()
    }

    private func showOrUpdateWidget() {
        let targetSize = store.settings.desktopWidgetSize.pointSize
        let currentPanel: TokiAmbientDesktopPanel

        if let existing = panel {
            currentPanel = existing
        } else {
            let newPanel = TokiAmbientDesktopPanel(
                contentRect: NSRect(origin: .zero, size: targetSize)
            )
            newPanel.delegate = self
            newPanel.onRightClickMenu = { [weak self] event in
                self?.presentWidgetContextMenu(with: event)
            }
            let host = NSHostingView(
                rootView: LiveDesktopWidgetContainerView(
                    store: store,
                    onOpenMainPanel: onOpenMainPanel
                )
            )
            newPanel.contentView = host
            self.hostingView = host
            self.panel = newPanel
            currentPanel = newPanel
        }

        currentPanel.appearance = store.settings.appearanceMode.nsAppearance
        let targetOrigin = resolvedWidgetOrigin(for: targetSize, existingPanel: currentPanel)

        isApplyingProgrammaticFrame = true
        currentPanel.setFrame(NSRect(origin: targetOrigin, size: targetSize), display: true)
        isApplyingProgrammaticFrame = false

        if !currentPanel.isVisible {
            currentPanel.orderFrontRegardless()
        }
    }

    public func teardownWidget() {
        guard let existing = panel else { return }
        existing.delegate = nil
        existing.onRightClickMenu = nil
        existing.orderOut(nil)
        existing.contentView = nil
        hostingView = nil
        panel = nil
        malloc_zone_pressure_relief(nil, 0)
    }

    public var isVisible: Bool {
        panel?.isVisible == true
    }

    public func windowDidMove(_ notification: Notification) {
        guard !isApplyingProgrammaticFrame, let panel else { return }
        store.settings.desktopWidgetOriginX = Double(panel.frame.origin.x)
        store.settings.desktopWidgetOriginY = Double(panel.frame.origin.y)
    }

    private func resolvedWidgetOrigin(for size: CGSize, existingPanel: NSPanel) -> NSPoint {
        let fallbackScreen = existingPanel.screen ?? NSScreen.main ?? NSScreen.screens.first
        let visible = fallbackScreen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        return Self.resolveClampedOrigin(
            savedX: store.settings.desktopWidgetOriginX,
            savedY: store.settings.desktopWidgetOriginY,
            size: size,
            screenVisibleFrames: NSScreen.screens.map(\.visibleFrame),
            fallbackVisibleFrame: visible
        )
    }

    nonisolated public static func resolveClampedOrigin(
        savedX: Double?,
        savedY: Double?,
        size: CGSize,
        screenVisibleFrames: [NSRect],
        fallbackVisibleFrame: NSRect
    ) -> NSPoint {
        if let savedX, let savedY {
            let candidateRect = NSRect(origin: NSPoint(x: savedX, y: savedY), size: size)
            let bestScreen = screenVisibleFrames
                .filter { $0.intersects(candidateRect) }
                .max { lhs, rhs in
                    let a = lhs.intersection(candidateRect)
                    let b = rhs.intersection(candidateRect)
                    return (a.width * a.height) < (b.width * b.height)
                }
            if let screen = bestScreen {
                let minX = screen.minX
                let maxX = max(screen.minX, screen.maxX - size.width)
                let minY = screen.minY
                let maxY = max(screen.minY, screen.maxY - size.height)
                return NSPoint(
                    x: round(min(max(CGFloat(savedX), minX), maxX)),
                    y: round(min(max(CGFloat(savedY), minY), maxY))
                )
            }
        }

        return NSPoint(
            x: round(max(fallbackVisibleFrame.minX, fallbackVisibleFrame.maxX - size.width - 24)),
            y: round(max(fallbackVisibleFrame.minY, fallbackVisibleFrame.maxY - size.height - 24))
        )
    }

    private func presentWidgetContextMenu(with event: NSEvent) {
        guard let panel, let contentView = panel.contentView else { return }
        let s = store.settings.strings
        let lang = store.settings.resolvedLanguage
        let menu = NSMenu()

        let openItem = NSMenuItem(
            title: s.openCalendarPanelMenu,
            action: #selector(handleOpenMainPanel),
            keyEquivalent: ""
        )
        openItem.target = self
        menu.addItem(openItem)

        menu.addItem(.separator())

        for opt in TokiWidgetSize.allCases {
            let item = NSMenuItem(
                title: L10n.widgetSizeName(opt, language: lang),
                action: #selector(handleSelectSize(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = opt.rawValue
            item.state = (store.settings.desktopWidgetSize == opt) ? .on : .off
            menu.addItem(item)
        }

        menu.addItem(.separator())

        let hideItem = NSMenuItem(
            title: s.showDesktopWidgetToggle,
            action: #selector(handleHideWidget),
            keyEquivalent: ""
        )
        hideItem.state = .on
        hideItem.target = self
        menu.addItem(hideItem)

        NSMenu.popUpContextMenu(menu, with: event, for: contentView)
    }

    @objc private func handleOpenMainPanel() {
        onOpenMainPanel()
    }

    @objc private func handleSelectSize(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let size = TokiWidgetSize(rawValue: raw) else { return }
        store.settings.desktopWidgetSize = size
        syncWithSettings()
    }

    @objc private func handleHideWidget() {
        store.settings.showDesktopWidget = false
        syncWithSettings()
    }
}
