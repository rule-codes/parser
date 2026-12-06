#if IteratorLeaves

    extension Parser.Literal where Input: ~Copyable & ~Escapable {

        public enum Error: Swift::Error, Equatable { case mismatch }
    }
#endif
