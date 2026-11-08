#if os(iOS)
import ActivityKit
import Foundation

public struct MemoActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable, Sendable {
        public let text: String
        public let dueDate: Date?

        public init(text: String, dueDate: Date?) {
            // 長いメモもActivityKitのペイロード上限内で表示する。
            let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
            let preview = String(trimmedText.unicodeScalars.prefix(350))
            self.text = preview == trimmedText ? preview : preview + "…"
            self.dueDate = dueDate
        }
    }

    public let memoID: UUID

    public init(memoID: UUID) {
        self.memoID = memoID
    }

    public var detailURL: URL? {
        var components = URLComponents()
        components.scheme = "sakumemo"
        components.host = "live-activity"
        components.path = "/\(memoID.uuidString)"
        return components.url
    }

    public static func memoID(from url: URL) -> UUID? {
        guard url.scheme == "sakumemo", url.host == "live-activity", url.pathComponents.count == 2 else {
            return nil
        }
        return UUID(uuidString: url.lastPathComponent)
    }
}
#endif
