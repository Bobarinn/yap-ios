import ActivityKit

struct SessionAttributes: ActivityAttributes {
  public struct ContentState: Codable, Hashable {
    var status: String            // "Connecting…", "Live", "Muted"
    var elapsedSeconds: Int
    var scenario: String          // "Interview", etc.
  }
  // immutable attributes
  var roomName: String
}
