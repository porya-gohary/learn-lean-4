/- Solutions — Module 4. -/
namespace S04

structure Vec2 where
  x : Int
  y : Int
deriving Repr, BEq

instance : ToString Vec2 where
  toString v := s!"({v.x}, {v.y})"

def u : Vec2 := ⟨1, 2⟩
def v : Vec2 := ⟨3, 4⟩

inductive Priority where
  | low | medium | high
deriving Repr, BEq, Ord, Inhabited

-- 4.1
instance : Sub Vec2 where
  sub a b := ⟨a.x - b.x, a.y - b.y⟩
#eval v - u

-- 4.2
instance : HMul Int Vec2 Vec2 where
  hMul k w := ⟨k * w.x, k * w.y⟩
#eval (3 : Int) * u

-- 4.3
instance : ToString Priority where
  toString p :=
    match p with
    | .low => "LOW"
    | .medium => "MEDIUM"
    | .high => "HIGH"
#eval s!"{Priority.high}"

-- 4.4
def largest {α : Type} [Max α] (first : α) (rest : List α) : α :=
  rest.foldl max first
#eval largest 3 [7, 2, 9]
#eval largest 2.5 [1.0, 7.5]

-- 4.5
class Describable (α : Type) where
  describe : α → String

instance : Describable Bool where
  describe b := if b then "yes" else "no"

instance : Describable Vec2 where
  describe w := s!"a vector pointing to {w}"

#eval Describable.describe true
#eval Describable.describe u

end S04
