#if CollectionLeaves
    public import Collection

    extension Parser::Parser.Prefix {

        public struct While<Input: Collection.Slice.`Protocol`>: Parsing
        where Input.Element: Copyable {

            @usableFromInline
            let minimum: Int

            @usableFromInline
            let maximum: Int

            @usableFromInline
            let predicate: (Input.Element) -> Bool

            @inlinable
            public init(
                minimum: Cardinal = 0,
                maximum: Cardinal? = nil,
                _ predicate: @escaping (Input.Element) -> Bool
            ) {
                self.minimum = Int(clamping: minimum)
                self.maximum = maximum.map { Int(clamping: $0) } ?? .max
                self.predicate = predicate
            }

            @available(*, deprecated, renamed: "init(minimum:maximum:_:)")
            @inlinable
            public init(
                minLength: Int,
                maxLength: Int?,
                _ predicate: @escaping (Input.Element) -> Bool
            ) {
                self.init(
                    minimum: Cardinal(UInt(clamping: minLength)),
                    maximum: maxLength.map { Cardinal(UInt(clamping: $0)) },
                    predicate
                )
            }

            @available(*, deprecated, renamed: "init(minimum:_:)")
            @inlinable
            public init(minLength: Int, _ predicate: @escaping (Input.Element) -> Bool) {
                self.init(minimum: Cardinal(UInt(clamping: minLength)), predicate)
            }

            @available(*, deprecated, renamed: "init(maximum:_:)")
            @inlinable
            public init(maxLength: Int?, _ predicate: @escaping (Input.Element) -> Bool) {
                self.init(maximum: maxLength.map { Cardinal(UInt(clamping: $0)) }, predicate)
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
                if count >= maximum {
                    break
                }
                guard predicate(input[endIndex]) else {
                    break
                }
                input.formIndex(after: &endIndex)
                count += 1
            }

            guard count >= minimum else {
                throw .countTooLow(expected: minimum, got: count)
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
