#if Machine

    extension Parser.Machine {

        @frozen public struct Edit<Checkpoint: Comparable> {

            public let replaced: Range<Checkpoint>

            public let end: Checkpoint

            @inlinable
            public init(replaced: Range<Checkpoint>, end: Checkpoint) {
                self.replaced = replaced
                self.end = end
            }
        }
    }

    extension Parser.Machine.Edit: Sendable where Checkpoint: Sendable {}

    extension Parser.Machine.Edit {

        @inlinable
        public var start: Checkpoint {
            replaced.lowerBound
        }

        @inlinable
        public static func delete(_ range: Range<Checkpoint>) -> Self {
            Self(replaced: range, end: range.lowerBound)
        }

        @inlinable
        public static func insert(_ range: Range<Checkpoint>) -> Self {
            Self(replaced: range.lowerBound..<range.lowerBound, end: range.upperBound)
        }
    }

    extension Parser.Machine.Edit: Swift.Equatable where Checkpoint: Swift.Equatable {}
    extension Parser.Machine.Edit: Swift.Hashable where Checkpoint: Swift.Hashable {}
#endif
