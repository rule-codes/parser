#if Either
    extension Parser.Separated {

        public enum Trailing: Sendable, Equatable {

            case rejected

            case allowed
        }
    }
#endif
