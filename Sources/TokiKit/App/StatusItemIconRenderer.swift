import AppKit
import Foundation

@MainActor
public enum StatusItemIconRenderer {
    private static let zhShortWeekdays = ["日", "一", "二", "三", "四", "五", "六"]

    private struct CacheKey: Equatable {
        let style: MenuBarIconStyle
        let year: Int
        let month: Int
        let day: Int
        let language: ResolvedLanguage
    }

    private static var lastKey: CacheKey?
    private static var lastImage: NSImage?

    public static func renderIcon(
        style: MenuBarIconStyle,
        date: Date,
        language: ResolvedLanguage = .zhHans
    ) -> NSImage {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month, .day, .weekday], from: date)
        let key = CacheKey(
            style: style,
            year: comps.year ?? 2026,
            month: comps.month ?? 1,
            day: comps.day ?? 1,
            language: language
        )
        if key == lastKey, let cached = lastImage {
            return cached
        }

        let rendered = buildIcon(
            style: style,
            dayNumber: key.day,
            weekdayIdx: min(max((comps.weekday ?? 1) - 1, 0), 6),
            language: language
        )
        lastKey = key
        lastImage = rendered
        return rendered
    }

    private static func localizedCompactWeekday(index: Int, language: ResolvedLanguage) -> String {
        switch language {
        case .zhHans:
            return "周\(zhShortWeekdays[index])"
        case .zhHant:
            return "週\(zhShortWeekdays[index])"
        default:
            var cal = Calendar(identifier: .gregorian)
            cal.locale = language.locale
            let syms = cal.shortWeekdaySymbols
            guard syms.count == 7 else { return "DAY" }
            let clean = syms[index].replacingOccurrences(of: ".", with: "").uppercased()
            return String(clean.prefix(3))
        }
    }

    private static func buildIcon(
        style: MenuBarIconStyle,
        dayNumber: Int,
        weekdayIdx: Int,
        language: ResolvedLanguage
    ) -> NSImage {
        if style == .minimalSymbol,
           let sym = NSImage(systemSymbolName: "calendar", accessibilityDescription: "Toki") {
            let config = NSImage.SymbolConfiguration(pointSize: 14, weight: .medium)
            let configured = sym.withSymbolConfiguration(config) ?? sym
            configured.isTemplate = true
            return configured
        }

        let weekdayLabel = localizedCompactWeekday(index: weekdayIdx, language: language)

        let size = NSSize(width: 19, height: 16)
        let image = NSImage(size: size, flipped: false) { rect in
            NSColor.black.setStroke()
            NSColor.black.setFill()

            let insetRect = rect.insetBy(dx: 1.0, dy: 1.0)

            switch style {
            case .calendarBoxDate:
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
                let topRect = NSRect(x: rect.minX, y: rect.midY + 0.5, width: rect.width, height: rect.height * 0.45)
                let bottomRect = NSRect(x: rect.minX, y: rect.minY - 0.5, width: rect.width, height: rect.height * 0.55)
                drawCenteredText(
                    weekdayLabel,
                    in: topRect,
                    font: .systemFont(ofSize: 6.4, weight: .bold),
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
