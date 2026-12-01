# Learn Lean 4 from Scratch  [a step-by-step course]

This repository is a complete, self-paced course that takes you from **zero** to
**writing programs and proving them correct** in Lean 4.

Lean is two things at once:

1. **A functional programming language** — you can write real, fast programs.
2. **An interactive theorem prover** — you can state facts about your programs
   (or about mathematics) and have the computer *check* your proofs.

The course follows that order: first you learn to *program* in Lean, then you
learn to *prove* things, then you combine both.

The course is also published as a **website** (lessons as web pages, solutions,
slides and search). See [The website](#the-website) below.

---

## How to use this course

1. Do the setup once: [docs/00-setup.md](docs/00-setup.md) (Windows, macOS and Linux).
2. Clone this repository and open its folder in VS Code.
3. Work through the modules **in order**. Each module is one lesson file in
   [LeanCourse/](LeanCourse/) (Module 10 is in [Mathlib_Track/](Mathlib_Track/)). For each one:
   - **Read** the comments from top to bottom.
   - **Watch the Infoview** panel on the right as you move your cursor: it shows
     the results of `#eval`/`#check` and, later, the proof goals.
   - **Experiment**: change numbers, break things, read the error messages.
   - **Exercises** are at the bottom of each file, marked `sorry`.
     Replace every `sorry` with your own code or proof.
     When a file has no more `sorry` warnings and no red errors, you're done.
   - **Check** your answers against [Solutions/](Solutions/) — *after* trying!
4. Keep [docs/cheatsheet.md](docs/cheatsheet.md) open in a side tab.
5. The [slide deck](#the-website) gives the big picture of every module — look at
   it before starting a module, and again after finishing it.

> No install yet? Every lesson file is self-contained: you can paste it into the
> browser editor at <https://live.lean-lang.org/> and work there.

---

## The website

The repository contains a small [MkDocs](https://www.mkdocs.org/) website
(Material theme): every lesson as a readable web page with highlighted code and an
*Open in the Lean web editor* button, the solutions, the setup guide, the cheat
sheet, search, and the slide deck.

- **The slides** are a single self-contained page,
  [`docs/deck/index.html`](docs/deck/index.html). Download it and open it in any
  browser (arrow keys / swipe to navigate, `F` for full screen, `N` for notes).
- **Publishing (repository owner, once):** *Settings → Pages → Build and deployment →
  Source: **GitHub Actions***. The [Website workflow](.github/workflows/docs.yml)
  then builds and publishes the site on every push to `main`. The address is shown
  under *Settings → Pages* and in the workflow run.
- **Previewing locally:**

  ```bash
  pip install -r requirements-docs.txt
  python scripts/gen_site.py
  mkdocs serve
  ```

  then open <http://127.0.0.1:8000/>. The lesson pages are generated from the
  `.lean` files by [`scripts/gen_site.py`](scripts/gen_site.py), so the `.lean`
  files stay the single source of truth.

---

## Syllabus

| #  | Module | File | You will learn | Time |
|----|--------|------|----------------|------|
| 0  | Setup | [docs/00-setup.md](docs/00-setup.md) | Install Lean, VS Code, the Infoview, typing Unicode | 1 h |
| 1  | First steps | [L01_FirstSteps.lean](LeanCourse/L01_FirstSteps.lean) | `#eval`, `#check`, `def`, basic types, functions, lambdas | 2 h |
| 2  | Data types | [L02_TypesAndStructures.lean](LeanCourse/L02_TypesAndStructures.lean) | `structure`, `inductive`, pattern matching, `Option`, pairs | 3 h |
| 3  | Recursion & lists | [L03_RecursionAndLists.lean](LeanCourse/L03_RecursionAndLists.lean) | Recursion, `List`, `map`/`filter`/`foldl`, polymorphism, termination | 3 h |
| 4  | Type classes | [L04_TypeClasses.lean](LeanCourse/L04_TypeClasses.lean) | `class`, `instance`, `deriving`, namespaces, operator overloading | 3 h |
| 5  | Real programs | [L05_ProgramsAndIO.lean](LeanCourse/L05_ProgramsAndIO.lean) + [Main.lean](Main.lean) | `IO`, `do`-notation, `mut`, loops, `Except`, building an executable | 3 h |
| 6  | Propositions as types | [L06_PropositionsAndProofs.lean](LeanCourse/L06_PropositionsAndProofs.lean) | `Prop`, `theorem`, `rfl`, proofs as programs: `→ ∧ ∨ ¬ ∀ ∃ ↔` | 3 h |
| 7  | Tactics | [L07_Tactics.lean](LeanCourse/L07_Tactics.lean) | `by`, `intro`, `exact`, `apply`, `constructor`, `cases`, `rw`, `simp`, `omega` | 4 h |
| 8  | Induction | [L08_Induction.lean](LeanCourse/L08_Induction.lean) | Proofs by induction on numbers and lists | 4 h |
| 9  | Dependent types | [L09_DependentTypes.lean](LeanCourse/L09_DependentTypes.lean) | Length-indexed vectors, `Fin`, subtypes, verified functions | 3 h |
| 10 | Mathlib | [Mathlib_Track/L10_Mathlib.lean](Mathlib_Track/L10_Mathlib.lean) (needs Mathlib: use the web editor or a separate project, see the file header) | Using the math library: `ring`, `linarith`, `norm_num`, `exact?` | 3 h |
| 11 | Capstone | [L11_Capstone.lean](LeanCourse/L11_Capstone.lean) | A **verified compiler** from expressions to a stack machine | 4 h |

Total: roughly **35–40 hours**. A comfortable pace is **6 weeks at ~6 h/week**:

| Week | Modules | Milestone |
|------|---------|-----------|
| 1 | 0, 1, 2 | You can define data types and functions |
| 2 | 3, 4 | You can write generic, recursive code |
| 3 | 5 | You've built and run your own executable (`lake exe guess`) |
| 4 | 6, 7 | You can prove simple logic and arithmetic facts |
| 5 | 8, 9 | You can prove things about your own recursive functions |
| 6 | 10, 11 | You've proven a compiler correct |

---

## Project layout

```
.
├── README.md                 ← you are here
├── docs/                     ← website sources (MkDocs)
│   ├── 00-setup.md           ← install guide (Windows / macOS / Linux)
│   ├── cheatsheet.md         ← syntax + tactics quick reference
│   ├── deck/index.html       ← the slide deck (open in a browser)
│   └── index.md, slides.md   ← website home and slides pages
├── LeanCourse/               ← the lessons (L01–L09, L11)
├── Solutions/                ← solutions to every exercise
├── Mathlib_Track/            ← Module 10 + its solutions (needs Mathlib)
├── Main.lean                 ← a small game you build in Module 5
├── lakefile.toml             ← Lake (Lean's build tool) project file
├── lake-manifest.json        ← Lake's dependency lock file (no dependencies)
├── lean-toolchain            ← the Lean version (pinned: v4.36.0)
├── mkdocs.yml, scripts/      ← website configuration and page generator
├── requirements-docs.txt     ← Python packages for the website
├── .github/workflows/        ← CI: compile check + website publishing
└── LICENSE                   ← MIT
```

Useful commands (run in a terminal inside this folder):

```bash
lake build
```

```bash
lake exe guess
```

`lake build` checks every lesson and solution file. You'll see `sorry`
warnings for exercises you haven't solved yet, and `info:` lines with the results
of the `#eval` commands. Both are expected; there should be no errors.
`lake exe guess` runs the number-guessing game from Module 5.

---

## After the course — where to go next

| Resource | What it's for |
|----------|---------------|
| [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/) | The book that goes deeper on Modules 1–5 |
| [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/) | The book that goes deeper on Modules 6–9 |
| [Natural Number Game](https://adam.math.hhu.de/#/g/leanprover-community/nng4) | A fun, gamified way to practise induction and `rw` |
| [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/) | Formalizing real math with Mathlib (after Module 10) |
| [Mathlib docs](https://leanprover-community.github.io/mathlib4_docs/) and [Loogle](https://loogle.lean-lang.org/) | Searching for lemmas and definitions |
| [Lean Zulip chat](https://leanprover.zulipchat.com/) (`#new members`) | Asking questions — the community is very friendly to beginners |
| [Lean web editor](https://live.lean-lang.org/) | Try code without installing anything |

---

## About this course

The lessons, exercises, solutions, setup guide and slides were generated with the
help of AI (Claude, by Anthropic). All Lean code was checked by the Lean
compiler (v4.36.0), and the Build workflow re-checks it on every push. That shows the
code compiles and the proofs are valid, but it doesn't guarantee that every
explanation is perfect. If you spot a mistake or something unclear, please open
an issue or a pull request.

---

## License

This course is released under the [MIT License](LICENSE): you are free to use, copy,
adapt and share it, as long as the copyright notice is kept.
