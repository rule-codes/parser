#if Predicate
    public import Predicate

    extension Predicate where T: Copyable & Escapable {

        @frozen public struct Parser<Input: Swift::Collection>: Parser::Parsing
        where Input.SubSequence == Input, Input.Element == T {
            public let wrapped: Predicate<T>
            public init(_ wrapped: Predicate<T>) { self.wrapped = wrapped }
        }
    }

    extension Predicate.Parser where T: Copyable & Escapable {
        public typealias Output = T

        public typealias Failure = Self.Error

        public typealias Error = Parser::Parser.Condition.Error
    }

    extension Predicate.Parser where T: Copyable & Escapable {
        public borrowing func parse(_ input: inout Input) throws(Self.Error) -> T {
            guard let element = input.first else { throw .empty }
            guard wrapped(element) else { throw .rejected }
            input = input[input.index(after: input.startIndex)...]
            return element
        }
    }

    extension Parser::Parser.Builder
    where Input: Swift::Collection, Input.SubSequence == Input {
        public static func buildExpression(_ predicate: Predicate<Input.Element>) -> Predicate<Input.Element>.Parser<Input> {
            .init(predicate)
        }
    }

#endif
