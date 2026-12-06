import Parser

func escapingResult() throws(Either<Never, Never>) -> Span<Int> {
    let values = [1, 2]
    var input = values.span
    let selected: Either<Parser.Witness<Span<Int>, Span<Int>, Never>, Parser.Witness<Span<Int>, Span<Int>, Never>> = .left(Parser.Witness { $0 })
    let parser = selected.parser()
    return try parser.parse(&input)
}
