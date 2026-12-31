module Mastermind
where

import Data.List ((\\))
import Control.Monad (replicateM)

-- This program features the boardgame Mastermind. Mastermind is designed for
-- two players. One player makes up a secret code and the other player has to
-- guess this code. The program gives feedback about the differences between
-- the secret code and the guess.
-- A white pawn means that a pawn has the correct color but a wrong position.
-- A black pawn means that a pawn has the correct color and position.
-- So when the player gets four black pawns the player has won.


-- All the colors that can be used in the code.
data Color      = Red | Yellow | Blue | Green | Orange | Purple
                deriving (Eq,Show,Bounded,Enum)

-- The pattern is the code, because it is a sequence of colors.
type Pattern    = [Color]

-- The number of white and black pawns: (# White, # Black)
type Feedback   = (Int, Int)


-- A list of all the colors.
colors :: [Color]
colors = [minBound..maxBound]

-- All the possible codes. With four pegs and six colors there are 6^4 = 1296
-- different patterns.
store :: [Pattern]
store = replicateM 4 colors


-- \\ :: Eq a => a -> [a] -> [a] The \\ function is a list difference. In the
-- result xs \\ ys, the first occurrence of each element of ys will be removed
-- from xs.

-- Compares two patterns. The amount of black pawns is the number of positions
-- where both patterns have the same color. The length of fstpat \\ sndpat is
-- the number of colors in fstpat that do not occur in sndpat, these do not get
-- a pawn. All the remaining pawns of the four are white.
reaction :: Pattern -> Pattern -> Feedback
reaction fstpat sndpat = (white, black)
    where black = length (filter id (zipWith (==) fstpat sndpat))
          white = 4 - black - length (fstpat \\ sndpat)


-- This algorithm tries to solve the code. It keeps a list of all possible
-- codes. After every try this list is reduced because of the feedback the
-- program gets, so that eventually the program knows what the secret code is.
naive_algorithm :: Pattern -> [Pattern]
naive_algorithm secret = recursion secret store


-- Guess the first code in the list of possible codes. When this gives 4 black
-- pawns the code is solved. Otherwise continue with only the codes that would
-- give the same feedback on this guess as the secret code does. The result is
-- the list of all the guesses. The list is never empty, because the secret
-- code itself is never removed. The first case is only there to cover all the
-- patterns.
recursion :: Pattern -> [Pattern] -> [Pattern]
recursion _ [] = []
recursion secret (x:xs)
    | reaction secret x == (0,4) = [x]
    | otherwise = x : recursion secret z
        where z = filter (\y -> reaction x y == reaction x secret) xs


-- Benchmarks an algorithm: calculates the average amount of tries it needs
-- over all the possible secret codes.
tester :: (Pattern -> [Pattern]) -> Double
tester ans = fromIntegral total / fromIntegral (length store)
    where total = sum (map (length . ans) store)
