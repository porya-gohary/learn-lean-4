/- Solutions — Module 5. -/
namespace S05

-- 5.1
def timesTable (n : Nat) : IO Unit := do
  for i in List.range 10 do
    IO.println s!"{n} x {i + 1} = {n * (i + 1)}"
#eval timesTable 7

-- 5.2
def sumEvens (xs : List Nat) : Nat := Id.run do
  let mut total := 0
  for x in xs do
    if x % 2 == 0 then
      total := total + x
  return total
#eval sumEvens [1, 2, 3, 4, 10]

-- 5.3
def safeDivide (a b : Int) : Except String Int :=
  if b == 0 then .error "division by zero" else .ok (a / b)
#eval safeDivide 10 2
#eval safeDivide 1 0

-- 5.4
def divSum (a b c d : Int) : Except String Int := do
  let x ← safeDivide a b
  let y ← safeDivide c d
  return x + y
#eval divSum 10 2 9 3
#eval divSum 10 0 9 3

-- 5.5
def rollStats (n : Nat) : IO (Array Nat) := do
  let mut counts := Array.replicate 6 0
  for _ in List.range n do
    let face ← IO.rand 1 6
    counts := counts.modify (face - 1) (· + 1)
  return counts
#eval rollStats 600

/-
5.6 — a possible new version of the game loop in Main.lean:

partial def gameLoop (secret : Nat) (tries : Nat) : IO Unit := do
  IO.print "Your guess: "
  (← IO.getStdout).flush
  let input ← readLine
  match input.toNat? with
  | none =>
    IO.println s!"'{input}' is not a number, try again."
    gameLoop secret tries
  | some guess =>
    if guess < 1 || guess > 100 then
      IO.println "Please guess between 1 and 100."
      gameLoop secret tries
    else if guess < secret then
      IO.println "Too small!"
      gameLoop secret (tries + 1)
    else if guess > secret then
      IO.println "Too big!"
      gameLoop secret (tries + 1)
    else
      IO.println s!"Correct! You needed {tries + 1} guesses."

-- and in `main`:  gameLoop secret 0
-/

end S05
