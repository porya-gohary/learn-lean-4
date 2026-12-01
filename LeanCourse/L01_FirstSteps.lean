/-
# Module 1 — First steps

Goals:
* evaluate expressions with `#eval`
* ask Lean for the type of anything with `#check`
* define values and functions with `def`
* write anonymous functions, use `let`, `if`, string interpolation

HOW TO WORK: put your cursor on each line and look at the Infoview (right panel).
Change things! Break things! Read the error messages.
-/

namespace L01

/-! ## 1. Evaluating expressions with `#eval` -/

#eval 1 + 2               -- 3
#eval 10 * 4 + 2          -- 42
#eval 2 ^ 100             -- Nat is unbounded: big numbers are fine
#eval 10 / 3              -- 3   (Nat division rounds down)
#eval 10 % 3              -- 1   (remainder)
#eval 10 - 20             -- 0 ! Nat has no negative numbers: subtraction stops at 0
#eval (10 : Int) - 20     -- -10 (use Int when you need negatives)
#eval 3.5 * 2.0           -- 7.000000 (Float)
#eval "Hello, " ++ "Lean" -- string concatenation
#eval "Lean".length       -- 4
#eval 'a'                 -- a Char
#eval true && !false      -- Bool operations: &&, ||, !
#eval 3 < 5               -- true
#eval 3 == 4              -- false

/-! ## 2. Asking for types with `#check`

Every expression in Lean has a type. `#check` tells you what it is.
-/

#check 42           -- Nat
#check (42 : Int)   -- Int    (a type ascription)
#check "hi"         -- String
#check 3.14         -- Float
#check true         -- Bool
#check [1, 2, 3]    -- List Nat
#check (1, "one")   -- Nat × String
#check Nat          -- Nat : Type      (types have types too!)
#check (Nat.succ)   -- Nat → Nat       (a function)

/-! ## 3. Definitions with `def`

`def name (arguments) : ResultType := body`
-/

def greeting : String := "Hello, Lean!"

def double (n : Nat) : Nat := n * 2

#eval greeting
#eval double 21          -- 42  (function application is just a space: no parentheses!)
#eval double (double 3)  -- 12  (parentheses group arguments)

def add (x y : Nat) : Nat := x + y

#eval add 3 4
#check add       -- add (x y : Nat) : Nat
#check (add)     -- Nat → Nat → Nat

/-
`Nat → Nat → Nat` means: "give me a Nat, and I give you back a function `Nat → Nat`".
This is called *currying*. It means you can give a function only some of its arguments:
-/

def addFive : Nat → Nat := add 5
#eval addFive 10   -- 15

/-! ## 4. Anonymous functions (lambdas) -/

#eval (fun x => x * x) 7            -- 49
#eval (fun (x : Nat) => x + 1) 1    -- 2
#eval (· * 3) 5                     -- 15 : `(· * 3)` is short for `fun x => x * 3`

def square : Nat → Nat := fun x => x * x
#eval square 12

/-! ## 5. Functions are values: higher-order functions -/

def applyTwice (f : Nat → Nat) (x : Nat) : Nat := f (f x)

#eval applyTwice double 5        -- 20
#eval applyTwice (· + 10) 0      -- 20
#eval applyTwice square 3        -- 81

-- Pipelines and composition
#eval 3 |> double |> square      -- square (double 3) = 36
#eval (square ∘ double) 3        -- same thing: ∘ is composition (type \o)

/-! ## 6. `let`, `if … then … else` -/

def describe (n : Nat) : String :=
  if n == 0 then "zero"
  else if n % 2 == 0 then "even"
  else "odd"

#eval describe 0
#eval describe 7

def hypotenuse (a b : Float) : Float :=
  let a2 := a * a
  let b2 := b * b
  Float.sqrt (a2 + b2)

#eval hypotenuse 3 4     -- 5.000000

/-! ## 7. String interpolation with `s!` -/

def greet (name : String) (age : Nat) : String :=
  s!"Hi {name}, next year you will be {age + 1}."

#eval greet "Ada" 36

/-! ## 8. Indentation matters (a little)

The body of a `def` that continues on the next lines must be indented.
Comments: `-- one line` and `/- several lines -/`.
-/

/-!
---------------------------------------------------------------------------
# EXERCISES
Replace each `sorry` with your solution, then uncomment the `#eval` lines
below it to test. (Lean refuses to `#eval` code that still contains `sorry`.)
Solutions: Solutions/S01_FirstSteps.lean
---------------------------------------------------------------------------
-/

/-- Exercise 1.1: multiply a number by three. -/
def triple (n : Nat) : Nat := sorry
-- #eval triple 7          -- expected: 21

/-- Exercise 1.2: the average of two Floats. -/
def average (a b : Float) : Float := sorry
-- #eval average 3 4       -- expected: 3.500000

/-- Exercise 1.3: the largest of three numbers. Hint: `max a b` exists. -/
def max3 (a b c : Nat) : Nat := sorry
-- #eval max3 4 9 2        -- expected: 9

/-- Exercise 1.4: leap years are divisible by 4, except centuries,
    except centuries divisible by 400. Hint: `!=` means "not equal". -/
def isLeapYear (y : Nat) : Bool := sorry
-- #eval isLeapYear 2024   -- expected: true
-- #eval isLeapYear 1900   -- expected: false
-- #eval isLeapYear 2000   -- expected: true

/-- Exercise 1.5: return the function that does `f` first, then `g`. -/
def andThen (f g : Nat → Nat) : Nat → Nat := sorry
-- #eval andThen double (· + 1) 5   -- expected: 11

/-- Exercise 1.6: convert Celsius to Fahrenheit (F = C × 9/5 + 32). -/
def celsiusToFahrenheit (c : Float) : Float := sorry
-- #eval celsiusToFahrenheit 100   -- expected: 212.000000

/-- Exercise 1.7: build the sentence "<name> is <n> years old" using `s!`. -/
def sentence (name : String) (n : Nat) : String := sorry
-- #eval sentence "Lean" 13   -- expected: "Lean is 13 years old"

end L01
