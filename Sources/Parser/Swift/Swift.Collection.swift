extension Swift::Collection where Element: Equatable {

    @inlinable
    package func end(of prefix: some Swift::Sequence<Element>, from start: Index) -> Index? {
        var end = start
        for element in prefix {
            guard end != endIndex, self[end] == element else { return nil }
            formIndex(after: &end)
        }
        return end
    }
}

extension Swift::Collection where SubSequence == Self, Element: Equatable {

    @inlinable
    package func rest(after prefix: some Swift::Sequence<Element>) -> Self? {
        guard let end = end(of: prefix, from: startIndex) else { return nil }
        return self[end...]
    }
}
