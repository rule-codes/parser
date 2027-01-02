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
        .library(
            name: "Parser Test Support",
            targets: ["Parser Test Support"]
        ),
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
        .trait(
            name: "Machine",
            description: "Stack-safe and incremental parsing on a machine",
            enabledTraits: ["CollectionLeaves", "Collection", "Either"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/compiler", branch: "main"),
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
        .package(url: "https://github.com/rule-codes/index", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/stack", branch: "main"),
        .package(url: "https://github.com/rule-codes/memory", branch: "main", traits: ["MemorySmall"]),
        .package(url: "https://github.com/rule-codes/storage", branch: "main"),
        .package(url: "https://github.com/rule-codes/machine", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Parser",
            dependencies: [
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Checkpoint", package: "checkpoint"),
                .product(name: "Repetition", package: "repetition", condition: .when(traits: ["Repetition"])),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Append", package: "append"),
                .product(name: "Either", package: "either"),
                .product(name: "Pair", package: "pair"),
                .product(name: "Skip", package: "skip", condition: .when(traits: ["Skip"])),
                .product(name: "Always", package: "always", condition: .when(traits: ["Always"])),
                .product(name: "Lazy", package: "lazy", condition: .when(traits: ["Lazy"])),
                .product(name: "Map", package: "map"),
                .product(name: "Optic", package: "optic", condition: .when(traits: ["Optic"])),
                .product(name: "Predicate", package: "predicate", condition: .when(traits: ["Predicate"])),
                .product(name: "Search", package: "search", condition: .when(traits: ["Search"])),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Collection", package: "collection"),
                .product(name: "Product", package: "product", condition: .when(traits: ["Product"])),
                .product(name: "Cursor", package: "cursor"),
                .product(name: "Stack", package: "stack", condition: .when(traits: ["Machine"])),
                .product(name: "Memory Small", package: "memory", condition: .when(traits: ["Machine"])),
                .product(name: "Storage", package: "storage", condition: .when(traits: ["Machine"])),
                .product(name: "Machine", package: "machine", condition: .when(traits: ["Machine"])),
            ]
        ),
        .target(
            name: "Parser Test Support",
            dependencies: [
                .target(name: "Parser")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Parser Tests",
            dependencies: [
                .target(name: "Parser Test Support"),
                .target(name: "Parser"),
                .product(name: "Compiler Test Support", package: "compiler"),
                .product(name: "Always", package: "always", condition: .when(traits: ["Always"])),
                .product(name: "Checkpoint", package: "checkpoint"),
                .product(name: "Collection", package: "collection"),
                .product(name: "Cursor", package: "cursor"),
                .product(name: "Either", package: "either"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Cardinal Test Support", package: "cardinal", condition: .when(traits: ["Repetition"])),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Machine", package: "machine", condition: .when(traits: ["Machine"])),
                .product(name: "Append", package: "append"),
                .product(name: "Search", package: "search", condition: .when(traits: ["Predicate", "Repetition", "Search"])),
                .product(name: "Repetition", package: "repetition", condition: .when(traits: ["Predicate", "Repetition", "Search"])),
                .product(name: "Predicate", package: "predicate", condition: .when(traits: ["Predicate"])),
                .product(name: "Map", package: "map"),
                .product(name: "Pair", package: "pair"),
                .product(name: "Skip", package: "skip", condition: .when(traits: ["Append", "Skip"])),
                .product(name: "Optic", package: "optic", condition: .when(traits: ["Optic"])),
                .product(name: "Lazy", package: "lazy", condition: .when(traits: ["Lazy"])),
                .product(name: "Index", package: "index"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ],
            resources: [.copy("Fixtures")]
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
