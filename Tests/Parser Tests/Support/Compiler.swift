import Compiler_Test_Support
import Foundation
import Testing

extension Compiler {
    static func emissionFailure(named name: String, in group: String = "Parser") throws(Compiler.Error) -> String {
        let result = try emitFixture(named: name, in: group)
        #expect(result.status != 0, "Fixture unexpectedly emitted a module")
        return result.diagnostic
    }

    static func emitFixture(named name: String, in group: String = "Parser") throws(Compiler.Error) -> (status: Int32, diagnostic: String) {
        let products = try Compiler.Products(holding: "Parser", above: Bundle.module)
        guard let resources = Bundle.module.resourceURL else { throw .missing("the resources of Parser Tests") }
        let fixture =
            resources
            .appendingPathComponent("Fixtures")
            .appendingPathComponent(group)
            .appendingPathComponent(name)

        guard FileManager.default.fileExists(atPath: fixture.path) else { throw .missing("compiler fixture \(group)/\(name)") }

        let module = FileManager.default.temporaryDirectory
            .appendingPathComponent("parser-emission-\(UUID().uuidString).swiftmodule")
        defer {
            do { try FileManager.default.removeItem(at: module) } catch {}
        }

        let run = try Compiler.run(
            [
                "-emit-module",
                "-emit-module-path", module.path,
                "-swift-version", "6",
                "-strict-memory-safety",
                "-enable-experimental-feature", "Lifetimes",
                "-module-name", "Proof",
            ] + products.search + [fixture.path]
        )

        #expect(run.resolved, "\(run.output)")
        return (run.status, run.output)
    }
}
