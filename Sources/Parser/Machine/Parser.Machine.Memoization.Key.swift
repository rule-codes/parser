#if Machine

    extension Parser.Machine.Memoization {

        struct Key: Hashable {
            let position: Checkpoint
            let node: Ordinal
        }
    }
#endif
