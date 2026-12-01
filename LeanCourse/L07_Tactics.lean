/-
# Module 7 — Tactics: proving interactively

Writing proofs as terms (Module 6) gets hard for long proofs. Instead, after
`by` you give a sequence of **tactics**: commands that transform the current
**goal** step by step until nothing is left.

THE MOST IMPORTANT HABIT: put your cursor at the end of each tactic line and
watch the Infoview. It shows
  * the hypotheses you have (above the `⊢`), and
  * the goal you still need to prove (after the `⊢`).
"No goals" means the proof is complete.
-/

namespace L07

/-! ## 1. `intro`, `exact`, `apply` -/

example (P Q R : Prop) (hpq : P → Q) (hqr : Q → R) : P → R := by
  intro hp          -- goal was `P → R`; now we have `hp : P`, goal `R`
  apply hqr         -- to get R it suffices to get Q (hqr : Q → R); goal: `Q`
  apply hpq         -- goal: `P`
  exact hp          -- done!

/-! ## 2. `constructor` and `obtain` for ∧ and ↔ -/

theorem and_swap (P Q : Prop) : P ∧ Q → Q ∧ P := by
  intro h
  obtain ⟨hp, hq⟩ := h      -- split the hypothesis into its two parts
  constructor               -- split the goal `Q ∧ P` into two goals
  · exact hq                -- `·` (type \.) focuses on the first goal
  · exact hp

theorem and_comm' (P Q : Prop) : P ∧ Q ↔ Q ∧ P := by
  constructor
  · exact and_swap P Q      -- reuse a theorem!
  · exact and_swap Q P

/-! ## 3. `left`, `right`, `cases` for ∨ -/

theorem or_swap (P Q : Prop) : P ∨ Q → Q ∨ P := by
  intro h
  cases h with
  | inl hp =>
    right
    exact hp
  | inr hq =>
    left
    exact hq

/-! ## 4. `exists` and `obtain` for ∃ -/

example : ∃ n : Nat, n + 3 = 10 := by
  exists 7                  -- provide the witness; Lean checks `7 + 3 = 10`

example (h : ∃ n : Nat, n > 5) : ∃ m : Nat, m > 3 := by
  obtain ⟨n, hn⟩ := h       -- unpack: some `n` with `hn : n > 5`
  exact ⟨n, by omega⟩

/-! ## 5. `rw`: rewriting with equations

If `h : a = b`, then `rw [h]` replaces every `a` in the goal by `b`.
`rw [← h]` goes the other way. `rw` tries `rfl` automatically at the end.
-/

example (a b c : Nat) (h1 : a = b) (h2 : b = c) : a = c := by
  rw [h1, h2]

example (a b : Nat) (h : a = b) : b + 1 = a + 1 := by
  rw [h]

-- Rewriting with library lemmas:
example (a b c : Nat) : a + b + c = c + (b + a) := by
  rw [Nat.add_comm a b, Nat.add_comm (b + a) c]

/-! ## 6. `unfold`, `simp`: computing and simplifying -/

def double (n : Nat) : Nat := n + n

theorem double_add (a b : Nat) : double (a + b) = double a + double b := by
  unfold double             -- replace `double` by its definition
  omega                     -- linear arithmetic finishes it

example (xs : List Nat) : (xs ++ []).length = xs.length := by
  simp                      -- simp knows hundreds of simplification lemmas

example (f : Nat → Nat) (h : ∀ x, f x = 2 * x) : f 3 + f 4 = 14 := by
  simp [h]                  -- give simp extra facts to use

/-! ## 7. The arithmetic workhorses: `omega` and `decide`

* `omega` proves linear arithmetic facts over `Nat` and `Int`
  (+, -, *, /, % by constants, <, ≤, =, ∧, ∨, ¬, using the hypotheses).
* `decide` evaluates a decidable statement with no free variables.
-/

example (x y : Nat) (h : x < y) : x + 1 ≤ y := by omega
example (n : Nat) : 2 * n + 3 > n := by omega
example (a b : Int) (h1 : a + b = 10) (h2 : a - b = 2) : a = 6 := by omega
example (n : Nat) : n % 2 = 0 ∨ n % 2 = 1 := by omega
example : 289 % 17 = 0 := by decide

/-! ## 8. `have`, `show`, `calc`: structuring longer proofs -/

example (a b c : Nat) (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c + 1 := by
  have h3 : a ≤ c := Nat.le_trans h1 h2     -- prove an intermediate fact
  omega

example (a b c d : Nat) (h1 : a = b) (h2 : b = c + 1) (h3 : c + 1 = d) : a = d := by
  calc a = b     := h1
    _ = c + 1    := h2
    _ = d        := h3

/-! ## 9. `split`: case analysis on `if` -/

def myMax (a b : Nat) : Nat := if a ≤ b then b else a

theorem le_myMax (a b : Nat) : a ≤ myMax a b := by
  unfold myMax
  split          -- two goals: one for `a ≤ b`, one for `¬ a ≤ b`
  · omega
  · omega

-- `<;>` runs the next tactic on ALL goals produced by the previous one:
theorem le_myMax' (a b : Nat) : b ≤ myMax a b := by
  unfold myMax
  split <;> omega

/-! ## 10. Getting help from Lean

* `exact?`  searches the library for a lemma that closes the goal.
* `simp?`   tells you which lemmas `simp` used.
* `sorry`   lets you skip a goal and come back later.

Try it: put your cursor after `exact?` below and read the suggestion in the Infoview,
then replace `exact?` by that suggestion.
-/

example (a b : Nat) : a * b = b * a := by
  exact?

/-! ## Tactic cheat sheet — see docs/cheatsheet.md for the full table

| Goal looks like… | Try                         |
|------------------|-----------------------------|
| `P → Q`, `∀ x, …`| `intro`                     |
| `P ∧ Q`, `P ↔ Q` | `constructor`               |
| `P ∨ Q`          | `left` / `right`            |
| `∃ x, P x`       | `exists a`                  |
| `a = b`          | `rfl`, `rw`, `simp`, `omega`|
| numbers          | `omega`, `decide`           |
| have `h : P ∧ Q`/`∃` | `obtain ⟨…⟩ := h`       |
| have `h : P ∨ Q` | `cases h`                   |
-/

/-!
---------------------------------------------------------------------------
# EXERCISES — use tactics (`by …`). Solutions: Solutions/S07_Tactics.lean
---------------------------------------------------------------------------
-/

/-- Exercise 7.1 -/
theorem ex_and_to_or (P Q : Prop) : P ∧ Q → P ∨ Q := by
  sorry

/-- Exercise 7.2 -/
theorem ex_contra (P Q : Prop) : (P → Q) → (¬Q → ¬P) := by
  sorry

/-- Exercise 7.3 -/
theorem ex_witness : ∃ x : Nat, x * 3 = 21 := by
  sorry

/-- Exercise 7.4: use `obtain`, then `exists`, then `omega` for what is left. -/
theorem ex_exists_succ (h : ∃ n : Nat, n % 2 = 0) : ∃ m : Nat, m % 2 = 1 := by
  sorry

/-- Exercise 7.5: use `unfold` and `omega`. -/
def triple (n : Nat) : Nat := 3 * n

theorem ex_triple_add (a b : Nat) : triple (a + b) = triple a + triple b := by
  sorry

/-- Exercise 7.6: use `rw` with the hypotheses. -/
theorem ex_rw (a b c : Nat) (h1 : a = 2 * b) (h2 : b = c + 1) : a = 2 * (c + 1) := by
  sorry

/-- Exercise 7.7: use `simp [h]` or `rw [h, h]`. -/
theorem ex_fun (f : Nat → Nat) (h : ∀ n, f n = n + 1) : f (f 0) = 2 := by
  sorry

/-- Exercise 7.8: `myMax` is commutative. Hint: `unfold`, `split`, and `omega`
    — you may need `split` twice (`split <;> split <;> omega`). -/
theorem ex_myMax_comm (a b : Nat) : myMax a b = myMax b a := by
  sorry

/-- Exercise 7.9: distributivity, with tactics this time. -/
theorem ex_and_or (P Q R : Prop) : P ∧ (Q ∨ R) → (P ∧ Q) ∨ (P ∧ R) := by
  sorry

end L07
