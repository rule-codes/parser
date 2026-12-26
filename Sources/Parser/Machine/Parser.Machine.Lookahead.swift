#if Machine
    extension Parser.Machine {

        // UNFROZEN: a list of lookahead kinds that will grow.
        public enum Lookahead {

            case unbounded

            case next
        }
    }

    extension Parser.Machine.Lookahead: Swift.Sendable {}
#endif
