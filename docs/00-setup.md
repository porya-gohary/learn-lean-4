# Module 0 — Setting up Lean 4

Goal: by the end of this page you can open a `.lean` file in VS Code, see the
**Infoview** panel, and get results from `#eval`.

Time: about 30–60 minutes (most of it is downloads).

> In a hurry? Skip to [Option B](#option-b-no-install-use-the-web-editor) and use the
> browser editor — no installation needed.

---

## Option A (recommended): VS Code + the Lean 4 extension

### Step 1 — Get the course
On the repository's GitHub page, click the green **Code** button. Then either
copy the URL and run `git clone` with it in a terminal, or choose
**Download ZIP** and unzip it.

### Step 2 — VS Code
Install VS Code from <https://code.visualstudio.com/> if you don't have it.

### Step 3 — Install the Lean 4 extension
1. Open VS Code.
2. Open the Extensions view (`Ctrl+Shift+X`, or `Cmd+Shift+X` on macOS).
3. Search for **"Lean 4"** and install the extension published by
   **leanprover** (id `leanprover.lean4`).

### Step 4 — Install `elan` (the Lean version manager)
`elan` installs and updates Lean itself, plus `lake`, Lean's build tool
(think *rustup + cargo* for Rust, or *pyenv + pip* for Python).

**Easiest:** after installing the extension, VS Code shows a *Lean 4 Setup* guide
(you can also open it with `Ctrl+Shift+P` → **"Lean 4: Docs: Show Setup Guide"**).
Follow its "Install Lean" button.

**Manual alternative** — the official install scripts from the
[`leanprover/elan`](https://github.com/leanprover/elan) repository:

*Windows (PowerShell):*

```powershell
curl.exe -O --location https://raw.githubusercontent.com/leanprover/elan/master/elan-init.ps1
powershell -ExecutionPolicy Bypass -f elan-init.ps1
del elan-init.ps1
```

*macOS / Linux:*

```bash
curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh
```

Accept the defaults, then **close and reopen** your terminal and VS Code so the new
`PATH` is picked up.

### Step 5 — Check the install
In a new terminal:

```bash
elan --version
lean --version
lake --version
```

All three should print a version number.

### Step 6 — Open the course
From inside the course folder:

```bash
code .
```

(or use *File → Open Folder…* in VS Code).

The first time, Lean downloads the toolchain named in `lean-toolchain`
(a few hundred MB). Wait for it to finish.

Now open `LeanCourse/L01_FirstSteps.lean`. You should see:

- A panel on the right called **Lean Infoview**. If it is hidden, press
  `Ctrl+Shift+Enter` (or click the `∀` icon at the top right of the editor).
- Blue underlines under each `#eval` line. Put your cursor on one, and its
  result appears in the Infoview.
- Yellow underlines under `sorry` — those are the exercises waiting for you.

If you see a message like "Imports are out of date", click **Restart File**.

### Step 7 — Build everything once (optional)
In VS Code's terminal (`` Ctrl+` ``):

```bash
lake build
```

You'll see `declaration uses 'sorry'` warnings (the unsolved exercises) and lots of
`info:` lines (the results of the `#eval` commands). Both are expected.
There should be no errors.

---

## Option B: no install, use the web editor
Go to <https://live.lean-lang.org/>. Paste the contents of a lesson file and work
there. Every lesson in this course is self-contained, so this works for
Modules 1–9 and 11. The web editor also has Mathlib, so Module 10 works there too.

---

## Typing Unicode symbols
Lean uses mathematical symbols. In VS Code (and the web editor) you type a
backslash and a short name, then space or Tab:

| You type | You get | Meaning |
|----------|---------|---------|
| `\to` or `\r` | `→` | function type / implication |
| `\l` | `←` | rewrite right-to-left, `do` bind |
| `\and` | `∧` | and |
| `\or` | `∨` | or |
| `\not` or `\neg` | `¬` | not |
| `\iff` | `↔` | if and only if |
| `\forall` or `\all` | `∀` | for all |
| `\exists` or `\ex` | `∃` | there exists |
| `\ne` | `≠` | not equal |
| `\le` / `\ge` | `≤` / `≥` | less/greater or equal |
| `\N` / `\Z` / `\R` | `ℕ` / `ℤ` / `ℝ` | Nat / Int / Real (these need Mathlib, Module 10) |
| `\a` `\b` `\g` | `α` `β` `γ` | type variables |
| `\<` and `\>` | `⟨` `⟩` | anonymous constructor |
| `\.` | `·` | placeholder in `(· + 1)`, tactic bullet |
| `\o` or `\comp` | `∘` | function composition |
| `\x` or `\times` | `×` | product type (pairs) |
| `\in` | `∈` | membership |

Hover over any symbol in a file to see how to type it.

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `lean` / `lake` not found | Close and reopen the terminal and VS Code after installing elan. Check that `~/.elan/bin` (Windows: `%USERPROFILE%\.elan\bin`) is on your `PATH`. |
| Infoview stays empty / "Waiting for Lean server" | `Ctrl+Shift+P` → **Lean 4: Restart Server**. The first start can take a minute. |
| Everything is red after editing an import | Click **Restart File** in the Infoview. |
| Corporate proxy blocks downloads | Set `HTTPS_PROXY` for the terminal, or use the web editor (Option B). |
