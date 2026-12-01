/-
# Module 11 — Capstone: a verified compiler

We put everything together: data types, recursion, lists, and induction.

THE PROJECT
* A tiny language of arithmetic expressions (`Expr`) with an interpreter (`eval`).
* A tiny *stack machine* (like the JVM, WebAssembly, or an RPN calculator):
  a list of instructions (`Instr`) run by `exec`.
* A **compiler** from expressions to machine instructions (`compile`).
* A **proof** that the compiler is correct: for EVERY expression, running the
  compiled code gives exactly the value the interpreter gives.

      Expr ──── eval ────▶ Nat
        │                   ▲
     compile                │ (top of stack)
        ▼                   │
   List Instr ── exec ──▶ stack

Testing could only check finitely many expressions. The proof covers all of them.
-/

namespace L11

/-! ## 1. The source language -/

inductive Expr where
  | const : Nat → Expr
  | plus : Expr → Expr → Expr
  | times : Expr → Expr → Expr
deriving Repr

def Expr.eval : Expr → Nat
  | const n => n
  | plus a b => a.eval + b.eval
  | times a b => a.eval * b.eval

/-! ## 2. The target machine

The machine has a stack of numbers.
* `push n` puts `n` on top of the stack,
* `add` / `mul` pop the top two numbers and push their sum / product.
-/

inductive Instr where
  | push : Nat → Instr
  | add : Instr
  | mul : Instr
deriving Repr

def exec : List Instr → List Nat → List Nat
  | [], stack => stack
  | .push n :: is, stack => exec is (n :: stack)
  | .add :: is, y :: x :: stack => exec is ((x + y) :: stack)
  | .mul :: is, y :: x :: stack => exec is ((x * y) :: stack)
  | _ :: is, stack => exec is stack            -- stack underflow: skip the instruction

/-! ## 3. The compiler

To compute `a + b`: compute `a` (result on the stack), then `b` (on top of it), then `add`.
-/

def compile : Expr → List Instr
  | .const n => [.push n]
  | .plus a b => compile a ++ compile b ++ [.add]
  | .times a b => compile a ++ compile b ++ [.mul]

/-! ## 4. Try it -/

-- (2 + 3) * 4
def sample : Expr := .times (.plus (.const 2) (.const 3)) (.const 4)

#eval sample.eval                  -- 20
#eval compile sample               -- [push 2, push 3, add, push 4, mul]  (Lean prints full names: L11.Instr.push 2, …)
#eval exec (compile sample) []     -- [20]

/-! ## 5. The correctness proof

A direct induction on `compile e` fails: after compiling `a` in `plus a b`, more
code (`compile b ++ [add]`) follows, and the stack is not empty. So we prove a
STRONGER statement that talks about *any* following code and *any* starting stack.
This "strengthen the induction hypothesis" trick is the heart of most verification proofs.
-/

theorem compile_correct_aux (e : Expr) (rest : List Instr) (s : List Nat) :
    exec (compile e ++ rest) s = exec rest (e.eval :: s) := by
  induction e generalizing rest s with
  | const n =>
    simp [compile, exec, Expr.eval]
  | plus a b iha ihb =>
    simp [compile, List.append_assoc, iha, ihb, exec, Expr.eval]
  | times a b iha ihb =>
    simp [compile, List.append_assoc, iha, ihb, exec, Expr.eval]

/-- **Compiler correctness**: running the compiled code on an empty stack leaves
    exactly the value of the expression. -/
theorem compile_correct (e : Expr) : exec (compile e) [] = [e.eval] := by
  simpa [exec] using compile_correct_aux e [] []

/-
Take a moment: you have just *proven* a compiler correct, for infinitely many programs.
This is the same idea (at a much larger scale) behind verified compilers like CompCert.
-/

/-!
---------------------------------------------------------------------------
# CAPSTONE EXERCISES  (Solutions: Solutions/S11_Capstone.lean)
---------------------------------------------------------------------------

Exercise 11.1 (warm-up): `Expr.size` (given below) counts the constructors of an
  expression. Prove `ex_compile_length`: `(compile e).length ≤ 2 * e.size`.
  Hint: induction on `e`, then `simp [compile, Expr.size]` and `omega`.

Exercise 11.2 (extend the language): copy this file's definitions into a new
  namespace and add a constructor `Expr.minus` (Nat subtraction) and an
  instruction `Instr.sub`. Update `eval`, `exec`, `compile` and fix the proof.
  Careful with the order of the operands on the stack!

Exercise 11.3 (optimizer): write `Expr.simplify : Expr → Expr` that rewrites
  `plus e (const 0)` to `e` and `times e (const 1)` to `e` (only at the top level
  is fine), and prove `(e.simplify).eval = e.eval`.
  Hint: `unfold Expr.simplify; split <;> simp_all [Expr.eval]`.

Exercise 11.4 (challenge, no hints): define `insertionSort : List Nat → List Nat`,
  a predicate `Sorted : List Nat → Prop`, and prove `Sorted (insertionSort xs)`.
-/

def Expr.size : Expr → Nat
  | const _ => 1
  | plus a b => a.size + b.size + 1
  | times a b => a.size + b.size + 1

theorem ex_compile_length (e : Expr) : (compile e).length ≤ 2 * e.size := by
  sorry

end L11
