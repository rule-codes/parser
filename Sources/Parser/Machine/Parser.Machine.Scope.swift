#if Machine

    extension Parser.Machine {

        struct Scope<Checkpoint: Comparable> {
            let node: Ordinal
            let start: Checkpoint
            let outer: Observation<Checkpoint>
        }
    }
#endif
