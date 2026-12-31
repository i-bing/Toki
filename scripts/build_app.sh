#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

APP_NAME="Toki"
APP_VERSION="${APP_VERSION:-0.0.3}"
APP_BUILD="${APP_BUILD:-3}"
DIST_DIR="$ROOT_DIR/dist"
APP_BUNDLE="$DIST_DIR/${APP_NAME}.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

echo "==> [1/4] Building ${APP_NAME} (Swift 6 Release)..."
swift build -c release

BIN_DIR="$(swift build -c release --show-bin-path)"
BIN_PATH="${BIN_DIR}/${APP_NAME}"
WIDGET_BIN_PATH="${BIN_DIR}/TokiWidgetExtension"
if [[ ! -f "$BIN_PATH" ]]; then
    echo "Error: compiled binary not found at $BIN_PATH" >&2
    exit 1
fi

echo "==> [2/4] Assembling ${APP_NAME}.app bundle..."
rm -rf "$APP_BUNDLE"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR/Holidays"
cp "$BIN_PATH" "$MACOS_DIR/${APP_NAME}"
chmod +x "$MACOS_DIR/${APP_NAME}"
cp -R "$ROOT_DIR/Sources/TokiKit/Resources/Holidays/"*.json "$RESOURCES_DIR/Holidays/"

# Bundle WidgetKit .appex plugin when an Apple signing identity is provided or EMBED_WIDGET_APPEX=1
SIGN_IDENTITY="${CODESIGN_IDENTITY:--}"
if [[ ( "$SIGN_IDENTITY" != "-" || "${EMBED_WIDGET_APPEX:-0}" == "1" ) && -f "$WIDGET_BIN_PATH" ]]; then
    echo "    Bundling TokiWidgetExtension.appex..."
    WIDGET_APPEX="$CONTENTS_DIR/PlugIns/TokiWidgetExtension.appex"
    mkdir -p "$WIDGET_APPEX/Contents/MacOS" "$WIDGET_APPEX/Contents/Resources/Holidays"
    cp "$WIDGET_BIN_PATH" "$WIDGET_APPEX/Contents/MacOS/TokiWidgetExtension"
    chmod +x "$WIDGET_APPEX/Contents/MacOS/TokiWidgetExtension"
    cp -R "$ROOT_DIR/Sources/TokiKit/Resources/Holidays/"*.json "$WIDGET_APPEX/Contents/Resources/Holidays/"
    cat > "$WIDGET_APPEX/Contents/Info.plist" << WPLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleDisplayName</key>
    <string>Toki Widget</string>
    <key>CFBundleExecutable</key>
    <string>TokiWidgetExtension</string>
    <key>CFBundleIdentifier</key>
    <string>com.yun.toki.widget</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>TokiWidgetExtension</string>
    <key>CFBundlePackageType</key>
    <string>XPC!</string>
    <key>CFBundleShortVersionString</key>
    <string>${APP_VERSION}</string>
    <key>CFBundleVersion</key>
    <string>${APP_BUILD}</string>
    <key>LSMinimumSystemVersion</key>
    <string>15.0</string>
    <key>NSCalendarsFullAccessUsageDescription</key>
    <string>Toki Widget 需要访问您的系统日历以在桌面小组件中显示当月日程与节假日。</string>
    <key>NSExtension</key>
    <dict>
        <key>NSExtensionPointIdentifier</key>
        <string>com.apple.widgetkit-extension</string>
    </dict>
</dict>
</plist>
WPLIST
fi

echo "==> [3/4] Rendering AppIcon.icns..."
ICONSET_TMP="$(mktemp -d "${TMPDIR:-/tmp}/toki-icon.XXXXXX")"
ICONSET_DIR="$ICONSET_TMP/AppIcon.iconset"
mkdir -p "$ICONSET_DIR"

swift - "$ICONSET_DIR" << 'SWIFT_ICON'
import AppKit
import CoreGraphics

let outDir = CommandLine.arguments[1]

func renderIcon(px: Int) -> Data? {
    let size = CGFloat(px)
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: px,
        pixelsHigh: px,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else { return nil }

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    guard let ctx = NSGraphicsContext.current?.cgContext else { return nil }

    let inset = size * 0.085
    let cardRect = CGRect(x: inset, y: inset, width: size - inset * 2, height: size - inset * 2)
    let radius = cardRect.width * 0.225
    let space = CGColorSpaceCreateDeviceRGB()

    // Base warm-white squircle body
    let cardPath = CGPath(roundedRect: cardRect, cornerWidth: radius, cornerHeight: radius, transform: nil)
    ctx.saveGState()
    ctx.addPath(cardPath)
    ctx.clip()

    let bodyColors = [
        CGColor(red: 1.00, green: 1.00, blue: 1.00, alpha: 1.0),
        CGColor(red: 0.95, green: 0.95, blue: 0.97, alpha: 1.0)
    ] as CFArray
    if let bodyGrad = CGGradient(colorsSpace: space, colors: bodyColors, locations: [0.0, 1.0]) {
        ctx.drawLinearGradient(
            bodyGrad,
            start: CGPoint(x: size * 0.5, y: cardRect.maxY),
            end: CGPoint(x: size * 0.5, y: cardRect.minY),
            options: []
        )
    }

    // Top coral-red calendar header band (top 31% of card)
    let headerHeight = cardRect.height * 0.31
    let headerRect = CGRect(
        x: cardRect.minX,
        y: cardRect.maxY - headerHeight,
        width: cardRect.width,
        height: headerHeight
    )
    let headerColors = [
        CGColor(red: 0.95, green: 0.37, blue: 0.29, alpha: 1.0),
        CGColor(red: 0.85, green: 0.25, blue: 0.21, alpha: 1.0)
    ] as CFArray
    if let headerGrad = CGGradient(colorsSpace: space, colors: headerColors, locations: [0.0, 1.0]) {
        ctx.drawLinearGradient(
            headerGrad,
            start: CGPoint(x: size * 0.5, y: headerRect.maxY),
            end: CGPoint(x: size * 0.5, y: headerRect.minY),
            options: []
        )
    }
    ctx.restoreGState()

    // Subtle outer border
    ctx.setStrokeColor(CGColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.08))
    ctx.setLineWidth(max(size * 0.008, 0.8))
    ctx.addPath(cardPath)
    ctx.strokePath()

    // Draw "GO" label in header and "30" date centerpiece in body
    let pStyle = NSMutableParagraphStyle()
    pStyle.alignment = .center

    let headerFont = NSFont.systemFont(ofSize: size * 0.135, weight: .heavy)
    let headerAttr = NSAttributedString(
        string: "Toki",
        attributes: [
            .font: headerFont,
            .foregroundColor: NSColor.white,
            .paragraphStyle: pStyle
        ]
    )
    let hSize = headerAttr.size()
    headerAttr.draw(in: NSRect(
        x: cardRect.minX,
        y: headerRect.midY - hSize.height * 0.5,
        width: cardRect.width,
        height: hSize.height
    ))

    let bodyAreaHeight = cardRect.height - headerHeight
    let dayFont = NSFont.monospacedDigitSystemFont(ofSize: size * 0.40, weight: .bold)
    let dayAttr = NSAttributedString(
        string: "30",
        attributes: [
            .font: dayFont,
            .foregroundColor: NSColor(calibratedRed: 0.14, green: 0.15, blue: 0.18, alpha: 1.0),
            .paragraphStyle: pStyle
        ]
    )
    let dSize = dayAttr.size()
    dayAttr.draw(in: NSRect(
        x: cardRect.minX,
        y: cardRect.minY + (bodyAreaHeight - dSize.height) * 0.52,
        width: cardRect.width,
        height: dSize.height
    ))

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])
}

let specs: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for (name, px) in specs {
    if let png = renderIcon(px: px) {
        try png.write(to: URL(fileURLWithPath: "\(outDir)/\(name)"))
    }
}
SWIFT_ICON

iconutil -c icns "$ICONSET_DIR" -o "$RESOURCES_DIR/AppIcon.icns" || true
rm -rf "$ICONSET_TMP"

cat > "$CONTENTS_DIR/Info.plist" << PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleLocalizations</key>
    <array>
        <string>en</string>
        <string>zh-Hans</string>
        <string>zh-Hant</string>
        <string>ja</string>
        <string>ko</string>
        <string>de</string>
        <string>fr</string>
        <string>es</string>
        <string>pl</string>
        <string>pt-BR</string>
        <string>uk</string>
        <string>ru</string>
    </array>
    <key>CFBundleDisplayName</key>
    <string>Toki</string>
    <key>CFBundleExecutable</key>
    <string>Toki</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.yun.toki</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Toki</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>${APP_VERSION}</string>
    <key>CFBundleVersion</key>
    <string>${APP_BUILD}</string>
    <key>LSMinimumSystemVersion</key>
    <string>15.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSSupportsAutomaticGraphicsSwitching</key>
    <true/>
    <key>NSCalendarsFullAccessUsageDescription</key>
    <string>Toki 需要完全访问您的系统日历，以便在菜单栏展示并管理已同步的 iCloud、Google、Outlook 等账户日程与会议链接。</string>
    <key>NSRemindersFullAccessUsageDescription</key>
    <string>Toki 需要完全访问您的提醒事项，以便在日程时间轴中同屏显示与勾选完成待办事项。</string>
    <key>CFBundleURLTypes</key>
    <array>
        <dict>
            <key>CFBundleURLName</key>
            <string>com.yun.toki.url</string>
            <key>CFBundleURLSchemes</key>
            <array>
                <string>toki</string>
            </array>
        </dict>
    </array>
</dict>
</plist>
PLIST

echo "==> [4/4] Signing and verifying ${APP_BUNDLE} (identity: ${SIGN_IDENTITY})..."
codesign --force --deep --sign "$SIGN_IDENTITY" "$APP_BUNDLE"
codesign --verify --deep --strict "$APP_BUNDLE"

echo "✓ Successfully built and verified: $APP_BUNDLE"
