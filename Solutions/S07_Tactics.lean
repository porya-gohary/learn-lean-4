/- Solutions — Module 7 (tactic proofs). -/
namespace S07

def myMax (a b : Nat) : Nat := if a ≤ b then b else a

-- 7.1
theorem ex_and_to_or (P Q : Prop) : P ∧ Q → P ∨ Q := by
  intro h
  left
  exact h.1

-- 7.2
theorem ex_contra (P Q : Prop) : (P → Q) → (¬Q → ¬P) := by
  intro hpq hnq hp
  exact hnq (hpq hp)

-- 7.3
theorem ex_witness : ∃ x : Nat, x * 3 = 21 := by
  exists 7

-- 7.4
theorem ex_exists_succ (h : ∃ n : Nat, n % 2 = 0) : ∃ m : Nat, m % 2 = 1 := by
  obtain ⟨n, hn⟩ := h
  exists n + 1
  omega

-- 7.5
def triple (n : Nat) : Nat := 3 * n

theorem ex_triple_add (a b : Nat) : triple (a + b) = triple a + triple b := by
  unfold triple
  omega

-- 7.6
theorem ex_rw (a b c : Nat) (h1 : a = 2 * b) (h2 : b = c + 1) : a = 2 * (c + 1) := by
  rw [h1, h2]

-- 7.7
theorem ex_fun (f : Nat → Nat) (h : ∀ n, f n = n + 1) : f (f 0) = 2 := by
  rw [h, h]

-- 7.8
theorem ex_myMax_comm (a b : Nat) : myMax a b = myMax b a := by
  unfold myMax
  split <;> split <;> omega

-- 7.9
theorem ex_and_or (P Q R : Prop) : P ∧ (Q ∨ R) → (P ∧ Q) ∨ (P ∧ R) := by
  intro ⟨hp, hqr⟩
  cases hqr with
  | inl hq => exact Or.inl ⟨hp, hq⟩
  | inr hr => exact Or.inr ⟨hp, hr⟩

end S07
