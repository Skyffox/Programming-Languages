-- Notes from the lecture. These are my own versions of some basic functions,
-- to try out in ghci. Nothing else in this project uses them.

module BasicFunctions
where

add :: Integer -> Integer -> Integer
add a b = a + b

-- The factorial of n.
foo :: Integer -> Integer
foo 0 = 1
foo n = n * foo (n-1)

-- Reverses a list, the helper function collects the result in its second
-- argument.
my_reverse :: [a] -> [a]
my_reverse s = my_reverse' s []

my_reverse' :: [a] -> [a] -> [a]
my_reverse' []  s = s
my_reverse' (x:xs) s = my_reverse' xs (x:s)

lucky :: Integer -> String
lucky 7 = "LUCKY NUMBER SEVEN!!!!!!!!!!"
lucky _ = "Sorry, you're out of luck pal!"

describeLetter :: Char -> String
describeLetter c | c >= 'a' && c <= 'z' = "Lower case"
                 | c >= 'A' && c <= 'Z' = "Upper case"
                 | otherwise            = "No ASCII letter"

-- initials "Ada" "Lovelace" = "A. L."
initials :: String -> String -> String
initials firstname lastname = f ++ ". " ++ l ++ "."
                              where f = initial firstname
                                    l = initial lastname
                                    initial = take 1

-- An infinite list of primes, try: take 10 primes
-- Every number that is left at the front of the list is a prime, after which
-- all its multiples are removed from the rest of the list.
primes :: [Integer]
primes = sieve [2..]
    where sieve [] = []
          sieve (p:xs) = p : sieve [x | x<-xs, x `mod` p /= 0]

filterfunction :: (a -> Bool) -> [a] -> [a]
filterfunction _ [] = []
filterfunction p (x:xs)
    | p x       = x : filterfunction p xs
    | otherwise = filterfunction p xs

mapfunction :: (a -> b) -> [a] -> [b]
mapfunction _ []     = []
mapfunction f (x:xs) = f x : mapfunction f xs

-- foldrfunction (\x y -> x + 2 * y) 4 [1,2,3]
--     = 1 + 2 * (2 + 2 * (3 + 2 * 4)) = 49
foldrfunction :: (a -> b -> b) -> b -> [a] -> b
foldrfunction _ z [] = z
foldrfunction f z (x:xs) = f x (foldrfunction f z xs)

-- foldlfunction (\x y -> 2 * x + y) 4 [1,2,3]
--     = 2 * (2 * (2 * 4 + 1) + 2) + 3 = 43
foldlfunction :: (b -> a -> b) -> b -> [a] -> b
foldlfunction f z0 xs0 = lgo z0 xs0
    where
        lgo z [] = z
        lgo z (x:xs) = lgo (f z x) xs

-- zipfunction [1,2,3] [4,5,6] = [(1,4),(2,5),(3,6)]
zipfunction :: [a] -> [b] -> [(a,b)]
zipfunction (a:as) (b:bs) = (a,b) : zipfunction as bs
zipfunction _      _      = []

-- zipWithfunction (+) [1,2,3] [4,5,6] = [5,7,9]
zipWithfunction :: (a->b->c) -> [a]->[b]->[c]
zipWithfunction f (a:as) (b:bs) = f a b : zipWithfunction f as bs
zipWithfunction _ _      _      = []
