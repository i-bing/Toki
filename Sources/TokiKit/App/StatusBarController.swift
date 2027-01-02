import AppKit
import Carbon
import Darwin
import Observation
import QuartzCore
import SwiftUI

private final class TokiFloatingPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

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
        level = .statusBar
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        animationBehavior = .utilityWindow
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
    }
}

private final class TopAnchoredPanelContainerView: NSView {
    override var isFlipped: Bool { true }
}

private final class IntrinsicSizingHostingView<Content: View>: NSHostingView<Content> {
    var onIntrinsicSizeChange: ((NSSize) -> Bool)?
    private var lastReportedSize: NSSize = .zero

    override func layout() {
        super.layout()
        let fitting = self.fittingSize
        guard fitting.width > 50, fitting.height > 50 else { return }
        if abs(fitting.width - lastReportedSize.width) >= 1.0
            || abs(fitting.height - lastReportedSize.height) >= 1.0 {
            if onIntrinsicSizeChange?(fitting) == true {
                lastReportedSize = fitting
            }
        }
    }
}

@MainActor
public final class StatusBarController: NSObject, NSWindowDelegate {
    private let store: AppStore
    private let statusItem: NSStatusItem

    // Lazily allocated & torn down on close so idle menu-bar footprint has 0 NSHostingViews and 0 CADisplayLinks
    private var mainPanel: TokiFloatingPanel?
    private var detailPanel: TokiFloatingPanel?
    private var mainHostingView: IntrinsicSizingHostingView<PopoverRootView>?
    private var detailHostingView: IntrinsicSizingHostingView<EventDetailPopoverView>?

    private var lastAnchorScreenRect: NSRect?
    private var lastAnchorScreen: NSScreen?
    private var anchoredPanelTopY: CGFloat?
    private var isResizingMainPanel: Bool = false
    private var isTransitioningWindows: Bool = false

    private var editorWindow: NSWindow?
    private var settingsWindow: NSWindow?
    private var desktopWidgetController: DesktopWidgetController!

    // Event monitors registered ONLY when panels/windows are visible (0 global hooks when idle)
    private var localKeyMonitor: Any?
    private var localMouseMonitor: Any?
    private var globalMouseMonitor: Any?
    private var spaceObserver: NSObjectProtocol?
    private var hotKeyManager: GlobalHotKeyManager!

    // Status bar diff cache to skip redundant AppKit redraws
    private var lastAppliedStatusTitle: String?
    private var lastAppliedStatusImage: NSImage?
    private var lastAppliedImagePosition: NSControl.ImagePosition?
    private var lastObservedLanguage: AppLanguage

    public init(store: AppStore) {
        self.store = store
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        self.lastObservedLanguage = store.settings.appLanguage
        super.init()

        self.desktopWidgetController = DesktopWidgetController(
            store: store,
            onOpenMainPanel: { [weak self] in
                self?.showMainPanel(viaHotKey: true)
            }
        )

        setupStatusItem()
        setupHotKeyAndObservation()
        wireStoreCallbacks()
        refreshStatusItemAppearance()
        desktopWidgetController.syncWithSettings()
    }

    private func setupStatusItem() {
        guard let button = statusItem.button else { return }
        button.target = self
        button.action = #selector(handleStatusItemClick(_:))
        button.sendAction(on: [.leftMouseDown, .rightMouseDown])
        button.imagePosition = .imageLeading
    }

    private func setupHotKeyAndObservation() {
        hotKeyManager = GlobalHotKeyManager { [weak self] in
            self?.toggleMainPanel(viaHotKey: true)
        }
        syncHotKeyRegistration()
        observeSettingsContinuously()
    }

    private func observeSettingsContinuously() {
        withObservationTracking {
            _ = store.settings.appLanguage
            _ = store.settings.globalHotKeyEnabled
            _ = store.settings.globalHotKeyCode
            _ = store.settings.globalHotKeyModifiers
            _ = store.settings.appearanceMode
            _ = store.settings.windowTranslucent
            _ = store.settings.popoverMaterial
            _ = store.settings.showDesktopWidget
            _ = store.settings.desktopWidgetSize
            _ = store.settings.menuBarDisplayMode
            _ = store.settings.menuBarIconStyle
            _ = store.settings.showAgendaList
            _ = store.settings.showGridWeekNumbers
            _ = store.settings.firstWeekday
            _ = store.settings.showLunar
            _ = store.settings.showHolidaysAndSolarTerms
            _ = store.settings.holidayRegion
            _ = store.settings.showEventDots
            _ = store.settings.agendaDaysCount
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                guard let self else { return }
                let currentLanguage = self.store.settings.appLanguage
                if currentLanguage != self.lastObservedLanguage {
                    self.lastObservedLanguage = currentLanguage
                    TokiAppDelegate.installStandardEditMenu(language: self.store.settings.resolvedLanguage)
                    self.store.scheduleEventReload()
                }
                self.syncHotKeyRegistration()
                self.store.rebuildAllDerivedCaches()
                self.applyAppearance()
                self.desktopWidgetController.syncWithSettings()
                self.refreshLocalizedWindowTitles()
                self.refreshStatusItemAppearance()
                if self.mainPanel?.isVisible == true {
                    self.recalculateAndApplyMainPanelFrame()
                }
                self.observeSettingsContinuously()
            }
        }
    }

    private func syncHotKeyRegistration() {
        hotKeyManager.updateRegistration(
            enabled: store.settings.globalHotKeyEnabled,
            keyCode: store.settings.globalHotKeyCode,
            modifiers: store.settings.globalHotKeyModifiers
        )
    }

    private func wireStoreCallbacks() {
        store.onStatusBarNeedsRefresh = { [weak self] in
            self?.refreshStatusItemAppearance()
        }

        store.onPinModeChanged = { [weak self] pinned in
            guard let self else { return }
            self.mainPanel?.isMovableByWindowBackground = pinned
        }

        store.onShowItemDetailPopover = { [weak self] item in
            self?.showDetailSidePanel(for: item)
        }

        store.onOpenEditorWindow = { [weak self] draft in
            self?.presentEditorWindow(draft: draft)
        }

        store.onOpenSettingsWindow = { [weak self] in
            self?.presentSettingsWindow()
        }
    }

    // MARK: - Diff-Guarded Status Bar Rendering

    public func refreshStatusItemAppearance() {
        guard let button = statusItem.button else { return }
        let mode = store.settings.menuBarDisplayMode
        let title = store.menuBarRenderedTitle

        let desiredImage: NSImage?
        let desiredPosition: NSControl.ImagePosition

        if mode == .clockOnly && !title.isEmpty {
            desiredImage = nil
            desiredPosition = .noImage
        } else {
            let style = (mode == .clockOnly) ? .calendarBoxDate : store.settings.menuBarIconStyle
            desiredImage = StatusItemIconRenderer.renderIcon(
                style: style,
                date: store.now,
                language: store.settings.resolvedLanguage
            )
            desiredPosition = (mode == .iconOnly || title.isEmpty) ? .imageOnly : .imageLeading
        }

        let formattedString = title.isEmpty ? "" : ((desiredImage != nil ? " " : "") + title)

        if desiredImage !== lastAppliedStatusImage {
            button.image = desiredImage
            lastAppliedStatusImage = desiredImage
        }
        if desiredPosition != lastAppliedImagePosition {
            button.imagePosition = desiredPosition
            lastAppliedImagePosition = desiredPosition
        }
        if formattedString != lastAppliedStatusTitle {
            lastAppliedStatusTitle = formattedString
            if formattedString.isEmpty {
                button.title = ""
            } else {
                let font = NSFont.monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
                button.attributedTitle = NSAttributedString(
                    string: formattedString,
                    attributes: [.font: font]
                )
            }
        }
    }

    // MARK: - Left / Right Click & Lazy Floating Panel Lifecycle

    @objc private func handleStatusItemClick(_ sender: NSStatusBarButton) {
        let event = NSApp.currentEvent
        let isRightClick = (event?.type == .rightMouseDown)
            || (event?.type == .rightMouseUp)
            || (event?.modifierFlags.contains(.control) == true)

        if isRightClick {
            presentStatusContextMenu(relativeTo: sender)
        } else {
            toggleMainPanel(viaHotKey: false)
        }
    }

    public func toggleMainPanel(viaHotKey: Bool = false) {
        if mainPanel?.isVisible == true {
            closeMainPanel()
        } else {
            showMainPanel(viaHotKey: viaHotKey)
        }
    }

    public func showMainPanel(viaHotKey: Bool = false) {
        // Keep Settings and the menu-bar popover mutually exclusive without triggering idle cache purge during handoff
        isTransitioningWindows = true
        defer { isTransitioningWindows = false }

        if let settings = settingsWindow, settings.isVisible, settings.attachedSheet == nil {
            settings.close()
        }

        let (anchorRect, targetScreen) = resolveAnchorRectAndScreen(viaHotKey: viaHotKey)
        self.lastAnchorScreenRect = anchorRect
        self.lastAnchorScreen = targetScreen

        store.isPopoverShown = true

        let panel: TokiFloatingPanel
        let hosting: IntrinsicSizingHostingView<PopoverRootView>

        if let existingPanel = mainPanel, let existingHosting = mainHostingView {
            panel = existingPanel
            hosting = existingHosting
        } else {
            let newPanel = TokiFloatingPanel(contentRect: NSRect(x: 0, y: 0, width: 346, height: 480))
            newPanel.delegate = self
            let container = TopAnchoredPanelContainerView(frame: NSRect(x: 0, y: 0, width: 346, height: 480))
            let newHosting = IntrinsicSizingHostingView(rootView: PopoverRootView(store: store))
            newHosting.translatesAutoresizingMaskIntoConstraints = false
            newHosting.onIntrinsicSizeChange = { [weak self] newSize in
                self?.resizeMainPanelKeepingTopPinned(to: newSize) ?? false
            }
            container.addSubview(newHosting)
            NSLayoutConstraint.activate([
                newHosting.topAnchor.constraint(equalTo: container.topAnchor),
                newHosting.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                newHosting.trailingAnchor.constraint(equalTo: container.trailingAnchor)
            ])
            newPanel.contentView = container
            self.mainPanel = newPanel
            self.mainHostingView = newHosting
            panel = newPanel
            hosting = newHosting
        }

        panel.appearance = store.settings.appearanceMode.nsAppearance
        panel.isMovableByWindowBackground = store.isPinned

        hosting.layoutSubtreeIfNeeded()
        let panelFrame = computeAnchoredPanelFrame(
            size: hosting.fittingSize,
            anchorRect: anchorRect,
            screen: targetScreen
        )
        self.anchoredPanelTopY = panelFrame.maxY

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        panel.setFrame(panelFrame, display: true, animate: false)
        CATransaction.commit()
        panel.alphaValue = 1.0
        installActivePanelMonitorsIfNeeded()

        NSApp.activate(ignoringOtherApps: true)
        panel.makeKeyAndOrderFront(nil)
    }

    public func closeMainPanel() {
        closeDetailSidePanel()
        store.isPopoverShown = false
        store.isQuickEntryVisible = false
        store.isYearMonthJumpVisible = false

        if let panel = mainPanel {
            panel.delegate = nil
            panel.orderOut(nil)
            panel.contentView = nil
        }
        mainHostingView = nil
        mainPanel = nil
        anchoredPanelTopY = nil

        removePanelMonitorsIfIdle()
        relieveMemoryIfAllWindowsClosed()
    }

    public func closeDetailSidePanel() {
        if let detail = detailPanel {
            detail.orderOut(nil)
            detail.contentView = nil
        }
        detailHostingView = nil
        detailPanel = nil
        store.activeDetailItem = nil
    }

    private func recalculateAndApplyMainPanelFrame() {
        guard let hosting = mainHostingView else { return }
        hosting.layoutSubtreeIfNeeded()
        _ = resizeMainPanelKeepingTopPinned(to: hosting.fittingSize)
    }

    @discardableResult
    private func resizeMainPanelKeepingTopPinned(to newIntrinsicSize: NSSize) -> Bool {
        guard !isResizingMainPanel, let panel = mainPanel, panel.isVisible else { return false }
        let screen = panel.screen ?? lastAnchorScreen ?? NSScreen.main ?? NSScreen.screens.first
        let visible = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)

        let targetWidth = max(min(ceil(newIntrinsicSize.width), 400), 330)
        let maxAllowedHeight = max(visible.height - 16, 360)
        let targetHeight = max(min(ceil(newIntrinsicSize.height), maxAllowedHeight), 260)

        let currentFrame = panel.frame
        let pinnedTopY = anchoredPanelTopY ?? currentFrame.maxY
        var newX = currentFrame.midX - targetWidth * 0.5
        newX = min(max(newX, visible.minX + 8), visible.maxX - targetWidth - 8)
        let newY = max(pinnedTopY - targetHeight, visible.minY + 8)

        let updatedFrame = NSRect(x: round(newX), y: round(newY), width: targetWidth, height: targetHeight)
        guard abs(currentFrame.origin.x - updatedFrame.origin.x) >= 1.0
            || abs(currentFrame.origin.y - updatedFrame.origin.y) >= 1.0
            || abs(currentFrame.width - updatedFrame.width) >= 1.0
            || abs(currentFrame.height - updatedFrame.height) >= 1.0 else {
            return true
        }

        isResizingMainPanel = true
        defer { isResizingMainPanel = false }

        // display: false prevents nested displayIfNeeded()/layoutIfNeeded() recursion inside NSView.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        panel.setFrame(updatedFrame, display: false, animate: false)
        CATransaction.commit()

        if detailPanel?.isVisible == true {
            repositionDetailPanelBesideMain()
        }
        return true
    }

    public func windowDidMove(_ notification: Notification) {
        guard !isResizingMainPanel,
              let moved = notification.object as? NSWindow,
              moved === mainPanel else { return }
        anchoredPanelTopY = moved.frame.maxY
    }

    private func resolveAnchorRectAndScreen(viaHotKey: Bool) -> (NSRect, NSScreen) {
        let fallbackScreen = NSScreen.main ?? NSScreen.screens.first!

        if !viaHotKey,
           let eventWin = NSApp.currentEvent?.window,
           let button = statusItem.button {
            let winFrame = eventWin.frame
            let screen = NSScreen.screens.first(where: { $0.frame.intersects(winFrame) })
                ?? eventWin.screen
                ?? fallbackScreen
            if eventWin === button.window {
                let rectInWin = button.convert(button.bounds, to: nil)
                return (eventWin.convertToScreen(rectInWin), screen)
            }
            return (winFrame, screen)
        }

        let mouseLoc = NSEvent.mouseLocation
        let mouseScreen = NSScreen.screens.first(where: { NSMouseInRect(mouseLoc, $0.frame, false) }) ?? fallbackScreen

        if let button = statusItem.button,
           let btnWin = button.window {
            let rectInWin = button.convert(button.bounds, to: nil)
            let btnScreenRect = btnWin.convertToScreen(rectInWin)
            if mouseScreen.frame.intersects(btnScreenRect) {
                return (btnScreenRect, mouseScreen)
            }
        }

        let syntheticAnchor = NSRect(
            x: mouseScreen.visibleFrame.maxX - 180,
            y: mouseScreen.visibleFrame.maxY,
            width: 40,
            height: 24
        )
        return (syntheticAnchor, mouseScreen)
    }

    private func computeAnchoredPanelFrame(size: NSSize, anchorRect: NSRect, screen: NSScreen) -> NSRect {
        let visible = screen.visibleFrame
        let width = max(min(ceil(size.width > 50 ? size.width : 346), 400), 330)
        let maxAllowedHeight = max(visible.height - 16, 360)
        let height = max(min(ceil(size.height > 50 ? size.height : 460), maxAllowedHeight), 260)

        var x = anchorRect.midX - width * 0.5
        x = min(max(x, visible.minX + 8), visible.maxX - width - 8)

        let topY = min(anchorRect.minY - 4, visible.maxY - 4)
        let y = max(topY - height, visible.minY + 8)

        return NSRect(x: round(x), y: round(y), width: width, height: height)
    }

    // MARK: - Secondary Side Floating Panel for Event Details

    private func showDetailSidePanel(for item: AgendaItem) {
        let detailView = EventDetailPopoverView(
            store: store,
            item: item,
            onDismiss: { [weak self] in
                self?.closeDetailSidePanel()
            }
        )
        let hc = IntrinsicSizingHostingView(rootView: detailView)
        hc.onIntrinsicSizeChange = { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.repositionDetailPanelBesideMain()
            }
            return true
        }
        hc.layoutSubtreeIfNeeded()

        let panel = detailPanel ?? TokiFloatingPanel(contentRect: NSRect(x: 0, y: 0, width: 300, height: 240))
        panel.contentView = hc
        panel.appearance = store.settings.appearanceMode.nsAppearance
        self.detailHostingView = hc
        self.detailPanel = panel

        repositionDetailPanelBesideMain()
        panel.alphaValue = 1.0
        panel.makeKeyAndOrderFront(nil)
    }

    private func repositionDetailPanelBesideMain() {
        guard let detail = detailPanel,
              let contentView = detail.contentView,
              let main = mainPanel else { return }
        contentView.layoutSubtreeIfNeeded()
        let fitting = contentView.fittingSize
        let mainFrame = main.frame
        let screen = main.screen ?? NSScreen.main ?? NSScreen.screens.first!
        let visible = screen.visibleFrame

        let width = max(min(ceil(fitting.width > 50 ? fitting.width : 300), 340), 280)
        let maxAllowedHeight = min(max(visible.height - 24, 520), 680)
        let height = max(min(ceil(fitting.height > 50 ? fitting.height : 220), maxAllowedHeight), 140)

        var x = mainFrame.minX - width - 8
        if x < visible.minX + 8 {
            x = min(mainFrame.maxX + 8, visible.maxX - width - 8)
        }

        var y = mainFrame.minY + max((mainFrame.height * 0.38) - height * 0.5, 16)
        y = min(max(y, visible.minY + 8), visible.maxY - height - 8)

        detail.setFrame(NSRect(x: round(x), y: round(y), width: width, height: height), display: true)
    }

    private func applyAppearance() {
        let targetAppearance = store.settings.appearanceMode.nsAppearance
        mainPanel?.appearance = targetAppearance
        detailPanel?.appearance = targetAppearance
        editorWindow?.appearance = targetAppearance
        settingsWindow?.appearance = targetAppearance
    }

    // MARK: - Right-Click Context Menu

    private func presentStatusContextMenu(relativeTo button: NSStatusBarButton) {
        let s = store.settings.strings
        let menu = NSMenu()

        let openItem = NSMenuItem(
            title: (mainPanel?.isVisible == true) ? s.closeCalendarPanelMenu : s.openCalendarPanelMenu,
            action: #selector(contextTogglePanel),
            keyEquivalent: ""
        )
        openItem.target = self
        menu.addItem(openItem)

        let createItem = NSMenuItem(title: s.newEventWindowTitle + "…", action: #selector(contextNewEvent), keyEquivalent: "n")
        createItem.target = self
        menu.addItem(createItem)

        let todayItem = NSMenuItem(
            title: L10n.stripInlineShortcutHint(s.backToToday),
            action: #selector(contextJumpToday),
            keyEquivalent: ""
        )
        todayItem.target = self
        menu.addItem(todayItem)

        let widgetItem = NSMenuItem(
            title: s.showDesktopWidgetToggle,
            action: #selector(contextToggleDesktopWidget),
            keyEquivalent: ""
        )
        widgetItem.state = store.settings.showDesktopWidget ? .on : .off
        widgetItem.target = self
        menu.addItem(widgetItem)

        if let meetingItem = store.nextJoinableMeetingItem {
            let joinItem = NSMenuItem(
                title: "\(s.join): \(meetingItem.title)",
                action: #selector(contextJoinMeeting),
                keyEquivalent: "j"
            )
            joinItem.target = self
            menu.addItem(joinItem)
        }

        menu.addItem(.separator())

        let settingsItem = NSMenuItem(
            title: L10n.stripInlineShortcutHint(s.preferencesMenu),
            action: #selector(contextOpenSettings),
            keyEquivalent: ","
        )
        settingsItem.target = self
        menu.addItem(settingsItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(
            title: L10n.stripInlineShortcutHint(s.quitTokiMenu),
            action: #selector(contextQuitApp),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)

        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: button.bounds.height + 4), in: button)
    }

    @objc private func contextTogglePanel() { toggleMainPanel(viaHotKey: false) }
    @objc private func contextNewEvent() { store.openNewEventEditor(prefillFromQuickEntry: false) }
    @objc private func contextJumpToday() {
        store.jumpToToday()
        if mainPanel?.isVisible != true { showMainPanel(viaHotKey: false) }
    }
    @objc private func contextJoinMeeting() { store.joinNextUpcomingMeeting() }
    @objc private func contextToggleDesktopWidget() {
        store.settings.showDesktopWidget.toggle()
        desktopWidgetController.syncWithSettings()
    }
    @objc private func contextOpenSettings() { presentSettingsWindow() }
    @objc private func contextQuitApp() { NSApplication.shared.terminate(nil) }

    // MARK: - Standalone Windows (Torn Down Cleanly on Close via NSWindowDelegate)

    public func presentEditorWindow(draft: EventDraft) {
        if !store.isPinned && mainPanel?.isVisible == true {
            closeMainPanel()
        }

        if let old = editorWindow {
            old.delegate = nil
            old.contentViewController = nil
            old.close()
            editorWindow = nil
        }

        let s = store.settings.strings
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 386, height: 470),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = (draft.editingEntityID == nil) ? s.newEventWindowTitle : s.editEventWindowTitle
        window.isReleasedWhenClosed = false
        window.acceptsMouseMovedEvents = true
        window.delegate = self
        window.appearance = store.settings.appearanceMode.nsAppearance
        window.level = .floating

        let view = EventEditorWindowView(
            store: store,
            initialDraft: draft,
            onClose: { [weak window] in
                window?.close()
            }
        )
        window.contentViewController = NSHostingController(rootView: view)
        centerWindowOnActiveScreen(window)
        installLocalKeyMonitorIfNeeded()
        self.editorWindow = window
        activateAndFocusWindow(window)
    }

    public func presentSettingsWindow() {
        isTransitioningWindows = true
        defer { isTransitioningWindows = false }

        // Close unpinned floating status-bar panel first so its .statusBar window level never steals key focus or blocks wheel scrolling
        if !store.isPinned && mainPanel?.isVisible == true {
            closeMainPanel()
        }

        if let existing = settingsWindow {
            existing.title = store.settings.strings.settingsWindowTitle
            if !existing.isVisible {
                centerWindowOnActiveScreen(existing)
            }
            activateAndFocusWindow(existing)
            return
        }

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 500, height: 520),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = store.settings.strings.settingsWindowTitle
        window.isReleasedWhenClosed = false
        window.acceptsMouseMovedEvents = true
        window.delegate = self
        window.appearance = store.settings.appearanceMode.nsAppearance

        let view = SettingsWindowView(store: store)
        window.contentViewController = NSHostingController(rootView: view)
        centerWindowOnActiveScreen(window)
        installLocalKeyMonitorIfNeeded()
        self.settingsWindow = window
        activateAndFocusWindow(window)
    }

    private func activateAndFocusWindow(_ window: NSWindow) {
        NSRunningApplication.current.activate(options: [.activateAllWindows])
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        if let contentView = window.contentView {
            window.makeFirstResponder(contentView)
        }
        // Re-assert key window focus on the next runloop turn after any parent NSMenu finishes tracking/closing
        DispatchQueue.main.async { [weak window] in
            guard let window, window.isVisible else { return }
            NSRunningApplication.current.activate(options: [.activateAllWindows])
            NSApp.activate(ignoringOtherApps: true)
            window.makeKeyAndOrderFront(nil)
            if window.firstResponder == nil || window.firstResponder === window {
                if let contentView = window.contentView {
                    window.makeFirstResponder(contentView)
                }
            }
        }
    }

    private func refreshLocalizedWindowTitles() {
        let s = store.settings.strings
        settingsWindow?.title = s.settingsWindowTitle
        if let editorWindow {
            editorWindow.title = (store.activeEditorDraft?.editingEntityID == nil)
                ? s.newEventWindowTitle
                : s.editEventWindowTitle
        }
    }

    public func windowWillClose(_ notification: Notification) {
        guard let win = notification.object as? NSWindow,
              !win.isSheet,
              !(win is NSPanel) else { return }

        if win === settingsWindow {
            win.contentViewController = nil
            win.delegate = nil
            settingsWindow = nil
        } else if win === editorWindow {
            win.contentViewController = nil
            win.delegate = nil
            editorWindow = nil
        }

        removePanelMonitorsIfIdle()
        relieveMemoryIfAllWindowsClosed()
    }

    private func relieveMemoryIfAllWindowsClosed() {
        guard !isTransitioningWindows,
              mainPanel?.isVisible != true,
              editorWindow?.isVisible != true,
              settingsWindow?.isVisible != true,
              desktopWidgetController?.isVisible != true else { return }
        store.trimTransientCachesOnIdle()
        malloc_zone_pressure_relief(nil, 0)
    }

    private func centerWindowOnActiveScreen(_ window: NSWindow) {
        let screen = mainPanel?.screen
            ?? lastAnchorScreen
            ?? NSScreen.screens.first(where: { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) })
            ?? NSScreen.main
        if let visible = screen?.visibleFrame {
            let x = visible.midX - window.frame.width * 0.5
            let y = visible.midY - window.frame.height * 0.5
            window.setFrameOrigin(NSPoint(x: round(x), y: round(y)))
        } else {
            window.center()
        }
    }

    // MARK: - On-Demand Event Monitors (Zero Background Event Taps When Closed)

    private func installActivePanelMonitorsIfNeeded() {
        if globalMouseMonitor == nil {
            globalMouseMonitor = NSEvent.addGlobalMonitorForEvents(
                matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]
            ) { [weak self] _ in
                Task { @MainActor [weak self] in
                    guard let self, self.mainPanel?.isVisible == true, !self.store.isPinned else { return }
                    self.closeMainPanel()
                }
            }
        }

        if localMouseMonitor == nil {
            localMouseMonitor = NSEvent.addLocalMonitorForEvents(
                matching: [.leftMouseDown, .rightMouseDown]
            ) { [weak self] event in
                guard let self else { return event }
                if let win = event.window,
                   win !== self.detailPanel,
                   win !== self.mainPanel,
                   win !== self.statusItem.button?.window,
                   !win.className.contains("Menu"),
                   !win.className.contains("Popup") {
                    if self.detailPanel?.isVisible == true {
                        self.closeDetailSidePanel()
                    }
                    if !self.store.isPinned && self.mainPanel?.isVisible == true {
                        self.closeMainPanel()
                    }
                }
                return event
            }
        }

        if spaceObserver == nil {
            spaceObserver = NSWorkspace.shared.notificationCenter.addObserver(
                forName: NSWorkspace.activeSpaceDidChangeNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor [weak self] in
                    guard let self, self.mainPanel?.isVisible == true, !self.store.isPinned else { return }
                    self.closeMainPanel()
                }
            }
        }

        installLocalKeyMonitorIfNeeded()
    }

    private func installLocalKeyMonitorIfNeeded() {
        guard localKeyMonitor == nil else { return }
        localKeyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            return self.handleLocalKeyDown(event)
        }
    }

    private func removePanelMonitorsIfIdle() {
        if mainPanel?.isVisible != true {
            if let gm = globalMouseMonitor {
                NSEvent.removeMonitor(gm)
                globalMouseMonitor = nil
            }
            if let lm = localMouseMonitor {
                NSEvent.removeMonitor(lm)
                localMouseMonitor = nil
            }
            if let so = spaceObserver {
                NSWorkspace.shared.notificationCenter.removeObserver(so)
                spaceObserver = nil
            }
        }

        if mainPanel?.isVisible != true
            && editorWindow?.isVisible != true
            && settingsWindow?.isVisible != true {
            if let km = localKeyMonitor {
                NSEvent.removeMonitor(km)
                localKeyMonitor = nil
            }
        }
    }

    private func handleLocalKeyDown(_ event: NSEvent) -> NSEvent? {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

        if flags == .command {
            if event.charactersIgnoringModifiers == "," {
                presentSettingsWindow()
                return nil
            }
            if event.charactersIgnoringModifiers?.lowercased() == "n" {
                store.openNewEventEditor(prefillFromQuickEntry: false)
                return nil
            }
        }

        guard let main = mainPanel,
              main.isVisible,
              (main.isKeyWindow || detailPanel?.isKeyWindow == true) else {
            return event
        }

        if let activeWin = NSApp.keyWindow,
           let textView = activeWin.firstResponder as? NSTextView {
            if textView.hasMarkedText() {
                return event
            }
            if Int(event.keyCode) == kVK_Escape {
                activeWin.makeFirstResponder(nil)
                store.isQuickEntryVisible = false
                return nil
            }
            return event
        }

        if flags == .command {
            if Int(event.keyCode) == kVK_LeftArrow {
                store.moveMonth(by: -1)
                return nil
            }
            if Int(event.keyCode) == kVK_RightArrow {
                store.moveMonth(by: 1)
                return nil
            }
        }

        guard flags.isEmpty else { return event }

        switch Int(event.keyCode) {
        case kVK_Escape:
            if detailPanel?.isVisible == true {
                closeDetailSidePanel()
            } else if store.isQuickEntryVisible {
                store.isQuickEntryVisible = false
            } else if store.isYearMonthJumpVisible {
                store.isYearMonthJumpVisible = false
            } else {
                closeMainPanel()
            }
            return nil

        case kVK_Space:
            store.jumpToToday()
            return nil

        case kVK_LeftArrow:
            store.moveSelectedDay(by: -1)
            return nil

        case kVK_RightArrow:
            store.moveSelectedDay(by: 1)
            return nil

        case kVK_UpArrow:
            store.moveSelectedDay(by: -7)
            return nil

        case kVK_DownArrow:
            store.moveSelectedDay(by: 7)
            return nil

        case kVK_ANSI_LeftBracket:
            store.moveMonth(by: -1)
            return nil

        case kVK_ANSI_RightBracket:
            store.moveMonth(by: -1 + 2)
            return nil

        default:
            break
        }

        guard let key = event.charactersIgnoringModifiers?.lowercased() else {
            return event
        }

        switch key {
        case "n":
            store.isQuickEntryVisible.toggle()
            return nil
        case "g":
            store.isYearMonthJumpVisible.toggle()
            return nil
        case "p":
            store.togglePinMode()
            return nil
        case "j":
            store.joinNextUpcomingMeeting()
            return nil
        default:
            return event
        }
    }
}
