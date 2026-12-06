#if Choice
    extension Parser {
        public enum Choice {}
    }

    @available(*, deprecated, renamed: "Parser.Choice")
    public typealias OneOf = Parser.Choice
#endif
