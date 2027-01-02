public import Parser

extension Parser {

    public enum Laws {}
}

extension Parser.Laws {

    @inlinable
    public static func determinism<P: Parsing & ~Copyable>(_ parser: borrowing P, on input: P.Input) -> Bool
    where
        P.Input: Equatable & Copyable & Escapable,
        P.Output: Equatable & Copyable & Escapable,
        P.Failure: Equatable
    {
        var first = input
        var second = input
        let one: Result<P.Output, P.Failure>
        do throws(P.Failure) {
            one = .success(try parser.parse(&first))
        } catch {
            one = .failure(error)
        }
        let other: Result<P.Output, P.Failure>
        do throws(P.Failure) {
            other = .success(try parser.parse(&second))
        } catch {
            other = .failure(error)
        }
        return one == other && first == second
    }
}
