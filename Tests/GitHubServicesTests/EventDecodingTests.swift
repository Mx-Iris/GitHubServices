import Foundation
import Testing
import GitHubModels

/// Decoding of the activity feed (`/users/{username}/received_events`, `/users/{username}/events`).
///
/// GitHub keeps adding event types, and a single event the client cannot decode used to fail the
/// whole page, so the dashboard showed nothing at all.
@Suite("Event decoding")
struct EventDecodingTests {
    private func decodeEvents(fromJSON json: String) throws -> [Event] {
        try JSONDecoder().decode([Event].self, from: Data(json.utf8))
    }

    /// Every event type listed in GitHub's "GitHub event types" documentation, with the smallest
    /// payload a real event of that type carries.
    @Test("an activity feed containing every documented event type decodes", arguments: [
        ("CommitCommentEvent", "{}"),
        ("CreateEvent", #"{"ref_type": "branch", "ref": "main"}"#),
        ("DeleteEvent", #"{"ref_type": "branch", "ref": "main"}"#),
        ("DiscussionEvent", #"{"action": "created"}"#),
        ("ForkEvent", "{}"),
        ("GollumEvent", #"{"pages": []}"#),
        ("IssueCommentEvent", "{}"),
        ("IssuesEvent", "{}"),
        ("MemberEvent", "{}"),
        ("PublicEvent", "{}"),
        ("PullRequestEvent", "{}"),
        ("PullRequestReviewCommentEvent", "{}"),
        ("PullRequestReviewEvent", "{}"),
        ("PushEvent", "{}"),
        ("ReleaseEvent", "{}"),
        ("WatchEvent", #"{"action": "started"}"#),
    ])
    func documentedEventTypeDecodes(typeName: String, payloadJSON: String) throws {
        let events = try decodeEvents(fromJSON: #"[{"type": "\#(typeName)", "payload": \#(payloadJSON)}]"#)

        #expect(events.map(\.type.rawValue) == [typeName])
    }

    @Test("an event type GitHub adds later decodes as unknown instead of failing the whole feed")
    func undocumentedEventTypeDecodesAsUnknown() throws {
        let events = try decodeEvents(fromJSON: """
        [
            {"type": "WatchEvent", "payload": {"action": "started"}},
            {"type": "SomeFutureEvent", "payload": {"anything": [1, 2, 3]}},
            {"type": "PushEvent", "payload": {"ref": "refs/heads/main"}}
        ]
        """)

        #expect(events.map(\.type) == [.star, .unknown, .push])
    }
}
