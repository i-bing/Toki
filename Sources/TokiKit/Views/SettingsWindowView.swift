import AppKit
import Carbon
import SwiftUI

public struct SettingsWindowView: View {
    @Bindable var store: AppStore
    @LocalState private var selectedTab: SettingsTab = .general
    @LocalState private var isManagingCalendarsSheet: Bool = false

    public enum SettingsTab: String, CaseIterable, Identifiable {
        case general
        case calendar
        case schedule
        case menuBar
        case about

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

        public func title(in s: L10nStrings) -> String {
            switch self {
            case .general: return s.tabGeneral
            case .calendar: return s.tabCalendar
            case .schedule: return s.tabSchedule
            case .menuBar: return s.tabMenuBar
            case .about: return s.tabAbout
            }
        }
    }

    public init(store: AppStore) {
        self.store = store
        let savedTab = SettingsTab(rawValue: store.lastSelectedSettingsTabRawValue) ?? .general
        self._selectedTab = LocalState(wrappedValue: savedTab)
    }

    private var lang: ResolvedLanguage {
        store.settings.resolvedLanguage
    }

    private var s: L10nStrings {
        store.settings.strings
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                ForEach(SettingsTab.allCases) { tab in
                    Button {
                        selectedTab = tab
                        store.lastSelectedSettingsTabRawValue = tab.rawValue
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 18, weight: .medium))
                            Text(tab.title(in: s))
                                .font(.system(size: 11, weight: .medium))
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                        .foregroundStyle(selectedTab == tab ? RGBColor.coralAccent.swiftUIColor : .secondary)
                        .padding(.horizontal, 6)
                        .frame(minWidth: 74, minHeight: 48)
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
        .frame(width: 500, height: 520)
        .environment(\.locale, lang.locale)
        .sheet(isPresented: $isManagingCalendarsSheet) {
            calendarSourcesSheet
        }
    }

    // MARK: - Tab 1: General

    private var generalTabContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            settingsGroup(title: s.groupApplication) {
                settingsRow(s.languageLabel) {
                    Picker("", selection: $store.settings.appLanguage) {
                        ForEach(AppLanguage.allCases) { option in
                            Text(option.displayName).tag(option)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 190)
                    .onChange(of: store.settings.appLanguage) { _, _ in
                        store.resetHolidaySyncStateOnRegionChange()
                    }
                }
                Divider()
                settingsRow(s.launchAtLogin) {
                    Toggle("", isOn: $store.settings.launchAtLogin)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
            }

            settingsGroup(title: s.groupShortcuts) {
                settingsRow(s.enableGlobalHotKey) {
                    Toggle("", isOn: $store.settings.globalHotKeyEnabled)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                Divider()
                settingsRow(s.toggleTokiHotKey) {
                    HotKeyRecorderButton(
                        keyCode: $store.settings.globalHotKeyCode,
                        modifiers: $store.settings.globalHotKeyModifiers,
                        displayText: store.settings.globalHotKeyDisplayString,
                        recordingPrompt: s.recordShortcutPrompt
                    )
                }
                Divider()
                VStack(alignment: .leading, spacing: 4) {
                    Text(s.keyboardNavigationTitle)
                        .font(.system(size: 12.5, weight: .medium))
                    Text(s.keyboardNavigationDesc)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 4)
            }

            settingsGroup(title: s.groupAppearance) {
                settingsRow(s.themeMode) {
                    Picker("", selection: $store.settings.appearanceMode) {
                        ForEach(AppearanceMode.allCases) { mode in
                            Text(mode.label(in: s)).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 210)
                }
                Divider()
                settingsRow(s.windowTranslucent) {
                    Toggle("", isOn: $store.settings.windowTranslucent)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                if store.settings.windowTranslucent {
                    Divider()
                    settingsRow(s.backgroundMaterial) {
                        Picker("", selection: $store.settings.popoverMaterial) {
                            ForEach(PopoverMaterialOption.allCases) { mat in
                                Text(mat.label(in: lang)).tag(mat)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 170)
                    }
                }
            }

            settingsGroup(title: s.groupDesktopWidget) {
                settingsRow(s.showDesktopWidgetToggle) {
                    Toggle("", isOn: $store.settings.showDesktopWidget)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                if store.settings.showDesktopWidget {
                    Divider()
                    settingsRow(s.widgetSizeLabel) {
                        Picker("", selection: $store.settings.desktopWidgetSize) {
                            ForEach(TokiWidgetSize.allCases) { sizeOpt in
                                Text(L10n.widgetSizeName(sizeOpt, language: lang)).tag(sizeOpt)
                            }
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 210)
                    }
                }
            }
        }
    }

    // MARK: - Tab 2: Calendar

    private var calendarTabContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            settingsGroup(title: s.groupCalendarView) {
                settingsRow(s.weekStartsOn) {
                    Picker("", selection: $store.settings.firstWeekday) {
                        Text(s.sunday).tag(1)
                        Text(s.monday).tag(2)
                        Text(s.saturday).tag(7)
                    }
                    .labelsHidden()
                    .frame(width: 150)
                }
                Divider()
                settingsRow(s.weekdaySymbolStyleLabel) {
                    Picker("", selection: $store.settings.weekdaySymbolStyle) {
                        ForEach(WeekdaySymbolStyle.allCases) { style in
                            Text(style.label(in: s)).tag(style)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 175)
                }
                Divider()
                settingsRow(s.showEventDots) {
                    Toggle("", isOn: $store.settings.showEventDots)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                Divider()
                settingsRow(s.showWeekNumbersColumn) {
                    Toggle("", isOn: $store.settings.showGridWeekNumbers)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                Divider()
                settingsRow(s.rememberLastMonth) {
                    Toggle("", isOn: $store.settings.rememberLastMonth)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
            }

            settingsGroup(title: s.groupLunarAndHolidays) {
                settingsRow(s.holidayRegionLabel) {
                    Picker("", selection: $store.settings.holidayRegion) {
                        Text(
                            L10n.holidayRegionName(
                                .system,
                                language: lang,
                                resolvedAutoRegion: HolidayRegion.system.resolved(for: store.settings.appLanguage)
                            )
                        )
                            .tag(HolidayRegion.system)
                        Divider()
                        ForEach(HolidayRegion.concreteRegions) { region in
                            Text(L10n.holidayRegionName(region, language: lang))
                                .tag(region)
                        }
                        Divider()
                        Text(L10n.holidayRegionName(.none, language: lang))
                            .tag(HolidayRegion.none)
                    }
                    .labelsHidden()
                    .frame(width: 210)
                    .onChange(of: store.settings.holidayRegion) { _, _ in
                        store.resetHolidaySyncStateOnRegionChange()
                    }
                }
                Divider()
                settingsRow(s.showLunarCalendar) {
                    Toggle("", isOn: $store.settings.showLunar)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                Divider()
                settingsRow(s.showSolarTermsAndHolidays) {
                    Toggle("", isOn: $store.settings.showHolidaysAndSolarTerms)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                if store.settings.resolvedHolidayRegion != .none {
                    Divider()
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(L10n.statutoryScheduleDescription(region: store.settings.resolvedHolidayRegion, language: lang))
                                .font(.system(size: 12.5))
                            Spacer()
                            Button(store.isSyncingHolidays ? s.syncingButton : s.syncOnlineButton) {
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
    }

    // MARK: - Tab 3: Schedule

    private var scheduleTabContent: some View {
        let writableEventCalendars = store.calendarSources.filter { !$0.isReminderList && $0.isEditable }

        return VStack(alignment: .leading, spacing: 18) {
            settingsGroup(title: s.groupAgendaList) {
                settingsRow(s.showAgendaListToggle) {
                    Toggle("", isOn: $store.settings.showAgendaList)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                if store.settings.showAgendaList {
                    Divider()
                    settingsRow(s.agendaDaysSpan) {
                        Picker("", selection: $store.settings.agendaDaysCount) {
                            ForEach([1, 3, 5, 7, 14, 30], id: \.self) { count in
                                Text(L10n.formatDaysOption(count, language: lang)).tag(count)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 125)
                        .onChange(of: store.settings.agendaDaysCount) { _, _ in
                            store.scheduleEventReload()
                        }
                    }
                    Divider()
                    settingsRow(s.showWeekInSectionHeader) {
                        Toggle("", isOn: $store.settings.showAgendaWeekNumber)
                            .labelsHidden()
                            .toggleStyle(.switch)
                            .tint(RGBColor.coralAccent.swiftUIColor)
                    }
                }
                Divider()
                settingsRow(s.integrateRemindersToggle) {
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

            settingsGroup(title: s.groupNewEventDefaults) {
                settingsRow(s.defaultCalendarLabel) {
                    Picker("", selection: $store.settings.defaultCalendarID) {
                        Text(s.followSystemDefault).tag("")
                        ForEach(writableEventCalendars) { cal in
                            Text("● \(cal.title)").tag(cal.id)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 185)
                }
                Divider()
                settingsRow(s.defaultDurationLabel) {
                    Picker("", selection: $store.settings.defaultEventDurationMinutes) {
                        ForEach([15, 30, 45, 60, 90, 120], id: \.self) { mins in
                            Text(L10n.formatDuration(minutes: mins, language: lang)).tag(mins)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 130)
                }
            }

            settingsGroup(title: s.groupSystemSync) {
                settingsRow(s.calendarPermissionLabel) {
                    permissionStatusBadge(
                        state: store.calendarAccess,
                        onAction: { Task { await store.requestCalendarPermissionExplicitly() } }
                    )
                }
                Divider()
                settingsRow(s.reminderPermissionLabel) {
                    permissionStatusBadge(
                        state: store.reminderAccess,
                        onAction: { Task { await store.requestReminderPermissionExplicitly() } }
                    )
                }
                Divider()
                settingsRow(s.subscribedCalendarsLabel) {
                    let total = store.calendarSources.count
                    let visible = store.calendarSources.filter { !store.settings.hiddenCalendarIDs.contains($0.id) }.count
                    Button("\(s.manageButton) (\(visible)/\(total))") {
                        isManagingCalendarsSheet = true
                    }
                    .controlSize(.small)
                }
            }
        }
    }

    // MARK: - Tab 4: Menu Bar & Clock

    private var menuBarTabContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            settingsGroup(title: s.groupMenuBarDisplay) {
                settingsRow(s.menuBarModeLabel) {
                    Picker("", selection: $store.settings.menuBarDisplayMode) {
                        ForEach(MenuBarDisplayMode.allCases) { mode in
                            Text(mode.label(in: s)).tag(mode)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 170)
                    .onChange(of: store.settings.menuBarDisplayMode) { _, _ in
                        store.onStatusBarNeedsRefresh?()
                    }
                }

                if store.settings.menuBarDisplayMode != .clockOnly {
                    Divider()
                    settingsRow(s.iconStyleLabel) {
                        Picker("", selection: $store.settings.menuBarIconStyle) {
                            ForEach(MenuBarIconStyle.allCases) { style in
                                Text(style.label(in: s)).tag(style)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 185)
                        .onChange(of: store.settings.menuBarIconStyle) { _, _ in
                            store.onStatusBarNeedsRefresh?()
                        }
                    }
                }

                Divider()
                settingsRow(s.showNextMeetingCountdown) {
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
                settingsGroup(title: s.groupStatusBarClock) {
                    settingsRow(s.enableCustomFormat) {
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
                            TextField(s.customFormatPlaceholder, text: $store.settings.customMenuBarFormat)
                                .textFieldStyle(.roundedBorder)
                                .font(.system(size: 12, design: .monospaced))
                                .onChange(of: store.settings.customMenuBarFormat) { _, _ in
                                    store.restartClockLoop()
                                    store.onStatusBarNeedsRefresh?()
                                }
                            HStack(spacing: 6) {
                                Text(s.presetsLabel)
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                                presetFormatButton(s.presetStandard, format: lang.isChineseFamily ? "M月d日 EEE HH:mm" : "EEE MMM d HH:mm")
                                presetFormatButton(s.presetSeconds, format: lang.isChineseFamily ? "EEE M月d日 HH:mm:ss" : "EEE MMM d HH:mm:ss")
                                presetFormatButton(s.presetDualUTC, format: "HH:mm | HH:mm@UTC 'UTC'")
                                presetFormatButton(s.presetNewYork, format: "HH:mm | HH:mm@America/New_York 'NY'")
                            }
                        }
                        .padding(.vertical, 4)
                    } else {
                        Divider()
                        settingsRow(s.showDateToggle) {
                            Toggle("", isOn: $store.settings.menuBarShowDate)
                                .labelsHidden()
                                .toggleStyle(.switch)
                                .tint(RGBColor.coralAccent.swiftUIColor)
                                .onChange(of: store.settings.menuBarShowDate) { _, _ in store.onStatusBarNeedsRefresh?() }
                        }
                        Divider()
                        settingsRow(s.showWeekdayToggle) {
                            Toggle("", isOn: $store.settings.menuBarShowWeekday)
                                .labelsHidden()
                                .toggleStyle(.switch)
                                .tint(RGBColor.coralAccent.swiftUIColor)
                                .onChange(of: store.settings.menuBarShowWeekday) { _, _ in store.onStatusBarNeedsRefresh?() }
                        }
                        Divider()
                        settingsRow(s.use24HourToggle) {
                            Toggle("", isOn: $store.settings.menuBarUse24Hour)
                                .labelsHidden()
                                .toggleStyle(.switch)
                                .tint(RGBColor.coralAccent.swiftUIColor)
                                .onChange(of: store.settings.menuBarUse24Hour) { _, _ in store.onStatusBarNeedsRefresh?() }
                        }
                        if !store.settings.menuBarUse24Hour {
                            Divider()
                            settingsRow(s.showAMPMToggle) {
                                Toggle("", isOn: $store.settings.menuBarShowAMPM)
                                    .labelsHidden()
                                    .toggleStyle(.switch)
                                    .tint(RGBColor.coralAccent.swiftUIColor)
                                    .onChange(of: store.settings.menuBarShowAMPM) { _, _ in store.onStatusBarNeedsRefresh?() }
                            }
                        }
                        Divider()
                        settingsRow(s.showSecondsToggle) {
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

            settingsGroup(title: s.groupPanelHeaderClock) {
                settingsRow(s.showPanelClockToggle) {
                    Toggle("", isOn: $store.settings.showPanelHeaderClock)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                }
                if store.settings.showPanelHeaderClock {
                    Divider()
                    settingsRow(s.secondaryTimeZoneLabel) {
                        TextField(s.secondaryTimeZonePlaceholder, text: $store.settings.secondaryTimeZoneID)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 150)
                    }
                }
            }
        }
    }

    // MARK: - Tab 5: About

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
                    Text("\(Calendar.current.component(.day, from: store.currentMinute))")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }
            }
            .padding(.top, 8)

            Text("Toki")
                .font(.system(size: 20, weight: .bold, design: .rounded))

            let appVersion = UpdateChecker.currentAppVersion()
            Text("v\(appVersion) · \(s.aboutBuildSubtitle)")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                Label(L10n.aboutAuthorLabel(in: lang), systemImage: "person.fill")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)

                Text("·")
                    .font(.system(size: 12))
                    .foregroundStyle(.tertiary)

                Button {
                    NSWorkspace.shared.open(UpdateChecker.repositoryURL)
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.right.square")
                            .font(.system(size: 11, weight: .medium))
                        Text(UpdateChecker.repositoryURL.absoluteString)
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                    .padding(.vertical, 2)
                    .padding(.horizontal, 4)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    Button(store.updateCheckStatus == .checking ? s.checkingForUpdatesButton : s.checkForUpdatesButton) {
                        Task { await store.checkForUpdates() }
                    }
                    .controlSize(.small)
                    .disabled(store.updateCheckStatus == .checking)

                    if case let .updateAvailable(_, releaseURL) = store.updateCheckStatus {
                        Button(s.downloadUpdateButton) {
                            NSWorkspace.shared.open(releaseURL)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                        .controlSize(.small)
                    }
                }

                switch store.updateCheckStatus {
                case .idle, .checking:
                    EmptyView()
                case .upToDate:
                    Label(s.upToDateStatus, systemImage: "checkmark.circle.fill")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.green)
                case let .updateAvailable(latestVersion, _):
                    Text(L10n.formatUpdateAvailable(version: latestVersion, language: lang))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                case let .failed(err):
                    Text(L10n.formatUpdateCheckFailed(error: err, language: lang))
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Label(s.aboutPrivacyBullet, systemImage: "lock.shield")
                Label(s.aboutAlmanacBullet, systemImage: "sparkles")
                Label(s.aboutMeetingBullet, systemImage: "video")
                Label(s.aboutURLSchemeBullet, systemImage: "link")
                Label(s.aboutCreditsBullet, systemImage: "heart")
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
                Text(s.manageCalendarsSheetTitle)
                    .font(.system(size: 15, weight: .bold))
                Spacer()
                Button(s.done) {
                    isManagingCalendarsSheet = false
                }
                .buttonStyle(.borderedProminent)
                .tint(RGBColor.coralAccent.swiftUIColor)
                .controlSize(.small)
            }

            if store.calendarSources.isEmpty {
                Text(s.noCalendarsFoundHint)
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
                                    Button {
                                        store.toggleCalendarVisibility(id: source.id)
                                    } label: {
                                        HStack(spacing: 8) {
                                            Image(systemName: isVisible ? "checkmark.square.fill" : "square")
                                                .font(.system(size: 13.5, weight: .medium))
                                                .foregroundStyle(isVisible ? RGBColor.coralAccent.swiftUIColor : .secondary)
                                            Circle()
                                                .fill(source.color.swiftUIColor)
                                                .frame(width: 9, height: 9)
                                            Text(source.title)
                                                .font(.system(size: 13))
                                                .foregroundStyle(.primary)
                                            Spacer()
                                        }
                                        .padding(.vertical, 3)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
                .frame(maxHeight: 280)
            }
        }
        .padding(18)
        .frame(width: 380)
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
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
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
            Text(s.permissionAuthorized)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.green)
        case .notDetermined:
            Button(s.permissionRequest, action: onAction)
                .controlSize(.small)
        case .denied:
            Button(s.permissionGoToSettings, action: onAction)
                .controlSize(.small)
        }
    }
}

// MARK: - Interactive Global HotKey Recorder Button

private struct HotKeyRecorderButton: View {
    @Binding var keyCode: UInt32
    @Binding var modifiers: UInt32
    let displayText: String
    let recordingPrompt: String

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
            Text(isRecording ? recordingPrompt : displayText)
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
