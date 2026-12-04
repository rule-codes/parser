import Parser

extension User {
    struct Records: Parsing {
    }
}

extension User.Records {
    var body: some Parsing<Substring, [User], Either<Repetition<PartialRangeFrom<Cardinal>, User.Parser>.Error, User.Parser.Invalid>> {
        (0...).parser { User.Parser() }
    }
}
