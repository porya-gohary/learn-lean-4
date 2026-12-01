/-
# Module 9 — Dependent types: types that depend on values

In most languages, types and values live in separate worlds. In Lean, a type
can mention a value: `Vect String 3` is "lists of exactly 3 strings". This lets
the type checker rule out whole classes of bugs (like taking the head of an
empty list or indexing out of bounds) BEFORE the program runs.

Goals:
* length-indexed vectors
* `Fin n` and safe array indexing
* subtypes `{ x : α // P x }`: values bundled with a proof
* two styles of verification: *intrinsic* (in the type) and *extrinsic* (separate theorem)
-/

namespace L09

/-! ## 1. Vectors with their length in the type -/

inductive Vect (α : Type) : Nat → Type where
  | nil : Vect α 0
  | cons {n : Nat} : α → Vect α n → Vect α (n + 1)

namespace Vect

-- `head` only accepts NON-empty vectors: the type says length `n + 1`.
-- There is no `nil` case to write — Lean knows it is impossible.
def head {α : Type} {n : Nat} : Vect α (n + 1) → α
  | cons x _ => x

def tail' {α : Type} {n : Nat} : Vect α (n + 1) → Vect α n
  | cons _ xs => xs

def toList {α : Type} {n : Nat} : Vect α n → List α
  | nil => []
  | cons x xs => x :: xs.toList

-- `map` provably preserves the length: it is in the type!
def map {α β : Type} {n : Nat} (f : α → β) : Vect α n → Vect β n
  | nil => nil
  | cons x xs => cons (f x) (xs.map f)

-- `zip` only accepts two vectors of the SAME length.
def zip {α β : Type} {n : Nat} : Vect α n → Vect β n → Vect (α × β) n
  | nil, nil => nil
  | cons x xs, cons y ys => cons (x, y) (zip xs ys)

end Vect

def v3 : Vect Nat 3 := .cons 1 (.cons 2 (.cons 3 .nil))
def w3 : Vect String 3 := .cons "a" (.cons "b" (.cons "c" .nil))

#eval v3.head                         -- 1
#eval (v3.map (· * 10)).toList        -- [10, 20, 30]
#eval (Vect.zip v3 w3).toList         -- [(1, "a"), (2, "b"), (3, "c")]
#check (Vect.nil : Vect Nat 0)
-- #eval (Vect.nil : Vect Nat 0).head    -- uncomment: a TYPE ERROR, not a crash!

/-! ## 2. `Fin n`: numbers below n, and safe indexing

`Fin n` is a number together with a proof that it is `< n`.
-/

#check (⟨2, by decide⟩ : Fin 5)
#eval (3 : Fin 5) + 4              -- 2 (arithmetic wraps around modulo 5)

def arr : Array Nat := #[10, 20, 30]

#eval arr[1]!          -- 20, checked at RUNTIME (panics if out of bounds)
#eval arr[7]?          -- none
#eval #[10, 20, 30][1] -- 20, checked at COMPILE time: Lean proves 1 < size

-- With a proof in scope, indexing needs no runtime check at all:
def firstOrZero (xs : Array Nat) : Nat :=
  if h : 0 < xs.size then xs[0] else 0     -- `h` is used to prove the index is valid

#eval firstOrZero #[7, 8]
#eval firstOrZero #[]

/-! ## 3. Subtypes: a value with a guarantee

`{ n : Nat // n > 0 }` is the type of natural numbers together with a proof
that they are positive. Build with `⟨value, proof⟩`; read with `.val` and `.property`.
-/

abbrev PosNat := { n : Nat // n > 0 }

def five : PosNat := ⟨5, by decide⟩

-- Division by a PosNat can never divide by zero — no check needed:
def divide (a : Nat) (b : PosNat) : Nat := a / b.val

#eval divide 20 five

-- A function that returns BOTH a result AND a proof about it ("intrinsic" verification):
def maxWithProof (a b : Nat) : { m : Nat // m ≥ a ∧ m ≥ b } :=
  if h : a ≤ b then ⟨b, by omega⟩ else ⟨a, by omega⟩

#eval (maxWithProof 3 8).val

/-! ## 4. Extrinsic verification: plain function + separate theorems

Often simpler: write the ordinary function, then prove facts about it.
-/

def myMax (a b : Nat) : Nat := if a ≤ b then b else a

theorem myMax_ge_left (a b : Nat) : myMax a b ≥ a := by
  unfold myMax; split <;> omega

theorem myMax_ge_right (a b : Nat) : myMax a b ≥ b := by
  unfold myMax; split <;> omega

theorem myMax_is_one_of (a b : Nat) : myMax a b = a ∨ myMax a b = b := by
  unfold myMax; split <;> omega

/-
Together these three theorems *specify* `max`: it is ≥ both inputs and equal to one of them.
Any function satisfying them is correct. This is the essence of verified programming:
  1. write the program,
  2. write the specification as theorems,
  3. prove them.
-/

/-! ## 5. Types are first-class values

Since types are values, functions can compute types.
-/

def NTuple (α : Type) : Nat → Type
  | 0 => Unit
  | n + 1 => α × NTuple α n

def pair3 : NTuple Nat 3 := (1, 2, 3, ())
#check pair3

/-!
---------------------------------------------------------------------------
# EXERCISES  (Solutions: Solutions/S09_DependentTypes.lean)
---------------------------------------------------------------------------
-/

/-- Exercise 9.1: a vector of `n` copies of `x`. -/
def Vect.replicate {α : Type} (n : Nat) (x : α) : Vect α n := sorry
-- #eval (Vect.replicate 3 "hi").toList   -- expected: ["hi", "hi", "hi"]

/-- Exercise 9.2: the last element of a non-empty vector.
    Hint: match on BOTH the length and the vector:
      `| 0, .cons x .nil => …`   and   `| _ + 1, .cons _ xs => …` -/
def Vect.last {α : Type} : {n : Nat} → Vect α (n + 1) → α := sorry
-- #eval v3.last      -- expected: 3

/-- Exercise 9.3: add two vectors of numbers element-wise (same length!). -/
def Vect.add {n : Nat} : Vect Nat n → Vect Nat n → Vect Nat n := sorry
-- #eval (Vect.add v3 v3).toList   -- expected: [2, 4, 6]

/-- Exercise 9.4: `myMin` and its specification. -/
def myMin (a b : Nat) : Nat := if a ≤ b then a else b

theorem ex_myMin_le_left (a b : Nat) : myMin a b ≤ a := by
  sorry

theorem ex_myMin_le_right (a b : Nat) : myMin a b ≤ b := by
  sorry

/-- Exercise 9.5: even numbers as a subtype, and their sum.
    Hint: `⟨a.val + b.val, by have ha := a.property; have hb := b.property; omega⟩` -/
abbrev EvenNat := { n : Nat // n % 2 = 0 }

def addEven (a b : EvenNat) : EvenNat := sorry
-- #eval (addEven ⟨4, by decide⟩ ⟨6, by decide⟩).val   -- expected: 10

/-- Exercise 9.6: the length of `toList` is the index `n`. Prove by induction on the vector:
    `induction v with | nil => rfl | cons x xs ih => …` -/
theorem ex_toList_length {α : Type} {n : Nat} (v : Vect α n) : v.toList.length = n := by
  sorry

end L09
