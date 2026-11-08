//
//  MemoDetailFeature.swift
//  SakuMemo
//
//  Created by saki on 2025/04/30.
//

import ComposableArchitecture
import Foundation
import Repository
import SharedModel

@Reducer
public struct MemoDetailFeature: Sendable {
    public init() {}
    @ObservableState
    public struct State {
        public init(memo: Memo, priorityValue: Double = 0.0) {
            self.memo = memo
            self.priorityValue = priorityValue
        }

        public var memo: Memo
        public var priorityValue = 0.0
        public var pendingDateUpdate: Date?

        #if os(iOS)
        var liveActivityID: String?
        var isChangingLiveActivity = false
        var liveActivityError: String?
        #endif
    }

    public enum Action: BindableAction, ViewAction {
        case binding(BindingAction<State>)
        case view(View)

        case setNotification
        case removeNotification
        case debouncedDateChanged(Date?)
        case executeDebouncedNotificationUpdate
        #if os(iOS)
        case liveActivityLoaded(String?)
        case liveActivityChanged(String?, error: String?)
        #endif

        public enum View {
            case onAppear
            #if os(iOS)
            case toggleLiveActivity
            case observeLiveActivity
            case liveActivityContentChanged
            case dismissLiveActivityError
            #endif
        }
    }

    @Dependency(\.notificationManager) var notificationManager
    public var body: some ReducerOf<Self> {
        BindingReducer()
        Reduce { state, action in
            switch action {
            case .view(.onAppear):
                state.priorityValue = state.memo.priorityValue
                #if os(iOS)
                let memoID = state.memo.id
                return .run { @MainActor send in
                    send(.liveActivityLoaded(MemoLiveActivity.activityID(for: memoID)))
                }
                #else
                return .none
                #endif

            #if os(iOS)

            case .view(.toggleLiveActivity):
                guard !state.isChangingLiveActivity, !state.memo.isArchived else {
                    return .none
                }
                state.isChangingLiveActivity = true
                let memoID = state.memo.id
                let content = MemoActivityAttributes.ContentState(text: state.memo.text, dueDate: state.memo.date)
                return .run { @MainActor send in
                    do {
                        let activityID: String?
                        if MemoLiveActivity.activityID(for: memoID) != nil {
                            await MemoLiveActivity.stop(memoIDs: [memoID])
                            activityID = nil
                        } else {
                            activityID = try await MemoLiveActivity.show(memoID: memoID, state: content)
                        }
                        send(.liveActivityChanged(activityID, error: nil))
                    } catch {
                        let message = (error as? LocalizedError)?.errorDescription
                            ?? "ロック画面に表示できませんでした。もう一度お試しください。"
                        send(.liveActivityChanged(MemoLiveActivity.activityID(for: memoID), error: message))
                    }
                }

            case .view(.observeLiveActivity):
                guard let activityID = state.liveActivityID else {
                    return .none
                }
                let memoID = state.memo.id
                return .run { @MainActor send in
                    await MemoLiveActivity.waitUntilEnded(memoID: memoID, activityID: activityID)
                    send(.liveActivityLoaded(MemoLiveActivity.activityID(for: memoID)))
                }

            case .view(.liveActivityContentChanged):
                let memoID = state.memo.id
                let content = MemoActivityAttributes.ContentState(text: state.memo.text, dueDate: state.memo.date)
                return .run { _ in
                    await MemoLiveActivity.update(memoID: memoID, state: content)
                }

            case .view(.dismissLiveActivityError):
                state.liveActivityError = nil
                return .none

            case let .liveActivityLoaded(id):
                state.liveActivityID = id
                return .none

            case let .liveActivityChanged(id, error):
                state.liveActivityID = id
                state.isChangingLiveActivity = false
                state.liveActivityError = error
                return .none
            #endif

            case let .binding(action):
                switch action {
                case \.memo.date:
                    // 日付が変更された時はデバウンス処理を開始
                    let newDate = state.memo.date
                    state.pendingDateUpdate = newDate
                    return .run { send in
                        // 1.5秒間待機してから実行
                        try await Task.sleep(for: .seconds(1.5))
                        await send(.executeDebouncedNotificationUpdate)
                    }
                    .cancellable(id: "dateUpdateDebounce")

                default:
                    return .none
                }

            case let .debouncedDateChanged(date):
                state.pendingDateUpdate = date
                return .run { send in
                    // 1.5秒間待機してから実行
                    try await Task.sleep(for: .seconds(1.5))
                    await send(.executeDebouncedNotificationUpdate)
                }
                .cancellable(id: "dateUpdateDebounce")

            case .executeDebouncedNotificationUpdate:
                // 最新の日付変更が反映されているかチェック
                let currentDate = state.memo.date
                if state.pendingDateUpdate == currentDate {
                    // 既存通知を削除
                    let id = state.memo.id.uuidString
                    notificationManager.removeReminderNotifications(for: id)

                    // 新しい日付で通知設定
                    if let date = currentDate {
                        print("3段階リマインド通知を設定しました！")
                        let text = state.memo.text
                        return .run { _ in
                            try await notificationManager.scheduleReminderNotifications(for: text, targetDate: date, memoId: id)
                        }
                    }
                }
                return .none

            case .setNotification:
                let date = state.memo.date
                if let date = date {
                    print("3段階リマインド通知を設定しました！")
                    let text = state.memo.text
                    let id = state.memo.id.uuidString
                    return .run { _ in
                        try await notificationManager.scheduleReminderNotifications(for: text, targetDate: date, memoId: id)
                    }
                }
                return .none

            case .removeNotification:
                let id = state.memo.id.uuidString
                notificationManager.removeReminderNotifications(for: id)
                return .none
            }
        }
    }
}
