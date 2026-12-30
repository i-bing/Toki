import AppKit
import Foundation

@MainActor
public enum StatusItemIconRenderer {
    private static let shortWeekdays = ["日", "一", "二", "三", "四", "五", "六"]

    private struct CacheKey: Equatable {
        let style: MenuBarIconStyle
        let year: Int
        let month: Int
        let day: Int
    }

    private static var lastKey: CacheKey?
    private static var lastImage: NSImage?

    public static func renderIcon(style: MenuBarIconStyle, date: Date) -> NSImage {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month, .day, .weekday], from: date)
        let key = CacheKey(
            style: style,
            year: comps.year ?? 2026,
            month: comps.month ?? 1,
            day: comps.day ?? 1
        )
        if key == lastKey, let cached = lastImage {
            return cached
        }

        let rendered = buildIcon(
            style: style,
            dayNumber: key.day,
            weekdayIdx: min(max((comps.weekday ?? 1) - 1, 0), 6)
        )
        lastKey = key
        lastImage = rendered
        return rendered
    }

    private static func buildIcon(style: MenuBarIconStyle, dayNumber: Int, weekdayIdx: Int) -> NSImage {
        if style == .minimalSymbol,
           let sym = NSImage(systemSymbolName: "calendar", accessibilityDescription: "Toki") {
            let config = NSImage.SymbolConfiguration(pointSize: 14, weight: .medium)
            let configured = sym.withSymbolConfiguration(config) ?? sym
            configured.isTemplate = true
            return configured
        }

        let weekdayChar = shortWeekdays[weekdayIdx]

        let size = NSSize(width: 19, height: 16)
        let image = NSImage(size: size, flipped: false) { rect in
            NSColor.black.setStroke()
            NSColor.black.setFill()

            let insetRect = rect.insetBy(dx: 1.0, dy: 1.0)

            switch style {
            case .calendarBoxDate:
                // Top Calendar [12] rounded rectangle outline with crisp day number inside
                let path = NSBezierPath(roundedRect: insetRect, xRadius: 3.6, yRadius: 3.6)
                path.lineWidth = 1.35
                path.stroke()
                drawCenteredText(
                    "\(dayNumber)",
                    in: insetRect.offsetBy(dx: 0, dy: -0.3),
                    font: .monospacedDigitSystemFont(ofSize: 10.2, weight: .bold),
                    color: .black
                )

            case .calendarHeaderDate:
                // Calendar icon with filled top header bar & bindings + day number
                let boxRect = NSRect(x: insetRect.minX, y: insetRect.minY, width: insetRect.width, height: insetRect.height - 1.0)
                let path = NSBezierPath(roundedRect: boxRect, xRadius: 3.2, yRadius: 3.2)
                path.lineWidth = 1.25
                path.stroke()

                let headerRect = NSRect(x: boxRect.minX, y: boxRect.maxY - 3.6, width: boxRect.width, height: 3.6)
                NSGraphicsContext.current?.saveGraphicsState()
                path.addClip()
                NSBezierPath(rect: headerRect).fill()
                NSGraphicsContext.current?.restoreGraphicsState()

                let bodyRect = NSRect(x: boxRect.minX, y: boxRect.minY, width: boxRect.width, height: boxRect.height - 3.2)
                drawCenteredText(
                    "\(dayNumber)",
                    in: bodyRect.offsetBy(dx: 0, dy: -0.3),
                    font: .monospacedDigitSystemFont(ofSize: 8.8, weight: .bold),
                    color: .black
                )

            case .weekdayStackDate:
                // Compact stacked weekday + date badge
                let topRect = NSRect(x: rect.minX, y: rect.midY + 0.5, width: rect.width, height: rect.height * 0.45)
                let bottomRect = NSRect(x: rect.minX, y: rect.minY - 0.5, width: rect.width, height: rect.height * 0.55)
                drawCenteredText(
                    "周\(weekdayChar)",
                    in: topRect,
                    font: .systemFont(ofSize: 6.8, weight: .bold),
                    color: .black
                )
                drawCenteredText(
                    "\(dayNumber)",
                    in: bottomRect,
                    font: .monospacedDigitSystemFont(ofSize: 9.2, weight: .heavy),
                    color: .black
                )

            case .minimalSymbol:
                break
            }
            return true
        }

        image.isTemplate = true
        return image
    }

    private static func drawCenteredText(
        _ text: String,
        in rect: NSRect,
        font: NSFont,
        color: NSColor
    ) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraph
        ]
        let attrStr = NSAttributedString(string: text, attributes: attrs)
        let textSize = attrStr.size()
        let drawRect = NSRect(
            x: rect.minX,
            y: rect.midY - textSize.height * 0.5,
            width: rect.width,
            height: textSize.height
        )
        attrStr.draw(in: drawRect)
    }
}
