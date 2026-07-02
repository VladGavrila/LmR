import AppKit
import Carbon.HIToolbox

final class GlobalHotKey {
    var onTrigger: (() -> Void)?

    private var hotKeyRef: EventHotKeyRef?
    private let id: UInt32

    private static let signature: OSType = {
        let chars: [UInt8] = [UInt8(ascii: "L"), UInt8(ascii: "m"), UInt8(ascii: "R"), UInt8(ascii: "k")]
        return (OSType(chars[0]) << 24) | (OSType(chars[1]) << 16) | (OSType(chars[2]) << 8) | OSType(chars[3])
    }()
    private static var nextID: UInt32 = 1
    /// Holds instances *weakly* so `deinit` can actually run — a strong map
    /// entry would keep every `GlobalHotKey` alive forever (the only thing that
    /// removes the entry is `deinit`, which the strong ref would prevent).
    private static var instances: [UInt32: WeakRef] = [:]
    private static var sharedHandler: EventHandlerRef?

    private final class WeakRef {
        weak var value: GlobalHotKey?
        init(_ value: GlobalHotKey) { self.value = value }
    }

    init() {
        Self.nextID += 1
        self.id = Self.nextID
        Self.instances[id] = WeakRef(self)
        Self.installSharedHandlerIfNeeded()
    }

    deinit {
        unregister()
        Self.instances.removeValue(forKey: id)
    }

    func reconfigure(enabled: Bool, keyCode: UInt32, modifiers: UInt32) {
        unregister()
        guard enabled, modifiers != 0 else { return }
        var ref: EventHotKeyRef?
        let hkID = EventHotKeyID(signature: Self.signature, id: id)
        let status = RegisterEventHotKey(
            keyCode,
            modifiers,
            hkID,
            GetApplicationEventTarget(),
            0,
            &ref
        )
        if status == noErr {
            hotKeyRef = ref
        }
    }

    private func unregister() {
        if let ref = hotKeyRef {
            UnregisterEventHotKey(ref)
            hotKeyRef = nil
        }
    }

    private static func installSharedHandlerIfNeeded() {
        guard sharedHandler == nil else { return }
        var spec = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )
        InstallEventHandler(
            GetApplicationEventTarget(),
            { _, eventRef, _ -> OSStatus in
                guard let eventRef else { return noErr }
                var hkID = EventHotKeyID()
                let status = GetEventParameter(
                    eventRef,
                    EventParamName(kEventParamDirectObject),
                    EventParamType(typeEventHotKeyID),
                    nil,
                    MemoryLayout<EventHotKeyID>.size,
                    nil,
                    &hkID
                )
                guard status == noErr else { return noErr }
                if let inst = GlobalHotKey.instances[hkID.id]?.value {
                    DispatchQueue.main.async { inst.onTrigger?() }
                }
                return noErr
            },
            1,
            &spec,
            nil,
            &sharedHandler
        )
    }
}
