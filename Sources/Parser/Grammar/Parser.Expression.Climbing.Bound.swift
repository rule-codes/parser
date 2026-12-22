public import Cardinal

extension Parser.Expression.Climbing {

    @usableFromInline
    struct Bound {
        @usableFromInline let precedence: Cardinal
        @usableFromInline let inclusive: Bool

        @inlinable
        init(precedence: Cardinal, inclusive: Bool) {
            self.precedence = precedence
            self.inclusive = inclusive
        }
    }
}

extension Parser.Expression.Climbing.Bound {

    @inlinable
    func admits(minimum other: Cardinal) -> Bool {
        inclusive ? other >= precedence : other > precedence
    }

    @inlinable
    func admits(maximum other: Cardinal) -> Bool {
        inclusive ? other <= precedence : other < precedence
    }
}
