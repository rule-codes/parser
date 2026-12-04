#if IteratorLeaves
    extension Parser {
        public enum First {}
    }

    @available(*, deprecated, renamed: "Parser.First")
    public typealias First = Parser.First
#endif
