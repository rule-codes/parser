#if Repetition

    extension Parser.Many where Source: ~Copyable & ~Escapable {

        @frozen public enum Error: Swift::Error {
            case invalidBounds
            case noProgress
            case countTooLow(expected: Int, got: Int)
            case countTooHigh(expected: Int, got: Int)
            case element(Element.Failure)
        }
    }

    extension Parser.Many.Error: Equatable where Source: ~Copyable & ~Escapable, Element.Failure: Equatable {}
#endif
