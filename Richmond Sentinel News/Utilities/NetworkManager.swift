//
//  NetworkManager.swift
//  Richmond Sentinel News
//

import Foundation
import Reachability

class NetworkManager: NSObject {
    
    var reachability: Reachability?
    
    // Create a singleton instance
    static let sharedInstance: NetworkManager = { return NetworkManager() }()
    
    override init() {
        super.init()
        
        // Initialise reachability (now throws)
        do {
            reachability = try Reachability()
        } catch {
            print("Unable to create Reachability: \(error)")
            return
        }
        
        // Register an observer for the network status
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(networkStatusChanged(_:)),
            name: .reachabilityChanged,
            object: reachability
        )
        
        do {
            // Start the network status notifier
            try reachability?.startNotifier()
        } catch {
            print("Unable to start notifier")
        }
    }
    
    @objc func networkStatusChanged(_ notification: Notification) {
        // Do something globally here!
    }
    
    static func stopNotifier() -> Void {
        // stopNotifier() no longer throws, and this now actually stops it
        NetworkManager.sharedInstance.reachability?.stopNotifier()
    }
    
    // Network is reachable
    static func isReachable(completed: @escaping (NetworkManager) -> Void) {
        if let connection = NetworkManager.sharedInstance.reachability?.connection,
           connection != .unavailable {
            completed(NetworkManager.sharedInstance)
        }
    }
    
    // Network is unreachable
    static func isUnreachable(completed: @escaping (NetworkManager) -> Void) {
        let connection = NetworkManager.sharedInstance.reachability?.connection
        if connection == nil || connection == .unavailable {
            completed(NetworkManager.sharedInstance)
        }
    }
    
    // Network is reachable via WWAN/Cellular
    static func isReachableViaWWAN(completed: @escaping (NetworkManager) -> Void) {
        if NetworkManager.sharedInstance.reachability?.connection == .cellular {
            completed(NetworkManager.sharedInstance)
        }
    }
    
    // Network is reachable via WiFi
    static func isReachableViaWiFi(completed: @escaping (NetworkManager) -> Void) {
        if NetworkManager.sharedInstance.reachability?.connection == .wifi {
            completed(NetworkManager.sharedInstance)
        }
    }
}
