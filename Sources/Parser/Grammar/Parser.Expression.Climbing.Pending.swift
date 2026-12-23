public import Cardinal

extension Parser.Expression.Climbing {

    @usableFromInline
    enum Pending {
        case binary(Parser.Expression.Operator<Operand, Op>, Op.Output)
        case middle(Parser.Expression.Ternary<Operand, Op>, opening: Op.Output)
        case last(Parser.Expression.Ternary<Operand, Op>, opening: Op.Output, middle: Operand, closing: Op.Output)
    }
}

extension Parser.Expression.Climbing.Pending {

    @inlinable
    var precedence: Cardinal {
        switch self {
        case .binary(let op, _): op.precedence

        case .middle(let ternary, _), .last(let ternary, _, _, _): ternary.precedence
        }
    }

    @inlinable
    var associativity: Parser.Expression.Associativity {
        switch self {
        case .binary(let op, _): op.associativity

        case .middle(let ternary, _), .last(let ternary, _, _, _): ternary.associativity
        }
    }

    @inlinable
    var ceiling: Parser.Expression.Climbing<Atom, Op>.Bound {
        .init(precedence: precedence, inclusive: associativity != .none)
    }

    @inlinable
    var operandFloor: Parser.Expression.Climbing<Atom, Op>.Bound {
        switch self {
        case .middle: .init(precedence: 0, inclusive: true)

        case .binary, .last: .init(precedence: precedence, inclusive: associativity == .right)
        }
    }
}
