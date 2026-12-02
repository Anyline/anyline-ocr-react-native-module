require "json"

package = JSON.parse(File.read(File.join(__dir__, "package.json")))

# Anyline iOS SDK — single source of truth, bumped by .devops/prepare_release.sh.
# The checksum is the SHA-256 of the xcframework archive and matches the one
# published in the SDK's Package.swift. Both lines are bumped together — keep
# adjacent. Keep the double quotes: prepare_release.sh's sed is quote-specific.
anyline_sdk_version = "57.0.0"
anyline_sdk_checksum = "4267eac583285e2c69f219c0c7da0a62e59ca28f1c17af8eed9e558fa17feb35"

Pod::Spec.new do |s|
  s.name         = "AnylineReact"
  s.version      = package["version"]
  s.summary      = "anyline-ocr-react-native-module"
  s.authors      = {
    'Anyline GmbH' => 'capture-team@anyline.com'
  }

  s.homepage     = "https://github.com/Anyline/anyline-ocr-react-native-module"

  s.license      = "MIT"
  s.platform     = :ios, "15.0"

  s.source       = { :git => "https://github.com/Anyline/anyline-ocr-react-native-module.git", :tag => "#{s.version}" }

  s.source_files = 'ios/**/*.{h,m,swift}'
  s.vendored_frameworks = 'Anyline.xcframework'
  s.dependency "React"

  # Anyline.xcframework's simulator slice is arm64 only. CocoaPods copies an xcframework slice only
  # when it covers every architecture being built, and Xcode builds the simulator for arm64 and
  # x86_64 unless told otherwise (Release, or any build without ONLY_ACTIVE_ARCH), so exclude x86_64
  # or the plugin finds no Anyline headers.
  s.pod_target_xcconfig  = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'x86_64' }
  s.user_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'x86_64' }

  # Fetch the Anyline xcframework from the CDN before CocoaPods collects vendored_frameworks.
  # Replaces the former `s.dependency "Anyline"` CocoaPods Trunk lookup. See
  # fetch_anyline_sdk.sh for the download, checksum check and caching. Invoked via
  # `sh` so a dropped exec bit during npm packaging is harmless.
  s.preserve_paths  = 'fetch_anyline_sdk.sh'
  s.prepare_command = "sh fetch_anyline_sdk.sh #{anyline_sdk_version} #{anyline_sdk_checksum}"

end
