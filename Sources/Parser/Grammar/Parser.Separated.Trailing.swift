#if Either
    extension Parser.Separated {

        @frozen public enum Trailing: Sendable, Equatable {

            case forbidden

            case allowed
        }
    }
#endif
