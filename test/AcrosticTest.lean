import Acrostic

-- Acrostic.lean の検証器に対するテストと具体例の証明。
-- ビルドが通ること自体がテストの合格を意味する。

namespace Acrostic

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
  contradiction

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
#print axioms diagnose_none_iff

end Acrostic
