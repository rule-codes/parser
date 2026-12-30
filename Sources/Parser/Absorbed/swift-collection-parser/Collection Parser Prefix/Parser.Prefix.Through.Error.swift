#if CollectionLeaves
    public import Collection

    extension Parser::Parser.Prefix.Through
    where Input: Collection.Slice.`Protocol`, Input.Element: Equatable, Input.Element: Copyable {

        @frozen public enum Error: Swift::Error, Equatable {
            case predicateFailed(description: String)
        }
    }

    extension Parser::Parser.Prefix.Through.Error: Swift.Hashable where Input: Swift.Hashable {}
#endif
