#if CollectionLeaves
    public import Either

    public import Collection

    extension Parsing {

        public func parse(
            _ input: consuming Input
        ) throws(Either<Failure, Parser.End<Input>.Error>) -> Output
        where Input: Collection.Slice.`Protocol` & Copyable, Output: Escapable {
            var input = input
            let output: Output
            do throws(Failure) {
                output = try parse(&input)
            } catch {
                throw .left(error)
            }
            guard input.isEmpty else {
                throw .right(.expectedEnd(remaining: input.parserRemainingCount))
            }
            return output
        }
    }

    extension Parsing
    where Input: Collection.Slice.`Protocol` & Copyable, Failure == Parser.End<Input>.Error {

        public func parse(_ input: consuming Input) throws(Parser.End<Input>.Error) -> Output
        where Output: Escapable {
            var input = input
            let output = try parse(&input)
            guard input.isEmpty else {
                throw .expectedEnd(remaining: input.parserRemainingCount)
            }
            return output
        }
    }
#endif
