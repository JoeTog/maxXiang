platform :ios,'8.0'
target 'nationalFitness' do
pod 'AFNetworking'
pod 'SVProgressHUD', '~> 2.0.4'
pod 'Masonry', '~> 1.0.2'
pod 'CocoaAsyncSocket', '~> 7.6.1'
pod 'JSONModel', '~> 1.7.0'
pod 'SocketRocket', '~> 0.5.1'
pod 'YYModel', '~> 1.0.4'
pod 'JPush', '~> 3.0.5'
pod 'SocketRocket', '~> 0.5.1'
pod 'Toast', '~> 3.0'
pod "QNRTCKit", :podspec => 'https://raw.githubusercontent.com/pili-engineering/QNRTC-iOS/master/QNRTCKit-universal.podspec'
pod 'JGProgressHUD'
pod 'MMMaterialDesignSpinner', '0.2.5'
pod 'PLPlayerKit'



end

post_install do |installer|
  installer.pods_project.build_configurations.each do |config|
    config.build_settings["EXCLUDED_ARCHS[sdk=iphonesimulator*]"] = "arm64"
  end
end
