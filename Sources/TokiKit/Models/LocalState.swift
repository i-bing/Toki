import Combine
import Foundation
import SwiftUI

/// CommandLineTools-safe `@LocalState` wrapper avoiding missing `libSwiftUIMacros.dylib` on MacOSX27+.sdk
@MainActor
@propertyWrapper
public struct LocalState<Value>: DynamicProperty {
    @MainActor
    public final class Storage: ObservableObject {
        @Published public var value: Value
        public init(_ value: Value) { self.value = value }
    }

    @StateObject private var storage: Storage

    public init(wrappedValue: Value) {
        _storage = StateObject(wrappedValue: Storage(wrappedValue))
    }

    public init(initialValue: Value) {
        _storage = StateObject(wrappedValue: Storage(initialValue))
    }

    public var wrappedValue: Value {
        get { storage.value }
        nonmutating set { storage.value = newValue }
    }

    public var projectedValue: Binding<Value> {
        $storage.value
    }
}
