#if os(iOS)
@preconcurrency import ActivityKit
import Foundation
import SharedModel

@MainActor
public enum MemoLiveActivity {
    public static func activityID(for memoID: UUID) -> String? {
        activity(for: memoID)?.id
    }

    public static func waitUntilEnded(memoID: UUID, activityID: String) async {
        guard let activity = activity(for: memoID), activity.id == activityID else {
            return
        }
        for await state in activity.activityStateUpdates {
            if state == .ended || state == .dismissed {
                return
            }
        }
    }

    public static func show(memoID: UUID, state: MemoActivityAttributes.ContentState) async throws -> String {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            throw StartError.disabled
        }
        guard !state.text.isEmpty else {
            throw StartError.emptyMemo
        }

        let previous = activeActivities
        let content = ActivityContent(state: state, staleDate: nil)
        let activityID: String
        if let current = previous.first(where: { $0.attributes.memoID == memoID }) {
            await current.update(content)
            activityID = current.id
        } else {
            // 開始に失敗した場合は表示中のメモを残す。
            activityID = try Activity.request(
                attributes: MemoActivityAttributes(memoID: memoID),
                content: content,
                pushType: nil
            ).id
        }

        for activity in previous where activity.attributes.memoID != memoID {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
        return activityID
    }

    public static func update(memoID: UUID, state: MemoActivityAttributes.ContentState) async {
        guard let activity = activity(for: memoID), activity.content.state != state else {
            return
        }
        if state.text.isEmpty {
            await activity.end(nil, dismissalPolicy: .immediate)
        } else {
            await activity.update(ActivityContent(state: state, staleDate: nil))
        }
    }

    public static func stop(memoIDs: Set<UUID>) async {
        for activity in activeActivities where memoIDs.contains(activity.attributes.memoID) {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    @discardableResult
    public static func stopCurrent() async -> Bool {
        let activities = activeActivities
        for activity in activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
        return !activities.isEmpty
    }

    private static func activity(for memoID: UUID) -> Activity<MemoActivityAttributes>? {
        activeActivities.first { $0.attributes.memoID == memoID }
    }

    private static var activeActivities: [Activity<MemoActivityAttributes>] {
        Activity<MemoActivityAttributes>.activities.filter {
            $0.activityState == .active || $0.activityState == .stale
        }
    }

    private enum StartError: LocalizedError {
        case disabled
        case emptyMemo

        var errorDescription: String? {
            switch self {
            case .disabled:
                "設定でサクメモのライブアクティビティをオンにしてください。"

            case .emptyMemo:
                "メモの内容を入力してください。"
            }
        }
    }
}
#endif
