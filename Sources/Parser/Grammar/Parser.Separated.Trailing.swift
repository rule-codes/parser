#if Either
    extension Parser.Separated {

        // UNFROZEN: a list of trailing-separator options that will grow.
        public enum Trailing: Sendable, Equatable {

            case forbidden

            case allowed
        }
    }
#endif
