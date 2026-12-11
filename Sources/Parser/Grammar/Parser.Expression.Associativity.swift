extension Parser.Expression {
    @frozen public enum Associativity: Sendable {

        case left

        case right

        case none
    }
}
