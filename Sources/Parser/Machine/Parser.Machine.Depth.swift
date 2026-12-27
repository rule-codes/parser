#if Machine
    extension Parser.Machine {

        package struct Depth {
            package private(set) var count = 0

            package init() {}
        }
    }

    extension Parser.Machine.Depth {

        package mutating func descend() {
            count += 1
        }

        package mutating func ascend() {
            count -= 1
        }
    }
#endif
