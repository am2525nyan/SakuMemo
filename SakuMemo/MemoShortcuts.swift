import AppIntent
import AppIntents

struct SakuMemoAppIntentsPackage: AppIntentsPackage {
    static var includedPackages: [any AppIntentsPackage.Type] {
        [SakuMemoIntentsPackage.self]
    }
}

struct MemoShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: AddMemoIntent(),
            phrases: ["\(.applicationName)でメモを追加"],
            shortTitle: "メモを追加",
            systemImageName: "square.and.pencil"
        )
        AppShortcut(
            intent: FindMemosIntent(),
            phrases: ["\(.applicationName)でメモを検索"],
            shortTitle: "メモを検索",
            systemImageName: "magnifyingglass"
        )
        AppShortcut(
            intent: ShowMemoLiveActivityIntent(),
            phrases: ["\(.applicationName)のメモをロック画面に表示"],
            shortTitle: "ロック画面に表示",
            systemImageName: "pin"
        )
        AppShortcut(
            intent: StopMemoLiveActivityIntent(),
            phrases: ["\(.applicationName)のロック画面表示を終了"],
            shortTitle: "ロック画面表示を終了",
            systemImageName: "pin.slash"
        )
    }
}
