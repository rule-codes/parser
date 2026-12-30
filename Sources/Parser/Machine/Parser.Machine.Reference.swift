#if Machine
    public import Cursor
    public import Machine

    extension Parser.Machine {

        @frozen
        public struct Reference<
            Input: Cursor.`Protocol` & ~Copyable,
            Failure: Swift::Error,
            Output
        > {
            package let node: Node<Input, Failure>.ID

            package init(node: Node<Input, Failure>.ID) {
                self.node = node
            }
        }
    }

    extension Parser.Machine.Reference {

        public func expression(
            in builder: inout Parser.Machine.Builder<Input, Failure>
        ) -> Parser.Machine.Expression<Input, Failure, Output> {
            let node = Parser.Machine.Node<Input, Failure>.ref(self.node)
            return Parser.Machine.Expression(node: builder.allocate(node))
        }
    }

    extension Parser.Machine.Reference: Swift.Equatable where Input: Swift.Equatable, Failure: Swift.Equatable, Output: Swift.Equatable {}
    extension Parser.Machine.Reference: Swift.Hashable where Input: Swift.Hashable, Failure: Swift.Hashable, Output: Swift.Hashable {}
#endif
