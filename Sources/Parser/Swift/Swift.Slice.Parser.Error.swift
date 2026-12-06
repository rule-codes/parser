extension Swift::Slice.Parser where Base.Element: Equatable & Copyable {

    public enum Error: Swift::Error, Equatable { case mismatch }
}
