#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint tap_apple_pay_flutter.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'tap_apple_pay_flutter'
  s.version          = '1.0.34'
  s.summary          = 'Accept apple pay payments in Flutter.'
  s.description      = <<-DESC
Accept apple pay payments in Flutter.
                       DESC
  s.homepage         = 'https://tap.company'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'a.maqbool@tap.company' }
  s.source           = { :path => '.' }
  s.source_files = 'tap_apple_pay_flutter/Sources/tap_apple_pay_flutter/**/*.swift'
  s.dependency 'Flutter'
  # CocoaPods trunk became read-only in December 2026 and stops at TapApplePayKit-iOS 1.0.34. 1.0.35
  # is published to Tap's spec repo (https://github.com/Tap-Payments/PodSpecs): apps whose Podfile
  # lists that source get 1.0.35, the others keep 1.0.34. Swift Package Manager builds use
  # tap_apple_pay_flutter/Package.swift.
  s.dependency 'TapApplePayKit-iOS', '>= 1.0.34', '<= 1.0.35'
  s.platform = :ios, '15.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
