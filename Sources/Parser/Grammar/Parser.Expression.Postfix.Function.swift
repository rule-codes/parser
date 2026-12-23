extension Parser.Expression.Postfix {

    @usableFromInline
    enum Function {

        case operand((Operand) -> Operand)

        case output((Operand, Op.Output) -> Operand)
    }
}
