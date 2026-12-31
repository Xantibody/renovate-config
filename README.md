# renovate-config

[Renovate](https://docs.renovatebot.com/) の設定のうち、どのリポジトリでも同じ部分を置く場所。

| preset                                     | 中身                                                                                                             |
| ------------------------------------------ | ---------------------------------------------------------------------------------------------------------------- |
| `github>Xantibody/renovate-config`         | 土台。`config:recommended`、`chore` のコミット、月曜の朝（東京時間）、`dependencies` ラベル、`flake.lock` の更新 |
| `github>Xantibody/renovate-config:grouped` | flake の入力と GitHub Actions を、それぞれ 1 本の PR にまとめる                                                  |

## 使い方

リポジトリの `renovate.json5` に書く。

```json5
{
  $schema: "https://docs.renovatebot.com/renovate-schema.json",
  extends: ["github>Xantibody/renovate-config", "github>Xantibody/renovate-config:grouped"],
}
```

- 1 依存 1 PR にしたいリポジトリは `grouped` を外す
- そのリポジトリだけの設定は、同じファイルに続けて書く。同じ項目はリポジトリ側が勝ち、`packageRules` は preset の規則の後ろに足される

## 直すとき

Renovate は main にある preset を読む。main に入れた変更は、使っている全部のリポジトリに次の実行から効く。先に検証する。CI も同じコマンドを回す。

```bash
nix develop --command just check
```
