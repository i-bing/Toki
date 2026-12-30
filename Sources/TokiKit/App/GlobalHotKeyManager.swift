import Carbon
import Foundation

@MainActor
public final class GlobalHotKeyManager {
    private var hotKeyRef: EventHotKeyRef?
    private var eventHandlerRef: EventHandlerRef?
    private var onTrigger: (() -> Void)?

    // Static trampoline pointer for Carbon C event callback
    nonisolated(unsafe) private static weak var sharedInstance: GlobalHotKeyManager?

    public init(onTrigger: @escaping () -> Void) {
        self.onTrigger = onTrigger
        Self.sharedInstance = self
        installCarbonHandlerIfNeeded()
    }

    public func updateRegistration(enabled: Bool, keyCode: UInt32, modifiers: UInt32) {
        unregister()
        guard enabled else { return }

        let hotKeyID = EventHotKeyID(signature: OSType(0x4743_414C), id: 1) // 'GCAL'
        var ref: EventHotKeyRef?
        let status = RegisterEventHotKey(
            keyCode,
            modifiers,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &ref
        )
        if status == noErr {
            self.hotKeyRef = ref
        }
    }

    public func unregister() {
        if let ref = hotKeyRef {
            UnregisterEventHotKey(ref)
            hotKeyRef = nil
        }
    }

    private func installCarbonHandlerIfNeeded() {
        guard eventHandlerRef == nil else { return }
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        let callback: EventHandlerUPP = { _, event, _ -> OSStatus in
            guard let event else { return OSStatus(eventNotHandledErr) }
            var hkID = EventHotKeyID()
            let err = GetEventParameter(
                event,
                EventParamName(kEventParamDirectObject),
                EventParamType(typeEventHotKeyID),
                nil,
                MemoryLayout<EventHotKeyID>.size,
                nil,
                &hkID
            )
            if err == noErr && hkID.signature == OSType(0x4743_414C) {
                Task { @MainActor in
                    GlobalHotKeyManager.sharedInstance?.onTrigger?()
                }
                return noErr
            }
            return OSStatus(eventNotHandledErr)
        }

        var handlerRef: EventHandlerRef?
        InstallEventHandler(
            GetApplicationEventTarget(),
            callback,
            1,
            &eventType,
            nil,
            &handlerRef
        )
        self.eventHandlerRef = handlerRef
    }
}
