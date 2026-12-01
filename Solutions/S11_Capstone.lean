/- Solutions — Module 11 (capstone). -/
namespace S11

inductive Expr where
  | const : Nat → Expr
  | plus : Expr → Expr → Expr
  | times : Expr → Expr → Expr
deriving Repr

def Expr.eval : Expr → Nat
  | const n => n
  | plus a b => a.eval + b.eval
  | times a b => a.eval * b.eval

inductive Instr where
  | push : Nat → Instr
  | add : Instr
  | mul : Instr
deriving Repr

def compile : Expr → List Instr
  | .const n => [.push n]
  | .plus a b => compile a ++ compile b ++ [.add]
  | .times a b => compile a ++ compile b ++ [.mul]

-- 11.1
def Expr.size : Expr → Nat
  | const _ => 1
  | plus a b => a.size + b.size + 1
  | times a b => a.size + b.size + 1

theorem ex_compile_length (e : Expr) : (compile e).length ≤ 2 * e.size := by
  induction e with
  | const n => simp [compile, Expr.size]
  | plus a b iha ihb => simp [compile, Expr.size]; omega
  | times a b iha ihb => simp [compile, Expr.size]; omega

-- 11.2 — the language extended with subtraction
namespace WithMinus

inductive Expr where
  | const : Nat → Expr
  | plus : Expr → Expr → Expr
  | minus : Expr → Expr → Expr
  | times : Expr → Expr → Expr

def Expr.eval : Expr → Nat
  | const n => n
  | plus a b => a.eval + b.eval
  | minus a b => a.eval - b.eval
  | times a b => a.eval * b.eval

inductive Instr where
  | push : Nat → Instr
  | add : Instr
  | sub : Instr
  | mul : Instr

def exec : List Instr → List Nat → List Nat
  | [], stack => stack
  | .push n :: is, stack => exec is (n :: stack)
  | .add :: is, y :: x :: stack => exec is ((x + y) :: stack)
  | .sub :: is, y :: x :: stack => exec is ((x - y) :: stack)   -- x was pushed FIRST
  | .mul :: is, y :: x :: stack => exec is ((x * y) :: stack)
  | _ :: is, stack => exec is stack

def compile : Expr → List Instr
  | .const n => [.push n]
  | .plus a b => compile a ++ compile b ++ [.add]
  | .minus a b => compile a ++ compile b ++ [.sub]
  | .times a b => compile a ++ compile b ++ [.mul]

theorem compile_correct_aux (e : Expr) (rest : List Instr) (s : List Nat) :
    exec (compile e ++ rest) s = exec rest (e.eval :: s) := by
  induction e generalizing rest s with
  | const n => simp [compile, exec, Expr.eval]
  | plus a b iha ihb => simp [compile, List.append_assoc, iha, ihb, exec, Expr.eval]
  | minus a b iha ihb => simp [compile, List.append_assoc, iha, ihb, exec, Expr.eval]
  | times a b iha ihb => simp [compile, List.append_assoc, iha, ihb, exec, Expr.eval]

theorem compile_correct (e : Expr) : exec (compile e) [] = [e.eval] := by
  simpa [exec] using compile_correct_aux e [] []

end WithMinus

-- 11.3 — a tiny optimizer, proven to preserve meaning
def Expr.simplify : Expr → Expr
  | plus e (const 0) => e
  | times e (const 1) => e
  | e => e

theorem simplify_correct (e : Expr) : e.simplify.eval = e.eval := by
  unfold Expr.simplify
  split <;> simp_all [Expr.eval]

-- 11.4 — insertion sort, proven to produce a sorted list
def insert' (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert' x ys

def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => insert' x (insertionSort xs)

inductive Sorted : List Nat → Prop where
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (ys : List Nat) : x ≤ y → Sorted (y :: ys) → Sorted (x :: y :: ys)

theorem insert_sorted (x : Nat) (l : List Nat) (h : Sorted l) : Sorted (insert' x l) := by
  induction h with
  | nil => exact Sorted.single x
  | single y =>
    by_cases hxy : x ≤ y
    · have e : insert' x [y] = [x, y] := by simp [insert', hxy]
      rw [e]
      exact Sorted.cons x y [] hxy (Sorted.single y)
    · have e : insert' x [y] = [y, x] := by simp [insert', hxy]
      rw [e]
      exact Sorted.cons y x [] (by omega) (Sorted.single x)
  | cons y z zs hyz hs ih =>
    -- ih : Sorted (insert' x (z :: zs))
    by_cases hxy : x ≤ y
    · have e : insert' x (y :: z :: zs) = x :: y :: z :: zs := by simp [insert', hxy]
      rw [e]
      exact Sorted.cons x y _ hxy (Sorted.cons y z zs hyz hs)
    · have e : insert' x (y :: z :: zs) = y :: insert' x (z :: zs) := by simp [insert', hxy]
      rw [e]
      by_cases hxz : x ≤ z
      · have e2 : insert' x (z :: zs) = x :: z :: zs := by simp [insert', hxz]
        rw [e2] at ih ⊢
        exact Sorted.cons y x _ (by omega) ih
      · have e2 : insert' x (z :: zs) = z :: insert' x zs := by simp [insert', hxz]
        rw [e2] at ih ⊢
        exact Sorted.cons y z _ hyz ih

theorem insertionSort_sorted (l : List Nat) : Sorted (insertionSort l) := by
  induction l with
  | nil => exact Sorted.nil
  | cons x xs ih => exact insert_sorted x _ ih

#eval insertionSort [5, 2, 9, 1, 5, 6]

end S11
