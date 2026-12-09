# acrostic-lean

あいうえお作文であることを形式検証するLeanのコード

Leanで作ったAPIも動かせます！

## API サーバー

[leanapi](https://github.com/theoriclabs/leanapi)（v0.8.2）で、`Acrostic.verify` を HTTP API として公開する。

### 必要なもの
- Lean `v4.36.0`（`lean-toolchain` で固定）
- OpenSSL 3（`brew install openssl@3`）

### コマンド
```sh
make help    # コマンド一覧
make build   # 全体をビルド（API とテストを含む）
make test    # テストを実行
make run     # API サーバーを起動（http://127.0.0.1:3000）
make clean   # ビルド成果物を削除
```

### エンドポイント
| メソッド | パス | 説明 |
|---|---|---|
| GET | `/health` | 死活確認。`{"status":"ok"}` |
| POST | `/verify` | あいうえお作文の判定 |

```sh
curl -X POST localhost:3000/verify \
  -H 'Content-Type: application/json' \
  -d '{"keyword":"あいうえお","poem":["あしたから本気出す","いつもそう言っている","うっかり昼まで寝て","えらい人に怒られて","おなじことを繰り返す"]}' | jq
```

合格のときのレスポンス

```json
{
  "reason":null,
  "valid":true
}
```

不合格のときは `reason` に最初に見つかった理由が入る（`line` は 1 始まり）。

```json
{
  "reason": {
    "actual": "た",
    "code": "line_initial_mismatch",
    "expected": "お",
    "line": 5,
    "message": "5行目の先頭文字が「た」です（「お」であるべきです）"
  },
  "valid": false
}
```

| code | 意味 | 追加フィールド |
|---|---|---|
| `empty_keyword` | キーワードが空 | なし |
| `line_count_mismatch` | 行数がキーワードの文字数と違う | `expected`, `actual`（行数） |
| `empty_line` | 空の行がある | `line`, `expected` |
| `line_initial_mismatch` | 先頭文字が違う | `line`, `expected`, `actual` |

- `keyword` は空でなく、`poem` の行数と一致し、各行の先頭文字が順番に一致すると `valid: true`。
- 必須フィールドがないなど型が不正な場合は 422（RFC 9457 problem+json）。
- 判定ロジックは `src/Acrostic.lean` の `verify`。`verify_correct` で数学的仕様との同値が証明されている。理由を返す `diagnose` も、`diagnose_none_iff` で「理由なし ⇔ `verify` が true」であることが証明されている。

## テスト
`test/AcrosticTest.lean` に、テスト用の作文、`#eval`、具体例の証明（`example` / `theorem`）、公理の確認がある。ビルドが通ればテスト合格。

```sh
make test
```
