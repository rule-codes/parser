#if !hasFeature(Embedded)
    public import Synchronization

    extension Parser.Profile {
        public final class Stats: Sendable {
            // swift-linter:disable:next lock without reason
            // REASON: guards parser profile counters; record runs on the synchronous parse hot path, so an actor hop per call is too costly.
            @usableFromInline
            let _state: Mutex<State>

            @inlinable
            public init() {
                _state = Mutex(State())
            }
        }
    }

    extension Parser.Profile.Stats {

        public var invocations: Int { _state.withLock { $0.invocations } }

        public var successes: Int { _state.withLock { $0.successes } }

        public var failures: Int { _state.withLock { $0.failures } }

        public var duration: (total: Duration, minimum: Duration?, maximum: Duration, average: Duration) {
            _state.withLock { state in
                (
                    total: state.totalDuration,
                    minimum: state.minDuration,
                    maximum: state.maxDuration,
                    average: state.invocations > 0 ? state.totalDuration / state.invocations : .zero
                )
            }
        }

        public var rate: (success: Double, failure: Double) {
            _state.withLock { state in
                guard state.invocations > 0 else { return (success: 0, failure: 0) }
                return (
                    success: Double(state.successes) / Double(state.invocations),
                    failure: Double(state.failures) / Double(state.invocations)
                )
            }
        }

        @inlinable
        package func record(succeeded: Swift::Bool, elapsed: Duration) {
            _state.withLock { state in
                state.invocations += 1
                if succeeded {
                    state.successes += 1
                } else {
                    state.failures += 1
                }
                state.totalDuration += elapsed
                if let min = state.minDuration {
                    state.minDuration = Swift.min(min, elapsed)
                } else {
                    state.minDuration = elapsed
                }
                state.maxDuration = Swift.max(state.maxDuration, elapsed)
            }
        }

        public func report(label: String = "Parser") -> String {

            let snapshot = _state.withLock { $0 }

            guard snapshot.invocations > 0 else {
                return label + ": no invocations"
            }

            let successPercent = Int(Double(snapshot.successes) / Double(snapshot.invocations) * 100)
            let average = snapshot.totalDuration / snapshot.invocations
            let minStr = snapshot.minDuration.map { "\($0)" } ?? "N/A"

            return """
                \(label) Statistics:
                  Invocations: \(snapshot.invocations)
                  Successes:   \(snapshot.successes) (\(successPercent)%)
                  Failures:    \(snapshot.failures)
                  Total time:  \(snapshot.totalDuration)
                  Average:     \(average)
                  Min:         \(minStr)
                  Max:         \(snapshot.maxDuration)
                """
        }

        public func reset() {
            _state.withLock { state in
                state = State()
            }
        }
    }
#endif
