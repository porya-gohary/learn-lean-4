/- Solutions — Module 3. -/
namespace S03

inductive Expr where
  | num (n : Int)
  | add (a b : Expr)
  | mul (a b : Expr)
  | neg (a : Expr)
deriving Repr

def sample : Expr := .mul (.add (.num 2) (.num 3)) (.neg (.num 4))

-- 3.1
def sumOfSquares : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) * (n + 1) + sumOfSquares n
#eval sumOfSquares 3

-- 3.2
def myReverse {α : Type} : List α → List α
  | [] => []
  | x :: xs => myReverse xs ++ [x]
#eval myReverse [1, 2, 3]

-- 3.3
def countIf {α : Type} (p : α → Bool) : List α → Nat
  | [] => 0
  | x :: xs => (if p x then 1 else 0) + countIf p xs
#eval countIf (· > 2) [1, 5, 2, 7]

-- 3.4
def maximum? : List Nat → Option Nat
  | [] => none
  | x :: xs =>
    match maximum? xs with
    | none => some x
    | some m => some (max x m)
#eval maximum? [3, 9, 4]
#eval maximum? []

-- 3.5
def isPalindrome (xs : List Nat) : Bool := xs == xs.reverse
#eval isPalindrome [1, 2, 1]
#eval isPalindrome [1, 2]

-- 3.6
def Expr.size : Expr → Nat
  | .num _ => 1
  | .add a b => 1 + a.size + b.size
  | .mul a b => 1 + a.size + b.size
  | .neg a => 1 + a.size
#eval sample.size

-- 3.7
def sumOddSquares (xs : List Nat) : Nat :=
  (xs.filter (· % 2 == 1)).map (fun x => x * x) |>.foldl (· + ·) 0
#eval sumOddSquares [1, 2, 3, 4, 5]

-- 3.8
def myZip {α β : Type} : List α → List β → List (α × β)
  | x :: xs, y :: ys => (x, y) :: myZip xs ys
  | _, _ => []
#eval myZip [1, 2, 3] ["a", "b"]

end S03
