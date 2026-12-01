/-
# Module 6 — Propositions as types: your first proofs

This is where Lean becomes different from almost every other language.

THE BIG IDEA (the "Curry–Howard correspondence"):
* A **proposition** (a statement that can be true or false) is a **type**.
  Its type is `Prop`.
* A **proof** of the proposition is a **value** of that type.
* Checking a proof = type-checking a program. Lean's kernel does this.

So "proving `P`" means "writing a program whose type is `P`". Everything you
learned about functions, pairs and pattern matching carries over directly.
In this lesson we write proofs as programs ("term mode"). In Module 7 we'll
use *tactics*, which are more convenient for longer proofs.
-/

namespace L06

/-! ## 1. Propositions are types -/

#check 2 + 2 = 4                 -- Prop
#check 2 + 2 = 5                 -- also a Prop! (a false one: it has no proofs)
#check ∀ n : Nat, n + 0 = n      -- Prop
#check Prop                      -- Type

/-! ## 2. `theorem` and `rfl`

`rfl` ("reflexivity") proves `a = a`. Lean will *compute* both sides first,
so `rfl` proves any equation that holds by evaluation.
-/

theorem two_plus_two : 2 + 2 = 4 := rfl

example : 2 + 2 = 4 := rfl           -- `example` = an anonymous theorem
example : [1, 2] ++ [3] = [1, 2, 3] := rfl
-- example : 2 + 2 = 5 := rfl        -- uncomment: Lean rejects it!

def double (n : Nat) : Nat := 2 * n
theorem double_three : double 3 = 6 := rfl

-- `n + 0 = n` holds by computation for ANY n (look at how + is defined),
theorem add_zero' (n : Nat) : n + 0 = n := rfl
-- …but `0 + n = n` does NOT reduce for an unknown n: it needs induction (Module 8).

/-! ## 3. `decide`: let Lean check a decidable statement by brute force -/

example : 10 < 100 := by decide
example : 37 % 5 = 2 := by decide
example : ∀ x, x < 5 → x * x < 30 := by decide   -- a bounded ∀ over Nat is decidable

/-! ## 4. Implication `P → Q` is a function type

A proof of `P → Q` is a function that turns any proof of `P` into a proof of `Q`.
`P Q R : Prop` are arbitrary propositions.
-/

theorem imp_self' (P : Prop) : P → P :=
  fun hp => hp                      -- the identity function!

theorem modus_ponens (P Q : Prop) (hp : P) (hpq : P → Q) : Q :=
  hpq hp                            -- apply the function to the argument

theorem imp_trans (P Q R : Prop) (hpq : P → Q) (hqr : Q → R) : P → R :=
  fun hp => hqr (hpq hp)            -- function composition!

/-! ## 5. And `P ∧ Q` is a pair

* build:  `⟨hp, hq⟩` (or `And.intro hp hq`)
* use:    `h.1 : P`, `h.2 : Q` (or `h.left`, `h.right`)
-/

theorem and_swap (P Q : Prop) (h : P ∧ Q) : Q ∧ P :=
  ⟨h.2, h.1⟩

/-! ## 6. Or `P ∨ Q` is a tagged union (like `Shape` in Module 2)

* build:  `Or.inl hp` or `Or.inr hq`
* use:    pattern matching — handle both cases
-/

theorem or_swap (P Q : Prop) (h : P ∨ Q) : Q ∨ P :=
  match h with
  | Or.inl hp => Or.inr hp
  | Or.inr hq => Or.inl hq

/-! ## 7. Negation: `¬P` means `P → False`

`False` is a proposition with no proofs at all. `¬P` is a function that would
turn a proof of `P` into the impossible. From `False`, anything follows:
`absurd`, `False.elim`.
-/

theorem not_not_intro (P : Prop) (hp : P) : ¬¬P :=
  fun hnp => hnp hp

theorem contradiction_example (P Q : Prop) (hp : P) (hnp : ¬P) : Q :=
  absurd hp hnp

/-! ## 8. For all `∀ x, P x` is a (dependent) function

A proof takes any `x` and returns a proof about that specific `x`.
-/

theorem forall_add_zero : ∀ n : Nat, n + 0 = n :=
  fun n => (rfl : n + 0 = n)

theorem forall_and (h : ∀ n : Nat, n > 0 ∧ n < 10) : ∀ n : Nat, n > 0 :=
  fun n => (h n).1     -- this hypothesis is false, but the logic is still valid!

/-! ## 9. Exists `∃ x, P x` is a pair: a witness and a proof -/

theorem exists_square : ∃ n : Nat, n * n = 49 :=
  ⟨7, rfl⟩

theorem exists_bigger (m : Nat) : ∃ n : Nat, n > m :=
  ⟨m + 1, Nat.lt_succ_self m⟩    -- `Nat.lt_succ_self m : m < m + 1` is a library lemma

-- To find library lemmas: `#check`, hover, or the `exact?` tactic (Module 7).
#check Nat.lt_succ_self
#check Nat.add_comm

/-! ## 10. If and only if `P ↔ Q` is a pair of implications -/

theorem and_comm' (P Q : Prop) : P ∧ Q ↔ Q ∧ P :=
  ⟨fun ⟨hp, hq⟩ => ⟨hq, hp⟩, fun ⟨hq, hp⟩ => ⟨hp, hq⟩⟩

/-! ## Summary table

| Logic        | Program                      | Build                 | Use                  |
|--------------|------------------------------|-----------------------|----------------------|
| `P → Q`      | function                     | `fun hp => …`         | `h hp`               |
| `P ∧ Q`      | pair                         | `⟨hp, hq⟩`            | `h.1`, `h.2`         |
| `P ∨ Q`      | tagged union                 | `Or.inl hp`/`Or.inr hq` | `match h with …`   |
| `¬P`         | function to `False`          | `fun hp => …`         | `hnp hp : False`     |
| `∀ x, P x`   | dependent function           | `fun x => …`          | `h a`                |
| `∃ x, P x`   | (witness, proof) pair        | `⟨a, proof⟩`          | `match h with ⟨x, hx⟩` |
| `P ↔ Q`      | pair of functions            | `⟨f, g⟩`              | `h.1`, `h.2`         |
-/

/-!
---------------------------------------------------------------------------
# EXERCISES — write each proof as a term (no `by`!), except where noted.
Solutions: Solutions/S06_PropositionsAndProofs.lean
---------------------------------------------------------------------------
-/

/-- Exercise 6.1 -/
theorem ex_and_intro (P Q : Prop) (hp : P) (hq : Q) : P ∧ Q := sorry

/-- Exercise 6.2 -/
theorem ex_or_left (P Q : Prop) (hp : P) : P ∨ Q := sorry

/-- Exercise 6.3: chain three implications. -/
theorem ex_imp_chain (P Q R S : Prop) (h1 : P → Q) (h2 : Q → R) (h3 : R → S) : P → S := sorry

/-- Exercise 6.4: contrapositive. -/
theorem ex_contrapositive (P Q : Prop) (hpq : P → Q) : ¬Q → ¬P := sorry

/-- Exercise 6.5: a witness for an existential. -/
theorem ex_exists : ∃ n : Nat, n + n = 10 := sorry

/-- Exercise 6.6: distribute ∧ over ∨. Hint: `match h.2 with …` -/
theorem ex_and_or (P Q R : Prop) (h : P ∧ (Q ∨ R)) : (P ∧ Q) ∨ (P ∧ R) := sorry

/-- Exercise 6.7: currying for proofs! -/
theorem ex_curry (P Q R : Prop) : (P ∧ Q → R) ↔ (P → Q → R) := sorry

/-- Exercise 6.8: using a ∀ hypothesis. -/
theorem ex_forall (f : Nat → Nat) (h : ∀ n, f n = n + 1) : f 4 = 5 := sorry

/-- Exercise 6.9: use `decide`: every number below 20 is even or odd. -/
theorem ex_decide : ∀ n, n < 20 → n % 2 = 0 ∨ n % 2 = 1 := sorry

end L06
