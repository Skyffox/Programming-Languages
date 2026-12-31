-- Prints the average amount of tries the algorithm in Mastermind.hs needs.

module Main
where

import Mastermind

main :: IO ()
main = do
    putStrLn "Naive algorithm:"
    print $ tester naive_algorithm
