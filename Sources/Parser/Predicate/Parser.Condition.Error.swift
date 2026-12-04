#if Predicate
    extension Parser.Condition {

        public enum Error: Swift::Error, Equatable {
            case empty
            case rejected
        }
    }
#endif
