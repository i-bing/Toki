import AppKit
import SwiftUI

public struct EventEditorWindowView: View {
    @Bindable var store: AppStore
    @LocalState private var draft: EventDraft
    @LocalState private var smartInput: String = ""
    @LocalState private var errorMessage: String? = nil
    let onClose: () -> Void

    public init(store: AppStore, initialDraft: EventDraft, onClose: @escaping () -> Void) {
        self.store = store
        self._draft = LocalState(initialValue: initialDraft)
        self.onClose = onClose
    }

    private var isEditingExisting: Bool {
        draft.editingEntityID != nil
    }

    private var writableCalendars: [CalendarSourceInfo] {
        store.calendarSources.filter {
            $0.isEditable && ($0.isReminderList == draft.isReminder)
        }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if !isEditingExisting {
                Picker("类型", selection: $draft.isReminder) {
                    Text("日程").tag(false)
                    Text("提醒事项").tag(true)
                }
                .pickerStyle(.segmented)
                .onChange(of: draft.isReminder) { _, isRem in
                    draft.calendarID = writableCalendars.first(where: { $0.isReminderList == isRem })?.id
                }

                // Calendr Natural-Language Smart Fill Bar
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                            .font(.system(size: 12))
                        TextField("智能填充：如 周五 14:00-15:30 评审会 /工作", text: $smartInput)
                            .textFieldStyle(.plain)
                            .font(.system(size: 12))
                            .onChange(of: smartInput) { _, newValue in
                                applySmartParse(newValue)
                            }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(RGBColor.coralAccent.swiftUIColor.opacity(0.08))
                    )
                }
            }

            // Top Calendar s3.jpg clean grouped card form
            VStack(spacing: 0) {
                formRow(icon: "t.square") {
                    TextField(draft.isReminder ? "提醒事项标题" : "日程标题", text: $draft.title)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13.5, weight: .medium))
                }

                Divider().padding(.leading, 34)

                formRow(icon: "location") {
                    TextField("地点或会议链接", text: $draft.location)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13))
                }

                Divider().padding(.leading, 34)

                HStack(spacing: 10) {
                    Toggle("全天", isOn: $draft.isAllDay)
                        .toggleStyle(.checkbox)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                        .font(.system(size: 13))

                    Spacer()

                    if !writableCalendars.isEmpty {
                        Picker("", selection: Binding(
                            get: { draft.calendarID ?? writableCalendars.first?.id ?? "" },
                            set: { draft.calendarID = $0 }
                        )) {
                            ForEach(writableCalendars) { cal in
                                Text("● \(cal.title)")
                                    .tag(cal.id)
                            }
                        }
                        .labelsHidden()
                        .frame(maxWidth: 165)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)

                Divider().padding(.leading, 12)

                // Start -> End Date/Time with automatic duration preservation (fixes Top Calendar v4.5 bug)
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Image(systemName: "clock")
                            .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                            .frame(width: 18)
                        Text(draft.isReminder ? "截止" : "开始")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                        Spacer()
                        DatePicker(
                            "",
                            selection: Binding(
                                get: { draft.startDate },
                                set: { newStart in
                                    let previousDuration = max(draft.endDate.timeIntervalSince(draft.startDate), Double(store.settings.defaultEventDurationMinutes * 60))
                                    draft.startDate = newStart
                                    draft.endDate = newStart.addingTimeInterval(previousDuration)
                                }
                            ),
                            displayedComponents: draft.isAllDay ? [.date] : [.date, .hourAndMinute]
                        )
                        .labelsHidden()
                    }

                    if !draft.isReminder {
                        HStack(spacing: 8) {
                            Color.clear.frame(width: 18, height: 1)
                            Text("结束")
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                            Spacer()
                            DatePicker(
                                "",
                                selection: $draft.endDate,
                                in: draft.startDate...,
                                displayedComponents: draft.isAllDay ? [.date] : [.date, .hourAndMinute]
                            )
                            .labelsHidden()
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)

                Divider().padding(.leading, 34)

                formRow(icon: "bell") {
                    Picker("提醒", selection: Binding(
                        get: { draft.alertMinutesBefore ?? -1 },
                        set: { draft.alertMinutesBefore = ($0 < 0 ? nil : $0) }
                    )) {
                        Text("无提醒").tag(-1)
                        Text("事件发生时").tag(0)
                        Text("5 分钟前").tag(5)
                        Text("15 分钟前").tag(15)
                        Text("30 分钟前").tag(30)
                        Text("1 小时前").tag(60)
                        Text("1 天前").tag(1440)
                    }
                    .labelsHidden()
                }

                Divider().padding(.leading, 34)

                formRow(icon: "link") {
                    TextField("URL（如会议链接）", text: $draft.urlString)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12.5))
                }

                Divider().padding(.leading, 34)

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "doc.text")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                        .frame(width: 18)
                        .padding(.top, 3)

                    TextEditor(text: $draft.notes)
                        .font(.system(size: 12.5))
                        .scrollContentBackground(.hidden)
                        .frame(height: 64)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color(nsColor: .controlBackgroundColor))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
                    )
            )

            if let err = errorMessage {
                Text(err)
                    .font(.system(size: 11.5))
                    .foregroundStyle(.red)
            }

            HStack {
                Text("更改将通过系统 EventKit 自动同步至所属账户")
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
                Spacer()
            }

            // Coral-red full-width action button matching Top Calendar s3.jpg
            Button {
                Task {
                    let ok = await store.saveEditorDraft(draft)
                    if ok {
                        onClose()
                    } else {
                        errorMessage = store.statusBannerMessage
                    }
                }
            } label: {
                Text(isEditingExisting ? "保存修改" : "创建")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        RGBColor.coralAccent.swiftUIColor,
                        in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                    )
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.return, modifiers: [.command])
        }
        .padding(18)
        .frame(width: 386)
        .onAppear {
            if draft.calendarID == nil || draft.calendarID?.isEmpty == true {
                draft.calendarID = writableCalendars.first?.id
            }
        }
    }

    private func formRow<Content: View>(icon: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .frame(width: 18)
            content()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private func applySmartParse(_ raw: String) {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let result = QuickEntryParser.parse(
            input: trimmed,
            referenceDate: store.now,
            selectedDate: store.selectedDate,
            defaultDurationMinutes: store.settings.defaultEventDurationMinutes,
            availableCalendars: store.calendarSources.filter(\.isEditable)
        )
        draft.title = result.cleanTitle
        draft.isReminder = result.isReminder
        draft.isAllDay = result.isAllDay
        draft.startDate = result.startDate
        draft.endDate = result.endDate
        if let matchedCal = result.matchedCalendar {
            draft.calendarID = matchedCal.id
        }
    }
}
