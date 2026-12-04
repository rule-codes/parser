#if Predicate && Iterator && Either
    public import Predicate
    public import Iterator
    public import Either

    extension Predicate where T: ~Copyable & ~Escapable {

        public func parser<I: Iterator::Iterator.`Protocol` & ~Copyable & ~Escapable>(
            for input: I.Type
        ) -> Parser::Parser.Witness<I, T, Either<Parser::Parser.Condition.Error, I.Failure>>
        where I.Element == T, I.Element: ~Copyable & ~Escapable {
            Parser::Parser.Witness { input throws(Either<Parser::Parser.Condition.Error, I.Failure>) in
                let next: T?
                do throws(I.Failure) {
                    next = try input.next()
                } catch { throw .right(error) }
                guard let element = consume next else { throw .left(.empty) }
                guard self(element) else { throw .left(.rejected) }
                return element
            }
        }
    }

#endif
