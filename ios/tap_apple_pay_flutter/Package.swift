// swift-tools-version: 5.9
// Swift Package Manager manifest for the iOS side of tap_apple_pay_flutter.
// Flutter uses it when Swift Package Manager is enabled; otherwise it falls back to
// ../tap_apple_pay_flutter.podspec. Keep the two in sync.

import PackageDescription

let package = Package(
    name: "tap_apple_pay_flutter",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "tap-apple-pay-flutter", targets: ["tap_apple_pay_flutter"])
    ],
    dependencies: [
        .package(url: "https://github.com/Tap-Payments/TapApplePayKit-iOS.git", exact: "1.0.35"),
        .package(url: "https://github.com/Tap-Payments/CommonDataModelsKit-iOS.git", from: "1.0.151"),
    ],
    targets: [
        .target(
            name: "tap_apple_pay_flutter",
            dependencies: [
                .product(name: "TapApplePayKit_iOS", package: "TapApplePayKit-iOS"),
                // Imported directly by the plugin sources, so declared explicitly.
                .product(name: "CommonDataModelsKit_iOS", package: "CommonDataModelsKit-iOS"),
            ]
        )
    ]
)
