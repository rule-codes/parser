public import Parser_Core
public import Checkpoint

extension Chain {
    public struct Access<Operand: Parsing> {
        @usableFromInline
        let operand: Operand

        @usableFromInline
        init(operand: Operand) {
            self.operand = operand
        }
    }
}

extension Chain.Access {
    @inlinable
    public func left<Op: Parsing>(
        _ op: Op,
        combine: @escaping (Operand.Output, Op.Output, Operand.Output) -> Operand.Output
    ) -> Chain.Left<Operand, Op>
    where Op.Input == Operand.Input, Operand.Input: Copyable & Restorable, Operand.Input.Checkpoint: Equatable {
        Chain.Left(operand: operand, operator: op, combine: combine)
    }

    @inlinable
    public func right<Op: Parsing>(
        _ op: Op,
        combine: @escaping (Operand.Output, Op.Output, Operand.Output) -> Operand.Output
    ) -> Chain.Right<Operand, Op>
    where Op.Input == Operand.Input, Operand.Input: Copyable & Restorable, Operand.Input.Checkpoint: Equatable {
        Chain.Right(operand: operand, operator: op, combine: combine)
    }
}
