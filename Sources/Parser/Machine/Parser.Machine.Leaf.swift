#if Machine
    public import Cursor
    public import Machine

    extension Parser.Machine {

        @frozen public struct Leaf<Input: Cursor.`Protocol` & ~Copyable, Failure: Swift::Error> {
            @usableFromInline
            package let run: (inout Input) throws(Failure) -> Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>

            let lookahead: Parser.Machine.Lookahead

            @usableFromInline
            package init(
                lookahead: Parser.Machine.Lookahead,
                _ run: @escaping (inout Input) throws(Failure) -> Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>
            ) {
                self.lookahead = lookahead
                self.run = run
            }
        }
    }
#endif
