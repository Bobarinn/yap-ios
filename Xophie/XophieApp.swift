//
//  XophieApp.swift
//  Xophie
//
//  Created by Kolade Abobarin on 23/08/2025.
//

import SwiftUI
import UserNotifications

@main
struct XophieApp: App {
  @StateObject private var notificationHandler = NotificationHandler()
  
  var body: some Scene {
    WindowGroup { 
      ContentView()
        .environmentObject(notificationHandler)
    }
  }
}

class NotificationHandler: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
  override init() {
    super.init()
    UNUserNotificationCenter.current().delegate = self
  }
  
  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    let identifier = response.actionIdentifier
    
    switch identifier {
    case "END_SESSION":
      // Post notification to end session
      NotificationCenter.default.post(name: .endSession, object: nil)
    case "OPEN_APP":
      // App will open automatically
      break
    default:
      break
    }
    
    completionHandler()
  }
  
  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    // Show notification even when app is in foreground
    completionHandler([.banner, .sound])
  }
}

extension Notification.Name {
  static let endSession = Notification.Name("endSession")
}
