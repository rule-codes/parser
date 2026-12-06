#if !hasFeature(Embedded)
    public import Synchronization

    extension Parser.Profile {
        public final class Stats: @unchecked Sendable {
            @usableFromInline
            let _state: Mutex<State>

            @inlinable
            public init() {
                _state = Mutex(State())
            }
        }
    }
#endif
