/-
# Module 10 — Mathlib: standing on the shoulders of giants

Mathlib is Lean's huge community library of formalized mathematics: algebra,
analysis, number theory, topology, combinatorics… plus powerful tactics.

## How to run this file

Mathlib is big, so this file is NOT part of the course project. Choose one:

**Option 1 — the web editor (zero setup):** paste this file into
<https://live.lean-lang.org/> (it has Mathlib built in).

**Option 2 — your own Mathlib project** (in a terminal, in any folder outside this course):

    lake +leanprover-community/mathlib4:lean-toolchain new my_math math
    cd my_math
    lake exe cache get        # downloads pre-built Mathlib (several GB!) — don't skip this
    code .

Then copy this file into the `my_math` folder (next to `lakefile.toml`), and open it.
(`lake exe cache get` avoids compiling Mathlib yourself, which would take hours.)

## Finding things in Mathlib
* `exact?` / `apply?` / `rw?` — let Lean search for you
* <https://loogle.lean-lang.org/> — search by name or by pattern, e.g. `_ * (_ + _) = _`
* <https://leanprover-community.github.io/mathlib4_docs/> — the API docs
* Names follow conventions: `mul_comm`, `add_le_add`, `Nat.Prime.two_le`, …
-/

import Mathlib

/-! ## 1. Number types: ℕ ℤ ℚ ℝ ℂ  (type \N \Z \Q \R \C) -/

#check (2 : ℝ)
#check Real.sqrt 2
#check Real.pi

/-! ## 2. `norm_num`: numeric facts -/

example : (2 : ℝ) + 2 = 4 := by norm_num
example : (1 : ℚ) / 3 + 1 / 6 = 1 / 2 := by norm_num
example : Nat.Prime 97 := by norm_num
example : ¬ Nat.Prime 91 := by norm_num        -- 91 = 7 * 13

/-! ## 3. `ring`: algebraic identities in commutative rings -/

example (a b : ℝ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by ring
example (x y : ℤ) : (x - y) * (x + y) = x ^ 2 - y ^ 2 := by ring

/-! ## 4. `linarith` / `nlinarith`: (non)linear inequalities from hypotheses -/

example (x y : ℝ) (h1 : x < y) (h2 : 0 < x) : 0 < y := by linarith
example (a b : ℝ) (h : a ≤ b) (c : ℝ) : a + c ≤ b + c := by linarith
example (x : ℝ) : 0 ≤ x ^ 2 - 2 * x + 1 := by nlinarith [sq_nonneg (x - 1)]

/-! ## 5. `positivity`, `field_simp`, `gcongr` -/

example (x : ℝ) : 0 < x ^ 2 + 1 := by positivity
example (x : ℝ) (hx : x ≠ 0) : x / x = 1 := by field_simp
example (a b c : ℝ) (h : a ≤ b) (hc : 0 ≤ c) : a * c ≤ b * c := by gcongr

/-! ## 6. The sum formula from Module 8 — now easy with `ring`

`∑ i ∈ Finset.range (n + 1), i` is 0 + 1 + … + n.
-/

open Finset in
theorem gauss_sum (n : ℕ) : 2 * (∑ i ∈ range (n + 1), i) = n * (n + 1) := by
  induction n with
  | zero => simp
  | succ k ih =>
    rw [sum_range_succ, mul_add, ih]
    ring

/-! ## 7. Using famous theorems from the library -/

#check Nat.exists_infinite_primes    -- for every n there is a prime p ≥ n
#check Nat.Prime.two_le

example : ∃ p, Nat.Prime p ∧ 100 ≤ p := by
  obtain ⟨p, hp1, hp2⟩ := Nat.exists_infinite_primes 100
  exact ⟨p, hp2, hp1⟩

/-! ## 8. Let Lean find the lemma for you -/

-- Try it: replace the proof line below by `exact?` and read the suggestion in the
-- Infoview. (It searches all of Mathlib, so give it a few seconds.) It should
-- find exactly this lemma:
example (a b : ℕ) (h : a ∣ b) (hb : 0 < b) : a ≤ b := by
  exact Nat.le_of_dvd hb h

/-!
---------------------------------------------------------------------------
# EXERCISES  (Solutions: Mathlib_Track/S10_Mathlib_Solutions.lean)
---------------------------------------------------------------------------
-/

/-- Exercise 10.1 -/
example (a b c : ℝ) : a * (b + c) - b * (a + c) = c * (a - b) := by
  sorry

/-- Exercise 10.2 -/
example (x y : ℝ) (h1 : 2 * x + y = 7) (h2 : x - y = -1) : x = 2 := by
  sorry

/-- Exercise 10.3 -/
example : (3 : ℝ) ^ 4 - 2 ^ 5 = 49 := by
  sorry

/-- Exercise 10.4: the sum of the first n odd numbers is n². -/
theorem ex_odd_sum (n : ℕ) : ∑ i ∈ Finset.range n, (2 * i + 1) = n ^ 2 := by
  sorry

/-- Exercise 10.5: AM–GM for two numbers. Hint: `nlinarith [sq_nonneg (a - b)]`. -/
theorem ex_am_gm (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  sorry
