public import Cardinal
public import Checkpoint

extension Parser {
    @frozen public enum Expression: Sendable {}
}

extension Parser.Expression.Climbing: Parsing {

    public typealias Input = Atom.Input
    public typealias Output = Atom.Output
    public typealias Failure = Atom.Failure

    @inlinable
    public func parse(_ input: inout Input) throws(Failure) -> Output {

        var suspended: [Suspension] = []
        var floor = Bound(precedence: 0, inclusive: true)
        var ceiling: Bound?
        var entry = input.checkpoint
        var lhs = try parseOperand(&input)

        while true {
            let before = input.checkpoint

            if let op = longest(&input, operators, \.parser),
                floor.admits(minimum: op.precedence),
                ceiling?.admits(maximum: op.precedence) ?? true,
                input.checkpoint != entry
            {
                let after = input.checkpoint
                do throws(Failure) {
                    let rhs = try parseOperand(&input)
                    suspended.append(Suspension(lhs: lhs, op: op, before: before, floor: floor, entry: entry))
                    floor = Bound(precedence: op.precedence, inclusive: op.associativity == .right)
                    ceiling = nil
                    entry = after
                    lhs = rhs
                    continue
                } catch {
                    input.seek(to: before)
                }
            } else {
                input.seek(to: before)
            }

            while true {
                guard let outer = suspended.popLast() else { return lhs }
                floor = outer.floor
                entry = outer.entry

                guard input.checkpoint != outer.before else {
                    lhs = outer.lhs
                    continue
                }

                lhs = outer.op.apply(outer.lhs, lhs)
                ceiling = Bound(precedence: outer.op.precedence, inclusive: outer.op.associativity != .none)
                break
            }
        }
    }

    @inlinable
    func parseOperand(_ input: inout Input) throws(Failure) -> Operand {

        var pending: [(prefix: Parser.Expression.Prefix<Operand, Op>, before: Input.Checkpoint)] = []

        while true {
            let before = input.checkpoint
            guard let prefix = longest(&input, prefixOps, \.parser), input.checkpoint != before else {
                input.seek(to: before)
                break
            }
            pending.append((prefix, before))
        }

        var operand: Operand
        while true {
            let before = input.checkpoint
            do throws(Failure) {
                operand = try atom.parse(&input)
                break
            } catch {
                guard let last = pending.popLast() else { throw error }
                input.seek(to: before)
                input.seek(to: last.before)
            }
        }

        while let last = pending.popLast() {
            operand = last.prefix.apply(operand)
        }

        while true {
            let before = input.checkpoint
            guard let postfix = longest(&input, postfixOps, \.parser), input.checkpoint != before else {
                input.seek(to: before)
                return operand
            }
            operand = postfix.apply(operand)
        }
    }

    @inlinable
    func longest<Candidate>(
        _ input: inout Input,
        _ candidates: [Candidate],
        _ parser: (Candidate) -> Op
    ) -> Candidate? {
        let start = input.checkpoint
        var best: (candidate: Candidate, end: Input.Checkpoint)?

        for candidate in candidates {
            input.seek(to: start)
            do throws(Op.Failure) {
                _ = try parser(candidate).parse(&input)
                let end = input.checkpoint
                if best.map({ $0.end < end }) ?? true {
                    best = (candidate, end)
                }
            } catch {
                continue
            }
        }

        input.seek(to: best?.end ?? start)
        return best?.candidate
    }
}

extension Parser.Expression.Climbing {

    public typealias Operand = Atom.Output
}
