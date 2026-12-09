# Siri連携の確認

## 公開している操作

| 操作 | 動作 |
| --- | --- |
| メモを追加 | 本文を保存し、作成したメモを返す |
| メモを検索 | 未アーカイブのメモを本文で検索する。検索語を省略すると一覧を返す |
| メモをロック画面に表示 | 選択したメモの最新の内容をライブアクティビティに表示する |
| メモのロック画面表示を終了 | 表示中のライブアクティビティを終了する。メモは保持する |

通常のApp IntentsとApp ShortcutsはiOS 18以降で利用できます。
`ToolIntent`への適合はiOS 27.3以降に限定しています。
メモは`EnumerableEntityQuery`で列挙し、`EntityStringQuery`で本文を検索します。
この連携のためにSpotlightへメモ本文を常時コピーする処理は追加していません。

## Siri AI Developer Preview

Apple IntelligenceとSiri AIに対応した実機・地域で、iOS 27.3以降を使用します。
Xcodeから開発用プロファイルで実行するか、TestFlightの内部テスター向けビルドを使用してください。
外部テスター向けTestFlightとApp Storeでは、Developer Previewのカスタムツール連携は利用できません。

ライブアクティビティが有効な間は、Siriへの依頼でアプリ名を省略できます。
これはSiriが対象アプリを判断する文脈であり、アプリのプロセスを常時実行する機能ではありません。

## 手動確認

1. アプリをインストールして一度開き、「牛乳を買う」などのメモを保存します。
2. ショートカットのサクメモ一覧に、上記4つの操作が表示されることを確認します。
3. 「メモをロック画面に表示」で保存したメモを選び、ロック画面とDynamic Islandの表示を確認します。
4. Siri AIで「サクメモで牛乳のメモを探して、ロック画面に表示して」と依頼します。
5. 表示中に「メモのロック画面表示を終了して」と、アプリ名を省略して依頼します。
6. 「サクメモに明日パンを買うとメモして」と依頼し、保存結果がアプリにも反映されることを確認します。
7. 空白だけのメモ作成、削除・アーカイブ済みのメモの表示、ライブアクティビティが無効な場合に、エラーが返ることを確認します。

Siriの自然言語解釈とアプリ名省略の挙動は、対応する実機で確認が必要です。

## 自動テスト

`SakuMemoPackage`ディレクトリから、追加した`AppIntentTests`スキームを実行します。

```sh
xcodebuild -scheme AppIntentTests -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.3' test
```

インメモリのSwiftDataストアで、空白の入力拒否、アーカイブ済みメモの除外、IDによる最新内容の再取得を確認します。

## 参考資料

- [Siri AI Developer Preview](https://developer.apple.com/documentation/appintents/siri-ai-developer-preview)
- [Bringing custom actions and content to Siri](https://developer.apple.com/documentation/appintents/bringing-custom-actions-and-content-to-siri)
- [Live Activities](https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities)
