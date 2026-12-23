#if Machine
    extension Parser.Machine {

        @frozen public enum Lookahead {

            case unbounded

            case next
        }
    }
#endif
