/-
# Module 2 — Your own data types

Goals:
* group data with `structure`
* define alternatives with `inductive` (enumerations and "tagged unions")
* take data apart with pattern matching (`match`)
* handle "maybe missing" values with `Option`
* use pairs `α × β`
-/

namespace L02

/-! ## 1. Structures: records with named fields -/

structure Point where
  x : Float
  y : Float
deriving Repr          -- `Repr` lets `#eval` print values of this type

-- Three ways to build a Point:
def origin : Point := { x := 0.0, y := 0.0 }
def p1 : Point := ⟨3.0, 4.0⟩           -- anonymous constructor (type \< and \>)
def p2 : Point := Point.mk 1.0 2.0     -- the constructor is called `Point.mk`

#eval p1
#eval p1.x                       -- field access
#eval { p1 with y := 10.0 }      -- a copy of p1 with one field changed

-- Functions in the `Point` namespace can be called with dot notation:
def Point.add (p q : Point) : Point := ⟨p.x + q.x, p.y + q.y⟩

def Point.dist (p q : Point) : Float :=
  let dx := p.x - q.x
  let dy := p.y - q.y
  Float.sqrt (dx * dx + dy * dy)

#eval p1.add p2             -- same as `Point.add p1 p2`
#eval origin.dist p1        -- 5.000000

/-! ## 2. Inductive types (1): enumerations -/

inductive Weekday where
  | monday | tuesday | wednesday | thursday | friday | saturday | sunday
deriving Repr, DecidableEq    -- DecidableEq gives us `==` and `=` checking

def Weekday.isWeekend : Weekday → Bool
  | .saturday | .sunday => true
  | _ => false                   -- `_` matches anything else

#eval Weekday.saturday.isWeekend      -- true
#eval Weekday.monday.isWeekend        -- false
#eval Weekday.monday == Weekday.friday

/-! ## 3. Inductive types (2): alternatives carrying data

Each constructor can carry its own fields. (In other languages: enum with data,
sum type, tagged union, variant.)
-/

inductive Shape where
  | circle (radius : Float)
  | rectangle (width height : Float)
  | triangle (a b c : Float)
deriving Repr

def Shape.area : Shape → Float
  | .circle r => 3.14159 * r * r
  | .rectangle w h => w * h
  | .triangle a b c =>
      let s := (a + b + c) / 2          -- Heron's formula
      Float.sqrt (s * (s - a) * (s - b) * (s - c))

#eval (Shape.circle 1).area
#eval (Shape.triangle 3 4 5).area     -- 6.000000
#eval [Shape.circle 1, Shape.rectangle 2 3].map Shape.area

/-
Lean checks that your `match` covers EVERY case. Try deleting the `.triangle`
line above: you get an error "missing cases". This catches lots of bugs.
-/

/-! ## 4. `match` expressions -/

def Weekday.next (d : Weekday) : Weekday :=
  match d with
  | .monday => .tuesday
  | .tuesday => .wednesday
  | .wednesday => .thursday
  | .thursday => .friday
  | .friday => .saturday
  | .saturday => .sunday
  | .sunday => .monday

#eval Weekday.sunday.next

/-! ## 5. Option: a value that may be missing

`Option α` is either `none` or `some x` (with `x : α`). It replaces `null`.
-/

def safeDiv (a b : Nat) : Option Nat :=
  if b == 0 then none else some (a / b)

#eval safeDiv 10 2     -- some 5
#eval safeDiv 10 0     -- none

def showResult (r : Option Nat) : String :=
  match r with
  | some v => s!"result = {v}"
  | none => "division by zero!"

#eval showResult (safeDiv 10 0)

#eval (safeDiv 10 2).getD 0      -- "get with default": 5
#eval (safeDiv 10 0).getD 0      -- 0

/-! ## 6. Pairs (product types) -/

def divMod (a b : Nat) : Nat × Nat := (a / b, a % b)

#eval divMod 17 5          -- (3, 2)
#eval (divMod 17 5).1      -- 3   (first component; also `.fst`)
#eval (divMod 17 5).2      -- 2   (second component; also `.snd`)

def swap (p : Nat × String) : String × Nat := (p.2, p.1)
#eval swap (1, "one")

/-! ## 7. A peek behind the curtain: `Nat` is an inductive type

The natural numbers are defined (in the standard library) almost exactly like this.
-/

inductive MyNat where
  | zero : MyNat
  | succ (n : MyNat) : MyNat      -- "the number after n"
deriving Repr

def MyNat.toNat : MyNat → Nat
  | .zero => 0
  | .succ n => n.toNat + 1

def three : MyNat := .succ (.succ (.succ .zero))
#eval three.toNat     -- 3

/-!
---------------------------------------------------------------------------
# EXERCISES  (Solutions: Solutions/S02_TypesAndStructures.lean)
---------------------------------------------------------------------------
-/

structure Rectangle where
  width : Float
  height : Float
deriving Repr

/-- Exercise 2.1: area and perimeter of a Rectangle. -/
def Rectangle.area (r : Rectangle) : Float := sorry
def Rectangle.perimeter (r : Rectangle) : Float := sorry
-- #eval (Rectangle.mk 3 4).area        -- expected: 12.000000
-- #eval (Rectangle.mk 3 4).perimeter   -- expected: 14.000000

/-- Exercise 2.2: scale a point by a factor (multiply both coordinates). -/
def Point.scale (k : Float) (p : Point) : Point := sorry
-- #eval p1.scale 2       -- expected: { x := 6.000000, y := 8.000000 }

/-- Exercise 2.3: a traffic light. Fill in `next` (red → green → yellow → red). -/
inductive Light where
  | red | yellow | green
deriving Repr, DecidableEq

def Light.next : Light → Light := sorry
-- #eval Light.red.next.next    -- expected: L02.Light.yellow

/-- Exercise 2.4: the first element of a list, if there is one.
    Hint: a list is either `[]` or `x :: rest`. -/
def safeHead (xs : List Nat) : Option Nat := sorry
-- #eval safeHead [5, 6, 7]   -- expected: some 5
-- #eval safeHead []          -- expected: none

/-- Exercise 2.5: add two optional numbers; the result is `none` if either is missing. -/
def addOptions (a b : Option Nat) : Option Nat := sorry
-- #eval addOptions (some 2) (some 3)   -- expected: some 5
-- #eval addOptions (some 2) none       -- expected: none

/-- Exercise 2.6: count the corners of each shape (a circle has 0). -/
def Shape.corners : Shape → Nat := sorry
-- #eval (Shape.rectangle 1 2).corners  -- expected: 4

/-- Exercise 2.7: convert a Nat back into a MyNat. -/
def MyNat.ofNat : Nat → MyNat := sorry
-- #eval (MyNat.ofNat 5).toNat   -- expected: 5

end L02
