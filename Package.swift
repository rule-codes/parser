// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "parser",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Parser", targets: ["Parser"]),
        .library(name: "Parser Test Support", targets: ["Parser Test Support"]),
        .library(name: "Collection Parser Test Support", targets: ["Collection Parser Test Support"]),
        .library(name: "Cursor Parser Test Support", targets: ["Cursor Parser Test Support"]),
    ],
    traits: [
        .trait(name: "Tagged", description: "Parsing into tagged values"),
        .trait(name: "Repetition", description: "Range-based repetition", enabledTraits: ["Either"]),
        .trait(
            name: "Append",
            description: "Parsing integration for Append",
            enabledTraits: ["Either"]
        ),
        .trait(
            name: "Either",
            description: "Parsing integration for Either"
        ),
        .trait(
            name: "Pair",
            description: "Parsing integration for Pair",
            enabledTraits: ["Either"]
        ),
        .trait(
            name: "Skip",
            description: "Parsing integration for Skip",
            enabledTraits: ["Either"]
        ),
        .trait(
            name: "Always",
            description: "Parsing integration for Always"
        ),
        .trait(
            name: "FlatMap",
            description: "Parsing integration for FlatMap",
            enabledTraits: ["Either"]
        ),
        .trait(
            name: "Lazy",
            description: "Parsing integration for Lazy",
            enabledTraits: ["Either"]
        ),
        .trait(
            name: "Map",
            description: "Parsing integration for Map",
            enabledTraits: ["Either"]
        ),
        .trait(
            name: "Optic",
            description: "Parsing integration for Optic",
            enabledTraits: ["Map"]
        ),
        .trait(
            name: "Predicate",
            description: "Parsing integration for Predicate"
        ),
        .trait(
            name: "Search",
            description: "Parsing integration for Search"
        ),
        .trait(
            name: "Iterator",
            description: "Parsing integration for Iterator"
        ),
        .trait(
            name: "Collection",
            description: "Parsing integration for Collection"
        ),
        .trait(name: "CollectionLeaves", description: "Absorbed CollectionLeaves integration", enabledTraits: ["Collection", "Either"]),
        .trait(name: "IteratorLeaves", description: "Absorbed IteratorLeaves integration", enabledTraits: ["Iterator", "Either"]),
        .trait(name: "Product", description: "Absorbed Product integration", enabledTraits: ["Either"]),
        .trait(name: "Choice", description: "Approved Choice integration", enabledTraits: []),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/checkpoint",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/repetition",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ordinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/append",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/either",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/pair",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/skip",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/always",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/flatmap",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/lazy",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/map",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/optic",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/predicate",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/search",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/iterator",
            branch: "main",
            traits: [.trait(name: "Search", condition: .when(traits: ["Search"])), .trait(name: "Repetition", condition: .when(traits: ["Repetition"]))]
        ),
        .package(
            url: "https://github.com/rule-codes/collection",
            branch: "main",
            traits: [.trait(name: "Search", condition: .when(traits: ["Search"])), .trait(name: "Repetition", condition: .when(traits: ["Repetition"]))]
        ),
        .package(url: "https://github.com/rule-codes/product", branch: "main"),
        .package(url: "https://github.com/rule-codes/cursor", branch: "main"),
    ],
    targets: [
        .testTarget(name: "Repetition Parser Tests", dependencies: [.target(name: "Parser")]),
        .target(name: "Parser Core"),
        .target(
            name: "Parser",
            dependencies: [
                .target(name: "Parser Core"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Checkpoint", package: "checkpoint"),
                .product(name: "Repetition", package: "repetition"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Append", package: "append"), .product(name: "Either", package: "either"),
                .product(name: "Pair", package: "pair"),
                .product(name: "Skip", package: "skip"),
                .product(name: "Always", package: "always"),
                .product(name: "FlatMap", package: "flatmap"),
                .product(name: "Lazy", package: "lazy"),
                .product(name: "Map", package: "map"),
                .product(name: "Optic", package: "optic"),
                .product(name: "Predicate", package: "predicate"),
                .product(name: "Search", package: "search"), .product(name: "Iterator", package: "iterator"), .product(name: "Collection", package: "collection"),
                .product(name: "Product", package: "product"),
            ]
        ),
        .target(
            name: "Parser Test Support",
            dependencies: [
                .target(name: "Parser"),
                .product(name: "Collection", package: "collection"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Support",
            resources: [.copy("Fixtures")]
        ),
        .testTarget(
            name: "Parser Tests",
            dependencies: [
                .target(name: "Parser"),
                .target(name: "Parser Test Support"),
            ]
        ),
        .testTarget(
            name: "Grammar Parser Tests",
            dependencies: [
                .target(name: "Parser"),
                .product(name: "Checkpoint", package: "checkpoint"),
            ]
        ),
        .testTarget(
            name: "Always Parser Tests",
            dependencies: [
                .target(name: "Parser"),
                .target(name: "Parser Test Support"),
            ]
        ),
        .testTarget(
            name: "Append Parser Tests",
            dependencies: [
                .target(name: "Parser"),
                .target(name: "Parser Test Support"),
            ]
        ),
        .testTarget(
            name: "Either Parser Tests",
            dependencies: [
                .target(name: "Parser"),
                .target(name: "Parser Test Support"),
            ]
        ),
        .testTarget(
            name: "FlatMap Parser Tests",
            dependencies: [
                .target(name: "Parser"),
                .target(name: "Parser Test Support"),
            ]
        ),
        .testTarget(
            name: "Lazy Parser Tests",
            dependencies: [
                .target(name: "Parser"),
                .target(name: "Parser Test Support"),
            ]
        ),
        .testTarget(
            name: "Map Parser Tests",
            dependencies: [
                .target(name: "Parser"),
                .target(name: "Parser Test Support"),
            ]
        ),
        .testTarget(
            name: "Optic Parser Tests",
            dependencies: [
                .target(name: "Parser"),
                .target(name: "Parser Test Support"),
            ]
        ),
        .testTarget(
            name: "Pair Parser Tests",
            dependencies: [
                .target(name: "Parser"),
                .target(name: "Parser Test Support"),
            ]
        ),
        .testTarget(
            name: "Predicate Parser Tests",
            dependencies: [
                .target(name: "Parser"),
                .target(name: "Parser Test Support"),
            ]
        ),
        .testTarget(
            name: "Collection Selection Parser Tests",
            dependencies: [
                .target(name: "Parser"),
                .target(name: "Parser Test Support"),
            ]
        ),
        .testTarget(
            name: "Selection Parser Tests",
            dependencies: [
                .target(name: "Parser"),
                .target(name: "Parser Test Support"),
            ]
        ),
        .testTarget(
            name: "Skip Parser Tests",
            dependencies: [
                .target(name: "Parser"),
                .target(name: "Parser Test Support"),
            ]
        ),
        .testTarget(
            name: "Swift Parser Tests",
            dependencies: [
                .target(name: "Parser"),
                .target(name: "Parser Test Support"),
            ]
        ),
        .testTarget(
            name: "Absorbed swift-collection-parser Collection Parser End Tests",
            dependencies: [.product(name: "Collection", package: "collection"), .target(name: "Collection Parser Test Support"), .target(name: "Parser")],
            path: "Tests/Absorbed/swift-collection-parser/Collection Parser End Tests"
        ),
        .testTarget(
            name: "Absorbed swift-collection-parser Collection Parser Prefix Tests",
            dependencies: [
                .product(name: "Collection", package: "collection"), .target(name: "Collection Parser Test Support"), .target(name: "Parser"), .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Absorbed/swift-collection-parser/Collection Parser Prefix Tests"
        ),
        .testTarget(
            name: "Absorbed swift-collection-parser Collection Parser Rest Tests",
            dependencies: [.product(name: "Collection", package: "collection"), .target(name: "Collection Parser Test Support"), .target(name: "Parser")],
            path: "Tests/Absorbed/swift-collection-parser/Collection Parser Rest Tests"
        ),
        .target(
            name: "Collection Parser Test Support",
            dependencies: [
                .product(name: "Collection", package: "collection"), .product(name: "Index", package: "index"), .product(name: "Iterator", package: "iterator"),
                .product(name: "Ordinal", package: "ordinal"), .target(name: "Parser"), .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Absorbed/swift-collection-parser/Support"
        ),
        .testTarget(
            name: "Absorbed swift-iterator-parser Iterator Parser Tests",
            dependencies: [.product(name: "Either", package: "either"), .product(name: "Iterator", package: "iterator"), .target(name: "Parser")],
            path: "Tests/Absorbed/swift-iterator-parser/Iterator Parser Tests"
        ),
        .testTarget(
            name: "Absorbed swift-product-parser Product Parser Tests",
            dependencies: [.target(name: "Parser")],
            path: "Tests/Absorbed/swift-product-parser/Product Parser Tests",
            resources: [.copy("Fixtures")]
        ),
        .testTarget(
            name: "Approved Cursor Parser FlatMap Tests",
            dependencies: [
                .target(name: "Parser"), .product(name: "Always", package: "always"), .product(name: "Checkpoint", package: "checkpoint"),
                .product(name: "Cursor", package: "cursor"), .target(name: "Cursor Parser Test Support"),
            ],
            path: "Tests/Approved Cursor Parsing/Cursor Parser FlatMap Tests"
        ),
        .testTarget(
            name: "Approved Cursor Parser Many Tests",
            dependencies: [
                .target(name: "Parser"), .product(name: "Always", package: "always"), .product(name: "Checkpoint", package: "checkpoint"),
                .product(name: "Cursor", package: "cursor"), .target(name: "Cursor Parser Test Support"),
            ],
            path: "Tests/Approved Cursor Parsing/Cursor Parser Many Tests"
        ),
        .testTarget(
            name: "Approved Cursor Parser Peek Tests",
            dependencies: [
                .target(name: "Parser"), .product(name: "Checkpoint", package: "checkpoint"), .product(name: "Cursor", package: "cursor"), .target(name: "Cursor Parser Test Support"),
            ],
            path: "Tests/Approved Cursor Parsing/Cursor Parser Peek Tests"
        ),
        .testTarget(
            name: "Approved Cursor Parser Invariant Tests",
            dependencies: [
                .target(name: "Parser"), .product(name: "Always", package: "always"), .product(name: "Checkpoint", package: "checkpoint"),
                .product(name: "Cursor", package: "cursor"), .target(name: "Cursor Parser Test Support"), .product(name: "Either", package: "either"),
            ],
            path: "Tests/Approved Cursor Parsing/Cursor Parser Invariant Tests"
        ),
        .target(name: "Cursor Parser Test Support", dependencies: [.target(name: "Parser"), .product(name: "Cursor", package: "cursor")], path: "Tests/Approved Cursor Parsing/Support"),
        .testTarget(
            name: "Approved Cursor Parser Optionally Tests",
            dependencies: [
                .target(name: "Parser"), .product(name: "Checkpoint", package: "checkpoint"), .product(name: "Cursor", package: "cursor"), .target(name: "Cursor Parser Test Support"),
            ],
            path: "Tests/Approved Cursor Parsing/Cursor Parser Optionally Tests"
        ),
        .testTarget(
            name: "Approved Cursor Parser Not Tests",
            dependencies: [
                .target(name: "Parser"), .product(name: "Checkpoint", package: "checkpoint"), .product(name: "Cursor", package: "cursor"), .target(name: "Cursor Parser Test Support"),
            ],
            path: "Tests/Approved Cursor Parsing/Cursor Parser Not Tests"
        ),
        .testTarget(
            name: "Approved Cursor Parser OneOf Tests",
            dependencies: [
                .target(name: "Parser"), .product(name: "Always", package: "always"), .product(name: "Checkpoint", package: "checkpoint"),
                .product(name: "Cursor", package: "cursor"), .target(name: "Cursor Parser Test Support"),
            ],
            path: "Tests/Approved Cursor Parsing/Cursor Parser OneOf Tests"
        ),
        .testTarget(
            name: "Approved Cursor Parser Map Tests",
            dependencies: [
                .target(name: "Parser"), .product(name: "Checkpoint", package: "checkpoint"), .product(name: "Cursor", package: "cursor"), .target(name: "Cursor Parser Test Support"),
            ],
            path: "Tests/Approved Cursor Parsing/Cursor Parser Map Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
