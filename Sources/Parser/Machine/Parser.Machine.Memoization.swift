#if Machine
    package import Cardinal

    extension Parser.Machine {

        @usableFromInline
        package struct Memoization<Checkpoint: Hashable, Failure: Swift::Error> {
            var storage: [Key: Entry]

            package init() {
                self.storage = [:]
            }

            package init(capacity: Cardinal) {
                self.storage = Dictionary(minimumCapacity: Swift.min(Int(clamping: capacity.rawValue), 1 << 20))
            }
        }
    }

    extension Parser.Machine.Memoization {
        package func lookup(
            at position: Checkpoint,
            node: Ordinal
        ) -> Parser.Machine.Outcome<Checkpoint, Failure>? {
            entry(at: position, node: node)?.outcome
        }

        func entry(at position: Checkpoint, node: Ordinal) -> Entry? {
            storage[Key(position: position, node: node)]
        }

        package mutating func store(
            _ outcome: Parser.Machine.Outcome<Checkpoint, Failure>,
            at position: Checkpoint,
            node: Ordinal,
            height: Int = 0
        ) {
            storage[Key(position: position, node: node)] = Entry(outcome: outcome, height: height)
        }
    }

    extension Parser.Machine.Memoization {
        package var count: Int {
            storage.count
        }

        package var isEmpty: Bool {
            storage.isEmpty
        }

        package mutating func clear() {
            storage.removeAll(keepingCapacity: true)
        }
    }

    extension Parser.Machine.Memoization where Checkpoint: Comparable {

        package mutating func invalidate(_ edit: Parser.Machine.Edit<Checkpoint>) {
            invalidate(from: edit.start)
        }

        package mutating func invalidate(from position: Checkpoint) {
            storage = storage.filter { _, entry in
                entry.outcome.reach.map { $0 < position } ?? false
            }
        }
    }
#endif
