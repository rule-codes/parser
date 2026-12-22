extension Parser.Constraint {
    @frozen public enum Error: Swift.Error, Equatable {

        case countTooLow(expected: Int, got: Int)

        case countTooHigh(expected: Int, got: Int)

        case validationFailed(value: String, reason: String)
    }
}

extension Parser.Constraint.Error: Swift.Hashable {}
