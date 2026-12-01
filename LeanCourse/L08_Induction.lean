/-
# Module 8 — Proof by induction

Recursive functions and inductive types go together with **proofs by induction**.
The structure of the proof mirrors the structure of the data:

* to prove `P n` for every `n : Nat`, prove
  - the base case `P 0`, and
  - the step `P k → P (k + 1)` (you may *use* `P k`, the *induction hypothesis*).
* to prove `P xs` for every list `xs`, prove `P []` and `P xs → P (x :: xs)`.

A proof by induction IS a recursive function: the induction hypothesis is the
recursive call.
-/

namespace L08

/-! ## 1. Building arithmetic from scratch

We re-create the natural numbers so that you can see EVERY step.
(This is the idea behind the famous "Natural Number Game".)
-/

inductive MyNat where
  | zero : MyNat
  | succ : MyNat → MyNat
deriving Repr

namespace MyNat

def add : MyNat → MyNat → MyNat
  | n, zero => n
  | n, succ m => succ (add n m)

instance : Add MyNat := ⟨add⟩

-- These two facts hold *by definition* (look at the two lines of `add`):
theorem add_zero (n : MyNat) : n + zero = n := rfl
theorem add_succ (n m : MyNat) : n + succ m = succ (n + m) := rfl

-- But this one is NOT by definition: `add` recurses on its SECOND argument.
-- We need induction on n.
theorem zero_add (n : MyNat) : zero + n = n := by
  induction n with
  | zero => rfl                   -- goal: zero + zero = zero
  | succ k ih =>                  -- ih : zero + k = k ; goal: zero + succ k = succ k
    rw [add_succ, ih]

theorem succ_add (n m : MyNat) : succ n + m = succ (n + m) := by
  induction m with
  | zero => rfl
  | succ k ih =>
    rw [add_succ, ih, add_succ]

theorem add_comm (n m : MyNat) : n + m = m + n := by
  induction m with
  | zero => rw [add_zero, zero_add]
  | succ k ih => rw [add_succ, succ_add, ih]

end MyNat

/-! ## 2. Induction on the real `Nat`

The same proofs work for Lean's `Nat`. Here, the step case shows `k + 1`.
For arithmetic facts, the automation (`omega`, `simp`) usually finishes the step.
-/

def sumUpTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumUpTo n

-- sumUpTo n = 0 + 1 + … + n. Prove it is at least n:
theorem le_sumUpTo (n : Nat) : n ≤ sumUpTo n := by
  induction n with
  | zero => simp [sumUpTo]
  | succ k ih =>
    simp only [sumUpTo]          -- unfold one step: goal `k + 1 ≤ k + 1 + sumUpTo k`
    omega

/-
The famous formula `2 * sumUpTo n = n * (n + 1)` needs multiplication of variables
(`n * n`), which `omega` cannot do. In Module 10, Mathlib's `ring` tactic makes it easy.
-/

/-! ## 3. Induction on lists -/

def len {α : Type} : List α → Nat
  | [] => 0
  | _ :: xs => len xs + 1

theorem len_append {α : Type} (xs ys : List α) :
    len (xs ++ ys) = len xs + len ys := by
  induction xs with
  | nil => simp [len]                         -- len ([] ++ ys) = len [] + len ys
  | cons x xs ih =>                           -- ih: len (xs ++ ys) = len xs + len ys
    simp only [List.cons_append, len, ih]     -- goal: len xs + len ys + 1 = len xs + 1 + len ys
    omega

def rev {α : Type} : List α → List α
  | [] => []
  | x :: xs => rev xs ++ [x]

theorem rev_append {α : Type} (xs ys : List α) :
    rev (xs ++ ys) = rev ys ++ rev xs := by
  induction xs with
  | nil => simp [rev]
  | cons x xs ih => simp [rev, ih]

-- Reversing twice gives back the original list. Notice how we USE `rev_append`:
-- big proofs are built from small lemmas, exactly like big programs.
theorem rev_rev {α : Type} (xs : List α) : rev (rev xs) = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [rev, rev_append, ih]

/-! ## 4. Proving that a program does what it should

`sumList` adds up a list. We prove: doubling every element doubles the sum.
-/

def sumList : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumList xs

theorem sum_map_double (xs : List Nat) :
    sumList (xs.map (fun x => 2 * x)) = 2 * sumList xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.map_cons, sumList, ih]
    omega

/-! ## 5. Generalizing the induction hypothesis

Sometimes the induction hypothesis is too weak because some other variable
is fixed. `induction xs generalizing acc` makes the hypothesis hold for EVERY `acc`.
This comes up constantly with *accumulator* (tail-recursive) functions:
-/

def sumAcc : List Nat → Nat → Nat
  | [], acc => acc
  | x :: xs, acc => sumAcc xs (acc + x)

theorem sumAcc_eq (xs : List Nat) (acc : Nat) : sumAcc xs acc = acc + sumList xs := by
  induction xs generalizing acc with
  | nil => simp [sumAcc, sumList]
  | cons x xs ih =>
    simp only [sumAcc, sumList, ih]
    omega

-- So the fast tail-recursive version computes the same result as the simple one:
theorem sumAcc_correct (xs : List Nat) : sumAcc xs 0 = sumList xs := by
  rw [sumAcc_eq]
  omega

/-!
---------------------------------------------------------------------------
# EXERCISES  (Solutions: Solutions/S08_Induction.lean)
---------------------------------------------------------------------------
-/

namespace MyNat

/-- Exercise 8.1: associativity. Induction on `c`; only `rw [add_succ, …]` needed. -/
theorem ex_add_assoc (a b c : MyNat) : (a + b) + c = a + (b + c) := by
  sorry

end MyNat

/-- Exercise 8.2: reversing doesn't change the length. Use `len_append`. -/
theorem ex_len_rev {α : Type} (xs : List α) : len (rev xs) = len xs := by
  sorry

/-- Exercise 8.3: `map` doesn't change the length. -/
theorem ex_len_map {α β : Type} (f : α → β) (xs : List α) : len (xs.map f) = len xs := by
  sorry

/-- Exercise 8.4: the sum of an appended list. -/
theorem ex_sum_append (xs ys : List Nat) :
    sumList (xs ++ ys) = sumList xs + sumList ys := by
  sorry

/-- Exercise 8.5: one step of `sumUpTo`. No induction needed: unfold and use `omega`. -/
theorem ex_sumUpTo_succ (n : Nat) : sumUpTo (n + 1) = sumUpTo n + n + 1 := by
  sorry

/-- Exercise 8.6: count elements satisfying `p`, and prove the count is at most the length. -/
def countIf {α : Type} (p : α → Bool) : List α → Nat
  | [] => 0
  | x :: xs => (if p x then 1 else 0) + countIf p xs

theorem ex_countIf_le {α : Type} (p : α → Bool) (xs : List α) : countIf p xs ≤ len xs := by
  sorry

end L08
