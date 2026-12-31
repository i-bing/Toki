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
                isRecurring: false,
                location: "飞书会议",
                notes: "讨论状态栏悬浮面板、多显示器定位与中式万年历细节。",
                url: sampleMeeting.url,
                meeting: sampleMeeting,
                alertMinutesBefore: 15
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
        renderSnapshot(
            view: PopoverRootView(store: store),
            appearance: NSAppearance(named: .darkAqua),
            to: outURL.appendingPathComponent("popover-de-dark.png")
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
}
