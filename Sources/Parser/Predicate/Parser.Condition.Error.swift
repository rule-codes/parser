#if Predicate
    public import Predicate

    extension Parser.Condition {

        public enum Error: Swift::Error, Equatable {
            case empty
            case rejected
        }
    }

    extension Predicate where T: ~Copyable & ~Escapable {
        @available(*, deprecated, renamed: "Parser.Condition.Error")
        public typealias Error = Parser::Parser.Condition.Error
    }
#endif
