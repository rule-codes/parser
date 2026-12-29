#if Machine
    public import Cardinal
    public import Cursor
    import Machine
    internal import Memory_Small
    internal import Stack
    internal import Storage

    extension Parser.Machine {

        // UNFROZEN: the stack-safe machine is still being designed and this record will gain fields.
        public struct Incremental<
            Input: Cursor.`Protocol` & ~Copyable,
            Output,
            Failure: Swift::Error
        > where Input.Checkpoint: Hashable & Comparable {
            package let parser: Prepared<Input, Output, Failure>

            package var memoization: Memoization<Input.Checkpoint, Failure>

            public init(parser: Prepared<Input, Output, Failure>) {
                self.parser = parser
                self.memoization = .init()
            }

            public init(parser: Prepared<Input, Output, Failure>, capacity: Cardinal) {
                self.parser = parser
                self.memoization = .init(capacity: capacity)
            }
        }
    }

    extension Parser.Machine.Prepared where Input: ~Copyable, Input.Checkpoint: Hashable & Comparable {

        public var incremental: Parser.Machine.Incremental<Input, Output, Failure> {
            Parser.Machine.Incremental(parser: self)
        }
    }

    extension Parser.Machine.Incremental where Input: ~Copyable {

        public mutating func invalidate(_ edit: Parser.Machine.Edit<Input.Checkpoint>) {
            memoization.invalidate(edit)
        }

        public mutating func invalidate(from position: Input.Checkpoint) {
            memoization.invalidate(from: position)
        }

        public var count: Int {
            memoization.count
        }

        public var isEmpty: Bool {
            memoization.isEmpty
        }

        public mutating func clear() {
            memoization.clear()
        }
    }

    extension Parser.Machine.Incremental where Input: ~Copyable {

        public mutating func callAsFunction(_ input: inout Input) throws(Failure) -> Output {
            guard let output = try run(&input) else {
                preconditionFailure("Parser.Machine: the program holds an expression of another builder or a choice without alternatives")
            }
            return output
        }
    }

    extension Parser.Machine.Incremental where Input: ~Copyable {

        mutating func run(_ input: inout Input) throws(Failure) -> Output? {

            let program = parser.program
            let root = parser.root
            let limit = parser.limit
            let reserve = parser.reserve
            var frames = Stack<Parser.Machine.Frame<Input, Failure, Parser.Machine.Scope<Input.Checkpoint>>>(minimumCapacity: .init(clamping: .init(reserve.frames)))
            var arena = Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>.Arena(capacity: reserve.values)
            var depth = Parser.Machine.Depth()
            var results: [[Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>]] = []
            var observed = Parser.Machine.Observation(reach: input.checkpoint)

            func close(_ scope: Parser.Machine.Scope<Input.Checkpoint>) -> Parser.Machine.Observation<Input.Checkpoint> {
                let closed = observed
                observed = scope.outer
                observed.absorb(reach: closed.reach, height: closed.height)
                return closed
            }

            func collected() -> [Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>] {
                var values: [Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>] = []
                if let last = results.popLast() { values = last }
                return values
            }

            func recover(from failure: Failure) throws(Failure) -> Parser.Machine.Step {
                while let frame = frames.pop() {
                    switch consume frame {
                    case .oneOf(let alternatives, let index, let savedCheckpoint):
                        guard index < alternatives.count else { continue }
                        input.seek(to: savedCheckpoint)
                        frames.push(
                            .oneOf(
                                alternatives: alternatives,
                                index: index + 1,
                                savedCheckpoint: savedCheckpoint
                            )
                        )
                        return Parser.Machine.Step(visiting: alternatives[index])

                    case .many(_, let savedCheckpoint, _, let finalize):
                        input.seek(to: savedCheckpoint)
                        return Parser.Machine.Step(finalize.finalize(using: program.captures, collected()))

                    case .optional(let savedCheckpoint, _, let handle), .fold(_, let savedCheckpoint, let handle, _):
                        input.seek(to: savedCheckpoint)
                        return Parser.Machine.Step(arena.release(handle))

                    case .recursiveExit:
                        depth.ascend()
                        observed.ascend()
                        continue

                    case .extra(let scope):
                        let closed = close(scope)
                        if let height = closed.height {
                            memoization.store(.failure(failure, reach: closed.reach), at: scope.start, node: scope.node, height: height)
                        }
                        continue

                    case .map, .tryMap, .flatMap, .sequence:
                        continue
                    }
                }
                throw failure
            }

            var step = Parser.Machine.Step(visiting: root)

            while true {
                switch step {
                case .value(let value):
                    guard let frame = frames.pop() else {
                        return value[as: Output.self]
                    }

                    switch consume frame {
                    case .map(let transform):
                        step = Parser.Machine.Step(transform.apply(using: program.captures, value))

                    case .tryMap(let transform):
                        do throws(Failure) {
                            step = Parser.Machine.Step(try transform.apply(using: program.captures, value))
                        } catch {
                            step = try recover(from: error)
                        }

                    case .flatMap(let follow):
                        step = Parser.Machine.Step(visiting: follow.next(using: program.captures, value))

                    case .sequence(.second(let b, let combine)):
                        frames.push(.sequence(.combine(firstHandle: arena.allocate(value), combine: combine)))
                        step = Parser.Machine.Step(visiting: b)

                    case .sequence(.combine(let firstHandle, let combine)):
                        step = Parser.Machine.Step(
                            arena.release(firstHandle).flatMap { combine.combine(using: program.captures, $0, value) }
                        )

                    case .oneOf:
                        step = .value(value)

                    case .many(let child, let priorCheckpoint, _, let finalize):
                        var values = collected()
                        values.append(value)
                        let checkpoint = input.checkpoint
                        if checkpoint == priorCheckpoint {
                            step = Parser.Machine.Step(finalize.finalize(using: program.captures, values))
                        } else {
                            results.append(values)
                            frames.push(
                                .many(
                                    child: child,
                                    savedCheckpoint: checkpoint,
                                    resultHandles: [],
                                    finalize: finalize
                                )
                            )
                            step = Parser.Machine.Step(visiting: child)
                        }

                    case .fold(let child, let priorCheckpoint, let accHandle, let combine):
                        let accumulated = arena.release(accHandle)
                            .flatMap { combine.combine(using: program.captures, $0, value) }
                        let checkpoint = input.checkpoint
                        if checkpoint != priorCheckpoint, let accumulated {
                            frames.push(
                                .fold(
                                    child: child,
                                    savedCheckpoint: checkpoint,
                                    accumulatorHandle: arena.allocate(accumulated),
                                    combine: combine
                                )
                            )
                            step = Parser.Machine.Step(visiting: child)
                        } else {
                            step = Parser.Machine.Step(accumulated)
                        }

                    case .optional(_, let wrapSome, let noneHandle):
                        _ = arena.release(noneHandle)
                        step = Parser.Machine.Step(wrapSome.apply(using: program.captures, value))

                    case .recursiveExit:
                        depth.ascend()
                        observed.ascend()
                        step = .value(value)

                    case .extra(let scope):
                        let closed = close(scope)
                        if let height = closed.height {
                            let outcome = Parser.Machine.Outcome<Input.Checkpoint, Failure>.success(
                                output: value,
                                end: input.checkpoint,
                                reach: closed.reach
                            )
                            memoization.store(outcome, at: scope.start, node: scope.node, height: height)
                        }
                        step = .value(value)
                    }

                case .absent:
                    return nil

                case .visit(let id):
                    let current = id.retag(Parser.Machine.Node<Input, Failure>.self)
                    if let entry = memoization.entry(at: input.checkpoint, node: current.underlying),
                        limit?.admits(height: entry.height, at: depth) ?? true
                    {
                        observed.absorb(reach: entry.outcome.reach, height: entry.height)
                        switch entry.outcome {
                        case .success(let output, let endPosition, _):
                            input.seek(to: endPosition)
                            step = .value(output)

                        case .failure(let failure, _):
                            step = try recover(from: failure)
                        }
                        continue
                    }

                    frames.push(.extra(Parser.Machine.Scope(node: current.underlying, start: input.checkpoint, outer: observed)))
                    observed = Parser.Machine.Observation(reach: input.checkpoint)

                    switch program[current] {
                    case .leaf(let leaf):
                        do throws(Failure) {
                            step = .value(try leaf.run(&input))
                            observed.extend(to: leaf.lookahead == .next ? input.checkpoint : nil)
                        } catch {
                            observed.extend(to: leaf.lookahead == .next ? input.checkpoint : nil)
                            step = try recover(from: error)
                        }

                    case .pure(let value):
                        step = .value(value)

                    case .map(let child, let transform):
                        frames.push(.map(transform: transform))
                        step = Parser.Machine.Step(visiting: child)

                    case .tryMap(let child, let transform):
                        frames.push(.tryMap(transform: transform))
                        step = Parser.Machine.Step(visiting: child)

                    case .flatMap(let child, let follow):
                        frames.push(.flatMap(next: follow))
                        step = Parser.Machine.Step(visiting: child)

                    case .sequence(let a, let b, let combine):
                        frames.push(.sequence(.second(b: b, combine: combine)))
                        step = Parser.Machine.Step(visiting: a)

                    case .oneOf(let alternatives):
                        if alternatives.count > 1 {
                            frames.push(
                                .oneOf(
                                    alternatives: alternatives,
                                    index: 1,
                                    savedCheckpoint: input.checkpoint
                                )
                            )
                        }
                        step = Parser.Machine.Step(visiting: alternatives.first)

                    case .many(let child, let finalize):
                        results.append([])
                        frames.push(
                            .many(
                                child: child,
                                savedCheckpoint: input.checkpoint,
                                resultHandles: [],
                                finalize: finalize
                            )
                        )
                        step = Parser.Machine.Step(visiting: child)

                    case .fold(let child, let initial, let combine):
                        frames.push(
                            .fold(
                                child: child,
                                savedCheckpoint: input.checkpoint,
                                accumulatorHandle: arena.allocate(initial),
                                combine: combine
                            )
                        )
                        step = Parser.Machine.Step(visiting: child)

                    case .optional(let child, let wrapSome, let noneValue):
                        frames.push(
                            .optional(
                                savedCheckpoint: input.checkpoint,
                                wrapSome: wrapSome,
                                noneHandle: arena.allocate(noneValue)
                            )
                        )
                        step = Parser.Machine.Step(visiting: child)

                    case .none:
                        step = .absent

                    case .ref, .hole:
                        if let limit, depth.count >= limit.depth {
                            observed.height = nil
                            step = try recover(from: limit.failure())
                        } else {
                            depth.descend()
                            frames.push(.recursiveExit)
                            step = Parser.Machine.Step(visiting: root)
                        }
                    }
                }
            }
        }
    }
#endif
