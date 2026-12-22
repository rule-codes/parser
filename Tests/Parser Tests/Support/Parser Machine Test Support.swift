#if Machine
    import Cursor
    import Ordinal
    import Parser

    extension Sample {
        struct Input: Cursor.`Protocol`, Hashable, Sendable {
            let bytes: [UInt8]
            var position: Int

            init(_ bytes: [UInt8]) {
                self.bytes = bytes
                self.position = 0
            }

            init(utf8 string: Swift::String) {
                self.init(Array(string.utf8))
            }
        }
    }

    extension Sample.Input {
        var first: UInt8? { position < bytes.count ? bytes[position] : nil }

        var isEmpty: Bool { position >= bytes.count }

        var checkpoint: Ordinal { Ordinal(UInt(position)) }

        mutating func advance() {
            position += 1
        }

        mutating func seek(to checkpoint: Ordinal) {
            position = Int(checkpoint.rawValue)
        }

        mutating func next() -> UInt8? {
            guard let element = first else { return nil }
            advance()
            return element
        }

        func remainingBytes() -> [UInt8] {
            Array(bytes[position...])
        }
    }

    enum Sample {}

    extension Sample {

        struct Byte: Parsing, Sendable {}

        struct Match: Parsing, Sendable {
            let expected: UInt8
        }
    }

    extension Sample.Byte {
        enum Error: Swift::Error, Sendable {
            case endOfInput
        }

        func parse(_ input: inout Sample.Input) throws(Error) -> UInt8 {
            guard let byte = input.first else {
                throw .endOfInput
            }

            input.advance()
            return byte
        }
    }

    extension Sample.Match {
        enum Error: Swift::Error, Sendable {
            case mismatch(expected: UInt8, actual: UInt8?)
        }

        func parse(_ input: inout Sample.Input) throws(Error) -> UInt8 {
            guard let byte = input.first else {
                throw .mismatch(expected: expected, actual: nil)
            }
            guard byte == expected else {
                throw .mismatch(expected: expected, actual: byte)
            }

            input.advance()
            return byte
        }
    }

    func makeInput(_ bytes: [UInt8]) -> Sample.Input {
        Sample.Input(bytes)
    }

    func makeInput(_ string: Swift::String) -> Sample.Input {
        Sample.Input(utf8: string)
    }

    extension Parser.Machine.Outcome {
        var isSuccess: Bool {
            switch self {
            case .success: true
            case .failure: false
            }
        }

        var isFailure: Bool { !isSuccess }
    }
#endif
