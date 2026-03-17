// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "RomanAPI",
    platforms: [.macOS(.v15)],
    products: [
        .library(
            name: "RomanConverter",
            targets: ["RomanConverter"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/hummingbird-project/hummingbird.git", from: "2.0.0"),
        .package(url: "https://github.com/awslabs/swift-aws-lambda-runtime.git", from: "2.0.0"),
        .package(url: "https://github.com/awslabs/swift-aws-lambda-events.git", branch: "main"),
    ],
    targets: [
        .executableTarget(
            name: "RomanAPI",
            dependencies: [
                "RomanConverter",
                .product(name: "Hummingbird", package: "hummingbird"),
            ]
        ),
        .target(
            name: "RomanConverter"
        ),
        .executableTarget(
            name: "RomanLambda",
            dependencies: [
                "RomanConverter",
                .product(name: "AWSLambdaRuntime", package: "swift-aws-lambda-runtime"),
                .product(name: "AWSLambdaEvents", package: "swift-aws-lambda-events"),
            ]
        ),
    ]
)
