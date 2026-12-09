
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
-- 4.5 不合格の理由
-- ========================================

-- 不合格の理由。行番号は 0 始まり。
inductive Reason where
  | emptyKeyword
  | lineCountMismatch (expected actual : Nat)
  | lineInitialMismatch (index : Nat) (expected : Char) (actual : Option Char)
  deriving Repr, DecidableEq

-- 先頭文字を先頭から順に比べ、最初の不一致を返す。
def firstMismatch : Nat → List (Option Char) → List Char → Option Reason
  | i, a :: as, c :: cs =>
    if a = some c then firstMismatch (i + 1) as cs
    else some (.lineInitialMismatch i c a)
  | _, _, _ => none

-- 最初に見つかった不合格の理由。合格なら none。
def diagnose (keyword : String) (poem : Poem) : Option Reason :=
  if keyword.toList = [] then some .emptyKeyword
  else if poem.length ≠ keyword.toList.length then
    some (.lineCountMismatch keyword.toList.length poem.length)
  else firstMismatch 0 (initials poem) keyword.toList

theorem firstMismatch_none_iff :
    ∀ (as : List (Option Char)) (cs : List Char) (i : Nat),
      as.length = cs.length →
      (firstMismatch i as cs = none ↔ as = cs.map some)
  | [], [], _, _ => by simp [firstMismatch]
  | [], _ :: _, _, h => by simp at h
  | _ :: _, [], _, h => by simp at h
  | a :: as, c :: cs, i, h => by
    have ih := firstMismatch_none_iff as cs (i + 1) (by simpa using h)
    by_cases hac : a = some c
    · simp [firstMismatch, hac, ih]
    · simp [firstMismatch, hac, List.map_cons]

-- 理由なしであることと、検証が通ることは同値。
theorem diagnose_none_iff
    (keyword : String) (poem : Poem) :
    diagnose keyword poem = none ↔ verify keyword poem = true := by
  rw [verify_correct]
  unfold diagnose IsAcrostic
  by_cases hk : keyword.toList = []
  · simp [hk]
  · by_cases hl : poem.length = keyword.toList.length
    · have key := firstMismatch_none_iff (initials poem) keyword.toList 0
        (by simpa [initials] using hl)
      simp [hk, hl, key]
    · simp [hk, hl]
      intro h
      exact hl (valid_line_count keyword poem ⟨hk, h⟩)

end Acrostic
