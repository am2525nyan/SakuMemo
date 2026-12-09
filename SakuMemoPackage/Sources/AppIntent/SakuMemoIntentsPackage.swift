import AppIntents
import Foundation
import Repository
import SharedModel

public struct SakuMemoIntentsPackage: AppIntentsPackage {}

public struct AddMemoIntent: AppIntent {
    public static let title: LocalizedStringResource = "メモを追加"
    public static let description = IntentDescription("サクメモに新しいメモを保存します。メモの内容を指定してください。")

    @Parameter(title: "メモの内容", description: "保存するメモの本文")
    public var content: String

    public static var parameterSummary: some ParameterSummary {
        Summary("\(\.$content)をメモに追加")
    }

    public init() {}

    @MainActor
    public func perform() async throws -> some IntentResult & ReturnsValue<MemoEntity> & ProvidesDialog {
        let memo = try MemoIntentStore().add(text: content)
        return .result(value: MemoEntity(memo: memo), dialog: "メモを追加しました。")
    }
}

public struct FindMemosIntent: AppIntent {
    public static let title: LocalizedStringResource = "メモを検索"
    public static let description = IntentDescription("サクメモの未アーカイブのメモを本文で検索します。検索語が空の場合はすべて返します。")

    @Parameter(title: "検索語", description: "メモの本文に含まれる言葉。省略すると一覧を取得します。")
    public var query: String?

    public static var parameterSummary: some ParameterSummary {
        Summary("\(\.$query)を含むメモを検索")
    }

    public init() {}

    @MainActor
    public func perform() async throws -> some IntentResult & ReturnsValue<[MemoEntity]> {
        let memos = try MemoIntentStore().search(query ?? "").map { MemoEntity(memo: $0) }
        return .result(value: memos)
    }
}

#if os(iOS)
public struct ShowMemoLiveActivityIntent: LiveActivityIntent {
    public static let title: LocalizedStringResource = "メモをロック画面に表示"
    public static let description = IntentDescription("保存済みのメモをロック画面とDynamic Islandに表示します。表示中の別のメモがある場合は置き換えます。")

    @Parameter(title: "メモ", description: "ロック画面に表示する未アーカイブのメモ")
    public var memo: MemoEntity

    public static var parameterSummary: some ParameterSummary {
        Summary("\(\.$memo)をロック画面に表示")
    }

    public init() {}

    @MainActor
    public func perform() async throws -> some IntentResult & ProvidesDialog {
        // Siriが保持する古い本文を使わず、IDから最新の内容を読み直す。
        let current = try MemoIntentStore().memo(id: memo.id)
        _ = try await MemoLiveActivity.show(
            memoID: current.id,
            state: MemoActivityAttributes.ContentState(text: current.text, dueDate: current.date)
        )
        return .result(dialog: "メモをロック画面に表示しました。")
    }
}

public struct StopMemoLiveActivityIntent: LiveActivityIntent {
    public static let title: LocalizedStringResource = "メモのロック画面表示を終了"
    public static let description = IntentDescription("サクメモで現在表示しているライブアクティビティを終了します。保存したメモは削除しません。")

    public init() {}

    @MainActor
    public func perform() async throws -> some IntentResult & ProvidesDialog {
        let stopped = await MemoLiveActivity.stopCurrent()
        return .result(dialog: stopped ? "ロック画面の表示を終了しました。" : "ロック画面に表示中のメモはありません。")
    }
}
#endif

// 通常のApp IntentsはiOS 18でも利用でき、Siri AIへの公開だけを27.3以降に限定する。
@available(iOS 27.3, macOS 27.3, *)
extension AddMemoIntent: ToolIntent {}

@available(iOS 27.3, macOS 27.3, *)
extension FindMemosIntent: ToolIntent {}

#if os(iOS)
@available(iOS 27.3, *)
extension ShowMemoLiveActivityIntent: ToolIntent {}

@available(iOS 27.3, *)
extension StopMemoLiveActivityIntent: ToolIntent {}
#endif
