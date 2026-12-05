#if Either
    extension Parser.Separated {

        public enum Trailing: Sendable, Equatable {

            case forbidden

            case allowed
        }
    }

    extension Parser.Separated.Trailing {

        @available(*, deprecated, renamed: "forbidden")
        public static var rejected: Self { .forbidden }
    }
#endif
