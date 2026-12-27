#if Machine
    import Machine
    import Ordinal
    import Tagged

    extension Parser.Machine {

        enum Step {
            case visit(ID)
            case value(Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>)
            case absent
        }
    }

    extension Parser.Machine.Step {
        typealias ID = Tagged<Parser.Machine.Step, Ordinal>

        init(_ value: Machine::Machine.Value<Machine::Machine.Capture.Mode.Unchecked>?) {
            switch value {
            case .some(let value): self = .value(value)
            case .none: self = .absent
            }
        }

        init<Tag>(visiting node: Tagged<Tag, Ordinal>?) {
            switch node {
            case .some(let node): self = .visit(node.retag(Parser.Machine.Step.self))
            case .none: self = .absent
            }
        }
    }
#endif
