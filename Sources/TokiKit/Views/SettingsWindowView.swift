import AppKit
import Carbon
import SwiftUI

public struct SettingsWindowView: View {
    @Bindable var store: AppStore
    @LocalState private var selectedTab: SettingsTab = .general
    @LocalState private var isManagingCalendarsSheet: Bool = false

    public enum SettingsTab: String, CaseIterable, Identifiable {
        case general = "通用"
        case calendar = "日历"
        case schedule = "日程"
        case menuBar = "菜单栏"
        case about = "关于"

        public var id: String { rawValue }

        public var icon: String {
            switch self {
            case .general: return "gearshape"
            case .calendar: return "calendar"
            case .schedule: return "list.bullet.rectangle"
            case .menuBar: return "menubar.rectangle"
            case .about: return "info.circle"
            }
        }
    }

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        VStack(spacing: 0) {
            // Top Calendar 4.5 5-Tab Header Bar (s4.jpg & s5.jpg)
            HStack(spacing: 14) {
                ForEach(SettingsTab.allCases) { tab in
                    Button {
                        selectedTab = tab
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 18, weight: .medium))
                            Text(tab.rawValue)
                                .font(.system(size: 11, weight: .medium))
                        }
                        .foregroundStyle(selectedTab == tab ? RGBColor.coralAccent.swiftUIColor : .secondary)
                        .frame(width: 58, height: 48)
                        .background(
                            selectedTab == tab
                                ? RGBColor.coralAccent.swiftUIColor.opacity(0.13)
                                : Color.clear,
                            in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 10)
            .padding(.bottom, 10)

            Divider()

            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 18) {
                    switch selectedTab {
                    case .general:
                        generalTabContent
                    case .calendar:
                        calendarTabContent
                    case .schedule:
                        scheduleTabContent
                    case .menuBar:
                        menuBarTabContent
                    case .about:
                        aboutTabContent
                    }
                }
                .padding(22)
            }
        }
        .frame(width: 480, height: 500)
        .sheet(isPresented: $isManagingCalendarsSheet) {
            calendarSourcesSheet
        }
    }

    // MARK: - Tab 1: 通用 (General — s5.jpg)

    private var generalTabContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            settingsGroup(title: "应用程序") {
                settingsRow("开机启动") {
                    Toggle("", isOn: $store.settings.launchAtLogin)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
            }

            settingsGroup(title: "快捷键") {
                settingsRow("启用全局呼出热键") {
                    Toggle("", isOn: $store.settings.globalHotKeyEnabled)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                Divider()
                settingsRow("打开 / 收起 Toki") {
                    HotKeyRecorderButton(
                        keyCode: $store.settings.globalHotKeyCode,
                        modifiers: $store.settings.globalHotKeyModifiers,
                        displayText: store.settings.globalHotKeyDisplayString
                    )
                }
                Divider()
                VStack(alignment: .leading, spacing: 4) {
                    Text("面板内键盘导航流")
                        .font(.system(size: 12.5, weight: .medium))
                    Text("Space 回到今天 · ←/→ 前后一天 · ↑/↓ 前后一周 · [/] 前后一月 · N 自然语言新建 · G 年月跳转 · P 钉住桌面 · J 一键入会")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 4)
            }

            settingsGroup(title: "外观") {
                settingsRow("主题模式") {
                    Picker("", selection: $store.settings.appearanceMode) {
                        ForEach(AppearanceMode.allCases) { mode in
                            Text(mode.label).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 180)
                }
                Divider()
                settingsRow("窗口毛玻璃透明") {
                    Toggle("", isOn: $store.settings.windowTranslucent)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                if store.settings.windowTranslucent {
                    Divider()
                    settingsRow("背景材质") {
                        Picker("", selection: $store.settings.popoverMaterial) {
                            ForEach(PopoverMaterialOption.allCases) { mat in
                                Text(mat.label).tag(mat)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 160)
                    }
                }
            }
        }
    }

    // MARK: - Tab 2: 日历 (Calendar — s5.jpg + holiday-cn sync)

    private var calendarTabContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            settingsGroup(title: "日历视图") {
                settingsRow("星期开始于") {
                    Picker("", selection: $store.settings.firstWeekday) {
                        Text("星期日").tag(1)
                        Text("星期一").tag(2)
                        Text("星期六").tag(7)
                    }
                    .labelsHidden()
                    .frame(width: 130)
                }
                Divider()
                settingsRow("星期符号样式") {
                    Picker("", selection: $store.settings.weekdaySymbolStyle) {
                        ForEach(WeekdaySymbolStyle.allCases) { style in
                            Text(style.label).tag(style)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 150)
                }
                Divider()
                settingsRow("显示事件彩色圆点") {
                    Toggle("", isOn: $store.settings.showEventDots)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                Divider()
                settingsRow("月历左侧显示周数列") {
                    Toggle("", isOn: $store.settings.showGridWeekNumbers)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                Divider()
                settingsRow("记住上次展示的月份") {
                    Toggle("", isOn: $store.settings.rememberLastMonth)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
            }

            settingsGroup(title: "中式农历与法定节假日") {
                settingsRow("显示农历") {
                    Toggle("", isOn: $store.settings.showLunar)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                Divider()
                settingsRow("显示二十四节气与法定休/班角标") {
                    Toggle("", isOn: $store.settings.showHolidaysAndSolarTerms)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                Divider()
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("国务院法定放假调休数据（内置 2024–2027）")
                            .font(.system(size: 12.5))
                        Spacer()
                        Button(store.isSyncingHolidays ? "同步中…" : "在线更新数据") {
                            Task { await store.syncLatestHolidays() }
                        }
                        .disabled(store.isSyncingHolidays)
                        .controlSize(.small)
                    }
                    if let msg = store.holidaySyncStatusMessage {
                        Text(msg)
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    // MARK: - Tab 3: 日程 (Schedule — s5.jpg + Apple Reminders)

    private var scheduleTabContent: some View {
        let writableEventCalendars = store.calendarSources.filter { !$0.isReminderList && $0.isEditable }

        return VStack(alignment: .leading, spacing: 18) {
            settingsGroup(title: "议程列表") {
                settingsRow("显示日程列表（关闭则为紧凑日历模式）") {
                    Toggle("", isOn: $store.settings.showAgendaList)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                if store.settings.showAgendaList {
                    Divider()
                    settingsRow("日程展示天数") {
                        Picker("", selection: $store.settings.agendaDaysCount) {
                            Text("1 天").tag(1)
                            Text("3 天").tag(3)
                            Text("5 天").tag(5)
                            Text("7 天").tag(7)
                            Text("14 天").tag(14)
                            Text("30 天").tag(30)
                        }
                        .labelsHidden()
                        .frame(width: 110)
                        .onChange(of: store.settings.agendaDaysCount) { _, _ in
                            store.scheduleEventReload()
                        }
                    }
                    Divider()
                    settingsRow("分组头显示周数") {
                        Toggle("", isOn: $store.settings.showAgendaWeekNumber)
                            .labelsHidden()
                            .toggleStyle(.switch)
                            .tint(RGBColor.coralAccent.swiftUIColor)
                    }
                }
                Divider()
                settingsRow("同屏整合系统「提醒事项」待办") {
                    Toggle("", isOn: $store.settings.includeReminders)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                        .onChange(of: store.settings.includeReminders) { _, enabled in
                            Task {
                                if enabled && store.reminderAccess == .notDetermined {
                                    await store.requestReminderPermissionExplicitly()
                                } else {
                                    await store.reloadEventKitData()
                                }
                            }
                        }
                }
            }

            settingsGroup(title: "新建日程默认值") {
                settingsRow("默认日历") {
                    Picker("", selection: $store.settings.defaultCalendarID) {
                        Text("跟随系统默认").tag("")
                        ForEach(writableEventCalendars) { cal in
                            Text("● \(cal.title)").tag(cal.id)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 170)
                }
                Divider()
                settingsRow("默认日程时长") {
                    Picker("", selection: $store.settings.defaultEventDurationMinutes) {
                        Text("15 分钟").tag(15)
                        Text("30 分钟").tag(30)
                        Text("45 分钟").tag(45)
                        Text("1 小时").tag(60)
                        Text("1.5 小时").tag(90)
                        Text("2 小时").tag(120)
                    }
                    .labelsHidden()
                    .frame(width: 120)
                }
            }

            settingsGroup(title: "系统同步与账户日历管理") {
                settingsRow("日历访问授权") {
                    permissionStatusBadge(
                        state: store.calendarAccess,
                        onAction: { Task { await store.requestCalendarPermissionExplicitly() } }
                    )
                }
                Divider()
                settingsRow("提醒事项访问授权") {
                    permissionStatusBadge(
                        state: store.reminderAccess,
                        onAction: { Task { await store.requestReminderPermissionExplicitly() } }
                    )
                }
                Divider()
                settingsRow("已订阅日历筛选（iCloud / Google / Exchange 等）") {
                    Button("管理 (\(store.calendarSources.count - store.settings.hiddenCalendarIDs.count)/\(store.calendarSources.count))") {
                        isManagingCalendarsSheet = true
                    }
                    .controlSize(.small)
                }
            }
        }
    }

    // MARK: - Tab 4: 菜单栏 (Menu Bar & Clock — s4.jpg + Calendr Multi-Timezone & Countdown)

    private var menuBarTabContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            settingsGroup(title: "菜单栏展示") {
                settingsRow("菜单栏模式") {
                    Picker("", selection: $store.settings.menuBarDisplayMode) {
                        ForEach(MenuBarDisplayMode.allCases) { mode in
                            Text(mode.label).tag(mode)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 150)
                    .onChange(of: store.settings.menuBarDisplayMode) { _, _ in
                        store.onStatusBarNeedsRefresh?()
                    }
                }

                if store.settings.menuBarDisplayMode != .clockOnly {
                    Divider()
                    settingsRow("动态日期图标样式") {
                        Picker("", selection: $store.settings.menuBarIconStyle) {
                            ForEach(MenuBarIconStyle.allCases) { style in
                                Text(style.label).tag(style)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 165)
                        .onChange(of: store.settings.menuBarIconStyle) { _, _ in
                            store.onStatusBarNeedsRefresh?()
                        }
                    }
                }

                Divider()
                settingsRow("显示下一场会议标题与倒计时") {
                    Toggle("", isOn: $store.settings.menuBarShowNextEvent)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                        .onChange(of: store.settings.menuBarShowNextEvent) { _, _ in
                            store.onStatusBarNeedsRefresh?()
                        }
                }
            }

            if store.settings.menuBarDisplayMode != .iconOnly {
                settingsGroup(title: "状态栏时钟与多时区") {
                    settingsRow("启用自定义格式（支持 Emoji 与多时区）") {
                        Toggle("", isOn: $store.settings.useCustomMenuBarFormat)
                            .labelsHidden()
                            .toggleStyle(.switch)
                            .tint(RGBColor.coralAccent.swiftUIColor)
                            .onChange(of: store.settings.useCustomMenuBarFormat) { _, _ in
                                store.restartClockLoop()
                                store.onStatusBarNeedsRefresh?()
                            }
                    }

                    if store.settings.useCustomMenuBarFormat {
                        Divider()
                        VStack(alignment: .leading, spacing: 6) {
                            TextField("例如：MM月dd日 EEE HH:mm | HH:mm@UTC 'UTC'", text: $store.settings.customMenuBarFormat)
                                .textFieldStyle(.roundedBorder)
                                .font(.system(size: 12, design: .monospaced))
                                .onChange(of: store.settings.customMenuBarFormat) { _, _ in
                                    store.restartClockLoop()
                                    store.onStatusBarNeedsRefresh?()
                                }
                            HStack(spacing: 6) {
                                Text("快捷模板：")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                                presetFormatButton("标准中文", format: "M月d日 EEE HH:mm")
                                presetFormatButton("含秒钟", format: "EEE M月d日 HH:mm:ss")
                                presetFormatButton("双时区 UTC", format: "HH:mm | HH:mm@UTC 'UTC'")
                                presetFormatButton("美东联动", format: "HH:mm | HH:mm@America/New_York 'NY'")
                            }
                        }
                        .padding(.vertical, 4)
                    } else {
                        Divider()
                        settingsRow("显示日期") {
                            Toggle("", isOn: $store.settings.menuBarShowDate)
                                .labelsHidden()
                                .toggleStyle(.switch)
                                .tint(RGBColor.coralAccent.swiftUIColor)
                                .onChange(of: store.settings.menuBarShowDate) { _, _ in store.onStatusBarNeedsRefresh?() }
                        }
                        Divider()
                        settingsRow("显示星期") {
                            Toggle("", isOn: $store.settings.menuBarShowWeekday)
                                .labelsHidden()
                                .toggleStyle(.switch)
                                .tint(RGBColor.coralAccent.swiftUIColor)
                                .onChange(of: store.settings.menuBarShowWeekday) { _, _ in store.onStatusBarNeedsRefresh?() }
                        }
                        Divider()
                        settingsRow("使用 24 小时制") {
                            Toggle("", isOn: $store.settings.menuBarUse24Hour)
                                .labelsHidden()
                                .toggleStyle(.switch)
                                .tint(RGBColor.coralAccent.swiftUIColor)
                                .onChange(of: store.settings.menuBarUse24Hour) { _, _ in store.onStatusBarNeedsRefresh?() }
                        }
                        if !store.settings.menuBarUse24Hour {
                            Divider()
                            settingsRow("显示上午 / 下午") {
                                Toggle("", isOn: $store.settings.menuBarShowAMPM)
                                    .labelsHidden()
                                    .toggleStyle(.switch)
                                    .tint(RGBColor.coralAccent.swiftUIColor)
                                    .onChange(of: store.settings.menuBarShowAMPM) { _, _ in store.onStatusBarNeedsRefresh?() }
                            }
                        }
                        Divider()
                        settingsRow("显示秒钟") {
                            Toggle("", isOn: $store.settings.menuBarShowSeconds)
                                .labelsHidden()
                                .toggleStyle(.switch)
                                .tint(RGBColor.coralAccent.swiftUIColor)
                                .onChange(of: store.settings.menuBarShowSeconds) { _, _ in
                                    store.restartClockLoop()
                                    store.onStatusBarNeedsRefresh?()
                                }
                        }
                    }
                }
            }

            settingsGroup(title: "面板顶部精准时钟条") {
                settingsRow("在弹出面板顶部显示大号时钟与干支农历") {
                    Toggle("", isOn: $store.settings.showPanelHeaderClock)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                if store.settings.showPanelHeaderClock {
                    Divider()
                    settingsRow("面板副时区（留空隐藏，如 UTC / Asia/Tokyo）") {
                        TextField("如 UTC", text: $store.settings.secondaryTimeZoneID)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 150)
                    }
                }
            }
        }
    }

    // MARK: - Tab 5: 关于 (About)

    private var aboutTabContent: some View {
        VStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.94, green: 0.36, blue: 0.28),
                                Color(red: 0.82, green: 0.23, blue: 0.20)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 68, height: 68)
                    .shadow(color: RGBColor.coralAccent.swiftUIColor.opacity(0.35), radius: 8, y: 4)

                VStack(spacing: 0) {
                    Text("TOKI")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white.opacity(0.85))
                    Text("\(Calendar.current.component(.day, from: store.now))")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }
            }
            .padding(.top, 8)

            Text("Toki")
                .font(.system(size: 20, weight: .bold, design: .rounded))

            let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.0.1"
            Text("版本 \(appVersion) · Swift 6 原生构建 (macOS 15+)")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 8) {
                Label("纯本地零追踪运行：直接通过系统 EventKit 双向同步所有日历与提醒事项", systemImage: "lock.shield")
                Label("内置农历、天干地支生肖、Meeus 天文二十四节气与国务院法定班休角标", systemImage: "sparkles")
                Label("中英双语自然语言日程速记 + 腾讯会议 / 飞书 / 钉钉 / Zoom / Teams 一键入会", systemImage: "video")
                Label("支持外部自动化跳转：open toki://date/2026-12-31 或 toki://today", systemImage: "link")
                Label("致敬 MacCalendar (macCal)、Calendr、Itsycal 与 Top Calendar 的优秀交互设计", systemImage: "heart")
            }
            .font(.system(size: 12))
            .foregroundStyle(.secondary)
            .padding(14)
            .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 10))
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Subscribed Calendar Management Sheet

    private var calendarSourcesSheet: some View {
        let grouped = Dictionary(grouping: store.calendarSources, by: \.accountName)
        let sortedAccounts = grouped.keys.sorted()

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("管理显示的日历与待办列表")
                    .font(.system(size: 15, weight: .bold))
                Spacer()
                Button("完成") {
                    isManagingCalendarsSheet = false
                }
                .buttonStyle(.borderedProminent)
                .tint(RGBColor.coralAccent.swiftUIColor)
                .controlSize(.small)
            }

            if store.calendarSources.isEmpty {
                Text("暂未读取到日历源，请先确认已开启系统日历或提醒事项访问权限。")
                    .font(.system(size: 12.5))
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 24)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(sortedAccounts, id: \.self) { account in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(account)
                                    .font(.system(size: 11.5, weight: .semibold))
                                    .foregroundStyle(.secondary)

                                ForEach(grouped[account] ?? []) { source in
                                    let isVisible = !store.settings.hiddenCalendarIDs.contains(source.id)
                                    HStack(spacing: 8) {
                                        Toggle(isOn: Binding(
                                            get: { isVisible },
                                            set: { _ in store.toggleCalendarVisibility(id: source.id) }
                                        )) {
                                            HStack(spacing: 6) {
                                                Circle()
                                                    .fill(source.color.swiftUIColor)
                                                    .frame(width: 9, height: 9)
                                                Text(source.title)
                                                    .font(.system(size: 13))
                                            }
                                        }
                                        .toggleStyle(.checkbox)
                                        Spacer()
                                    }
                                }
                            }
                        }
                    }
                }
                .frame(maxHeight: 280)
            }
        }
        .padding(18)
        .frame(width: 360)
    }

    // MARK: - Reusable Building Blocks

    private func settingsGroup<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
                .padding(.leading, 4)

            VStack(alignment: .leading, spacing: 8) {
                content()
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color(nsColor: .controlBackgroundColor))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(Color.primary.opacity(0.07), lineWidth: 1)
                    )
            )
        }
    }

    private func settingsRow<Control: View>(_ label: String, @ViewBuilder control: () -> Control) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13))
            Spacer()
            control()
        }
    }

    private func presetFormatButton(_ title: String, format: String) -> some View {
        Button(title) {
            store.settings.customMenuBarFormat = format
            store.restartClockLoop()
            store.onStatusBarNeedsRefresh?()
        }
        .buttonStyle(.bordered)
        .controlSize(.mini)
    }

    @ViewBuilder
    private func permissionStatusBadge(state: EventAccessState, onAction: @escaping () -> Void) -> some View {
        switch state {
        case .authorized:
            Text("已授权")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.green)
        case .notDetermined:
            Button("请求授权", action: onAction)
                .controlSize(.small)
        case .denied:
            Button("前往系统设置开启", action: onAction)
                .controlSize(.small)
        }
    }
}

// MARK: - Interactive Global HotKey Recorder Button

private struct HotKeyRecorderButton: View {
    @Binding var keyCode: UInt32
    @Binding var modifiers: UInt32
    let displayText: String

    @LocalState private var isRecording: Bool = false
    @LocalState private var monitor: Any? = nil

    var body: some View {
        Button {
            if isRecording {
                stopRecording()
            } else {
                startRecording()
            }
        } label: {
            Text(isRecording ? "请按下组合键 (Esc 取消)…" : displayText)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
        }
        .buttonStyle(.bordered)
        .tint(isRecording ? RGBColor.coralAccent.swiftUIColor : nil)
        .onDisappear {
            stopRecording()
        }
    }

    private func startRecording() {
        isRecording = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if event.keyCode == UInt16(kVK_Escape) {
                stopRecording()
                return nil
            }

            let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
            var carbonMods: UInt32 = 0
            if flags.contains(.command) { carbonMods |= UInt32(cmdKey) }
            if flags.contains(.option) { carbonMods |= UInt32(optionKey) }
            if flags.contains(.control) { carbonMods |= UInt32(controlKey) }
            if flags.contains(.shift) { carbonMods |= UInt32(shiftKey) }

            // Require at least one modifier key so normal typing is never hijacked
            guard carbonMods != 0 else {
                return nil
            }

            keyCode = UInt32(event.keyCode)
            modifiers = carbonMods
            stopRecording()
            return nil
        }
    }

    private func stopRecording() {
        isRecording = false
        if let monitor {
            NSEvent.removeMonitor(monitor)
            self.monitor = nil
        }
    }
}
