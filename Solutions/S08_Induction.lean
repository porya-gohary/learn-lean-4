/- Solutions — Module 8 (induction). -/
namespace S08

inductive MyNat where
  | zero : MyNat
  | succ : MyNat → MyNat

namespace MyNat

def add : MyNat → MyNat → MyNat
  | n, zero => n
  | n, succ m => succ (add n m)

instance : Add MyNat := ⟨add⟩

theorem add_succ (n m : MyNat) : n + succ m = succ (n + m) := rfl

-- 8.1
theorem ex_add_assoc (a b c : MyNat) : (a + b) + c = a + (b + c) := by
  induction c with
  | zero => rfl
  | succ k ih => simp only [add_succ, ih]

end MyNat

def len {α : Type} : List α → Nat
  | [] => 0
  | _ :: xs => len xs + 1

theorem len_append {α : Type} (xs ys : List α) :
    len (xs ++ ys) = len xs + len ys := by
  induction xs with
  | nil => simp [len]
  | cons x xs ih =>
    simp only [List.cons_append, len, ih]
    omega

def rev {α : Type} : List α → List α
  | [] => []
  | x :: xs => rev xs ++ [x]

def sumList : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumList xs

def sumUpTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumUpTo n

-- 8.2
theorem ex_len_rev {α : Type} (xs : List α) : len (rev xs) = len xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [rev, len_append, len, ih]

-- 8.3
theorem ex_len_map {α β : Type} (f : α → β) (xs : List α) : len (xs.map f) = len xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [len, ih]

-- 8.4
theorem ex_sum_append (xs ys : List Nat) :
    sumList (xs ++ ys) = sumList xs + sumList ys := by
  induction xs with
  | nil => simp [sumList]
  | cons x xs ih =>
    simp only [List.cons_append, sumList, ih]
    omega

-- 8.5
theorem ex_sumUpTo_succ (n : Nat) : sumUpTo (n + 1) = sumUpTo n + n + 1 := by
  simp only [sumUpTo]
  omega

-- 8.6
def countIf {α : Type} (p : α → Bool) : List α → Nat
  | [] => 0
  | x :: xs => (if p x then 1 else 0) + countIf p xs

theorem ex_countIf_le {α : Type} (p : α → Bool) (xs : List α) : countIf p xs ≤ len xs := by
  induction xs with
  | nil => simp [countIf, len]
  | cons x xs ih =>
    simp only [countIf, len]
    split <;> omega

end S08
