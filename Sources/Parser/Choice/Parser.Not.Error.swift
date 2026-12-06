#if Choice

    extension Parser.Not where Upstream.Input: ~Copyable & ~Escapable, Upstream.Output: ~Copyable & ~Escapable {

        public enum Error: Swift::Error {
            case unexpectedMatch
            case upstream(Upstream.Failure)
        }
    }
#endif
