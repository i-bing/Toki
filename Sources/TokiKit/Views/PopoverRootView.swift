import AppKit
import SwiftUI

public struct FloatingCardSurface<Content: View>: View {
    let settings: AppSettings
    @ViewBuilder let content: () -> Content
    @Environment(\.colorScheme) private var colorScheme

    public init(settings: AppSettings, @ViewBuilder content: @escaping () -> Content) {
        self.settings = settings
        self.content = content
    }

    public var body: some View {
        content()
            .background {
                if settings.windowTranslucent && settings.popoverMaterial != .opaque {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(settings.popoverMaterial.swiftUIMaterial)
                } else {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color(nsColor: .windowBackgroundColor))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(
                        colorScheme == .dark
                            ? Color.white.opacity(0.14)
                            : Color.black.opacity(0.10),
                        lineWidth: 0.8
                    )
            )
    }
}

public struct PopoverRootView: View {
    @Bindable var store: AppStore
    @FocusState private var isQuickEntryFocused: Bool

    @LocalState private var jumpYear: Int = Calendar.current.component(.year, from: Date())
    @LocalState private var jumpMonth: Int = Calendar.current.component(.month, from: Date())

    public init(store: AppStore) {
        self.store = store
    }

    public var panelWidth: CGFloat {
        store.settings.showGridWeekNumbers ? 368 : 346
    }

    private var isTodaySelected: Bool {
        Calendar.current.isDateInToday(store.selectedDate)
            && Calendar.current.isDate(store.displayedMonth, equalTo: Date(), toGranularity: .month)
    }

    private var s: L10nStrings {
        store.settings.strings
    }

    public var body: some View {
        FloatingCardSurface(settings: store.settings) {
            VStack(spacing: 0) {
                if store.settings.showPanelHeaderClock {
                    HeaderClockStripView(store: store)
                    Divider().opacity(0.4)
                }

                monthNavigationBar

                if store.isYearMonthJumpVisible {
                    yearMonthJumpBar
                }

                if store.isQuickEntryVisible {
                    quickEntrySection
                }

                if let banner = store.activeErrorDisplayMessage, !banner.isEmpty {
                    errorBanner(banner)
                }

                MonthGridView(store: store)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 10)
                    .background(
                        TrackpadHorizontalSwipeCatcher { direction in
                            store.moveMonth(by: direction)
                        }
                    )

                if store.calendarAccess != .authorized {
                    permissionBanner
                }

                if store.settings.showAgendaList {
                    Divider().opacity(0.45)
                    AgendaListView(store: store)
                }
            }
            .frame(width: panelWidth)
            .fixedSize(horizontal: true, vertical: true)
        }
        .environment(\.locale, store.settings.resolvedLanguage.locale)
        .onChange(of: store.isQuickEntryVisible) { _, visible in
            if visible {
                isQuickEntryFocused = true
            }
        }
    }

    // MARK: - Month Title & Restrained Controls

    private var monthNavigationBar: some View {
        HStack(spacing: 6) {
            Button {
                let cal = Calendar.current
                jumpYear = cal.component(.year, from: store.displayedMonth)
                jumpMonth = cal.component(.month, from: store.displayedMonth)
                store.isYearMonthJumpVisible.toggle()
            } label: {
                HStack(spacing: 4) {
                    Text(store.displayedMonthTitle)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                        .layoutPriority(1)
                    Image(systemName: store.isYearMonthJumpVisible ? "chevron.up" : "chevron.down")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 2)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(s.jumpYearMonthTooltip)

            if !isTodaySelected {
                Button {
                    store.jumpToToday()
                } label: {
                    Text(s.todayShort)
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(
                            RGBColor.coralAccent.swiftUIColor.opacity(0.15),
                            in: Capsule()
                        )
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .help(s.backToToday)
            }

            if store.isPinned {
                Button {
                    store.togglePinMode()
                } label: {
                    Image(systemName: "pin.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                        .padding(4)
                        .background(RGBColor.coralAccent.swiftUIColor.opacity(0.14), in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help(s.pinnedTooltip)
            }

            Spacer()

            HStack(spacing: 2) {
                headerIconButton(symbol: "chevron.left", tooltip: s.previousMonthTooltip) {
                    store.moveMonth(by: -1)
                }

                headerIconButton(symbol: "chevron.right", tooltip: s.nextMonthTooltip) {
                    store.moveMonth(by: 1)
                }

                headerIconButton(
                    symbol: "plus",
                    tooltip: s.quickCreateTooltip,
                    isActive: store.isQuickEntryVisible
                ) {
                    store.isQuickEntryVisible.toggle()
                }

                Menu {
                    Button(s.newEventWindowMenu) {
                        store.openNewEventEditor(prefillFromQuickEntry: true)
                    }
                    Button(store.isQuickEntryVisible ? s.collapseQuickEntryMenu : s.expandQuickEntryMenu) {
                        store.isQuickEntryVisible.toggle()
                    }
                    Button(s.backToToday) {
                        store.jumpToToday()
                    }
                    Divider()
                    Button(store.settings.showAgendaList ? s.hideAgendaListMenu : s.showAgendaListMenu) {
                        store.settings.showAgendaList.toggle()
                    }
                    Button(store.isPinned ? s.unpinFromDesktopMenu : s.pinToDesktopMenu) {
                        store.togglePinMode()
                    }
                    Divider()
                    Button(s.preferencesMenu) {
                        store.onOpenSettingsWindow?()
                    }
                    Divider()
                    Button(s.quitTokiMenu) {
                        NSApplication.shared.terminate(nil)
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 26, height: 24)
                        .contentShape(Rectangle())
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
            }
        }
        .frame(height: 26)
        .padding(.horizontal, 16)
        .padding(.top, 11)
        .padding(.bottom, 8)
    }

    private func headerIconButton(
        symbol: String,
        tooltip: String,
        isActive: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(isActive ? RGBColor.coralAccent.swiftUIColor : .secondary)
                .frame(width: 26, height: 24)
                .background(
                    isActive ? RGBColor.coralAccent.swiftUIColor.opacity(0.14) : Color.clear,
                    in: RoundedRectangle(cornerRadius: 6, style: .continuous)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(tooltip)
    }

    // MARK: - Quick Year / Month Jump Bar

    private var yearMonthJumpBar: some View {
        let monthNames = localizedMonthNames()
        return HStack(spacing: 8) {
            Stepper(value: $jumpYear, in: 1970...2100) {
                Text(String(jumpYear))
                    .font(.system(size: 12.5, weight: .semibold))
                    .monospacedDigit()
            }

            Picker("", selection: $jumpMonth) {
                ForEach(1...12, id: \.self) { m in
                    Text(monthNames[m - 1]).tag(m)
                }
            }
            .labelsHidden()
            .frame(width: 96)

            Spacer()

            Button(s.jumpButton) {
                store.jumpToYearMonth(year: jumpYear, month: jumpMonth)
                store.isYearMonthJumpVisible = false
            }
            .buttonStyle(.borderedProminent)
            .tint(RGBColor.coralAccent.swiftUIColor)
            .controlSize(.small)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.primary.opacity(0.04))
    }

    private func localizedMonthNames() -> [String] {
        var cal = Calendar(identifier: .gregorian)
        cal.locale = store.settings.resolvedLanguage.locale
        let syms = cal.shortStandaloneMonthSymbols
        return syms.count == 12 ? syms : (1...12).map { "\($0)" }
    }

    // MARK: - Bilingual Natural-Language Quick Entry Bar

    private var quickEntrySection: some View {
        let preview = store.quickEntryPreview
        let trimmed = store.quickEntryText.trimmingCharacters(in: .whitespacesAndNewlines)

        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(RGBColor.coralAccent.swiftUIColor)

                TextField(s.quickEntryPlaceholder, text: $store.quickEntryText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12.5))
                    .focused($isQuickEntryFocused)
                    .onSubmit {
                        Task { _ = await store.submitQuickEntryDirectly() }
                    }

                Button {
                    store.openNewEventEditor(prefillFromQuickEntry: true)
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                        .frame(width: 22, height: 20)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(s.openFullEditorTooltip)

                if !trimmed.isEmpty {
                    Button(s.create) {
                        Task { _ = await store.submitQuickEntryDirectly() }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(RGBColor.coralAccent.swiftUIColor)
                    .controlSize(.mini)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.primary.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(RGBColor.coralAccent.swiftUIColor.opacity(0.35), lineWidth: 1)
                    )
            )

            if !trimmed.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 5) {
                        if !preview.cleanTitle.isEmpty {
                            tokenChip(label: s.tokenTitle, value: preview.cleanTitle, accent: .primary.opacity(0.75))
                        }
                        ForEach(preview.tokens) { token in
                            tokenChip(
                                label: token.kind.localizedLabel(in: s),
                                value: token.displayValue,
                                accent: RGBColor.coralAccent.swiftUIColor
                            )
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 8)
    }

    private func tokenChip(label: String, value: String, accent: Color) -> some View {
        HStack(spacing: 3) {
            Text(label)
                .font(.system(size: 9.5, weight: .bold))
                .foregroundStyle(accent)
            Text(value)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.primary)
                .lineLimit(1)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2.5)
        .background(accent.opacity(0.12), in: Capsule())
    }

    private func errorBanner(_ message: String) -> some View {
        let tccErr = store.activeServiceError
        let isPrivacyErr = (tccErr?.isTCCPermissionError == true)
            || message == s.errCalendarDenied
            || message == s.errReminderDenied
        let isRemindersErr = (tccErr?.isRemindersPermissionError == true)
            || message == s.errReminderDenied
        return HStack(spacing: 6) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 11))
                .foregroundStyle(.orange)
            Text(message)
                .font(.system(size: 11))
                .foregroundStyle(.primary)
                .lineLimit(2)
            Spacer()
            if isPrivacyErr {
                Button(s.openSettingsButton) {
                    store.openSystemPrivacySettings(forReminders: isRemindersErr)
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
            }
            Button {
                store.clearErrorBanner()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 18, height: 18)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .background(Color.orange.opacity(0.14))
    }

    private var permissionBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 13))
                .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
            Text(s.authorizeCalendarBanner)
                .font(.system(size: 11.5))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer()
            Button(store.calendarAccess == .notDetermined ? s.authorizeButton : s.openPrivacySettingsButton) {
                Task { await store.requestCalendarPermissionExplicitly() }
            }
            .buttonStyle(.borderedProminent)
            .tint(RGBColor.coralAccent.swiftUIColor)
            .controlSize(.mini)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color.primary.opacity(0.04))
    }
}

// MARK: - Isolated 1s Clock Leaf View

private struct HeaderClockStripView: View {
    let store: AppStore

    var body: some View {
        let lang = store.settings.resolvedLanguage
        let s = store.settings.strings
        let todayAlmanac = store.todayAlmanac
        let secondaryTZ = formattedSecondaryTimeZone(store.currentMinute, locale: lang.locale)
        let nextMeetingItem = store.nextJoinableMeetingItem
        let hasJoinPill = (nextMeetingItem?.meeting != nil)

        HStack(alignment: .center, spacing: 8) {
            Text(formattedLiveClock(store.now, locale: lang.locale))
                .font(.system(size: 19, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.primary)
                .fixedSize()

            VStack(alignment: .leading, spacing: 1.5) {
                HStack(spacing: 4) {
                    if store.settings.showLunar {
                        Text(hasJoinPill && secondaryTZ != nil
                             ? todayAlmanac.lunarFullText
                             : "\(todayAlmanac.ganZhiZodiacYear) \(todayAlmanac.lunarFullText)")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    } else {
                        Text(L10n.formatAgendaSectionDate(store.currentMinute, isoWeek: todayAlmanac.isoWeekNumber, showWeek: false, language: lang))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }

                    if let badge = todayAlmanac.statutoryBadge {
                        Text(badge == .offDay ? s.offDayBadge : s.workDayBadge)
                            .font(.system(size: 8, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(
                                badge == .offDay ? RGBColor.holidayGreen.swiftUIColor : RGBColor.workdayAmber.swiftUIColor,
                                in: Capsule()
                            )
                    }

                    if !hasJoinPill, let fest = todayAlmanac.festivalName, !fest.isEmpty {
                        Text(fest)
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                            .lineLimit(1)
                    }
                }

                if let secondaryTZ {
                    HStack(spacing: 5) {
                        Text(secondaryTZ)
                            .font(.system(size: 10, weight: .medium))
                            .monospacedDigit()
                            .foregroundStyle(.tertiary)
                            .lineLimit(1)
                        if hasJoinPill, let fest = todayAlmanac.festivalName, !fest.isEmpty {
                            Text("· \(fest)")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                                .lineLimit(1)
                        }
                    }
                } else if hasJoinPill, let fest = todayAlmanac.festivalName, !fest.isEmpty {
                    Text(fest)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 4)

            if let meetingItem = nextMeetingItem,
               let meeting = meetingItem.meeting {
                Button {
                    store.joinMeeting(meeting)
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: meeting.service.symbolName)
                            .font(.system(size: 10, weight: .semibold))
                        Text(s.join)
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3.5)
                    .background(RGBColor.coralAccent.swiftUIColor, in: Capsule())
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .help("\(s.join): \(meetingItem.title) (J)")
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 11)
        .padding(.bottom, 8)
    }

    private func formattedLiveClock(_ date: Date, locale: Locale) -> String {
        L10n.formatClockTime(
            date,
            use24Hour: store.settings.menuBarUse24Hour,
            showAMPM: true,
            showSeconds: true,
            locale: locale
        )
    }

    private func formattedSecondaryTimeZone(_ date: Date, locale: Locale) -> String? {
        let raw = store.settings.secondaryTimeZoneID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty, let tz = MenuBarFormatRenderer.parseTimeZone(raw) else { return nil }
        let timeText = L10n.formatClockTime(
            date,
            use24Hour: true,
            showAMPM: false,
            showSeconds: false,
            locale: locale,
            timeZone: tz
        )
        let shortName = raw.components(separatedBy: "/").last ?? raw
        return "\(shortName) \(timeText)"
    }
}

// MARK: - Trackpad Horizontal Swipe Gesture Detector

private struct TrackpadHorizontalSwipeCatcher: NSViewRepresentable {
    let onSwipeMonth: (Int) -> Void

    func makeNSView(context: Context) -> SwipeTrackingNSView {
        let v = SwipeTrackingNSView()
        v.onSwipeMonth = onSwipeMonth
        return v
    }

    func updateNSView(_ nsView: SwipeTrackingNSView, context: Context) {
        nsView.onSwipeMonth = onSwipeMonth
    }

    final class SwipeTrackingNSView: NSView {
        var onSwipeMonth: ((Int) -> Void)?
        private var accumulatedX: CGFloat = 0
        private var lastTriggerTime: TimeInterval = 0

        override func scrollWheel(with event: NSEvent) {
            if event.momentumPhase != [] {
                super.scrollWheel(with: event)
                return
            }
            if event.phase == .began {
                accumulatedX = 0
            }
            if abs(event.scrollingDeltaX) > abs(event.scrollingDeltaY) * 1.4 {
                accumulatedX += event.scrollingDeltaX
                let now = ProcessInfo.processInfo.systemUptime
                if abs(accumulatedX) > 48 && (now - lastTriggerTime) > 0.38 {
                    let direction = accumulatedX < 0 ? 1 : -1
                    lastTriggerTime = now
                    accumulatedX = 0
                    onSwipeMonth?(direction)
                }
            } else {
                super.scrollWheel(with: event)
            }
        }
    }
}
