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

                if let banner = store.statusBannerMessage, !banner.isEmpty {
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
        .onChange(of: store.isQuickEntryVisible) { _, visible in
            if visible {
                isQuickEntryFocused = true
            }
        }
    }

    // MARK: - Month Title & Restrained Controls (Top Calendar 4.5 Layout)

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
                    Image(systemName: store.isYearMonthJumpVisible ? "chevron.up" : "chevron.down")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 2)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("点击快速跳转年/月（快捷键 G）")

            if !isTodaySelected {
                Button {
                    store.jumpToToday()
                } label: {
                    Text("今")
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
                .help("回到今天（快捷键 Space）")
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
                .help("已钉在桌面，点击取消（P）")
            }

            Spacer()

            HStack(spacing: 2) {
                headerIconButton(symbol: "chevron.left", tooltip: "上个月（[）") {
                    store.moveMonth(by: -1)
                }

                headerIconButton(symbol: "chevron.right", tooltip: "下个月（]）") {
                    store.moveMonth(by: 1)
                }

                headerIconButton(
                    symbol: "plus",
                    tooltip: "自然语言快速创建（N）",
                    isActive: store.isQuickEntryVisible
                ) {
                    store.isQuickEntryVisible.toggle()
                }

                Menu {
                    Button("新建日程窗口… (⌘N)") {
                        store.openNewEventEditor(prefillFromQuickEntry: true)
                    }
                    Button(store.isQuickEntryVisible ? "收起自然语言速记栏" : "自然语言快速创建 (N)") {
                        store.isQuickEntryVisible.toggle()
                    }
                    Button("回到今天 (Space)") {
                        store.jumpToToday()
                    }
                    Divider()
                    Button(store.settings.showAgendaList ? "隐藏日程列表（纯日历模式）" : "显示日程列表") {
                        store.settings.showAgendaList.toggle()
                    }
                    Button(store.isPinned ? "取消钉在桌面 (P)" : "钉在桌面悬浮 (P)") {
                        store.togglePinMode()
                    }
                    Divider()
                    Button("偏好设置… (⌘,)") {
                        store.onOpenSettingsWindow?()
                    }
                    Divider()
                    Button("退出 Toki") {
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
        HStack(spacing: 8) {
            Stepper(value: $jumpYear, in: 1970...2100) {
                Text("\(String(jumpYear))年")
                    .font(.system(size: 12.5, weight: .semibold))
                    .monospacedDigit()
            }

            Picker("", selection: $jumpMonth) {
                ForEach(1...12, id: \.self) { m in
                    Text("\(m)月").tag(m)
                }
            }
            .labelsHidden()
            .frame(width: 72)

            Spacer()

            Button("跳转") {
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

    // MARK: - Bilingual Natural-Language Quick Entry Bar

    private var quickEntrySection: some View {
        let preview = store.quickEntryPreview
        let trimmed = store.quickEntryText.trimmingCharacters(in: .whitespacesAndNewlines)

        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(RGBColor.coralAccent.swiftUIColor)

                TextField("如：明天 15:00-16:00 架构评审 /工作 或 !待办", text: $store.quickEntryText)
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
                .help("展开完整新建日程窗口")

                if !trimmed.isEmpty {
                    Button("创建") {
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
                            tokenChip(label: "标题", value: preview.cleanTitle, accent: .primary.opacity(0.75))
                        }
                        ForEach(preview.tokens) { token in
                            tokenChip(
                                label: token.kind.rawValue,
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
        HStack(spacing: 6) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 11))
                .foregroundStyle(.orange)
            Text(message)
                .font(.system(size: 11))
                .foregroundStyle(.primary)
                .lineLimit(2)
            Spacer()
            if message.contains("隐私与安全性") {
                Button("打开设置") {
                    store.openSystemPrivacySettings(forReminders: message.contains("提醒事项"))
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
            }
            Button {
                store.statusBannerMessage = nil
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
            Text("授权系统日历以同步日程与会议")
                .font(.system(size: 11.5))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer()
            Button(store.calendarAccess == .notDetermined ? "授权日历" : "打开隐私设置") {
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

// MARK: - Isolated 1s Clock Leaf View (Prevents 1-Second Re-Layout of Grid & Agenda)

private struct HeaderClockStripView: View {
    let store: AppStore

    var body: some View {
        let todayAlmanac = store.almanac.dayInfo(for: store.now)
        let secondaryTZ = formattedSecondaryTimeZone(store.now)
        let hasJoinPill = (store.nextJoinableMeetingItem?.meeting != nil)

        HStack(alignment: .center, spacing: 8) {
            Text(formattedLiveClock(store.now))
                .font(.system(size: 19, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.primary)
                .fixedSize()

            VStack(alignment: .leading, spacing: 1) {
                Text(hasJoinPill && secondaryTZ != nil
                     ? todayAlmanac.lunarFullText
                     : "\(todayAlmanac.ganZhiZodiacYear) \(todayAlmanac.lunarFullText)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                if let secondaryTZ {
                    Text(secondaryTZ)
                        .font(.system(size: 10, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 4)

            if let meetingItem = store.nextJoinableMeetingItem,
               let meeting = meetingItem.meeting {
                Button {
                    store.joinMeeting(meeting)
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: meeting.service.symbolName)
                            .font(.system(size: 10, weight: .semibold))
                        Text("入会")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3.5)
                    .background(RGBColor.coralAccent.swiftUIColor, in: Capsule())
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .help("一键加入：\(meetingItem.title)（快捷键 J）")
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 11)
        .padding(.bottom, 8)
    }

    private func formattedLiveClock(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = store.settings.menuBarUse24Hour ? "HH:mm:ss" : "a h:mm:ss"
        return f.string(from: date)
    }

    private func formattedSecondaryTimeZone(_ date: Date) -> String? {
        let raw = store.settings.secondaryTimeZoneID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty, let tz = MenuBarFormatRenderer.parseTimeZone(raw) else { return nil }
        let f = DateFormatter()
        f.timeZone = tz
        f.dateFormat = "HH:mm"
        let shortName = raw.components(separatedBy: "/").last ?? raw
        return "\(shortName) \(f.string(from: date))"
    }
}

// MARK: - Trackpad Horizontal Swipe Gesture Detector (Top Calendar v4.1)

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
