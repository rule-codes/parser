#if CollectionLeaves
    public import Collection

    extension Parser::Parser.Prefix {

        public struct While<Input: Collection.Slice.`Protocol`>: Parsing
        where Input.Element: Copyable {

            @usableFromInline
            let minLength: Int

            @usableFromInline
            let maxLength: Int

            @usableFromInline
            let predicate: (Input.Element) -> Bool

            @inlinable
            public init(
                minLength: Cardinal = 0,
                maxLength: Cardinal? = nil,
                _ predicate: @escaping (Input.Element) -> Bool
            ) {
                self.minLength = Int(clamping: minLength)
                self.maxLength = maxLength.map { Int(clamping: $0) } ?? .max
                self.predicate = predicate
            }
        }
    }

    extension Parser::Parser.Prefix.While {
        public typealias Output = Input

        public typealias Failure = Error
    }

    extension Parser::Parser.Prefix.While {
        @inlinable
        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            var count = 0
            var endIndex = input.startIndex

            while endIndex < input.endIndex {
                if count >= maxLength {
                    break
                }
                guard predicate(input[endIndex]) else {
                    break
                }
                input.formIndex(after: &endIndex)
                count += 1
            }

            guard count >= minLength else {
                throw .countTooLow(expected: minLength, got: count)
            }

            let result = input[input.startIndex..<endIndex]
            input = input[endIndex...]
            return result
        }
    }

    extension Parser::Parser.Prefix.While {

        public enum Error: Swift::Error, Equatable {

            case countTooLow(expected: Int, got: Int)
        }
    }
#endif
