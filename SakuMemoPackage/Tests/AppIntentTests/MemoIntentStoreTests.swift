@testable import AppIntent
import Foundation
import SharedModel
import SwiftData
import Testing

@MainActor
struct MemoIntentStoreTests {
    private func makeStore() throws -> MemoIntentStore {
        let container = try ModelContainer(
            for: Memo.self,
            UserSubscription.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        return MemoIntentStore(context: ModelContext(container))
    }

    @Test func searchExcludesArchivedAndEmptyMemos() throws {
        let store = try makeStore()
        let active = try store.add(text: "牛乳を買う")
        let archived = try store.add(text: "牛乳を飲む")
        archived.isArchived = true
        store.context.insert(Memo(text: " \n "))
        try store.context.save()

        #expect(try store.search(" 牛乳 ").map(\.id) == [active.id])
        #expect(try store.search("").map(\.id) == [active.id])
        #expect(try store.search("パン").isEmpty)
    }

    @Test func addTrimsInputAndRejectsBlankContent() throws {
        let store = try makeStore()
        #expect(try store.add(text: "  買い物\n").text == "買い物")
        #expect(throws: MemoIntentError.self) { try store.add(text: " \n ") }
        #expect(try store.activeMemos().count == 1)
    }

    @Test func lookupUsesLatestContentAndRejectsUnavailableMemo() throws {
        let store = try makeStore()
        let memo = try store.add(text: "変更前")
        let entity = MemoEntity(memo: memo)
        memo.text = "変更後"
        memo.date = Date(timeIntervalSince1970: 2_000_000_000)
        try store.context.save()

        let latest = try store.memo(id: entity.id)
        #expect(latest.text == "変更後")
        #expect(latest.date == memo.date)
        memo.isArchived = true
        #expect(throws: MemoIntentError.self) { try store.memo(id: entity.id) }
        #expect(throws: MemoIntentError.self) { try store.memo(id: UUID()) }
    }
}
