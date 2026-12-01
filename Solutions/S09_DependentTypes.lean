/- Solutions — Module 9 (dependent types). -/
namespace S09

inductive Vect (α : Type) : Nat → Type where
  | nil : Vect α 0
  | cons {n : Nat} : α → Vect α n → Vect α (n + 1)

def Vect.toList {α : Type} {n : Nat} : Vect α n → List α
  | .nil => []
  | .cons x xs => x :: xs.toList

def v3 : Vect Nat 3 := .cons 1 (.cons 2 (.cons 3 .nil))

-- 9.1
def Vect.replicate {α : Type} (n : Nat) (x : α) : Vect α n :=
  match n with
  | 0 => .nil
  | k + 1 => .cons x (Vect.replicate k x)
#eval (Vect.replicate 3 "hi").toList

-- 9.2
def Vect.last {α : Type} : {n : Nat} → Vect α (n + 1) → α
  | 0, .cons x .nil => x
  | _ + 1, .cons _ xs => xs.last
#eval v3.last

-- 9.3
def Vect.add {n : Nat} : Vect Nat n → Vect Nat n → Vect Nat n
  | .nil, .nil => .nil
  | .cons x xs, .cons y ys => .cons (x + y) (Vect.add xs ys)
#eval (Vect.add v3 v3).toList

-- 9.4
def myMin (a b : Nat) : Nat := if a ≤ b then a else b

theorem ex_myMin_le_left (a b : Nat) : myMin a b ≤ a := by
  unfold myMin; split <;> omega

theorem ex_myMin_le_right (a b : Nat) : myMin a b ≤ b := by
  unfold myMin; split <;> omega

-- 9.5
abbrev EvenNat := { n : Nat // n % 2 = 0 }

def addEven (a b : EvenNat) : EvenNat :=
  ⟨a.val + b.val, by have ha := a.property; have hb := b.property; omega⟩
#eval (addEven ⟨4, by decide⟩ ⟨6, by decide⟩).val

-- 9.6
theorem ex_toList_length {α : Type} {n : Nat} (v : Vect α n) : v.toList.length = n := by
  induction v with
  | nil => rfl
  | cons x xs ih => simp [Vect.toList, ih]

end S09
