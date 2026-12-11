#if Choice

    extension Parser.Choice.Two
    where
        P0.Input: ~Copyable & ~Escapable,
        P1.Input: ~Copyable & ~Escapable,
        P0.Output: ~Copyable & Escapable,
        P1.Output: ~Copyable & Escapable
    {

        @frozen public enum Error: Swift::Error {
            case first(P0.Failure)
            case second(P1.Failure)
            case rejected(first: P0.Failure, second: P1.Failure)
        }
    }
#endif
