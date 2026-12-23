extension Parser.Expression.Prefix {

    @usableFromInline
    enum Function {

        case operand((Operand) -> Operand)

        case output((Op.Output, Operand) -> Operand)
    }
}
