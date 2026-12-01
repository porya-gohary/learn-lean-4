# Lean 4 cheat sheet

## Commands
| Command | What it does |
|---------|--------------|
| `#eval e` | Run `e` and show the result |
| `#check e` | Show the type of `e` |
| `#print foo` | Show the definition of `foo` |
| `def f (x : Nat) : Nat := ...` | Define a function / value |
| `theorem t : P := proof` | Prove a proposition `P` and name it |
| `example : P := proof` | Prove `P` without naming it |
| `namespace N ... end N` | Group names under `N.` |
| `open N` | Use names from `N` without the prefix |
| `variable (α : Type)` | Declare an argument used by following definitions |

## Basic types
`Nat` (0, 1, 2, …) · `Int` · `Float` · `String` · `Char` · `Bool` (`true`/`false`) ·
`List α` (`[1, 2, 3]`) · `Array α` (`#[1, 2, 3]`) · `Option α` (`some x` / `none`) ·
`α × β` (pairs `(a, b)`) · `Unit` (`()`) · `Prop` (propositions)

**Watch out:** `Nat` subtraction stops at 0 (`3 - 5 = 0`), and `Nat` division
rounds down (`7 / 2 = 3`).

## Functions
```lean
def add (x y : Nat) : Nat := x + y      -- named arguments
fun x => x + 1                          -- anonymous function (lambda)
(· + 1)                                 -- same thing, shorter
add 3                                   -- partial application: Nat → Nat
x |> f |> g                             -- pipeline: g (f x)
g ∘ f                                   -- composition
def id' {α : Type} (x : α) : α := x     -- {α} is an implicit argument
```

## Data types
```lean
structure Point where
  x : Float
  y : Float
deriving Repr

inductive Shape where
  | circle (r : Float)
  | rect (w h : Float)
deriving Repr

def Shape.area : Shape → Float
  | .circle r => 3.14 * r * r
  | .rect w h => w * h
```

## Control flow & programs
```lean
if c then a else b
match x with
  | 0 => "zero"
  | n + 1 => s!"successor of {n}"

def main : IO Unit := do
  let mut total := 0
  for i in [1, 2, 3] do
    total := total + i
  IO.println s!"total = {total}"
```

## Logic ↔ programming (propositions as types)
| Logic | Type / value |
|-------|--------------|
| `P → Q` | a function from proofs of `P` to proofs of `Q` |
| `P ∧ Q` | a pair `⟨hp, hq⟩` |
| `P ∨ Q` | `Or.inl hp` or `Or.inr hq` |
| `¬P` | `P → False` |
| `∀ x, P x` | a function `fun x => (proof of P x)` |
| `∃ x, P x` | a pair `⟨witness, proof⟩` |
| `P ↔ Q` | a pair of functions `⟨P → Q, Q → P⟩` |
| `True` | `trivial` |
| `False` | no proof exists |

## Tactics (use inside `by`)
| Goal / situation | Tactic |
|------------------|--------|
| Goal is `P → Q` or `∀ x, …` | `intro h` / `intro x` |
| You have `h : P` and goal is `P` | `exact h` (or `assumption`) |
| You have `h : P → Q` and goal is `Q` | `apply h` (new goal: `P`) |
| Goal is `P ∧ Q` or `P ↔ Q` | `constructor` |
| Goal is `P ∨ Q` | `left` / `right` |
| Goal is `∃ x, P x` | `exists 5` or `refine ⟨5, ?_⟩` |
| Hypothesis `h : P ∧ Q` / `∃ x, P x` | `obtain ⟨hp, hq⟩ := h` |
| Hypothesis `h : P ∨ Q` | `cases h with`, then one case per side: `inl hp =>` and `inr hq =>` |
| Have `h : a = b`, replace `a` by `b` | `rw [h]` (right-to-left: `rw [← h]`) |
| Unfold a definition | `unfold f` or `simp only [f]` |
| Goal is "obviously true by computing" | `rfl`, `decide` |
| Simplify using known lemmas | `simp`, `simp [f, h]`, `simp at h` |
| Linear arithmetic on Nat/Int | `omega` |
| Case split on `if`/`match` in the goal | `split` |
| Prove an intermediate fact | `have h : P := by …` |
| Proof by induction | `induction n with`, then `zero =>` and `succ k ih =>` cases |
| Ask Lean for a lemma | `exact?` |
| Placeholder (come back later) | `sorry` |
| Several goals | `·` bullets, or `<;>` to run a tactic on all |

**Mathlib-only tactics** (Module 10): `ring`, `linarith`, `nlinarith`,
`norm_num`, `positivity`, `field_simp`, `gcongr`, `aesop`.
