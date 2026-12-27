#if Machine
    package import Cardinal

    extension Parser.Machine {

        package struct Limit<Failure: Swift::Error> {
            let depth: Int
            let failure: () -> Failure

            package init(depth: Cardinal, failure: @escaping () -> Failure) {
                self.depth = Int(clamping: depth.rawValue)
                self.failure = failure
            }
        }
    }

    extension Parser.Machine.Limit {

        package func admits(height: Int, at depth: Parser.Machine.Depth) -> Bool {
            let (deepest, overflow) = depth.count.addingReportingOverflow(height)
            return !overflow && deepest <= self.depth
        }
    }
#endif
