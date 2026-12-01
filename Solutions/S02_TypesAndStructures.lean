/- Solutions — Module 2. -/
namespace S02

structure Point where
  x : Float
  y : Float
deriving Repr

inductive Shape where
  | circle (radius : Float)
  | rectangle (width height : Float)
  | triangle (a b c : Float)
deriving Repr

inductive MyNat where
  | zero : MyNat
  | succ (n : MyNat) : MyNat
deriving Repr

def MyNat.toNat : MyNat → Nat
  | .zero => 0
  | .succ n => n.toNat + 1

structure Rectangle where
  width : Float
  height : Float
deriving Repr

-- 2.1
def Rectangle.area (r : Rectangle) : Float := r.width * r.height
def Rectangle.perimeter (r : Rectangle) : Float := 2 * (r.width + r.height)
#eval (Rectangle.mk 3 4).area
#eval (Rectangle.mk 3 4).perimeter

-- 2.2
def Point.scale (k : Float) (p : Point) : Point := ⟨k * p.x, k * p.y⟩
#eval (Point.mk 3 4).scale 2

-- 2.3
inductive Light where
  | red | yellow | green
deriving Repr, DecidableEq

def Light.next : Light → Light
  | .red => .green
  | .green => .yellow
  | .yellow => .red
#eval Light.red.next.next

-- 2.4
def safeHead (xs : List Nat) : Option Nat :=
  match xs with
  | [] => none
  | x :: _ => some x
#eval safeHead [5, 6, 7]
#eval safeHead []

-- 2.5
def addOptions (a b : Option Nat) : Option Nat :=
  match a, b with
  | some x, some y => some (x + y)
  | _, _ => none
#eval addOptions (some 2) (some 3)
#eval addOptions (some 2) none

-- 2.6
def Shape.corners : Shape → Nat
  | .circle _ => 0
  | .rectangle _ _ => 4
  | .triangle _ _ _ => 3
#eval (Shape.rectangle 1 2).corners

-- 2.7
def MyNat.ofNat : Nat → MyNat
  | 0 => .zero
  | n + 1 => .succ (MyNat.ofNat n)
#eval (MyNat.ofNat 5).toNat

end S02
