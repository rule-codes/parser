extension Parser.Expression.Ternary {

    @usableFromInline
    enum Function {

        case operands((Operand, Operand, Operand) -> Operand)

        case outputs((Operand, Op.Output, Operand, Op.Output, Operand) -> Operand)
    }
}
