import AppKit
import Foundation
import SwiftUI

@MainActor
public final class TokiAppDelegate: NSObject, NSApplicationDelegate {
    private var store: AppStore!
    private var statusBarController: StatusBarController!

    public func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        let appStore = AppStore()
        self.store = appStore
        Self.installStandardEditMenu(language: appStore.settings.resolvedLanguage)
        self.statusBarController = StatusBarController(store: appStore)

        Task { @MainActor in
            await appStore.bootstrapPermissionsAndLoad()
        }
    }

    public func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            store?.handleURLScheme(url)
        }
        statusBarController?.showMainPanel(viaHotKey: true)
    }

    public static func installStandardEditMenu(language: ResolvedLanguage) {
        let s = L10n.strings(for: language)
        let labels = editMenuTitles(for: language)
        let mainMenu = NSMenu()

        let appMenuItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(
            withTitle: L10n.stripInlineShortcutHint(s.quitTokiMenu),
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )
        appMenuItem.submenu = appMenu
        mainMenu.addItem(appMenuItem)

        let editMenuItem = NSMenuItem()
        let editMenu = NSMenu(title: labels.edit)
        editMenu.addItem(withTitle: labels.undo, action: Selector(("undo:")), keyEquivalent: "z")
        editMenu.addItem(withTitle: labels.redo, action: Selector(("redo:")), keyEquivalent: "Z")
        editMenu.addItem(.separator())
        editMenu.addItem(withTitle: labels.cut, action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: labels.copy, action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: labels.paste, action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: labels.selectAll, action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editMenuItem.submenu = editMenu
        mainMenu.addItem(editMenuItem)

        NSApp.mainMenu = mainMenu
    }

    private struct EditMenuTitles {
        let edit: String
        let undo: String
        let redo: String
        let cut: String
        let copy: String
        let paste: String
        let selectAll: String
    }

    private static func editMenuTitles(for language: ResolvedLanguage) -> EditMenuTitles {
        switch language {
        case .zhHans:
            return EditMenuTitles(edit: "编辑", undo: "撤销", redo: "重做", cut: "剪切", copy: "拷贝", paste: "粘贴", selectAll: "全选")
        case .zhHant:
            return EditMenuTitles(edit: "編輯", undo: "還原", redo: "重做", cut: "剪下", copy: "拷貝", paste: "貼上", selectAll: "全選")
        case .ja:
            return EditMenuTitles(edit: "編集", undo: "取り消す", redo: "やり直す", cut: "カット", copy: "コピー", paste: "ペースト", selectAll: "すべてを選択")
        case .ko:
            return EditMenuTitles(edit: "편집", undo: "실행 취소", redo: "실행 복귀", cut: "오려두기", copy: "복사하기", paste: "붙여넣기", selectAll: "전체 선택")
        case .de:
            return EditMenuTitles(edit: "Bearbeiten", undo: "Widerrufen", redo: "Wiederholen", cut: "Ausschneiden", copy: "Kopieren", paste: "Einsetzen", selectAll: "Alles auswählen")
        case .fr:
            return EditMenuTitles(edit: "Édition", undo: "Annuler", redo: "Rétablir", cut: "Couper", copy: "Copier", paste: "Coller", selectAll: "Tout sélectionner")
        case .es:
            return EditMenuTitles(edit: "Edición", undo: "Deshacer", redo: "Rehacer", cut: "Cortar", copy: "Copiar", paste: "Pegar", selectAll: "Seleccionar todo")
        case .pl:
            return EditMenuTitles(edit: "Edycja", undo: "Cofnij", redo: "Przywróć", cut: "Wytnij", copy: "Kopiuj", paste: "Wklej", selectAll: "Zaznacz wszystko")
        case .ptBR:
            return EditMenuTitles(edit: "Editar", undo: "Desfazer", redo: "Refazer", cut: "Cortar", copy: "Copiar", paste: "Colar", selectAll: "Selecionar Tudo")
        case .uk:
            return EditMenuTitles(edit: "Редагування", undo: "Відмінити", redo: "Повторити", cut: "Вирізати", copy: "Скопіювати", paste: "Вставити", selectAll: "Вибрати все")
        case .ru:
            return EditMenuTitles(edit: "Правка", undo: "Отменить", redo: "Повторить", cut: "Вырезать", copy: "Скопировать", paste: "Вставить", selectAll: "Выбрать все")
        case .en:
            return EditMenuTitles(edit: "Edit", undo: "Undo", redo: "Redo", cut: "Cut", copy: "Copy", paste: "Paste", selectAll: "Select All")
        }
    }
}

public enum TokiBootstrap {
    @MainActor
    public static func run() {
        let args = CommandLine.arguments
        if let idx = args.firstIndex(of: "--export-hero-preview"), idx + 1 < args.count {
            let outFile = args[idx + 1]
            exportEnglishHeroPreview(to: outFile)
            return
        }
        if let idx = args.firstIndex(of: "--export-snapshots"), idx + 1 < args.count {
            let outDir = args[idx + 1]
            exportDevelopmentSnapshots(to: outDir)
            return
        }

        let app = NSApplication.shared
        let delegate = TokiAppDelegate()
        app.delegate = delegate
        app.run()
    }

    @MainActor
    private static func exportDevelopmentSnapshots(to directoryPath: String) {
        let app = NSApplication.shared
        app.setActivationPolicy(.prohibited)

        let outURL = URL(fileURLWithPath: directoryPath, isDirectory: true)
        try? FileManager.default.createDirectory(at: outURL, withIntermediateDirectories: true)

        let suiteName = "com.yun.toki.snapshots.\(UUID().uuidString)"
        let tempDefaults = UserDefaults(suiteName: suiteName)!
        defer { tempDefaults.removePersistentDomain(forName: suiteName) }

        let settings = AppSettings(defaults: tempDefaults)
        settings.windowTranslucent = false
        settings.secondaryTimeZoneID = "UTC"

        let store = AppStore(settings: settings)
        let baseDay = Calendar.current.startOfDay(for: Date())
        store.calendarAccess = .authorized

        let sampleMeeting = DetectedMeeting(
            service: .feishu,
            url: URL(string: "https://vc.feishu.cn/j/123456789")!
        )
        let sampleItems: [AgendaItem] = [
            AgendaItem(
                id: "s1",
                entityIdentifier: "s1",
                kind: .event,
                title: "Toki 产品架构评审",
                calendarID: "c1",
                calendarTitle: "工作",
                color: .coralAccent,
                startDate: baseDay.addingTimeInterval(14 * 3600 + 30 * 60),
                endDate: baseDay.addingTimeInterval(15 * 3600 + 30 * 60),
                isAllDay: false,
                isRecurring: true,
                recurrenceOption: .weekly,
                location: "上海外滩 18 号",
                notes: "讨论状态栏悬浮面板、多显示器定位与中式万年历细节。",
                url: sampleMeeting.url,
                meeting: sampleMeeting,
                alertMinutesBefore: 15,
                attendees: [
                    EventAttendeeInfo(id: "a1", name: "Yun", email: "yun@example.com", status: .accepted, isOrganizer: true),
                    EventAttendeeInfo(id: "a2", name: "Alex Chen", email: "alex@example.com", status: .accepted, isCurrentUser: true),
                    EventAttendeeInfo(id: "a3", name: "Sara Lin", email: "sara@example.com", status: .tentative),
                    EventAttendeeInfo(id: "a4", name: "Tom Wu", email: "tom@example.com", status: .pending)
                ]
            ),
            AgendaItem(
                id: "s2",
                entityIdentifier: "s2",
                kind: .reminder(isCompleted: false),
                title: "确认 2027 法定节假日调休数据",
                calendarID: "c2",
                calendarTitle: "待办",
                color: .defaultBlue,
                startDate: baseDay.addingTimeInterval(17 * 3600),
                endDate: baseDay.addingTimeInterval(17 * 3600 + 1800),
                isAllDay: false,
                isRecurring: false,
                location: nil,
                notes: nil,
                url: nil,
                meeting: nil,
                alertMinutesBefore: nil
            ),
            AgendaItem(
                id: "s3",
                entityIdentifier: "s3",
                kind: .event,
                title: "跨年团队聚餐",
                calendarID: "c3",
                calendarTitle: "个人",
                color: .holidayGreen,
                startDate: baseDay.addingTimeInterval(86_400 + 18 * 3600 + 30 * 60),
                endDate: baseDay.addingTimeInterval(86_400 + 20 * 3600 + 30 * 60),
                isAllDay: false,
                isRecurring: false,
                location: "外滩 18 号",
                notes: nil,
                url: nil,
                meeting: nil,
                alertMinutesBefore: 30
            )
        ]
        store.windowItems = sampleItems

        renderSnapshot(
            view: PopoverRootView(store: store),
            appearance: NSAppearance(named: .aqua),
            to: outURL.appendingPathComponent("popover-light.png")
        )

        store.isQuickEntryVisible = true
        store.quickEntryText = "明天 15:00-16:30 季度复盘 /工作"
        renderSnapshot(
            view: PopoverRootView(store: store),
            appearance: NSAppearance(named: .darkAqua),
            to: outURL.appendingPathComponent("popover-dark-quickentry.png")
        )

        renderSnapshot(
            view: EventDetailPopoverView(store: store, item: sampleItems[0], onDismiss: {}),
            appearance: NSAppearance(named: .aqua),
            to: outURL.appendingPathComponent("detail-card.png")
        )

        renderSnapshot(
            view: SettingsWindowView(store: store),
            appearance: NSAppearance(named: .aqua),
            to: outURL.appendingPathComponent("settings-window.png")
        )

        store.settings.appLanguage = .en
        store.isQuickEntryVisible = false
        renderSnapshot(
            view: SettingsWindowView(store: store),
            appearance: NSAppearance(named: .aqua),
            to: outURL.appendingPathComponent("settings-en.png")
        )

        store.settings.appLanguage = .de
        store.settings.holidayRegion = .de
        store.settings.showLunar = false
        store.jumpToYearMonth(year: 2026, month: 12)
        store.rebuildAllDerivedCaches()
        renderSnapshot(
            view: PopoverRootView(store: store),
            appearance: NSAppearance(named: .darkAqua),
            to: outURL.appendingPathComponent("popover-de-dark.png")
        )

        store.settings.appLanguage = .en
        store.settings.holidayRegion = .us
        store.settings.showLunar = false
        store.jumpToYearMonth(year: 2027, month: 11)
        store.rebuildAllDerivedCaches()
        renderSnapshot(
            view: PopoverRootView(store: store),
            appearance: NSAppearance(named: .aqua),
            to: outURL.appendingPathComponent("popover-us-nov.png")
        )

        store.settings.holidayRegion = .cn
        store.settings.showLunar = true
        store.jumpToToday()
        store.rebuildAllDerivedCaches()

        store.settings.appLanguage = .en
        let sampleDraft = EventDraft(
            title: "Weekly Architecture Sync",
            location: "Room 4B",
            startDate: baseDay.addingTimeInterval(10 * 3600),
            endDate: baseDay.addingTimeInterval(11 * 3600),
            recurrenceOption: .weekly,
            recurrenceEndDate: baseDay.addingTimeInterval(30 * 86_400)
        )
        renderSnapshot(
            view: EventEditorWindowView(store: store, initialDraft: sampleDraft, onClose: {}),
            appearance: NSAppearance(named: .aqua),
            to: outURL.appendingPathComponent("editor-recurrence-en.png")
        )

        store.settings.appLanguage = .zhHans
        let widgetData = TokiWidgetSnapshotData.from(store: store)
        renderSnapshot(
            view: TokiDesktopWidgetView(data: widgetData, size: .small, includeCardChrome: true, settings: store.settings),
            appearance: NSAppearance(named: .aqua),
            to: outURL.appendingPathComponent("widget-small.png")
        )
        renderSnapshot(
            view: TokiDesktopWidgetView(data: widgetData, size: .medium, includeCardChrome: true, settings: store.settings),
            appearance: NSAppearance(named: .aqua),
            to: outURL.appendingPathComponent("widget-medium.png")
        )
        renderSnapshot(
            view: TokiDesktopWidgetView(data: widgetData, size: .large, includeCardChrome: true, settings: store.settings),
            appearance: NSAppearance(named: .darkAqua),
            to: outURL.appendingPathComponent("widget-large-dark.png")
        )
    }

    @MainActor
    private static func renderSnapshot<V: View>(view: V, appearance: NSAppearance?, to fileURL: URL) {
        let hosting = NSHostingView(rootView: view)
        if let appearance {
            hosting.appearance = appearance
        }
        hosting.layoutSubtreeIfNeeded()
        var size = hosting.fittingSize
        if size.width < 50 || size.height < 50 {
            size = NSSize(width: 360, height: 520)
        }
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.appearance = appearance
        window.contentView = hosting
        hosting.frame = NSRect(origin: .zero, size: size)
        hosting.layoutSubtreeIfNeeded()

        guard let rep = hosting.bitmapImageRepForCachingDisplay(in: hosting.bounds) else { return }
        hosting.cacheDisplay(in: hosting.bounds, to: rep)
        if let png = rep.representation(using: .png, properties: [:]) {
            try? png.write(to: fileURL)
        }
    }

    @MainActor
    private static func exportEnglishHeroPreview(to outputPath: String) {
        let app = NSApplication.shared
        app.setActivationPolicy(.prohibited)

        let suiteName = "com.yun.toki.hero.\(UUID().uuidString)"
        let tempDefaults = UserDefaults(suiteName: suiteName)!
        defer { tempDefaults.removePersistentDomain(forName: suiteName) }

        let settings = AppSettings(defaults: tempDefaults)
        settings.appLanguage = .en
        settings.windowTranslucent = false
        settings.showPanelHeaderClock = false
        settings.showLunar = false
        settings.showHolidaysAndSolarTerms = false
        settings.weekdaySymbolStyle = .englishShort
        settings.firstWeekday = 1
        settings.showAgendaList = true
        settings.agendaDaysCount = 7
        settings.showAgendaWeekNumber = true

        let store = AppStore(settings: settings)
        store.calendarAccess = .authorized

        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = .current
        let jan1 = cal.date(from: DateComponents(year: 2027, month: 1, day: 1))!
        let jan4 = cal.date(from: DateComponents(year: 2027, month: 1, day: 4))!
        store.displayedMonth = jan1
        store.selectedDate = jan1

        let meetLink = DetectedMeeting(service: .googleMeet, url: URL(string: "https://meet.google.com/abc-defg-hij")!)
        let zoomLink = DetectedMeeting(service: .zoom, url: URL(string: "https://zoom.us/j/9123456789")!)

        store.windowItems = [
            AgendaItem(
                id: "en-1",
                entityIdentifier: "en-1",
                kind: .event,
                title: "Product Architecture Review",
                calendarID: "c1",
                calendarTitle: "Work",
                color: .coralAccent,
                startDate: jan1.addingTimeInterval(10 * 3600 + 30 * 60),
                endDate: jan1.addingTimeInterval(11 * 3600 + 30 * 60),
                isAllDay: false,
                isRecurring: false,
                location: "Google Meet",
                notes: nil,
                url: meetLink.url,
                meeting: meetLink,
                alertMinutesBefore: 15
            ),
            AgendaItem(
                id: "en-2",
                entityIdentifier: "en-2",
                kind: .event,
                title: "Global Infra Sync with Tokyo",
                calendarID: "c2",
                calendarTitle: "Engineering",
                color: .defaultBlue,
                startDate: jan1.addingTimeInterval(15 * 3600),
                endDate: jan1.addingTimeInterval(16 * 3600),
                isAllDay: false,
                isRecurring: false,
                location: "Zoom",
                notes: nil,
                url: zoomLink.url,
                meeting: zoomLink,
                alertMinutesBefore: 10
            ),
            AgendaItem(
                id: "en-3",
                entityIdentifier: "en-3",
                kind: .reminder(isCompleted: false),
                title: "Publish Toki v0.0.2 Release",
                calendarID: "c3",
                calendarTitle: "Tasks",
                color: .holidayGreen,
                startDate: jan1.addingTimeInterval(17 * 3600),
                endDate: jan1.addingTimeInterval(17 * 3600 + 1800),
                isAllDay: false,
                isRecurring: false,
                location: nil,
                notes: nil,
                url: nil,
                meeting: nil,
                alertMinutesBefore: nil
            ),
            AgendaItem(
                id: "en-4",
                entityIdentifier: "en-4",
                kind: .event,
                title: "Q1 Roadmap Kickoff",
                calendarID: "c4",
                calendarTitle: "Strategy",
                color: .workdayAmber,
                startDate: jan4.addingTimeInterval(9 * 3600 + 30 * 60),
                endDate: jan4.addingTimeInterval(10 * 3600 + 30 * 60),
                isAllDay: false,
                isRecurring: false,
                location: "Room 4B",
                notes: nil,
                url: nil,
                meeting: nil,
                alertMinutesBefore: 15
            )
        ]

        guard let lightCard = renderRetinaCardCGImage(view: PopoverRootView(store: store), appearance: NSAppearance(named: .aqua)),
              let darkCard = renderRetinaCardCGImage(view: PopoverRootView(store: store), appearance: NSAppearance(named: .darkAqua)) else {
            return
        }

        let pxW = 1744
        let pxH = 1308
        guard let canvasRep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: pxW,
            pixelsHigh: pxH,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else { return }

        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: canvasRep)
        guard let ctx = NSGraphicsContext.current?.cgContext else {
            NSGraphicsContext.restoreGraphicsState()
            return
        }

        let fullRect = CGRect(x: 0, y: 0, width: CGFloat(pxW), height: CGFloat(pxH))
        let outerPath = CGPath(roundedRect: fullRect, cornerWidth: 44, cornerHeight: 44, transform: nil)
        ctx.saveGState()
        ctx.addPath(outerPath)
        ctx.clip()

        let space = CGColorSpaceCreateDeviceRGB()
        let bgColors = [
            CGColor(red: 0.980, green: 0.945, blue: 0.925, alpha: 1.0),
            CGColor(red: 0.948, green: 0.956, blue: 0.974, alpha: 1.0)
        ] as CFArray
        if let grad = CGGradient(colorsSpace: space, colors: bgColors, locations: [0.0, 1.0]) {
            ctx.drawLinearGradient(
                grad,
                start: CGPoint(x: 0, y: CGFloat(pxH)),
                end: CGPoint(x: CGFloat(pxW), y: 0),
                options: []
            )
        }

        let cardW = CGFloat(lightCard.width)
        let cardH = CGFloat(lightCard.height)
        let gap: CGFloat = 92
        let totalW = cardW * 2 + gap
        let leftX = round((CGFloat(pxW) - totalW) * 0.5)
        let rightX = leftX + cardW + gap
        let cardY = round((CGFloat(pxH) - cardH) * 0.5)

        let leftRect = CGRect(x: leftX, y: cardY, width: cardW, height: cardH)
        let rightRect = CGRect(x: rightX, y: cardY, width: cardW, height: cardH)

        for (rect, cgImg) in [(leftRect, lightCard), (rightRect, darkCard)] {
            ctx.saveGState()
            ctx.setShadow(
                offset: CGSize(width: 0, height: -16),
                blur: 44,
                color: CGColor(red: 0.08, green: 0.10, blue: 0.16, alpha: 0.16)
            )
            let shadowPath = CGPath(roundedRect: rect.insetBy(dx: 2, dy: 2), cornerWidth: 28, cornerHeight: 28, transform: nil)
            ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.01))
            ctx.addPath(shadowPath)
            ctx.fillPath()
            ctx.draw(cgImg, in: rect)
            ctx.restoreGState()
        }

        ctx.restoreGState()
        NSGraphicsContext.restoreGraphicsState()

        let outURL = URL(fileURLWithPath: outputPath)
        try? FileManager.default.createDirectory(at: outURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        if let png = canvasRep.representation(using: .png, properties: [:]) {
            try? png.write(to: outURL, options: .atomic)
        }
    }

    @MainActor
    private static func renderRetinaCardCGImage<V: View>(view: V, appearance: NSAppearance?) -> CGImage? {
        let hosting = NSHostingView(rootView: view)
        if let appearance {
            hosting.appearance = appearance
        }
        hosting.layoutSubtreeIfNeeded()
        var ptSize = hosting.fittingSize
        if ptSize.width < 50 || ptSize.height < 50 {
            ptSize = NSSize(width: 346, height: 540)
        }
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: ptSize),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.appearance = appearance
        window.contentView = hosting
        hosting.frame = NSRect(origin: .zero, size: ptSize)
        hosting.layoutSubtreeIfNeeded()

        let scale: CGFloat = 2.0
        let pxW = Int(round(ptSize.width * scale))
        let pxH = Int(round(ptSize.height * scale))
        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: pxW,
            pixelsHigh: pxH,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else { return nil }
        rep.size = ptSize
        hosting.cacheDisplay(in: hosting.bounds, to: rep)
        return rep.cgImage
    }
}
