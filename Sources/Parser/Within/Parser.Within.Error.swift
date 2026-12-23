extension Parser.Within where Outer.Input: ~Copyable & ~Escapable, Content.Output: ~Copyable & Escapable {

    @frozen public enum Error: Swift::Error {
        case outer(Outer.Failure)
        case content(Content.Failure)
        case expectedEnd(remaining: Int)
    }
}

extension Parser.Within.Error: Equatable
where
    Outer.Input: ~Copyable & ~Escapable,
    Outer.Failure: Equatable,
    Content.Output: ~Copyable & Escapable,
    Content.Failure: Equatable
{}
