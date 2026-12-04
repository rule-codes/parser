import Foundation
import Parser

@main
private struct UserRecordsExample {
}

extension UserRecordsExample {
    static func main() {
        let paths = Array(CommandLine.arguments.dropFirst())
        var samples: [(String, String)] = []
        do {
            if paths.isEmpty {
                let directory = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent()
                for name in ["complete", "rejected", "invalid-age"] {
                    let url = directory.appendingPathComponent("Samples/\(name).txt")
                    samples.append((name, try String(contentsOf: url, encoding: .utf8)))
                }
            } else {
                for path in paths {
                    samples.append((path, try String(contentsOfFile: path, encoding: .utf8)))
                }
            }
        } catch {
            print("Cannot read the samples.")
            return
        }

        for (name, text) in samples {
            print("\n--- \(name) ---")
            var input = text[...]
            do {
                let users = try User.Records().parse(&input)
                for user in users { print("User(name: \(user.name.debugDescription), age: \(user.age))") }
                print(input.isEmpty ? "Complete: \(users.count) records" : "Stopped: \(users.count) records; next record rejected")
            } catch {
                switch error {
                case .left(let failure): print("Repetition failed: \(failure)")
                case .right(.age(let age)): print("Fatal: age \(age) must be an integer in 0...130")
                }
                print("No batch returned; earlier accepted input remains consumed.")
            }
            print("Remaining input: \(String(input).debugDescription)")
        }
    }
}
