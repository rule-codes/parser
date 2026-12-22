#if Machine

    extension Parser.Machine {

        struct Scope<Checkpoint> {
            let node: Ordinal
            let start: Checkpoint
            let depth: Int
        }
    }
#endif
