#if !hasFeature(Embedded)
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
