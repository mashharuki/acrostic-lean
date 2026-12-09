import LeanApi
import Acrostic
-- API用のライブラリをインポートする
open LeanApi Lean

/-- Request body of `POST /verify`. -/
structure VerifyRequest where
  keyword : String
  poem : List String

-- `VerifyRequest` を JSON から読み込むためのインスタンスを定義する。
instance : FromBody VerifyRequest :=
  .record (VerifyRequest.mk <$> .req "keyword" <*> .req "poem")

/-- Failure reason as JSON. `line` is 1-based. -/
def reasonJson : Acrostic.Reason → Lean.Json
  | .emptyKeyword =>
    Lean.Json.mkObj [
      ("code", "empty_keyword"),
      ("message", "キーワードが空です")
    ]
  | .lineCountMismatch expected actual =>
    Lean.Json.mkObj [
      ("code", "line_count_mismatch"),
      ("message", s!"行数がキーワードの文字数と一致しません（期待 {expected} 行、実際 {actual} 行）"),
      ("expected", toJson expected), ("actual", toJson actual)]
  | .lineInitialMismatch i expected none =>
    Lean.Json.mkObj [
      ("code", "empty_line"),
      ("message", s!"{i + 1}行目が空です（先頭文字は「{expected}」であるべきです）"),
      ("line", toJson (i + 1)), ("expected", toJson (toString expected))]
  | .lineInitialMismatch i expected (some actual) =>
    Lean.Json.mkObj [
      ("code", "line_initial_mismatch"),
      ("message", s!"{i + 1}行目の先頭文字が「{actual}」です（「{expected}」であるべきです）"),
      ("line", toJson (i + 1)),
      ("expected", toJson (toString expected)), ("actual", toJson (toString actual))]

-- あいうえお作文判定用の API。`POST /verify` に対して JSON を返す。
-- Judgement itself is `Acrostic.verify`, proved sound and complete in Acrostic.lean.
-- The reason comes from `Acrostic.diagnose`; `diagnose_none_iff` proves that
-- "no reason" holds exactly when `verify` accepts.
def verifyHandler (body : Body VerifyRequest) : Json :=
  -- リクエストボディを読み込む。`body.val` は `VerifyRequest` 型。
  let r := body.val
  -- Reason is optional; if `diagnose` returns none, it means the acrostic is valid.
  let reason : Lean.Json :=
    match Acrostic.diagnose r.keyword r.poem with
    | none => Lean.Json.null
    | some e => reasonJson e
  -- Acrostic.verify の結果と理由を JSON で返す。
  json% {"valid": $(Acrostic.verify r.keyword r.poem), "reason": $(reason)}

-- ヘルスチェック用のエンドポイント。常に {"status": "ok"} を返す。
def healthCheck : Json := json% {"status": "ok"}

-- API のルーティングを定義する。
-- `app.listen` でサーバーを起動する。
def app : Api Unit := api! [
  .get  "/health" healthCheck,
  .post "/verify" verifyHandler ]

-- サーバーを起動する。ポート番号は 3000。
def main : IO Unit := app.listen 3000
