---
hide:
  - navigation
---

# Learn Lean 4 from Scratch

A complete, self-paced course that takes you from **zero** to
**writing programs and proving them correct** in [Lean 4](https://lean-lang.org/).

Lean is two things at once:

1. **A functional programming language**: you can write real, fast programs.
2. **An interactive theorem prover**: you can state facts about your programs
   (or about mathematics) and have the computer *check* your proofs.

The course follows that order. First you learn to *program* in Lean, then to
*prove* things, then you combine both and prove a small compiler correct.

[Start with the setup](00-setup.md){ .md-button .md-button--primary }
[View the slides](slides.md){ .md-button }
[Lesson 1](lessons/L01_FirstSteps.md){ .md-button }

---

## How to use this course

1. Do the [setup](00-setup.md) once, or use the browser editor at
   <https://live.lean-lang.org/> with nothing installed.
2. Work through the lessons **in order**. Each lesson page is also a `.lean` file
   in the repository: open it in VS Code (or click *Open in the Lean web editor*)
   and work in the file, not just on the page.
    - **Read** the explanations from top to bottom.
    - **Watch the Infoview** panel as you move your cursor: it shows the results of
      `#eval` / `#check` and, later, the proof goals.
    - **Experiment**: change numbers, break things, read the error messages.
    - **Solve the exercises** at the bottom of each file by replacing every `sorry`.
      When a file has no `sorry` warnings and no red errors, you're done.
    - **Check** your answers against the solutions, *after* trying.
3. Keep the [cheat sheet](cheatsheet.md) open in another tab.
4. Look at the [slides](slides.md) before starting a module, and again after finishing it.

---

## Syllabus

| #  | Module | You will learn | Time |
|----|--------|----------------|------|
| 0  | [Setup](00-setup.md) | Install Lean, VS Code, the Infoview, typing Unicode | 1 h |
| 1  | [First steps](lessons/L01_FirstSteps.md) | `#eval`, `#check`, `def`, basic types, functions, lambdas | 2 h |
| 2  | [Data types](lessons/L02_TypesAndStructures.md) | `structure`, `inductive`, pattern matching, `Option`, pairs | 3 h |
| 3  | [Recursion & lists](lessons/L03_RecursionAndLists.md) | Recursion, `List`, `map` / `filter` / `foldl`, polymorphism, termination | 3 h |
| 4  | [Type classes](lessons/L04_TypeClasses.md) | `class`, `instance`, `deriving`, namespaces, operator overloading | 3 h |
| 5  | [Real programs](lessons/L05_ProgramsAndIO.md) | `IO`, `do`-notation, `mut`, loops, `Except`, building an executable | 3 h |
| 6  | [Propositions as types](lessons/L06_PropositionsAndProofs.md) | `Prop`, `theorem`, `rfl`, proofs as programs: `→ ∧ ∨ ¬ ∀ ∃ ↔` | 3 h |
| 7  | [Tactics](lessons/L07_Tactics.md) | `intro`, `exact`, `apply`, `constructor`, `cases`, `rw`, `simp`, `omega` | 4 h |
| 8  | [Induction](lessons/L08_Induction.md) | Proofs by induction on numbers and lists | 4 h |
| 9  | [Dependent types](lessons/L09_DependentTypes.md) | Length-indexed vectors, `Fin`, subtypes, verified functions | 3 h |
| 10 | [Mathlib](lessons/L10_Mathlib.md) | The math library: `ring`, `linarith`, `norm_num`, `exact?` | 3 h |
| 11 | [Capstone](lessons/L11_Capstone.md) | A **verified compiler** from expressions to a stack machine | 4 h |

Total: roughly **35–40 hours**. A comfortable pace is **6 weeks at about 6 hours a week**:

| Week | Modules | Milestone |
|------|---------|-----------|
| 1 | 0, 1, 2 | You can define data types and functions |
| 2 | 3, 4 | You can write generic, recursive code |
| 3 | 5 | You've built and run your own executable |
| 4 | 6, 7 | You can prove simple logic and arithmetic facts |
| 5 | 8, 9 | You can prove things about your own recursive functions |
| 6 | 10, 11 | You've proven a compiler correct |

---

## After the course

| Resource | What it's for |
|----------|---------------|
| [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/) | Going deeper on Modules 1–5 |
| [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/) | Going deeper on Modules 6–9 |
| [Natural Number Game](https://adam.math.hhu.de/#/g/leanprover-community/nng4) | Gamified practice of induction and `rw` |
| [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/) | Formalizing real math with Mathlib |
| [Mathlib docs](https://leanprover-community.github.io/mathlib4_docs/) and [Loogle](https://loogle.lean-lang.org/) | Searching for lemmas and definitions |
| [Lean Zulip chat](https://leanprover.zulipchat.com/) (`#new members`) | Asking questions in a friendly community |

---

## About this course

The lessons, exercises, solutions, setup guide and slides were generated with the
help of AI (Claude, by Anthropic). All Lean code was checked by the Lean
compiler (v4.36.0), and the repository's CI re-checks it on every push. That shows
the code compiles and the proofs are valid, but it doesn't guarantee that every
explanation is perfect. If you spot a mistake or something unclear, please open an
issue or a pull request.

Released under the MIT License.
