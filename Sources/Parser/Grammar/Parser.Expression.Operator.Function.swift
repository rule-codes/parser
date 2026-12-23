extension Parser.Expression.Operator {

    @usableFromInline
    enum Function {

        case operands((Operand, Operand) -> Operand)

        case output((Operand, Op.Output, Operand) -> Operand)
    }
}
