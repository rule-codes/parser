extension Parser.Match {
    // UNFROZEN: a list of failure kinds that will grow.
    public enum Error: Swift.Error, Equatable {

        case literalMismatch(expected: String, found: String)

        case predicateFailed(description: String)

        case byteMismatch(expected: [UInt8], found: [UInt8])

        case expectedEnd(remaining: Int)
    }
}

extension Parser.Match.Error: Swift.Hashable {}
