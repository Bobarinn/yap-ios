import Foundation
import LiveKit
import AVFAudio
import ActivityKit
#if os(iOS)
import UIKit
import UserNotifications
#endif

@MainActor
final class CallViewModel: ObservableObject {
  @Published var phase: AppPhase = .idle
  @Published var scenario: Scenario = .interview
  @Published var isAISpeaking = false
  @Published var elapsedSeconds = 0

  private let room = Room()
  private var timer: Timer?
  private static var activity: Activity<SessionAttributes>?
  #if os(iOS)
  private var backgroundTaskID: UIBackgroundTaskIdentifier = .invalid
  #endif

  func startSession() async {
    phase = .connecting
    
    // 1) mic permission + audio route (iOS and macOS)
    do {
      let granted = await AVAudioApplication.requestRecordPermission()
      guard granted else {
        phase = .idle
        return
      }
      
      #if os(iOS)
      // iOS-specific audio session configuration
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.defaultToSpeaker, .allowBluetooth])
      #endif
    } catch {
      phase = .idle
      return
    }

    // 2) connect to LiveKit
    do {
      let roomName = "xophie-\(UUID().uuidString.prefix(6))"
      let token = try await TokenService.fetchToken(
        roomName: roomName,
        identity: "ios-\(UUID().uuidString.prefix(6))",
        config: scenario.roomConfig
      )
      
      // Start Live Activity BEFORE connecting
      await startActivity(room: roomName, scenario: scenario.displayName)
      
      let url = Secrets.liveKitURL
      try await room.connect(url: url, token: token)
      try await room.localParticipant.setMicrophone(enabled: true)
      
      phase = .inCall
      startTimer()
      await updateActivity(status: "Live")
      
      // Request notification permission and show local notification
      await requestNotificationPermission()
      await showSessionNotification()
      
      // Start background task
      startBackgroundTask()
      
    } catch {
      print("❌ LiveKit connection failed: \(error.localizedDescription)")
      phase = .idle
    }
  }

  func leave() async {
    stopTimer()
    endBackgroundTask()
    await endActivity()
    await hideSessionNotification()
    await room.disconnect()
    phase = .idle
    elapsedSeconds = 0
  }
  
  private func startTimer() {
    timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
      Task { @MainActor in
        self?.elapsedSeconds += 1
        await self?.updateActivity(elapsed: self?.elapsedSeconds ?? 0)
      }
    }
  }
  
  private func stopTimer() {
    timer?.invalidate()
    timer = nil
  }
  
  func setAISpeaking(_ speaking: Bool) {
    isAISpeaking = speaking
    // You can add visual feedback here
  }
  
  private func startBackgroundTask() {
    #if os(iOS)
    backgroundTaskID = UIApplication.shared.beginBackgroundTask(withName: "XophieSession") {
      self.endBackgroundTask()
    }
    print("🔄 Background task started")
    #endif
  }
  
  private func endBackgroundTask() {
    #if os(iOS)
    if backgroundTaskID != .invalid {
      UIApplication.shared.endBackgroundTask(backgroundTaskID)
      backgroundTaskID = .invalid
      print("🔄 Background task ended")
    }
    #endif
  }
}

// MARK: - Live Activity Management
@MainActor
extension CallViewModel {
  func startActivity(room: String, scenario: String) async {
    guard ActivityAuthorizationInfo().areActivitiesEnabled else { 
      print("⚠️ Live Activities not enabled")
      return 
    }
    
    let attributes = SessionAttributes(roomName: room)
    let state = SessionAttributes.ContentState(status: "Connecting…", elapsedSeconds: 0, scenario: scenario)
    
    do {
      Self.activity = try Activity.request(attributes: attributes, content: ActivityContent(state: state, staleDate: nil), pushType: nil)
      print("✅ Live Activity started successfully")
    } catch {
      print("❌ Live Activity start failed: \(error.localizedDescription)")
    }
  }

  func updateActivity(status: String? = nil, elapsed: Int? = nil, scenario: String? = nil) async {
    guard let act = Self.activity else { 
      print("⚠️ No Live Activity to update")
      return 
    }
    
    var current = act.content.state ?? SessionAttributes.ContentState(status: "Live", elapsedSeconds: 0, scenario: "General")
    if let s = status { current.status = s }
    if let e = elapsed { current.elapsedSeconds = e }
    if let sc = scenario { current.scenario = sc }
    
    await act.update(ActivityContent(state: current, staleDate: nil))
    print("✅ Live Activity updated: \(current.status) - \(current.elapsedSeconds)s")
  }

  func endActivity() async {
    guard let act = Self.activity else { return }
    
    let finalState = SessionAttributes.ContentState(status: "Ended", elapsedSeconds: elapsedSeconds, scenario: scenario.displayName)
    await act.end(ActivityContent(state: finalState, staleDate: nil), dismissalPolicy: .immediate)
    print("✅ Live Activity ended successfully")
    
    Self.activity = nil
  }
}

// MARK: - Notification Management
@MainActor
extension CallViewModel {
  func requestNotificationPermission() async {
    let center = UNUserNotificationCenter.current()
    let settings = await center.notificationSettings()
    
    if settings.authorizationStatus == .notDetermined {
      do {
        let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
        print("🔔 Notification permission granted: \(granted)")
      } catch {
        print("❌ Notification permission request failed: \(error)")
      }
    }
  }
  
  func showSessionNotification() async {
    let content = UNMutableNotificationContent()
    content.title = "Xophie Session Active"
    content.body = "\(scenario.displayName) practice session is running"
    content.sound = .default
    content.categoryIdentifier = "SESSION_CONTROL"
    
    // Add actions
    let endAction = UNNotificationAction(
      identifier: "END_SESSION",
      title: "End Session",
      options: [.destructive]
    )
    
    let openAction = UNNotificationAction(
      identifier: "OPEN_APP",
      title: "Open App",
      options: []
    )
    
    let category = UNNotificationCategory(
      identifier: "SESSION_CONTROL",
      actions: [endAction, openAction],
      intentIdentifiers: [],
      options: []
    )
    
    UNUserNotificationCenter.current().setNotificationCategories([category])
    
    // Show the notification
    let request = UNNotificationRequest(
      identifier: "xophie-session-\(UUID().uuidString)",
      content: content,
      trigger: nil
    )
    
    do {
      try await UNUserNotificationCenter.current().add(request)
      print("✅ Session notification shown")
    } catch {
      print("❌ Failed to show session notification: \(error)")
    }
  }
  
  func hideSessionNotification() async {
    UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: ["xophie-session-\(UUID().uuidString)"])
    print("✅ Session notification hidden")
  }
}

// MARK: - Scenarios & config → room metadata
enum Scenario: CaseIterable {
  case interview, presentation, speech, lecture, general

  var displayName: String {
    switch self {
      case .interview: return "Interview"
      case .presentation: return "Presentation"
      case .speech: return "Speech"
      case .lecture: return "Lecture"
      case .general: return "General"
    }
  }

  /// Minimal metadata your backend will attach to room.metadata
  var roomConfig: [String: Any] {
    switch self {
      case .interview:
        return [
          "scenario": "interview",
          "role": "interviewer",
          "language": "en",
          "extra_instructions": "Push for STAR and quantified results.",
          "llm_model": "gpt-4o-mini",
          "stt_model": "nova-3",
          "voice_model": "eleven_flash_v2_5",
          "greeting": "Greet the user and ask one interview warm-up question."
        ]
      case .presentation:
        return [
          "scenario": "presentation",
          "role": "coach",
          "language": "en",
          "extra_instructions": "Focus on key points, timing, and signposting.",
          "llm_model": "gpt-4o-mini",
          "stt_model": "nova-3",
          "voice_model": "eleven_flash_v2_5",
          "greeting": "Greet and ask for a 60s summary of the presentation."
        ]
      case .speech:
        return [
          "scenario": "speech",
          "role": "coach",
          "language": "en",
          "extra_instructions": "Clarity, pacing, rhetorical structure.",
          "llm_model": "gpt-4o-mini",
          "stt_model": "nova-3",
          "voice_model": "eleven_flash_v2_5",
          "greeting": "Greet and ask for the speech opening."
        ]
      case .lecture:
        return [
          "scenario": "lecture",
          "role": "audience",
          "language": "en",
          "extra_instructions": "Chunk content and check comprehension.",
          "llm_model": "gpt-4o-mini",
          "stt_model": "nova-3",
          "voice_model": "eleven_flash_v2_5",
          "greeting": "Greet and ask for the first topic overview."
        ]
      case .general:
        return [
          "scenario": "general",
          "role": "coach",
          "language": "en",
          "extra_instructions": "General conversation confidence and clarity.",
          "llm_model": "gpt-4o-mini",
          "stt_model": "nova-3",
          "voice_model": "eleven_flash_v2_5",
          "greeting": "Greet and ask a warm-up question."
        ]
    }
  }
}

// MARK: - Token fetch (backend stub)
enum TokenService {
  static func fetchToken(roomName: String, identity: String, config: [String: Any]) async throws -> String {
    // Replace BASE_URL with your server (e.g. http://localhost:3000)
    let base = Secrets.backendBaseURL
    guard let url = URL(string: "\(base)/token") else { throw URLError(.badURL) }

    var req = URLRequest(url: url)
    req.httpMethod = "POST"
    req.addValue("application/json", forHTTPHeaderField: "Content-Type")
    req.timeoutInterval = 10.0 // 10 second timeout instead of default 60s

    let body: [String: Any] = [
      "roomName": roomName,
      "userIdentity": identity,
      "config": config
    ]
    req.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])

    let (data, resp) = try await URLSession.shared.data(for: req)
    guard let http = resp as? HTTPURLResponse, http.statusCode == 200 else { throw URLError(.badServerResponse) }

    // expected response: { token: "<jwt>", roomName: "..." }
    let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
    guard let token = json?["token"] as? String else { throw URLError(.cannotDecodeContentData) }
    return token
  }
}

enum Secrets {
  // Fill these for dev
  static let liveKitURL = "wss://kay-nn4rjo40.livekit.cloud"
  static let backendBaseURL = "https://naturally-feasible-cat.ngrok-free.app"
}
