public import Checkpoint

extension Parser {
    @frozen public enum Chain: Sendable {}
}

extension Parser.Chain.Left: Parsing {

    public typealias Input = Operand.Input
    public typealias Output = Operand.Output
    public typealias Failure = Operand.Failure

    @inlinable
    public func parse(_ input: inout Input) throws(Failure) -> Output {

        var result = try operand.parse(&input)

        while true {
            let saved = input.checkpoint

            let op: Operator.Output
            do throws(Operator.Failure) {
                op = try `operator`.parse(&input)
            } catch {

                input.seek(to: saved)
                break
            }

            let rhs: Operand.Output
            do throws(Operand.Failure) {
                rhs = try operand.parse(&input)
            } catch {

                input.seek(to: saved)
                break
            }

            guard input.checkpoint != saved else {
                input.seek(to: saved)
                break
            }

            result = combine(result, op, rhs)
        }

        return result
    }
}

extension Parser.Chain.Right: Parsing {

    public typealias Input = Operand.Input
    public typealias Output = Operand.Output
    public typealias Failure = Operand.Failure

    @inlinable
    public func parse(_ input: inout Input) throws(Failure) -> Output {

        var entry = input.checkpoint

        var last = try operand.parse(&input)

        var pending: [(lhs: Operand.Output, op: Operator.Output)] = []

        while true {
            let saved = input.checkpoint

            let op: Operator.Output
            do throws(Operator.Failure) {
                op = try `operator`.parse(&input)
            } catch {

                input.seek(to: saved)
                break
            }

            let next = input.checkpoint
            guard next != entry else {
                input.seek(to: saved)
                break
            }

            let rhs: Operand.Output
            do throws(Operand.Failure) {
                rhs = try operand.parse(&input)
            } catch {

                input.seek(to: saved)
                break
            }

            pending.append((last, op))
            last = rhs
            entry = next
        }

        while let step = pending.popLast() {
            last = combine(step.lhs, step.op, last)
        }

        return last
    }
}

extension Parsing {

    @inlinable
    public var chain: Parser.Chain.Access<Self> {
        Parser.Chain.Access(operand: self)
    }
}
