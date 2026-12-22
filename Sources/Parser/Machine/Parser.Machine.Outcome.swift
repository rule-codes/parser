#if Machine
    package import Machine

    extension Parser.Machine {

        package enum Outcome<Checkpoint, Failure: Swift::Error> {

            case success(output: Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>, end: Checkpoint, reach: Checkpoint?)

            case failure(Failure, reach: Checkpoint?)
        }
    }

    extension Parser.Machine.Outcome {
        package var reach: Checkpoint? {
            switch self {
            case .success(_, _, let reach): return reach
            case .failure(_, let reach): return reach
            }
        }
    }
#endif
