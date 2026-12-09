//
//  AppView.swift
//  SakuMemo
//
//  Created by saki on 2025/04/29.
//

import ArchiveFeature
import ComposableArchitecture

// import GoogleMobileAds
import MemoFeature
import SettingsFeature
import SharedModel
import SwiftData
import SwiftUI
import Utils

public struct AppView: View {
    public init(store: StoreOf<AppFeature>) {
        self.store = store
    }

    public let store: StoreOf<AppFeature>
    @State private var selectedTab = 0
    @Environment(\.modelContext) private var modelContext

    public var body: some View {
        TabView(selection: $selectedTab) {
            Tab("ホーム", systemImage: "house.fill", value: 0) {
                VStack {
                    MemoView(store: store.scope(state: \.memo, action: \.memo))
                    //   bannerAdView
                }
                .dismissKeyboardOnTap()
                .modifier(MemoInputAccessoryModifier(store: store))
            }
            Tab("アーカイブ", systemImage: "archivebox.fill", value: 1) {
                VStack {
                    ArchiveMemoView(store: store.scope(state: \.archive, action: \.archive))
                    //  bannerAdView
                }
                .dismissKeyboardOnTap()
            }
            Tab("設定", systemImage: "gearshape.fill", value: 2) {
                SettingsView(store: store.scope(state: \.settings, action: \.settings))
            }
            Tab(value: 3, role: .search) {
                Color.clear
            } label: {
                Label("新規メモ", systemImage: "square.and.pencil")
            }
        }
        .modifier(TabBarBehaviorModifier())
        .onChange(of: selectedTab) { _, newValue in
            if newValue == 3 {
                selectedTab = 0
                store.send(.memo(.view(.showAddMemo)))
            }
        }
        #if os(iOS)
        .onOpenURL { url in
            guard let memoID = MemoActivityAttributes.memoID(from: url) else {
                return
            }
            var descriptor = FetchDescriptor<Memo>(predicate: #Predicate { $0.id == memoID && !$0.isArchived })
            descriptor.fetchLimit = 1
            guard let memo = try? modelContext.fetch(descriptor).first else {
                return
            }
            selectedTab = 0
            store.send(.memo(.view(.showDetail(memo))))
        }
        #endif
    }

//    private var bannerAdView: some View {
//        let adSize = currentOrientationAnchoredAdaptiveBanner(width: 375)
//        return BannerViewContainer(adSize)
//            .frame(width: adSize.size.width, height: adSize.size.height)
//    }
}

private struct TabBarBehaviorModifier: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.tabBarMinimizeBehavior(.onScrollDown)
        } else {
            content
        }
    }
}

private struct MemoInputAccessoryModifier: ViewModifier {
    let store: StoreOf<AppFeature>

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    TabMemoView(store: store.scope(state: \.memo, action: \.memo))
                        .padding(.horizontal, 12)
                        .padding(.bottom, 4)
                }
        } else {
            content
        }
    }
}

#Preview {
    AppView(
        store:
        .init(
            initialState: AppFeature.State(),
            reducer: {
                AppFeature()
            }
        )
    )
}
