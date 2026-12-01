/-
# Module 3 — Recursion and lists

Goals:
* write recursive functions on numbers and lists (Lean has no `while`-loops in pure code)
* use the classic list functions `map`, `filter`, `foldl`
* write *polymorphic* functions that work for any element type
* understand why Lean insists that recursion terminates
-/

namespace L03

/-! ## 1. Recursion on natural numbers

A `Nat` is either `0` or `n + 1`. So we match on those two shapes.
-/

def factorial : Nat → Nat
  | 0 => 1
  | n + 1 => (n + 1) * factorial n

#eval factorial 5      -- 120
#eval factorial 30     -- big, but fine

def fib : Nat → Nat
  | 0 => 0
  | 1 => 1
  | n + 2 => fib n + fib (n + 1)

#eval (List.range 12).map fib

/-! ## 2. Lists

A `List α` is either `[]` (empty) or `x :: xs` (an element `x` in front of a list `xs`).
`[1, 2, 3]` is just nicer syntax for `1 :: 2 :: 3 :: []`.
-/

#eval [1, 2, 3]
#eval 0 :: [1, 2, 3]
#eval [1, 2] ++ [3, 4]
#eval [1, 2, 3].length
#eval [1, 2, 3].reverse
#eval [1, 2, 3].head?          -- some 1
#eval ([] : List Nat).head?    -- none
#eval List.range 5             -- [0, 1, 2, 3, 4]
#eval [3, 1, 2].contains 2

/-! ## 3. Recursion on lists -/

def sum : List Nat → Nat
  | [] => 0
  | x :: xs => x + sum xs

#eval sum [1, 2, 3, 4]     -- 10

/-! ## 4. Polymorphism: one function, any element type

`{α : Type}` declares a *type parameter*. The curly braces make it *implicit*:
Lean figures out `α` from the list you pass in.
-/

def length {α : Type} : List α → Nat
  | [] => 0
  | _ :: xs => 1 + length xs

#eval length [1, 2, 3]
#eval length ["a", "b"]
#check @length            -- {α : Type} → List α → Nat

/-! ## 5. Higher-order list functions -/

#eval [1, 2, 3, 4].map (· * 10)                    -- [10, 20, 30, 40]
#eval [1, 2, 3, 4, 5, 6].filter (· % 2 == 0)       -- [2, 4, 6]
#eval [1, 2, 3, 4].foldl (· + ·) 0                 -- 10
#eval ["a", "b", "c"].foldl (· ++ ·) ""            -- "abc"
#eval ((List.range 10).map (fun n => n * n)).filter (· > 20)
#eval (List.range 10 |>.map (· * 2) |>.filter (· > 10))  -- `|>.` chains methods

-- Writing them ourselves shows there is no magic:
def myMap {α β : Type} (f : α → β) : List α → List β
  | [] => []
  | x :: xs => f x :: myMap f xs

def myFilter {α : Type} (p : α → Bool) : List α → List α
  | [] => []
  | x :: xs => if p x then x :: myFilter p xs else myFilter p xs

def myFoldl {α β : Type} (f : β → α → β) (acc : β) : List α → β
  | [] => acc
  | x :: xs => myFoldl f (f acc x) xs

#eval myMap (· + 1) [1, 2, 3]
#eval myFilter (· > 1) [1, 2, 3]
#eval myFoldl (· + ·) 0 [1, 2, 3]

/-! ## 6. A tree: recursive data, recursive functions

An arithmetic expression is a number, a sum or product of two expressions, or
the negation of an expression.
-/

inductive Expr where
  | num (n : Int)
  | add (a b : Expr)
  | mul (a b : Expr)
  | neg (a : Expr)
deriving Repr

def Expr.eval : Expr → Int
  | .num n => n
  | .add a b => a.eval + b.eval
  | .mul a b => a.eval * b.eval
  | .neg a => - a.eval

-- (2 + 3) * -(4)
def sample : Expr := .mul (.add (.num 2) (.num 3)) (.neg (.num 4))
#eval sample.eval        -- -20

def Expr.toString : Expr → String
  | .num n => s!"{n}"
  | .add a b => s!"({a.toString} + {b.toString})"
  | .mul a b => s!"({a.toString} * {b.toString})"
  | .neg a => s!"-{a.toString}"

#eval sample.toString

/-! ## 7. Termination

Lean only accepts functions that are guaranteed to finish (otherwise you could
"prove" anything with an infinite loop). For the functions above, Lean sees
that each recursive call is on a *smaller piece* of the input (`n` from `n + 1`,
`xs` from `x :: xs`): this is *structural recursion*.

When the argument shrinks in a less obvious way, tell Lean *what* decreases
(`termination_by`) and, if needed, *why* (`decreasing_by`):
-/

def digits (n : Nat) : List Nat :=
  if _h : n < 10 then [n]
  else digits (n / 10) ++ [n % 10]
termination_by n
decreasing_by omega     -- proves `n / 10 < n` using the hypothesis `_h : ¬ n < 10`
-- (`_h` starts with `_` because only the termination proof uses it.)

#eval digits 2024       -- [2, 0, 2, 4]

/-
Try it: delete the two last lines of `digits`. Lean can often figure it out on
its own. Now change `n / 10` to `n + 1` — Lean refuses, because that would loop
forever.
-/

/-!
---------------------------------------------------------------------------
# EXERCISES  (Solutions: Solutions/S03_RecursionAndLists.lean)
---------------------------------------------------------------------------
-/

/-- Exercise 3.1: 0² + 1² + … + n². -/
def sumOfSquares : Nat → Nat := sorry
-- #eval sumOfSquares 3        -- expected: 14

/-- Exercise 3.2: reverse a list (don't use `List.reverse`!).
    Hint: the reverse of `x :: xs` is the reverse of `xs`, followed by `[x]`. -/
def myReverse {α : Type} : List α → List α := sorry
-- #eval myReverse [1, 2, 3]   -- expected: [3, 2, 1]

/-- Exercise 3.3: how many elements satisfy `p`? -/
def countIf {α : Type} (p : α → Bool) : List α → Nat := sorry
-- #eval countIf (· > 2) [1, 5, 2, 7]   -- expected: 2

/-- Exercise 3.4: the largest element, or `none` for an empty list. -/
def maximum? : List Nat → Option Nat := sorry
-- #eval maximum? [3, 9, 4]    -- expected: some 9
-- #eval maximum? []           -- expected: none

/-- Exercise 3.5: is the list the same forwards and backwards? -/
def isPalindrome (xs : List Nat) : Bool := sorry
-- #eval isPalindrome [1, 2, 1]   -- expected: true
-- #eval isPalindrome [1, 2]      -- expected: false

/-- Exercise 3.6: count the nodes of an expression tree (every constructor counts 1). -/
def Expr.size : Expr → Nat := sorry
-- #eval sample.size           -- expected: 6

/-- Exercise 3.7: using `map`, `filter` and `foldl` (no recursion!), compute
    the sum of the squares of the odd numbers in the list. -/
def sumOddSquares (xs : List Nat) : Nat := sorry
-- #eval sumOddSquares [1, 2, 3, 4, 5]   -- expected: 35

/-- Exercise 3.8: `zip` two lists into a list of pairs (stop at the shorter one). -/
def myZip {α β : Type} : List α → List β → List (α × β) := sorry
-- #eval myZip [1, 2, 3] ["a", "b"]   -- expected: [(1, "a"), (2, "b")]

end L03
