# 🍓 とれたて！いちごの王さまカフェ (`kingcafe`)

スマホ縦画面（9:16 / 論理サイズ `360x640`）向けのスピードスイーツクッキングゲーム（Flutter：Android / iOS / Web マルチプラットフォーム対応）。

## プレイURL（GitHub Pages）
- https://kawaikouji.github.io/kingcafe/

## 主な特徴
- **高精細ベクターCanvas描画**: パステルピンク＆クリームのスイーツカフェ、3匹の動物お客さん（ウサギ・クマ・いちご帽ヒヨコ）、黄金王冠＆コック帽の「いちごの王さま」、銀トレイ盛り付け、苺ピンク×ゴールドのリボンHUD、濃紺×金縁ブースターパネルを `CustomPainter` で完全描画。
- **ピタッとノーミス連鎖（PERFECT ORDER!）**: ノーミス＆素早い提供でコンボ倍率（`1.0x → 1.5x → 2.0x → 3.0x`）とチップコインが増加。
- **いちごタイム FEVER**: 上部虹色ゲージ100%で10秒間突入。全客の待ち時間停止＆任意食材1タップでスペシャル苺パフェが爆速完成・スコア3倍。
- **3種の親指ブースター**:
  - **Smile Tea（青・25コイン）**: 全お客さんの待ち時間ゲージを50%回復
  - **Auto Chef（緑・35コイン）**: 5秒間（強化で延長）、正解食材をキラキラガイド＆誤タップ無効化
  - **Berry Rush（黄・50コイン）**: 並んでいる全お客さんの注文を一括完成＆同時提供
- **ハイブリッド・プロシージャル効果音**: Web は Web Audio API、Android / iOS は純 Dart WAV シンセサイザー + `audioplayers` で外部音声アセット不要の効果音再生。
- **ローカル保存＆SHOP強化**: `SharedPreferences`（Web は `localStorage`）でハイスコア・コイン・最高ステージ・恒久アップグレードを保存。

## ローカル実行方法
```bash
flutter pub get
flutter run            # Android / iOS 実機・シミュレータ
flutter run -d chrome  # Web
```
