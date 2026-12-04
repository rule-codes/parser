#if CollectionLeaves
    public import Collection

    extension Parser::Parser.Prefix {

        public struct Before<Input: Collection.Slice.`Protocol`>: Parsing
        where Input.Element: Equatable, Input.Element: Copyable {

            @usableFromInline
            let delimiter: [Input.Element]

            @inlinable
            public init(_ delimiter: [Input.Element]) {
                self.delimiter = delimiter
            }
        }
    }

    extension Parser::Parser.Prefix.Before {
        public typealias Output = Input

        public typealias Failure = Never
    }

    extension Parser::Parser.Prefix.Before {
        @inlinable
        public borrowing func parse(_ input: inout Input) -> Output {
            var endIndex = input.startIndex

            outer: while endIndex < input.endIndex {

                var checkIndex = endIndex
                for element in delimiter {
                    guard checkIndex < input.endIndex else {
                        endIndex = input.endIndex
                        break outer
                    }
                    guard input[checkIndex] == element else {

                        input.formIndex(after: &endIndex)
                        continue outer
                    }
                    input.formIndex(after: &checkIndex)
                }

                break
            }

            let result = input[input.startIndex..<endIndex]
            input = input[endIndex...]
            return result
        }
    }

    extension Parser::Parser.Prefix {
        @available(*, deprecated, renamed: "Parser.Prefix.Before")
        public typealias UpTo = Before
    }
#endif
