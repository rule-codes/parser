#if CollectionLeaves
    extension Parser {
        public enum Prefix {}
    }

    @available(*, deprecated, renamed: "Parser.Prefix")
    public typealias Prefix = Parser.Prefix
#endif
