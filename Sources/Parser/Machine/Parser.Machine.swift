#if Machine
    public import Cursor
    public import Machine

    extension Parser {

        public enum Machine {}
    }

    extension Parser.Machine {

        public typealias Program<
            Input: Cursor.`Protocol` & ~Copyable,
            Failure: Swift::Error
        > =
            Machine::Machine.Program<Leaf<Input, Failure>, Failure, Machine::Machine.Capture.Mode.Unchecked>

        public typealias Node<
            Input: Cursor.`Protocol` & ~Copyable,
            Failure: Swift::Error
        > =
            Machine::Machine.Node<Leaf<Input, Failure>, Failure, Machine::Machine.Capture.Mode.Unchecked>

        typealias Frame<
            Input: Cursor.`Protocol` & ~Copyable,
            Failure: Swift::Error,
            Extra
        > = Machine::Machine.Frame<
            Node<Input, Failure>.ID,
            Input.Checkpoint,
            Machine::Machine.Capture.Mode.Unchecked,
            Failure,
            Extra
        >
    }

    extension Parser.Machine {

        @inlinable
        public static func leaf<Input, Output, Failure, P>(
            _ parser: consuming P,
            lookahead: Lookahead = .unbounded,
            in builder: inout Builder<Input, Failure>
        ) -> Expression<Input, Failure, Output>
        where
            P: Parser::Parsing & ~Copyable,
            P.Input == Input,
            P.Output == Output,
            P.Failure == Failure,
            Input: Cursor.`Protocol` & ~Copyable,
            Failure: Swift::Error
        {
            let node = Node<Input, Failure>.leaf(
                Leaf(lookahead: lookahead) { (input: inout Input) throws(Failure) -> Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked> in
                    Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>.make(try parser.parse(&input))
                }
            )
            return Expression(node: builder.allocate(node))
        }

        @inlinable
        public static func leaf<Input, Output, Failure, P>(
            _ parser: consuming P,
            mapError: @escaping (P.Failure) -> Failure,
            lookahead: Lookahead = .unbounded,
            in builder: inout Builder<Input, Failure>
        ) -> Expression<Input, Failure, Output>
        where
            P: Parser::Parsing & ~Copyable,
            P.Input == Input,
            P.Output == Output,
            Input: Cursor.`Protocol` & ~Copyable,
            Failure: Swift::Error
        {
            let node = Node<Input, Failure>.leaf(
                Leaf(lookahead: lookahead) { (input: inout Input) throws(Failure) -> Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked> in
                    do throws(P.Failure) {
                        return Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>.make(try parser.parse(&input))
                    } catch {
                        throw mapError(error)
                    }
                }
            )
            return Expression(node: builder.allocate(node))
        }

        public static func pure<Input, Output, Failure>(
            _ value: Output,
            in builder: inout Builder<Input, Failure>
        ) -> Expression<Input, Failure, Output>
        where
            Input: Cursor.`Protocol` & ~Copyable,
            Failure: Swift::Error
        {
            let node = Node<Input, Failure>.pure(Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>.make(value))
            return Expression(node: builder.allocate(node))
        }

        public static func sequence<Input, Failure, A, B, C>(
            _ a: Expression<Input, Failure, A>,
            _ b: Expression<Input, Failure, B>,
            combine: @escaping (A, B) -> C,
            in builder: inout Builder<Input, Failure>
        ) -> Expression<Input, Failure, C>
        where
            Input: Cursor.`Protocol` & ~Copyable,
            Failure: Swift::Error
        {
            let capture = builder.inner.captures.insert(combine)
            let node = Node<Input, Failure>.sequence(
                a: a.node,
                b: b.node,
                combine: Machine::Machine.Combine.Erased(capture: capture)
            )
            return Expression(node: builder.allocate(node))
        }

        public static func choice<Input, Failure, Output>(
            _ first: Expression<Input, Failure, Output>,
            _ rest: Expression<Input, Failure, Output>...,
            in builder: inout Builder<Input, Failure>
        ) -> Expression<Input, Failure, Output>
        where
            Input: Cursor.`Protocol` & ~Copyable,
            Failure: Swift::Error
        {
            var nodes: [Node<Input, Failure>.ID] = []
            nodes.reserveCapacity(rest.count + 1)
            nodes.append(first.node)
            for expression in rest { nodes.append(expression.node) }
            return Expression(node: builder.allocate(.oneOf(nodes)))
        }

        public static func many<Input, Failure, T>(
            _ expression: Expression<Input, Failure, T>,
            in builder: inout Builder<Input, Failure>
        ) -> Expression<Input, Failure, [T]>
        where
            Input: Cursor.`Protocol` & ~Copyable,
            Failure: Swift::Error
        {
            let node = Node<Input, Failure>.many(
                child: expression.node,
                finalize: Machine::Machine.Finalize.Array(elementType: T.self, store: &builder.inner.captures)
            )
            return Expression(node: builder.allocate(node))
        }

        public static func optional<Input, Failure, T>(
            _ expression: Expression<Input, Failure, T>,
            in builder: inout Builder<Input, Failure>
        ) -> Expression<Input, Failure, T?>
        where
            Input: Cursor.`Protocol` & ~Copyable,
            Failure: Swift::Error
        {
            let some: (T) -> T? = { Swift::Optional.some($0) }
            let capture = builder.inner.captures.insert(some)
            let node = Node<Input, Failure>.optional(
                child: expression.node,
                wrapSome: Machine::Machine.Transform.Erased(capture: capture),
                noneValue: Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>.make(T?.none)
            )
            return Expression(node: builder.allocate(node))
        }
    }

    extension Parser.Machine {

        public static func recursive<Input, Output, Failure>(
            _ build: (
                inout Builder<Input, Failure>,
                Reference<Input, Failure, Output>
            ) -> Expression<Input, Failure, Output>
        ) -> Prepared<Input, Output, Failure>
        where
            Input: Cursor.`Protocol` & ~Copyable,
            Failure: Swift::Error
        {
            var builder = Builder<Input, Failure>()
            let reference = Reference<Input, Failure, Output>(node: builder.allocate(.hole))
            let root = build(&builder, reference)
            return Prepared(program: builder.build(), root: root.node)
        }

        public static func build<Input, Output, Failure>(
            _ build: (inout Builder<Input, Failure>) -> Expression<Input, Failure, Output>
        ) -> Prepared<Input, Output, Failure>
        where
            Input: Cursor.`Protocol` & ~Copyable,
            Failure: Swift::Error
        {
            var builder = Builder<Input, Failure>()
            let root = build(&builder)
            return Prepared(program: builder.build(), root: root.node)
        }
    }
#endif
