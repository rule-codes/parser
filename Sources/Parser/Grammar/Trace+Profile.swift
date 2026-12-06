extension Parser.Trace: Parsing {

    public typealias Input = P.Input
    public typealias Output = P.Output
    public typealias Failure = P.Failure

    @inlinable
    public func parse(_ input: inout Input) throws(Failure) -> Output {
        let startCount = input.count
        output("[\(label)] entering at offset \(startCount)")

        do throws(P.Failure) {
            let result = try inner.parse(&input)
            let consumed = startCount - input.count
            output("[\(label)] succeeded, consumed \(consumed) bytes")
            return result
        } catch {
            let consumed = startCount - input.count
            output("[\(label)] failed after consuming \(consumed) bytes: \(error)")
            throw error
        }
    }
}

#if !hasFeature(Embedded)
    public import Synchronization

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

        @available(*, deprecated, renamed: "duration.total")
        public var totalDuration: Duration { duration.total }

        @available(*, deprecated, renamed: "duration.minimum")
        public var minDuration: Duration? { duration.minimum }

        @available(*, deprecated, renamed: "duration.maximum")
        public var maxDuration: Duration { duration.maximum }

        @available(*, deprecated, renamed: "duration.average")
        public var averageDuration: Duration { duration.average }

        public var rate: (success: Double, failure: Double) {
            _state.withLock { state in
                guard state.invocations > 0 else { return (success: 0, failure: 0) }
                return (
                    success: Double(state.successes) / Double(state.invocations),
                    failure: Double(state.failures) / Double(state.invocations)
                )
            }
        }

        @available(*, deprecated, renamed: "rate.success")
        public var successRate: Double { rate.success }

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
                return "\(label): no invocations"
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

    extension Parser.Profile: Parsing {

        public typealias Input = P.Input
        public typealias Output = P.Output
        public typealias Failure = P.Failure

        @inlinable
        public func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = ContinuousClock.now

            do throws(P.Failure) {
                let result = try inner.parse(&input)
                let elapsed = ContinuousClock.now - start
                stats.record(succeeded: true, elapsed: elapsed)
                return result
            } catch {
                let elapsed = ContinuousClock.now - start
                stats.record(succeeded: false, elapsed: elapsed)
                throw error
            }
        }
    }
#endif

extension Parsing where Input: Swift.Collection {

    @inlinable
    public func trace(
        _ label: String,
        output: @escaping (String) -> Void = { print($0) }
    ) -> Parser.Trace<Self> {
        Parser.Trace(self, label: label, output: output)
    }
}

#if !hasFeature(Embedded)
    extension Parsing {

        @inlinable
        public func profile(_ label: String) -> Parser.Profile<Self> {
            Parser.Profile(self, label: label)
        }
    }
#endif
