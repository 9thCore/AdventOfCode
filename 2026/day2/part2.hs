import Data.List (sortBy)
import Data.Ord (Ordering)

main :: IO ()
main = readFile "input.txt" >>= \raw -> print . solve $ rearrange raw

rearrange :: String -> String
rearrange x = sortBy (\a b -> compare (arrangementScore a) (arrangementScore b)) x

solve :: String -> Int
solve = step 0 'r'

step :: Int -> Char -> String -> Int
step distance _ [] = distance
step distance position (target:others) = step (distance + dist position target) target others

dist :: Char -> Char -> Int
dist position target = fixModuloDistance $ mod (lookupPos target - lookupPos position) patternLength

fixModuloDistance :: Int -> Int
fixModuloDistance x = case x of
    0 -> patternLength
    otherwise -> x

lookupPos :: Char -> Int
lookupPos x = case x of 
    'r' -> 1
    'o' -> 2
    'y' -> 3
    'g' -> 4
    'b' -> 5
    'v' -> 6
    otherwise -> 0

patternLength :: Int
patternLength = 6

arrangementScore :: Char -> Int
arrangementScore x = case x of
    'r' -> 1
    otherwise -> 8 - lookupPos x