import Foundation
import SharedModel
import SwiftData

/// Siriもアプリと同じ永続ストアを利用し、実行時に最新のメモを取得する。
@MainActor
struct MemoIntentStore {
    let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    init() throws {
        let container = try ModelContainer(for: Memo.self, UserSubscription.self)
        context = ModelContext(container)
    }

    func activeMemos() throws -> [Memo] {
        try context.fetch(FetchDescriptor<Memo>(
            predicate: #Predicate { !$0.isArchived },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        ))
        .filter { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    func search(_ text: String) throws -> [Memo] {
        let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let memos = try activeMemos()
        return query.isEmpty ? memos : memos.filter { $0.text.localizedStandardContains(query) }
    }

    func memo(id: UUID) throws -> Memo {
        let descriptor = FetchDescriptor<Memo>(predicate: #Predicate { $0.id == id })
        guard let memo = try context.fetch(descriptor).first, !memo.isArchived else {
            throw MemoIntentError.memoUnavailable
        }
        return memo
    }

    func add(text: String) throws -> Memo {
        let content = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !content.isEmpty else { throw MemoIntentError.emptyContent }
        let memo = Memo(text: content)
        context.insert(memo)
        try context.save()
        return memo
    }
}

enum MemoIntentError: LocalizedError {
    case emptyContent
    case memoUnavailable

    var errorDescription: String? {
        switch self {
        case .emptyContent:
            "メモの内容を入力してください。"

        case .memoUnavailable:
            "このメモは削除またはアーカイブされています。別のメモを選んでください。"
        }
    }
}
