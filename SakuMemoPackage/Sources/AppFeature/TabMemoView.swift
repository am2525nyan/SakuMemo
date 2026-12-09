//
//  TabMemoView.swift
//  SakuMemoPackage
//
//  Created by saki on 2026/04/25.
//

import ComposableArchitecture
import MemoFeature
import SwiftUI
import Utils

@available(iOS 26.0, *)
struct TabMemoView: View {
    @Bindable var store: StoreOf<MemoFeature>
    @FocusState private var isFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var trimmedText: String {
        store.text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSend: Bool { !trimmedText.isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            inputRow
                .padding(.horizontal, 12)
            toolbarRow
                .padding(.top, 4)
                .frame(height: isFocused ? nil : 0, alignment: .top)
                .opacity(isFocused ? 1 : 0)
                .clipped()
                .allowsHitTesting(isFocused)
                .accessibilityHidden(!isFocused)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 8)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        // 入力欄の背景と内容を同じアニメーションで伸縮させます。
        .animation(reduceMotion ? nil : .smooth(duration: 0.25), value: isFocused)
    }

    private var inputRow: some View {
        TextField("メモを入力", text: $store.text, axis: .vertical)
            .focused($isFocused)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            // 編集を終えたら改行を含む下書きも1行の高さに戻します。
            .lineLimit(1...(isFocused ? 4 : 1))
            .submitLabel(.return)
    }

    private var toolbarRow: some View {
        HStack {
            Button {
                isFocused = false
            } label: {
                Label("キーボードを閉じる", systemImage: "keyboard.chevron.compact.down")
                    .labelStyle(.iconOnly)
                    .font(.system(size: 18))
                    .foregroundStyle(.secondary)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Spacer()
            sendButton
        }
    }

    private var sendButton: some View {
        Button {
            guard canSend else {
                return
            }
            store.send(.view(.addMemo))
            isFocused = false
        } label: {
            Label("メモを追加", systemImage: "paperplane.fill")
                .labelStyle(.iconOnly)
                .font(.system(size: 18))
                .foregroundStyle(canSend ? Color.mainColor : Color.secondary)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!canSend)
    }
}

@available(iOS 26.0, *)
#Preview {
    TabMemoView(
        store: .init(
            initialState: MemoFeature.State(),
            reducer: { MemoFeature() }
        )
    )
}
