# Uncomment the next line to define a global platform for your project
# Raised to 13.0: IQKeyboardManagerSwift 7.x requires iOS 13; also required by
# updated privacy-manifest releases of other pods and the WKWebView player code.
platform :ios, '13.0'

target 'Richmond Sentinel News' do
  # Comment the next line if you're not using Swift and don't want to use dynamic frameworks
  use_frameworks!

  # Pods for Richmond Sentinel

  pod 'AACarousel'

  # Privacy manifest added in 5.19.x (Apple commonly-used SDK list)
  pod 'SDWebImage', '~> 5.19'

  #pod 'LNZTreeView'
  #pod 'XLPagerTabStrip'
  pod "TabPageViewController"

  # Privacy manifest added in 5.9.0 (Apple commonly-used SDK list)
  pod 'Alamofire', '~> 5.9'

  # Privacy manifest added in 5.0.2 (Apple commonly-used SDK list)
  pod 'SwiftyJSON', '~> 5.0.2'

  pod 'SVProgressHUD'
  # Privacy manifest added in 7.0.0
  pod 'IQKeyboardManagerSwift', '~> 7.0'
  # Privacy manifest added in 4.2.2
  pod 'KeychainAccess', '~> 4.2'
  #pod 'CalendarDateRangePickerViewController'
  pod 'FSCalendar'
  pod 'UIScrollView-InfiniteScroll'
  # Privacy manifest added in 7.11.0
  pod 'Kingfisher', '~> 7.11'
  pod 'Toast-Swift'
  #pod 'MMPlayerView'
  pod 'CRRefresh'

  # --- REMOVED: Fabric + Crashlytics ---
  # Fabric was shut down by Google in 2020 and no longer reports crashes.
  # If you want crash reporting, migrate to Firebase instead:
  #   pod 'Firebase/Crashlytics'
  # (requires adding GoogleService-Info.plist and switching import Fabric -> import FirebaseCrashlytics)

  # Privacy manifest added in 5.2.4 — fixes ITMS-91061
  pod 'ReachabilitySwift', '~> 5.2'

  # --- REMOVED: youtube-ios-player-helper-swift ---
  # Replaced by the WKWebView-based YTPlayerView class added directly to the app.
  # Delete the old pod and use YTPlayerView-WKWebView.swift in your project instead.

  target 'Richmond Sentinel NewsTests' do
    inherit! :search_paths
    # Pods for testing
  end

  target 'Richmond Sentinel NewsUITests' do
    inherit! :search_paths
    # Pods for testing
  end

end
