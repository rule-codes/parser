import Parser

struct Cursor: ~Copyable, ~Escapable {
    let values: Span<Int>
    @_lifetime(copy values)
    init(_ values: Span<Int>) { self.values = values }
}

@Parser.Builder<Cursor>
func branch(_ left: Bool) -> Either<Parser.Witness<Cursor, Span<Int>, Never>, Parser.Witness<Cursor, Span<Int>, Never>>.Parser {
    if left { Parser.Witness<Cursor, Span<Int>, Never> { $0.values } } else { Parser.Witness<Cursor, Span<Int>, Never> { $0.values } }
}

func scopedResult() throws(Either<Never, Never>) {
    let values = [1, 2]
    var input = Cursor(values.span)
    let parser = branch(true)
    let output = try parser.parse(&input)
    _ = output.count
}
