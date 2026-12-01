/- Solutions — Module 1. Try the exercises yourself before reading these! -/
namespace S01

def double (n : Nat) : Nat := n * 2

-- 1.1
def triple (n : Nat) : Nat := 3 * n
#eval triple 7

-- 1.2
def average (a b : Float) : Float := (a + b) / 2
#eval average 3 4

-- 1.3
def max3 (a b c : Nat) : Nat := max a (max b c)
#eval max3 4 9 2

-- 1.4
def isLeapYear (y : Nat) : Bool :=
  (y % 4 == 0 && y % 100 != 0) || y % 400 == 0
#eval isLeapYear 2024
#eval isLeapYear 1900
#eval isLeapYear 2000

-- 1.5
def andThen (f g : Nat → Nat) : Nat → Nat := fun x => g (f x)
-- (equivalently: `g ∘ f`)
#eval andThen double (· + 1) 5

-- 1.6
def celsiusToFahrenheit (c : Float) : Float := c * 9 / 5 + 32
#eval celsiusToFahrenheit 100

-- 1.7
def sentence (name : String) (n : Nat) : String := s!"{name} is {n} years old"
#eval sentence "Lean" 13

end S01
