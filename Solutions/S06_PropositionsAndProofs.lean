/- Solutions — Module 6 (term-mode proofs). -/
namespace S06

-- 6.1
theorem ex_and_intro (P Q : Prop) (hp : P) (hq : Q) : P ∧ Q := ⟨hp, hq⟩

-- 6.2
theorem ex_or_left (P Q : Prop) (hp : P) : P ∨ Q := Or.inl hp

-- 6.3
theorem ex_imp_chain (P Q R S : Prop) (h1 : P → Q) (h2 : Q → R) (h3 : R → S) : P → S :=
  fun hp => h3 (h2 (h1 hp))

-- 6.4
theorem ex_contrapositive (P Q : Prop) (hpq : P → Q) : ¬Q → ¬P :=
  fun hnq hp => hnq (hpq hp)

-- 6.5
theorem ex_exists : ∃ n : Nat, n + n = 10 := ⟨5, rfl⟩

-- 6.6
theorem ex_and_or (P Q R : Prop) (h : P ∧ (Q ∨ R)) : (P ∧ Q) ∨ (P ∧ R) :=
  match h.2 with
  | Or.inl hq => Or.inl ⟨h.1, hq⟩
  | Or.inr hr => Or.inr ⟨h.1, hr⟩

-- 6.7
theorem ex_curry (P Q R : Prop) : (P ∧ Q → R) ↔ (P → Q → R) :=
  ⟨fun h hp hq => h ⟨hp, hq⟩, fun h hpq => h hpq.1 hpq.2⟩

-- 6.8
theorem ex_forall (f : Nat → Nat) (h : ∀ n, f n = n + 1) : f 4 = 5 := h 4

-- 6.9
theorem ex_decide : ∀ n, n < 20 → n % 2 = 0 ∨ n % 2 = 1 := by decide

end S06
