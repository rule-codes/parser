#if CollectionLeaves
    package import Collection
    package import Index
    package import Iterator
    import Ordinal
    import Parser
    import Tagged

    package enum CollectionParserTest {}

    extension CollectionParserTest {

        package struct Input: Sendable {

            @usableFromInline
            let bytes: [UInt8]

            @usableFromInline
            let _start: Int

            @usableFromInline
            let _end: Int

            @usableFromInline
            init(bytes: [UInt8], start: Int, end: Int) {
                self.bytes = bytes
                self._start = start
                self._end = end
            }

            @inlinable
            package init(_ bytes: [UInt8]) {
                self.init(bytes: bytes, start: 0, end: bytes.count)
            }

            @inlinable
            package init(utf8 string: Swift::String) {
                self.init([UInt8](string.utf8))
            }
        }
    }

    extension CollectionParserTest.Input: Collection.`Protocol` {

        package typealias Element = UInt8

        @inlinable
        package var startIndex: Index::Index<UInt8> {
            Index::Index<UInt8>(_unchecked: Ordinal::Ordinal(UInt(_start)))
        }

        @inlinable
        package var endIndex: Index::Index<UInt8> {
            Index::Index<UInt8>(_unchecked: Ordinal::Ordinal(UInt(_end)))
        }

        @inlinable
        package subscript(_ position: Index::Index<UInt8>) -> UInt8 {
            bytes[Int(bitPattern: position.underlying)]
        }

        @inlinable
        package func index(after i: Index::Index<UInt8>) -> Index::Index<UInt8> {
            i.successor.saturating()
        }

        @inlinable
        @_lifetime(borrow self)
        package borrowing func makeIterator() -> Iterator::Iterator.Chunk<UInt8> {
            Iterator::Iterator.Chunk(bytes.span.extracting(_start..<_end))
        }
    }

    extension CollectionParserTest.Input: Collection.Slice.`Protocol` {

        @inlinable
        package subscript(bounds: Range<Index::Index<UInt8>>) -> Self {
            Self(
                bytes: bytes,
                start: Int(bitPattern: bounds.lowerBound.underlying),
                end: Int(bitPattern: bounds.upperBound.underlying)
            )
        }
    }

    extension CollectionParserTest.Input: ExpressibleByArrayLiteral {

        @inlinable
        package init(arrayLiteral elements: UInt8...) {
            self.init(elements)
        }
    }

    extension CollectionParserTest.Input: Equatable {

        @inlinable
        package static func == (lhs: Self, rhs: Self) -> Bool {
            lhs.bytes[lhs._start..<lhs._end] == rhs.bytes[rhs._start..<rhs._end]
        }
    }
#endif
