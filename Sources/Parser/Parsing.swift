public protocol Parsing<Input, Output, Failure>: ~Copyable {

    associatedtype Input: ~Copyable & ~Escapable

    associatedtype Output: ~Copyable & ~Escapable

    associatedtype Failure: Swift::Error = Never

    // Copyable: with a noncopyable Body the requirement is a read coroutine, and the default's coroutine reached a
    // conforming module as a shared function without a body, which a compiler with assertions (Windows) stops on
    // (rule-codes/toolchain-issues#25).
    associatedtype Body = Never

    @Parser.Builder<Input>
    var body: Body { borrowing get }

    @_lifetime(borrow self, &input)
    borrowing func parse(_ input: inout Input) throws(Failure) -> Output
}

extension Parsing
where
    Self: ~Copyable,
    Input: ~Copyable & ~Escapable,
    Output: ~Copyable & ~Escapable,
    Body == Never
{

    public var body: Never {
        borrowing get {
            fatalError("\(Self.self) is a leaf parser: implement parse(_:) directly")
        }
    }
}

extension Parsing
where
    Self: ~Copyable,
    Input: ~Copyable & ~Escapable,
    Output: ~Copyable & Escapable,
    Body: Parsing,
    Body.Input: ~Copyable & ~Escapable,
    Body.Output: ~Copyable & Escapable
{

    @inlinable
    public borrowing func parse(_ input: inout Body.Input) throws(Body.Failure) -> Body.Output {
        try body.parse(&input)
    }
}
