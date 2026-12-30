public import Checkpoint

extension Parser.Chain {
    @frozen public struct Access<Operand: Parsing> {
        @usableFromInline
        let operand: Operand

        @usableFromInline
        init(operand: Operand) {
            self.operand = operand
        }
    }
}

extension Parser.Chain.Access {
    @inlinable
    public func left<Op: Parsing>(
        _ op: Op,
        combine: @escaping (Operand.Output, Op.Output, Operand.Output) -> Operand.Output
    ) -> Parser.Chain.Left<Operand, Op>
    where Op.Input == Operand.Input, Operand.Input: Copyable & Checkpoint.`Protocol`, Operand.Input.Checkpoint: Equatable {
        Parser.Chain.Left(operand: operand, operator: op, combine: combine)
    }

    @inlinable
    public func right<Op: Parsing>(
        _ op: Op,
        combine: @escaping (Operand.Output, Op.Output, Operand.Output) -> Operand.Output
    ) -> Parser.Chain.Right<Operand, Op>
    where Op.Input == Operand.Input, Operand.Input: Copyable & Checkpoint.`Protocol`, Operand.Input.Checkpoint: Equatable {
        Parser.Chain.Right(operand: operand, operator: op, combine: combine)
    }
}

extension Parser.Chain.Access: Swift.Sendable where Operand: Swift.Sendable {}
extension Parser.Chain.Access: Swift.Equatable where Operand: Swift.Equatable {}
extension Parser.Chain.Access: Swift.Hashable where Operand: Swift.Hashable {}
