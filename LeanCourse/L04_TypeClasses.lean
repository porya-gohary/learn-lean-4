/-
# Module 4 — Type classes, namespaces, and overloading

Goals:
* understand how `+` can work on `Nat`, `Float`, `String`… (type classes!)
* make `+`, `toString`, `==` work on your own types (`instance`)
* define your own type classes (`class`)
* write generic functions with *constraints* like `[Add α]`
* organise code with `namespace` and `open`

A type class is like an *interface* (Java/C#), a *trait* (Rust) or a *concept* (C++):
a set of operations a type can implement.
-/

namespace L04

/-! ## 1. Operators are type-class methods -/

#eval 1 + 2            -- Nat addition
#eval 1.5 + 2.5        -- Float addition
#eval (-3 : Int) + 1   -- Int addition
#check @Add.add        -- {α : Type} → [self : Add α] → α → α → α

/-! ## 2. Making your own type support `+` and `toString` -/

structure Vec2 where
  x : Int
  y : Int
deriving Repr, BEq      -- `deriving` writes simple instances for you

instance : Add Vec2 where
  add a b := ⟨a.x + b.x, a.y + b.y⟩

instance : ToString Vec2 where
  toString v := s!"({v.x}, {v.y})"

def u : Vec2 := ⟨1, 2⟩
def v : Vec2 := ⟨3, 4⟩

#eval u + v                        -- uses our Add instance
#eval toString (u + v)             -- "(4, 6)"
#eval s!"u + v = {u + v}"          -- interpolation uses ToString
#eval u == v                       -- false (from `deriving BEq`)

/-! ## 3. Generic functions with constraints

`[Add α]` means "for any type α that has an `Add` instance".
`[OfNat α 0]` means "the literal `0` makes sense in α".
-/

def sumList {α : Type} [Add α] [OfNat α 0] : List α → α
  | [] => 0
  | x :: xs => x + sumList xs

#eval sumList [1, 2, 3]          -- works for Nat
#eval sumList [1.5, 2.5]         -- works for Float

instance : OfNat Vec2 0 where
  ofNat := ⟨0, 0⟩

#eval sumList [u, v, u]          -- …and now for our Vec2 too!

/-! ## 4. Defining your own type class -/

class HasArea (α : Type) where
  area : α → Float
  name : α → String

structure Square where
  side : Float

structure Circle where
  radius : Float

instance : HasArea Square where
  area s := s.side * s.side
  name _ := "square"

instance : HasArea Circle where
  area c := 3.14159 * c.radius * c.radius
  name _ := "circle"

def describe {α : Type} [HasArea α] (shape : α) : String :=
  s!"This {HasArea.name shape} has area {HasArea.area shape}"

#eval describe (Square.mk 2)
#eval describe (Circle.mk 1)

/-! ## 5. Some important built-in classes

| Class       | Gives you                         | Derivable? |
|-------------|-----------------------------------|------------|
| `Repr`      | printing with `#eval`             | yes        |
| `ToString`  | `toString x`, `s!"{x}"`           | no         |
| `BEq`       | `x == y`                          | yes        |
| `DecidableEq` | `x = y` can be decided (and `==`) | yes      |
| `Hashable`  | use as a key in a `HashMap`       | yes        |
| `Ord`       | `compare x y`                     | yes        |
| `Inhabited` | a default value                   | yes        |
| `Add`, `Mul`, `Sub`, `Neg` | `+`, `*`, `-`      | no         |
-/

inductive Priority where
  | low | medium | high
deriving Repr, BEq, Ord, Inhabited

#eval compare Priority.low Priority.high     -- Ordering.lt
#eval (default : Priority)                   -- the first constructor

/-! ## 6. Functor-style mapping with `<$>`

`f <$> container` applies `f` inside a container (List, Option, …).
-/

#eval (· + 1) <$> [1, 2, 3]       -- [2, 3, 4]
#eval (· + 1) <$> some 5          -- some 6
#eval (· + 1) <$> (none : Option Nat)

/-! ## 7. Namespaces and `open` -/

namespace Geometry
  def pi : Float := 3.14159
  def circleArea (r : Float) : Float := pi * r * r
end Geometry

#eval Geometry.circleArea 2

section
open Geometry           -- inside this section we can drop the prefix
#eval circleArea 2
end

/-!
---------------------------------------------------------------------------
# EXERCISES  (Solutions: Solutions/S04_TypeClasses.lean)
---------------------------------------------------------------------------
-/

/-- Exercise 4.1: make `-` work on Vec2. -/
instance : Sub Vec2 where
  sub a b := sorry
-- #eval v - u          -- expected: { x := 2, y := 2 }

/-- Exercise 4.2: make `*` work as *scalar* multiplication `Int * Vec2`.
    `HMul α β γ` is the class for `(a : α) * (b : β) : γ`. -/
instance : HMul Int Vec2 Vec2 where
  hMul k w := sorry
-- #eval (3 : Int) * u  -- expected: { x := 3, y := 6 }

/-- Exercise 4.3: give `Priority` a `ToString` instance ("LOW", "MEDIUM", "HIGH"). -/
instance : ToString Priority where
  toString p := sorry
-- #eval s!"{Priority.high}"   -- expected: "HIGH"

/-- Exercise 4.4: write a generic function returning the largest element of a
    non-empty list given as `first` and `rest`. Use the constraint `[Max α]`. -/
def largest {α : Type} [Max α] (first : α) (rest : List α) : α := sorry
-- #eval largest 3 [7, 2, 9]         -- expected: 9
-- #eval largest 2.5 [1.0, 7.5]      -- expected: 7.500000

/- Exercise 4.5: define a class `Describable` with one method
   `describe : α → String`, and instances for `Bool` and `Vec2`. Then uncomment the tests.
   (Write the class and instances below this comment.) -/

-- #eval Describable.describe true      -- e.g. "yes"
-- #eval Describable.describe u         -- e.g. "a vector pointing to (1, 2)"

end L04
