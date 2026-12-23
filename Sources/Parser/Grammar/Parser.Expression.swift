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

            if let found = infix(&input),
                floor.admits(minimum: found.precedence),
                ceiling?.admits(maximum: found.precedence) ?? true,
                input.checkpoint != entry
            {
                let after = input.checkpoint
                do throws(Failure) {
                    let rhs = try parseOperand(&input)
                    suspended.append(Suspension(lhs: lhs, pending: found, before: before, floor: floor, entry: entry))
                    floor = found.operandFloor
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

                switch outer.pending {
                case .binary(let op, let output):
                    lhs = op.apply(outer.lhs, output, lhs)
                    ceiling = outer.pending.ceiling

                case .last(let ternary, let opening, let middle, let closing):
                    lhs = ternary.apply(outer.lhs, opening, middle, closing, lhs)
                    ceiling = outer.pending.ceiling

                case .middle(let ternary, let opening):
                    guard let (closing, after, third) = rest(&input, closing: ternary.closing) else {
                        input.seek(to: outer.before)
                        lhs = outer.lhs
                        continue
                    }
                    let pending = Pending.last(ternary, opening: opening, middle: lhs, closing: closing)
                    suspended.append(
                        Suspension(lhs: outer.lhs, pending: pending, before: outer.before, floor: floor, entry: entry)
                    )
                    floor = pending.operandFloor
                    ceiling = nil
                    entry = after
                    lhs = third
                }
                break
            }
        }
    }

    @inlinable
    func infix(_ input: inout Input) -> Pending? {
        let start = input.checkpoint
        let binary = longest(&input, operators, \.parser)
        guard !ternaryOps.isEmpty else { return binary.map { .binary($0.candidate, $0.output) } }

        let end = input.checkpoint
        input.seek(to: start)
        if let ternary = longest(&input, ternaryOps, \.opening), binary == nil || end < input.checkpoint {
            return .middle(ternary.candidate, opening: ternary.output)
        }
        input.seek(to: end)
        return binary.map { .binary($0.candidate, $0.output) }
    }

    @inlinable
    func rest(
        _ input: inout Input,
        closing parser: Op
    ) -> (closing: Op.Output, after: Input.Checkpoint, operand: Operand)? {
        do throws(Op.Failure) {
            let closing = try parser.parse(&input)
            let after = input.checkpoint
            do throws(Failure) {
                return (closing, after, try parseOperand(&input))
            } catch {
                return nil
            }
        } catch {
            return nil
        }
    }

    @inlinable
    func parseOperand(_ input: inout Input) throws(Failure) -> Operand {

        var pending: [(prefix: Parser.Expression.Prefix<Operand, Op>, output: Op.Output, before: Input.Checkpoint)] = []

        while true {
            let before = input.checkpoint
            guard let prefix = longest(&input, prefixOps, \.parser), input.checkpoint != before else {
                input.seek(to: before)
                break
            }
            pending.append((prefix.candidate, prefix.output, before))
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

        while true {
            let before = input.checkpoint
            guard let postfix = longest(&input, postfixOps, \.parser), input.checkpoint != before else {
                input.seek(to: before)
                break
            }
            operand = postfix.candidate.apply(operand, postfix.output)
        }

        while let last = pending.popLast() {
            operand = last.prefix.apply(last.output, operand)
        }

        return operand
    }

    @inlinable
    func longest<Candidate>(
        _ input: inout Input,
        _ candidates: [Candidate],
        _ parser: (Candidate) -> Op
    ) -> (candidate: Candidate, output: Op.Output)? {
        let start = input.checkpoint
        var best: (candidate: Candidate, output: Op.Output, end: Input.Checkpoint)?

        for candidate in candidates {
            input.seek(to: start)
            do throws(Op.Failure) {
                let output = try parser(candidate).parse(&input)
                let end = input.checkpoint
                if best.map({ $0.end < end }) ?? true {
                    best = (candidate, output, end)
                }
            } catch {
                continue
            }
        }

        input.seek(to: best?.end ?? start)
        return best.map { ($0.candidate, $0.output) }
    }
}

extension Parser.Expression.Climbing {

    public typealias Operand = Atom.Output
}
