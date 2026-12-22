#if Machine
    extension Parser.Machine.Memoization {

        struct Entry {
            let outcome: Parser.Machine.Outcome<Checkpoint, Failure>

            let height: Int
        }
    }
#endif
