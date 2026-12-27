#if Machine
    extension Parser.Machine {

        package struct Observation<Checkpoint: Comparable> {
            package var reach: Checkpoint?

            package var height: Int? = 0

            package init(reach: Checkpoint?) {
                self.reach = reach
            }
        }
    }

    extension Parser.Machine.Observation {

        package mutating func extend(to position: Checkpoint?) {
            reach = reach.flatMap { current in position.map { Swift.max(current, $0) } }
        }

        package mutating func absorb(reach: Checkpoint?, height: Int?) {
            extend(to: reach)
            self.height = self.height.flatMap { current in height.map { Swift.max(current, $0) } }
        }

        package mutating func ascend() {
            height = height.map { Swift.min($0, .max - 1) + 1 }
        }
    }
#endif
