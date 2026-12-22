#if Machine
    extension Parser.Machine {

        @frozen public enum Lookahead: Sendable {

            case unbounded

            case next
        }
    }
#endif
