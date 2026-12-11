### 1.0.34 - 2026-12-10
- Requires Flutter 3.35.5 or later, with CocoaPods or Swift Package Manager. With Xcode 27, Flutter before 3.44 needs `ARCHS[sdk=iphonesimulator*] = arm64` in `ios/Flutter/Debug.xcconfig` and `Release.xcconfig` for simulator builds (a Flutter bug that also hits apps without plugins); see the README.
- Added Swift Package Manager support on iOS. With Swift Package Manager enabled (the default from Flutter 3.44), the plugin uses TapApplePayKit-iOS 1.0.35. With CocoaPods it uses TapApplePayKit-iOS 1.0.35 when the app's `ios/Podfile` lists Tap's spec repo (https://github.com/Tap-Payments/PodSpecs), and 1.0.34, the last version on CocoaPods trunk, otherwise. CocoaPods trunk became read-only in December 2026.
- Raised the minimum iOS version to 15.0, matching the Tap iOS SDKs it depends on. This fixes Xcode's "Target Integrity" error when archiving with Swift Package Manager.

### 1.0.33 - 2026-10-05
- Added `AllowedCardNetworks.JAYWAN` (UAE domestic card scheme). Requires iOS 18.4 or later; ignored on older versions.
- Updated iOS version to 1.0.34.

### 1.0.32 - 2026-04-22
- Fixed `applePayButtonRadius` not being passed to the native iOS button. The value set in `setupApplePayConfiguration` is now correctly applied as the `cornerRadius` of the Apple Pay button.

## 1.0.31 - 2025-05-25

* Updated iOS version to 1.0.30.

## 1.0.30 - 2025-03-02

* Updated iOS version to 1.0.29.
* Update cancellation of payment callback.

## 1.0.29 - 2025-02-25

* Updated iOS version to 1.0.28.

## 1.0.28 - 2024-01-13

* Rename merchantId to applePayMerchantId for clarity in configuration.

## 1.0.27 - 2024-01-08

* Updated iOS version to 1.0.27.

## 1.0.26 - 2024-11-21

* Updated iOS version to 1.0.26.

## 1.0.4 - 2024-10-16

* Updated iOS version to 1.0.25.

## 1.0.3 - 2024-07-08

* Updated iOS version to 1.0.23.
* Enhancements in production

## 1.0.2 - 2024-05-14

* Updated iOS version to 1.0.22.

## 1.0.1 - 2023-10-05

* Documentation is added

## 1.0.0 - 2023-10-05

* Initial release.