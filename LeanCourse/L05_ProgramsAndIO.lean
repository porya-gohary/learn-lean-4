/-
# Module 5 — Real programs: IO, `do`-notation, loops, errors

Goals:
* understand the difference between *pure* functions and *actions* (`IO`)
* write imperative-looking code with `do`, `let mut`, `for`, `return`
* handle errors with `Except`
* build and run an executable with Lake (see `Main.lean`)

Pure functions (everything so far) always return the same output for the same
input and have no side effects. Talking to the outside world (printing, reading
files, random numbers) happens inside `IO`. A value of type `IO α` is a
*recipe* for an action that, when run, produces an `α`.
-/

namespace L05

/-! ## 1. Your first IO actions -/

def hello : IO Unit := IO.println "Hello from IO!"

#eval hello      -- `#eval` can run IO actions

def greetTwice (name : String) : IO Unit := do
  IO.println s!"Hello, {name}!"
  IO.println s!"Goodbye, {name}!"

#eval greetTwice "Lean"

/-! ## 2. `do`-notation: sequencing, `let`, and `←`

* `let x := e`   — give a name to a pure value
* `let x ← act`  — RUN the action `act` and name its result (type `\l` for ←)
-/

def rollDie : IO Nat := IO.rand 1 6

def rollTwo : IO Unit := do
  let a ← rollDie
  let b ← rollDie
  let total := a + b
  IO.println s!"You rolled {a} and {b}: total {total}"

#eval rollTwo

/-! ## 3. Recursion in IO -/

def countdown : Nat → IO Unit
  | 0 => IO.println "Liftoff!"
  | n + 1 => do
      IO.println s!"{n + 1}..."
      countdown n

#eval countdown 3

/-! ## 4. Mutable variables and loops

Inside `do` you may write imperative-style code. It is still pure underneath:
Lean translates it into recursion for you.
`Id.run do …` lets you use this style in a *pure* function (no IO).
-/

def sumTo (n : Nat) : Nat := Id.run do
  let mut total := 0
  for i in List.range (n + 1) do
    total := total + i
  return total

#eval sumTo 100     -- 5050

def fizzbuzz (n : Nat) : String :=
  if n % 15 == 0 then "FizzBuzz"
  else if n % 3 == 0 then "Fizz"
  else if n % 5 == 0 then "Buzz"
  else toString n

def runFizzBuzz (upTo : Nat) : IO Unit := do
  for i in List.range (upTo + 1) do
    if i > 0 then
      IO.println (fizzbuzz i)

#eval runFizzBuzz 15

-- `while`, `break`, `continue` also exist:
def firstPowerOfTwoAbove (limit : Nat) : Nat := Id.run do
  let mut p := 1
  while p ≤ limit do
    p := p * 2
  return p

#eval firstPowerOfTwoAbove 1000     -- 1024

/-! ## 5. Arrays: the efficient sequence type

`List` is a linked list (great for recursion and proofs).
`Array` is a contiguous, growable array (great for performance).
-/

def squares (n : Nat) : Array Nat := Id.run do
  let mut arr := #[]
  for i in List.range n do
    arr := arr.push (i * i)
  return arr

#eval squares 6          -- #[0, 1, 4, 9, 16, 25]
#eval (squares 6)[2]!    -- 4   (`!` panics if the index is out of bounds)
#eval (squares 6)[10]?   -- none (`?` returns an Option)

/-! ## 6. Error handling with `Except`

`Except ε α` is either `.error (e : ε)` or `.ok (x : α)`.
Inside `do`, `←` stops at the first error automatically.
-/

def parseAge (s : String) : Except String Nat :=
  match s.toNat? with
  | none => .error s!"'{s}' is not a number"
  | some n => if n < 150 then .ok n else .error s!"{n} is not a realistic age"

#eval parseAge "42"
#eval parseAge "abc"
#eval parseAge "200"

def totalAge (a b : String) : Except String Nat := do
  let x ← parseAge a      -- if this fails, the whole function returns the error
  let y ← parseAge b
  return x + y

#eval totalAge "30" "12"   -- Except.ok 42
#eval totalAge "30" "xx"   -- Except.error "'xx' is not a number"

/-! ## 7. Building an executable

An executable needs a `main : IO Unit` (or `IO UInt32`, or taking `List String`
arguments). Open `Main.lean` (in the project root) — a number-guessing game.
Build and run it from a terminal in the project folder:

    lake build
    lake exe guess

(`#eval` cannot read from the keyboard, so interactive programs are run this way.)
-/

/-!
---------------------------------------------------------------------------
# EXERCISES  (Solutions: Solutions/S05_ProgramsAndIO.lean)
---------------------------------------------------------------------------
-/

/-- Exercise 5.1: print the multiplication table for `n` (lines "n x 1 = n" … "n x 10 = …"). -/
def timesTable (n : Nat) : IO Unit := sorry
-- #eval timesTable 7

/-- Exercise 5.2: using `Id.run do`, `let mut` and `for`, sum the even numbers of a list. -/
def sumEvens (xs : List Nat) : Nat := sorry
-- #eval sumEvens [1, 2, 3, 4, 10]   -- expected: 16

/-- Exercise 5.3: division that reports an error instead of returning 0. -/
def safeDivide (a b : Int) : Except String Int := sorry
-- #eval safeDivide 10 2   -- expected: Except.ok 5
-- #eval safeDivide 1 0    -- expected: Except.error "division by zero"

/-- Exercise 5.4: compute (a / b) + (c / d) with `safeDivide`, using `do` and `←`. -/
def divSum (a b c d : Int) : Except String Int := sorry
-- #eval divSum 10 2 9 3   -- expected: Except.ok 8
-- #eval divSum 10 0 9 3   -- expected: Except.error "division by zero"

/-- Exercise 5.5: count how many times each die face appears in `n` rolls.
    Return an array of 6 counters. Hint: `arr := arr.modify i (· + 1)`. -/
def rollStats (n : Nat) : IO (Array Nat) := sorry
-- #eval rollStats 600

/- Exercise 5.6 (in Main.lean): change the guessing game so it tells you
   at the end how many guesses you needed, and refuses guesses outside 1–100. -/

end L05
