extension Swift::Slice.Parser where Base.Element: Equatable & Copyable {

    @frozen public enum Error: Swift::Error, Equatable { case mismatch }
}
