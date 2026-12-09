import AppIntents
import CoreTransferable
import Foundation
import SharedModel

public struct MemoEntity: AppEntity, Transferable {
    public static let typeDisplayRepresentation: TypeDisplayRepresentation = "メモ"
    public static let defaultQuery = MemoEntityQuery()

    public let id: UUID

    @Property(title: "メモの内容")
    public var text: String

    @Property(title: "期限")
    public var dueDate: Date?

    public var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(text)", image: .init(systemName: "note.text"))
    }

    public static var transferRepresentation: some TransferRepresentation {
        ProxyRepresentation(exporting: \.text)
    }

    @MainActor
    init(memo: Memo) {
        id = memo.id
        text = memo.text
        dueDate = memo.date
    }
}

public struct MemoEntityQuery: EntityStringQuery, EnumerableEntityQuery {
    public init() {}

    @MainActor
    public func entities(for identifiers: [UUID]) async throws -> [MemoEntity] {
        let store = try MemoIntentStore()
        let memos = try store.activeMemos()
        return identifiers.compactMap { id in
            memos.first { $0.id == id }.map { MemoEntity(memo: $0) }
        }
    }

    @MainActor
    public func entities(matching string: String) async throws -> [MemoEntity] {
        try MemoIntentStore().search(string).map { MemoEntity(memo: $0) }
    }

    @MainActor
    public func suggestedEntities() async throws -> [MemoEntity] {
        try MemoIntentStore().activeMemos().prefix(10).map { MemoEntity(memo: $0) }
    }

    @MainActor
    public func allEntities() async throws -> [MemoEntity] {
        try MemoIntentStore().activeMemos().map { MemoEntity(memo: $0) }
    }
}
