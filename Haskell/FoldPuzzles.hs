module FoldPuzzles
where

-- The main purpose of the puzzles was to get me used to Haskell, and mainly
-- getting used to the foldr and foldl functions.
-- foldr :: (a -> b -> b) -> b -> [a] -> b
-- foldr combines the items from right to left, starting with the second
-- argument:
-- foldr f z [1,2,3] = f 1 (f 2 (f 3 z))
-- foldl :: (b -> a -> b) -> b -> [a] -> b
-- foldl combines the items from left to right:
-- foldl f z [1,2,3] = f (f (f z 1) 2) 3


-- This returns the number of items in a list.
myLength :: [a] -> Integer
myLength list = foldr (\_ y -> y + 1) 0 list


-- Returns True if at least one item in the list is True. This also works for
-- an infinite list, as long as it contains a True.
myOr :: [Bool] -> Bool
myOr = foldr (||) False


-- Returns True if the list contains an item equal to the first argument.
myElem :: (Eq a) => a -> [a] -> Bool
myElem a b = foldr (\x y -> x == a || y) False b


-- Applies the function to every item in the list.
myMap :: (a -> b) -> [a] -> [b]
myMap f = foldr (\x y -> f x : y) []


-- Concatenates two lists, by putting the items of the first list one by one in
-- front of the second list.
myPlus :: [a] -> [a] -> [a]
myPlus a b = foldr (:) a b


-- Reverses a list. Every next item is put in front of the items before it.
reverseL :: [a] -> [a]
reverseL a = foldl (\x y -> y : x) [] a


-- Reverses a list with foldr. The fold does not build a list but a function,
-- which takes the part that is already reversed (z). For every item x this
-- function puts x in front of z and gives that to the function for the rest of
-- the list (y). At the end of the list id returns the result unchanged. The
-- fold is started with the empty list.
reverseR :: [a] -> [a]
reverseR a = foldr (\x y z -> y (x : z)) id a []


-- Bonus! Returns the item at index i, like the (!!) operator. The fold keeps a
-- tuple of the number of steps that are left and the current item. As long as
-- there are steps left it moves on to the next item, after that it keeps the
-- item it has. An index past the end of the list returns the last item.
-- Finally snd takes the item out of the tuple.
myIndex :: Int -> [a] -> a
myIndex _ [] = error "myIndex: empty list"
myIndex i (x:xs) = snd $ foldl (\(j, a) b -> if j < 1
    then (j - 1, a)
    else (j - 1, b)) (i, x) xs


-- A palindrome is a list which reads the same backward or forward.
isPalindrome :: (Eq a) => [a] -> Bool
isPalindrome xs = xs == reverse xs

-- The same, but with recursion: the first and last item have to be equal and
-- the part in between has to be a palindrome. Lists with less than two items
-- are always a palindrome.
isPalindrome' :: (Eq a) => [a] -> Bool
isPalindrome' (x:xs@(_:_)) = x == last xs && isPalindrome' (init xs)
isPalindrome' _ = True


-- scanl :: (b -> a -> b) -> b -> [a] -> [b]
-- scanl is like foldl, but it returns a list of all the intermediate results.
-- The infinite list of Fibonacci numbers is defined in terms of itself: each
-- number is the sum of all the numbers up to two places before it, plus one.
-- This works because Haskell only calculates the items that are needed.
fibonacci :: [Integer]
fibonacci = scanl (+) 0 (1 : fibonacci)
