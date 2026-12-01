/-
# Module 5 — a small executable: number-guessing game

Build and run from a terminal in the project folder:

    lake build
    lake exe guess

Exercise 5.6: make the game (a) print how many guesses you needed, and
(b) refuse guesses outside 1–100 with a friendly message.
A solution is in Solutions/S05_ProgramsAndIO.lean.
-/

/-- Read one line from the keyboard, without the trailing newline. -/
def readLine : IO String := do
  let stdin ← IO.getStdin
  let line ← stdin.getLine
  return line.trimAscii.copy   -- drop spaces/newline (`trimAscii` gives a slice, `copy` makes a String)

/-- The game loop. `partial` tells Lean we don't promise this terminates
    (the player could guess forever!). -/
partial def gameLoop (secret : Nat) : IO Unit := do
  IO.print "Your guess: "
  (← IO.getStdout).flush
  let input ← readLine
  match input.toNat? with
  | none =>
    IO.println s!"'{input}' is not a number, try again."
    gameLoop secret
  | some guess =>
    if guess < secret then
      IO.println "Too small!"
      gameLoop secret
    else if guess > secret then
      IO.println "Too big!"
      gameLoop secret
    else
      IO.println "Correct, well done!"

def main : IO Unit := do
  IO.println "I'm thinking of a number between 1 and 100."
  let secret ← IO.rand 1 100
  gameLoop secret
