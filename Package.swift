// swift-tools-version: 5.9
//
//  Package.swift
//  ObfMacros
//
//  Created by Osama Almanasra on 08/07/2026.
//
//  https://www.linkedin.com/in/osamamanasra
//
import PackageDescription
import CompilerPluginSupport

let package = Package(
    name: "ObfMacros",
    // .iOS(.v13) satisfies swift-syntax's own declared floor for Xcode's
    // package-graph validation. It does NOT mean the macro plugin actually
    // runs on iOS: `.macro` targets are always compiled and executed as a
    // macOS host tool during the build, regardless of what platform the
    // consuming app targets.
    platforms: [.iOS(.v13), .macOS(.v13)],
    products: [
        // The library apps/frameworks link against: exposes #obf(_:).
        .library(name: "ObfMacros", targets: ["ObfMacros"]),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-syntax.git", from: "509.0.0"),
    ],
    targets: [
        // The compiler plugin performing the source transformation at build time.
        .macro(
            name: "ObfMacrosPlugin",
            dependencies: [
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
            ]
        ),
        // Thin client-facing target: declares the `#obf` macro signature and
        // forwards to the plugin above. This is what app targets link against.
        .target(name: "ObfMacros", dependencies: ["ObfMacrosPlugin"]),

        .testTarget(
            name: "ObfMacrosTests",
            dependencies: [
                "ObfMacros",
                "ObfMacrosPlugin",
                .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
            ]
        ),
    ]
)
