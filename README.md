# ApplePay-Flutter

A flutter sdk provided by [Tap Payments](https://tap.company), to accept Apple Pay payments within your Flutter applications.


[![Pub](https://camo.githubusercontent.com/8cd9770d1a75643cbdc23e2e6f60a3474264f029ee1e7cf6445278aea0e500e8/68747470733a2f2f696d672e736869656c64732e696f2f7075622f762f666c75747465725f7374616767657265645f677269645f766965772e737667)](https://pub.dartlang.org/packages/tap_apple_pay_flutter)

- [Getting started](#getting-started)
- [iOS setup](#ios-setup)
  - [Xcode 27 with Flutter before 3.44](XCODE_27.md)
- [Supported versions](#supported-versions)
- [SDK response format](#sdk-response-format)
- [Pre rendering setup](#pre-rendering-setup)
- [Adding the Apple Pay widget](#adding-the-apple-pay-widget)
- [Generating Apple Pay token](#generating-apple-pay-token)
- [Generating Tap Apple Pay token](#generating-tap-apple-pay-token)
- [Xcode needed setup](#xcode-needed-setup)
- [Integration needed steps:](#integration-needed-steps)

## Getting started

In the  `pubspec.yaml`  of your flutter project, add the following dependency:

```yaml
dependencies:
  tap_apple_pay_flutter: 1.0.34
```
In your library add the following imports:
```dart
import 'package:tap_apple_pay_flutter/tap_apple_pay_flutter.dart';
import 'package:tap_apple_pay_flutter/models/models.dart';
```

The plugin works on iOS only. On Android, `buildApplePayButton` returns an empty widget, and `setupApplePay`, `getApplePayToken` and `getTapToken` throw an exception.

## iOS setup

Set your app's iOS deployment target to **15.0** or later: in Xcode, select the `Runner` target → General → Minimum Deployments.

The plugin supports both Swift Package Manager and CocoaPods. Flutter picks one automatically.

### Swift Package Manager (default from Flutter 3.44)

No extra steps: `flutter run` / `flutter build ios` resolves the native SDK (TapApplePayKit-iOS 1.0.35) through Swift Package Manager.

If you are upgrading and Xcode reports `The package product '...' requires minimum platform version 15.0 for the iOS platform`, refresh the resolved package versions: in Xcode open `ios/Runner.xcworkspace` and choose File → Packages → Update to Latest Package Versions.

### CocoaPods (Flutter before 3.44, or Swift Package Manager turned off)

CocoaPods trunk became read-only in December 2026, so new TapApplePayKit-iOS versions are published to Tap's own spec repo, [Tap-Payments/PodSpecs](https://github.com/Tap-Payments/PodSpecs). At the top of `ios/Podfile`, add it together with trunk (naming any source turns off the default one), and set the platform:
```ruby
source 'https://github.com/Tap-Payments/PodSpecs.git'
source 'https://cdn.cocoapods.org/'

platform :ios, '15.0'
```
Then run:
```
cd ios
pod install --repo-update
```

With these lines CocoaPods installs TapApplePayKit-iOS 1.0.35, as Swift Package Manager does. Without them it installs 1.0.34, the last version on trunk.

> [!NOTE]
> With Xcode 27, Flutter before 3.44 needs one setting for simulator builds: see [Xcode 27 with Flutter before 3.44](XCODE_27.md).

### Running the example app

Clone the repository into a folder named after the plugin, then run the example:
```
git clone https://github.com/Tap-Payments/ApplePay-Flutter.git tap_apple_pay_flutter
cd tap_apple_pay_flutter/example
flutter run
```
With Swift Package Manager, Xcode fails to resolve packages (`unable to override package 'tap_apple_pay_flutter'`) when the example's parent folder has a different name, such as the default `ApplePay-Flutter`. Apps that install the plugin from pub.dev are not affected.

## Supported versions

| | Version |
|---|---|
| Plugin | tap_apple_pay_flutter **1.0.34** |
| Native iOS SDK | TapApplePayKit-iOS **1.0.35**, with Swift Package Manager or with CocoaPods from Tap's spec repo (see [CocoaPods](#cocoapods-flutter-before-344-or-swift-package-manager-turned-off)). CocoaPods trunk, which became read-only in December 2026, stops at **1.0.34**. |
| Minimum iOS | 15.0 |
| Flutter | 3.35.5 or later, with Swift Package Manager or CocoaPods. With Xcode 27, Flutter before 3.44 needs one setting for simulator builds: see [Xcode 27 with Flutter before 3.44](XCODE_27.md). Swift Package Manager is on by default from 3.44. |
| Dart | 3.9.2 or later (comes with Flutter 3.35.5) |
| Xcode | 15 or later |

## SDK response format

`setupApplePay`, `getApplePayToken` and `getTapToken` all return a map:

| Result | Map |
|---|---|
| Success | `{'success': true, 'data': ...}` |
| Error | `{'success': false, 'error': '<what went wrong>'}` |
| The payer closed the Apple Pay sheet (`getApplePayToken` and `getTapToken`) | `{'success': false, 'cancelled': true}` |

`data` depends on the call:

| Call | `data` |
|---|---|
| `setupApplePay` | `""` |
| `getApplePayToken` | The Apple Pay payment token, as a string |
| `getTapToken` | A map: `token` (the Tap token id), `token_currency`, `card_first_six`, `card_last_four`, `card_exp_month`, `card_exp_year`, `card_object`, `issuer_bank`, `issuer_country`, `issuer_id`, `sdk_result` (`"SUCCESS"`) and `trx_mode` (`"TOKENIZE"`) |

## Pre rendering setup 

A setup is needed to be done, before rendering the Apple Pay widget. These configurations, will define to the Apple Pay widget the data required for tokenization & styling afterwards. Following is a code snippet example, of how to setup Apple Pay widget.

```dart
Future<void> setupApplePay(
		// This is the testing key, provided upon registering your bundle id in Tap
      {String sandboxKey = "pk_test_Vlk842......",
	    // This is the production key, provided upon registering your bundle id in Tap
      String productionKey = "pk_live_UYnihb.....",
      // This is the sdk mode enum, defines the environment your application is running in.
      // Accepted values are : SdkMode.sandbox / SdkMode.production
      required SdkMode sdkMode}) async {
      // Store your data in our plugin level
    TapApplePayFlutter.setupApplePayConfiguration(
      sandboxKey: sandboxKey,
      productionKey: productionKey,
      sdkMode: sdkMode,
      merchantId: "", // Required. Your Tap merchant ID, or "" (or null) if you don't have one.
      applePayButtonRadius: 50, // Optional. Corner radius of the Apple Pay button. Defaults to 0 (square corners).
    );
    try {
	  // Now we call a public interface provided by Apple pay flutter sdk.
	  // It is of type future, and the response will follow the structure described before.
      var result = await TapApplePayFlutter.setupApplePay;
      if(result["success"]) {
	      debugPrint("Apple pay plugin is configured properly.");
      }else{
	      debugPrint("Apple pay plugin configuration failed: ${result['error']}");      
      }
    } catch (ex) {
      debugPrint("Error >>>>>>> $ex");
    }
  }
```

Then from your code anywhere **before rendering** the widget call it like it this:
```dart
setupApplePay(
	sandboxKey: "",
	productionKey: "",
	sdkMode: widget.sdkMode,
);
```

### `setupApplePayConfiguration` parameters

| Parameter | Type | Required | Default | Description |
|---|---|---|---|---|
| `sandboxKey` | `String` | Yes | — | Testing key provided by Tap upon registering your bundle ID |
| `productionKey` | `String` | Yes | — | Production key provided by Tap upon registering your bundle ID |
| `sdkMode` | `SdkMode` | Yes | — | `SdkMode.sandbox` or `SdkMode.production` |
| `merchantId` | `String?` | Yes, may be `null` | — | Your Tap merchant ID, from Tap's integration team. Pass `""` or `null` if you don't have one; `null` is sent as `""`. This is not the Apple Pay merchant identifier, which goes in `ApplePayConfig.applePayMerchantId`. |
| `applePayButtonRadius` | `int` | No | `0` | Corner radius of the Apple Pay button in points. Use `0` for square corners, or any positive value (e.g. `50`) for rounded corners |

## Adding the Apple Pay widget

Within your widget hierarchy, you can add our Apple Pay widget as normally as you do with native provided widgets. A sample is as follows:
```dart
TapApplePayFlutter.buildApplePayButton( // The button widget
  applePayButtonType: ApplePayButtonType.appleLogoOnly, // Defines the type of apple pay button. it is one of the provided values by [Apple](https://developer.apple.com/documentation/apple_pay_on_the_web/applepaybuttontype)
  applePayButtonStyle: ApplePayButtonStyle.black,
  onPress: () { // Called when the payer taps the button. Required; pass null for no action.
    getApplePayToken(); // A sample code below to show how to generate a raw apple pay token
    getTapTokenToken(); // A sample code below to show how to generate a Tap token that can be used to charge the customer through Tap apis.
  },
)
```

### `buildApplePayButton` parameters

| Parameter | Type | Required | Description |
|---|---|---|---|
| `applePayButtonType` | `ApplePayButtonType` | Yes | The button's label: `appleLogoOnly`, `buyWithApplePay`, `payWithApplePay`, `checkoutWithApplePay`, `bookWithApplePay`, `donateWithApplePay`, `subscribeWithApplePay` or `setupApplePay`. |
| `applePayButtonStyle` | `ApplePayButtonStyle` | Yes | `black`, `white`, `whiteoutline` or `auto`. |
| `onPress` | `Function()?` | Yes, may be `null` | Called when the payer taps the button. |

The button is 45 points high. It takes its corner radius from `applePayButtonRadius`, so call `setupApplePayConfiguration` before you build it.


## Generating Apple Pay token

You can ask our plugin to authorize a payment from Apple Pay system, and provide you back with the raw Apple Pay token for your own further usages. Make sure you already called the `setup` process we indicated above before calling this interface.
A sample code to generate the Apple Pay token is as follows:
```dart
/// A sample function simulating how can you ask our plugin to generate a raw apple pay token
Future<void> getApplePayToken() async {
    try {
	// our interface is of future type.
      var result = await TapApplePayFlutter.getApplePayToken(
        config: ApplePayConfig(
          transactionCurrency: TapCurrencyCode.SAR, // A 3 iso digits currency code. We have created a list of enums to prevent typos.
          allowedCardNetworks: [ // Define the list of allowed card schemes for your customer to pay with
            AllowedCardNetworks.AMEX,
            AllowedCardNetworks.VISA,
            AllowedCardNetworks.MASTERCARD,
          ],
          applePayMerchantId: "merchant.tap.gosell", // This is the apple pay merchant id you created and linked with your apple pay certificate from within your apple pay developer account
          amount: 1.0, // The total amount
          merchantCapabilities: [ // The allowed card funding sources your customer can pay with
            MerchantCapabilities.ThreeDS,
            MerchantCapabilities.Debit,
            MerchantCapabilities.Credit,
          ],
        ),
      );
	  
	  if(result["success"]) {
	      debugPrint("Result of Apple Pay Token >>>>>>> $result");
	   }else{
		  debugPrint("Error of Apple Pay Token >>>>>>> $result"); 
	   }
    } catch (ex) {
      debugPrint("Error >>>>>>> $ex");
    }
  }
```



### `ApplePayConfig` parameters

`getApplePayToken` and `getTapToken` both take a `config:` of this type.

| Parameter | Type | Required | Description |
|---|---|---|---|
| `transactionCurrency` | `TapCurrencyCode` | Yes | The ISO 4217 currency, for example `TapCurrencyCode.SAR`. |
| `amount` | `double` | Yes | The total amount. |
| `applePayMerchantId` | `String` | Yes | Your Apple Pay merchant identifier, the one selected in your app's Apple Pay capability (see [Xcode needed setup](#xcode-needed-setup)). |
| `allowedCardNetworks` | `List<AllowedCardNetworks>` | Yes | The card networks the payer can use: `AMEX`, `CARTESBANCAIRES`, `DISCOVER`, `EFTPOS`, `ELECTRON`, `IDCREDIT`, `INTERAC`, `JCB`, `MADA`, `MAESTRO`, `MASTERCARD`, `PRIVATELABEL`, `QUICPAY`, `SUICA`, `VISA`, `VPAY`, and `JAYWAN` (iOS 18.4 or later; ignored on older versions). |
| `merchantCapabilities` | `List<MerchantCapabilities>` | Yes | `ThreeDS`, `Credit` and `Debit`. |

## Generating Tap Apple Pay token

You can ask our plugin to authorize a payment from Apple Pay system, and then generate a Tap token for it. By that token, you can perform a charge through our [APIS](https://developers.tap.company/reference/create-a-charge). Make sure you already called the `setup` process we indicated above before calling this interface.
A sample code to generate the Tap Apple Pay token is as follows:
```dart
/// A sample function simulating how can you ask our plugin to generate a tap apple pay token
Future<void> getTapTokenToken() async {
    try {
	// our interface is of future type.
      var result = await TapApplePayFlutter.getTapToken(
        config: ApplePayConfig(
          transactionCurrency: TapCurrencyCode.SAR, // A 3 iso digits currency code. We have created a list of enums to prevent typos.
          allowedCardNetworks: [ // Define the list of allowed card schemes for your customer to pay with
            AllowedCardNetworks.AMEX,
            AllowedCardNetworks.VISA,
            AllowedCardNetworks.MASTERCARD,
          ],
          applePayMerchantId: "merchant.tap.gosell", // This is the apple pay merchant id you created and linked with your apple pay certificate from within your apple pay developer account
          amount: 1.0, // The total amount
          merchantCapabilities: [ // The allowed card funding sources your customer can pay with
            MerchantCapabilities.ThreeDS,
            MerchantCapabilities.Debit,
            MerchantCapabilities.Credit,
          ],
        ),
      );
	  
	  if(result["success"]) {
	      debugPrint("Result of Tap Apple Pay Token >>>>>>> $result");
	   }else{
		  debugPrint("Error of Tap Apple Pay Token >>>>>>> $result"); 
	   }
    } catch (ex) {
      debugPrint("Error >>>>>>> $ex");
    }
  }
```


## Xcode needed setup
You will need to add Apple Pay as a capability inside your project's settings in Xcode. And select the Apple Pay merchant id you are passing to our plugin.

![enter image description here](https://i.ibb.co/DgWBzWK/Screenshot-2023-10-05-at-5-52-25-PM.jpg)


## Integration needed steps:
1. Onboard with Tap at [Tap Payments](https://tap.company)
2. Register your bundle id.
3. Ask for Apple Pay CSR from our integration team.
4. Go to your Apple Pay developer account [Certificates](https://developer.apple.com/account/resources/certificates/list)
5. Click on `Add certificate` ![enter image description here](https://i.ibb.co/wpV3Vvg/Screenshot-2023-10-05-at-5-56-21-PM.png)
6. Choose Apple Pay payment processing certificate![enter image description here](https://i.ibb.co/JBkD6qH/Screenshot-2023-10-05-at-5-56-32-PM.png) 
7. Select the Apple Pay merchant id. Make sure, it is the one you will pass inside the Xcode ![enter image description here](https://i.ibb.co/6v1X7F5/Screenshot-2023-10-05-at-5-56-43-PM.png)
8. Upload the CSR you got from Tap team.
9. Download the Apple Pay certificate and share it back to the Tap team ![enter image description here](https://i.ibb.co/SsCG3my/Screenshot-2023-10-05-at-5-57-09-PM.png)
