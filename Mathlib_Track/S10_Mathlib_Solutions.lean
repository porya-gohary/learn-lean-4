/- Solutions — Module 10. Needs Mathlib: run it in https://live.lean-lang.org/
   or in your own Mathlib project (see Mathlib_Track/L10_Mathlib.lean).
   It is NOT part of `lake build` for this course project. -/
import Mathlib

-- 10.1
example (a b c : ℝ) : a * (b + c) - b * (a + c) = c * (a - b) := by
  ring

-- 10.2
example (x y : ℝ) (h1 : 2 * x + y = 7) (h2 : x - y = -1) : x = 2 := by
  linarith

-- 10.3
example : (3 : ℝ) ^ 4 - 2 ^ 5 = 49 := by
  norm_num

-- 10.4
theorem ex_odd_sum (n : ℕ) : ∑ i ∈ Finset.range n, (2 * i + 1) = n ^ 2 := by
  induction n with
  | zero => simp
  | succ k ih =>
    rw [Finset.sum_range_succ, ih]
    ring

-- 10.5
theorem ex_am_gm (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  nlinarith [sq_nonneg (a - b)]
