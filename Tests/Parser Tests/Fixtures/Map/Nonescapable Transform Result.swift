import Map
import Parser

struct Scoped: ~Copyable, ~Escapable {
    let value: Int
}

struct Source: Parsing {
}

extension Source {
    typealias Input = Int

    typealias Output = Int

    typealias Failure = Never
}

extension Source {
    borrowing func parse(_ input: inout Int) -> Int {
        input
    }
}

func proveStoredTransformCannotReturnNonescapableResult() {
    _ = Source().map { (value: consuming Int) -> Scoped in
        Scoped(value: value)
    }
}
