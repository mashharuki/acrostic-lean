
import Std

namespace Acrostic

abbrev Poem := List String

-- ========================================
-- 1. 数学的仕様
-- ========================================

-- 各行の先頭文字を取得する。
-- 空行は none になる。
def initials (poem : Poem) : List (Option Char) :=
  poem.map (fun line => line.toList.head?)

-- あいうえお作文が満たすべき条件
-- ・キーワードが空ではない
-- ・行数がキーワードの文字数と一致する
-- ・各行が空ではない
-- ・各行の先頭文字が一致する
-- ・文字の順序が一致する
def IsAcrostic (keyword : String) (poem : Poem) : Prop :=
  keyword.toList ≠ [] ∧
  initials poem = keyword.toList.map some

-- ========================================
-- 2. 実行可能な検証関数
-- ========================================

def verify (keyword : String) (poem : Poem) : Bool :=
  decide (keyword.toList ≠ []) &&
  (initials poem == keyword.toList.map some)

-- ========================================
-- 3. 検証器の正当性の証明
-- ========================================

-- 健全性（Soundness）
-- 偽物のあいうえお作文を受理しない。
theorem verify_sound
    (keyword : String)
    (poem : Poem) :
    verify keyword poem = true →
    IsAcrostic keyword poem := by
  simp [verify, IsAcrostic]

-- 完全性（Completeness）
-- 正しいあいうえお作文を拒否しない。
theorem verify_complete
    (keyword : String)
    (poem : Poem) :
    IsAcrostic keyword poem →
    verify keyword poem = true := by
  simp [verify, IsAcrostic]

-- 正当性（Correctness）
-- 任意の入力について検証結果と数学的仕様が一致する。
theorem verify_correct
    (keyword : String)
    (poem : Poem) :
    verify keyword poem = true ↔
    IsAcrostic keyword poem :=
  ⟨verify_sound keyword poem,
   verify_complete keyword poem⟩

-- ========================================
-- 4. 個別の性質の証明
-- ========================================

-- 正しい作文はキーワードと同じ行数を持つ。
theorem valid_line_count
    (keyword : String)
    (poem : Poem)
    (h : IsAcrostic keyword poem) :
    poem.length = keyword.toList.length := by
  have h' := congrArg List.length h.2
  simpa [initials] using h'

-- 正しい作文のキーワードは空ではない。
theorem valid_keyword_nonempty
    (keyword : String)
    (poem : Poem)
    (h : IsAcrostic keyword poem) :
    keyword.toList ≠ [] :=
  h.1

-- 空のキーワードは常に拒否される。
theorem reject_empty_keyword (poem : Poem) :
    verify "" poem = false := by
  rfl

-- ========================================
-- 5. テスト用の作文
-- ========================================

-- 正しいあいうえお作文
def goodPoem : Poem :=
  ["あしたから本気出す",
   "いつもそう言っている",
   "うっかり昼まで寝て",
   "えらい人に怒られて",
   "おなじことを繰り返す"]

-- 偽物のあいうえお作文
def badPoem : Poem :=
  ["あしたから本気出す",
   "いつもそう言っている",
   "うっかり昼まで寝て",
   "えらい人に怒られて",
   "もう帰りたい"]

-- ========================================
-- 6. 具体的な作文の証明
-- ========================================

-- 正しいあいうえお作文であることを証明
theorem good_poem_valid :
    IsAcrostic "あいうえお" goodPoem :=
  verify_sound _ _ (by decide)

-- 偽物のあいうえお作文であることを証明
theorem bad_poem_invalid :
    ¬ IsAcrostic "あいうえお" badPoem := by
  intro h
  have hv := verify_complete _ _ h
  have hf :
    verify "あいうえお" badPoem = false := by
    decide
  rw [hf] at hv

-- 任意のキーワードにも対応できることを確認
theorem arigatou_valid :
    IsAcrostic "ありがとう"
      ["あさから",
       "りそうを求め",
       "がんばって",
       "とにかくLeanを書き",
       "うれしくなる"] :=
  verify_sound _ _ (by decide)

-- ========================================
-- 7. 実行テスト
-- ========================================

-- 正常系
#eval verify "あいうえお" goodPoem
-- true

-- 先頭文字の不一致
#eval verify "あいうえお" badPoem
-- false

-- 行数不足
#eval verify "あいうえお" ["あ", "い"]
-- false

-- 行数超過
#eval verify "あい" ["あ", "い", "う"]
-- false

-- 空行
#eval verify "あいう" ["あ", "", "う"]
-- false

-- 空のキーワード
#eval verify "" []
-- false

-- 順序の不一致
#eval verify "あいう" ["い", "あ", "う"]
-- false

-- 英語の作文
#eval verify "LEAN" ["Logic", "Error", "Axiom", "Nat"]
-- true

-- ========================================
-- 8. テストの期待値も数学的に証明
-- ========================================

example :
    verify "あいうえお" goodPoem = true := by
  decide

example :
    verify "あいうえお" badPoem = false := by
  decide

example :
    verify "あいうえお" ["あ", "い"] = false := by
  decide

example :
    verify "あい" ["あ", "い", "う"] = false := by
  decide

example :
    verify "あいう" ["あ", "", "う"] = false := by
  decide

example :
    verify "" [] = false := by
  decide

example :
    verify "あいう" ["い", "あ", "う"] = false := by
  decide

example :
    verify "LEAN"
      ["Logic", "Error", "Axiom", "Nat"] = true := by
  decide

-- ========================================
-- 9. 公理への依存関係の確認
-- ========================================

#print axioms verify_sound
#print axioms verify_complete
#print axioms verify_correct
#print axioms valid_line_count
#print axioms good_poem_valid
#print axioms bad_poem_invalid

end Acrostic
