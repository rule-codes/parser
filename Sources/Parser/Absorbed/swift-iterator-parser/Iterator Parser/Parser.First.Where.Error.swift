#if IteratorLeaves

    extension Parser::Parser.First.Where
    where Source: ~Copyable & ~Escapable, Source.Element: Copyable & Escapable, Source.Failure == Never {

        @frozen public enum Error: Swift::Error, Equatable {
            case predicateFailed(expected: String)
        }
    }
#endif
