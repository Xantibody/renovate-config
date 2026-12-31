# renovate-config

[Renovate](https://docs.renovatebot.com/) の設定のうち、どのリポジトリでも同じ部分を置く場所。

- 依存ごとに PR を 1 本出す
- major 以外は、CI が全部緑になったら Renovate が自動で merge する
- 公開から 3 日待つ。公開日の無いもの（lock ファイルの作り直しなど）は待たない
- `flake.lock` は毎週月曜にまとめて更新する

## 使い方

リポジトリの `renovate.json5` に書く。PR で走る CI があることが前提で、CI が 1 つも無いと自動の merge は起きない。

```json5
{
  $schema: "https://docs.renovatebot.com/renovate-schema.json",
  extends: ["github>Xantibody/renovate-config"],
  mode: "full",
}
```

`mode: "full"` を書いたリポジトリだけで動く。書かないと、Renovate は調べるだけで PR も Dashboard も出さない。

preset の側には `mode` を書かない。Renovate は `renovate-config` という名前のリポジトリを特別に扱い、設定ファイルの無いリポジトリにも同じ持ち主の `default.json` を当てる。ここに書くと、持っている全部のリポジトリで動き出す。

そのリポジトリだけの設定は、同じファイルに続けて書く。同じ項目はリポジトリ側が勝ち、`packageRules` は preset の規則の後ろに足される。書くのは次のようなもの。

- 同じ版でないと動かない依存を 1 本の PR にする（`groupName`）
- CI が検査しない依存は、人が見てから入れる（`automerge: false`）

## 直すとき

Renovate は main にある preset を読む。main に入れた変更は、使っている全部のリポジトリに次の実行から効く。先に検証する。CI も同じコマンドを回す。

```bash
nix develop --command just check
```
