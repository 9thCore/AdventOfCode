main :: IO ()
main = readFile "input.txt" >>= \raw -> print . solve $ raw

solve :: String -> Int
solve = step 0 'r'

step :: Int -> Char -> String -> Int
step distance _ [] = distance
step distance position (target:others) = step (distance + dist position target) target others

dist :: Char -> Char -> Int
dist position target = fixModuloDistance $ mod (lookup target - lookup position) patternLength

fixModuloDistance :: Int -> Int
fixModuloDistance x = case x of
    0 -> patternLength
    otherwise -> x

lookup :: Char -> Int
lookup x = case x of 
    'r' -> 1
    'o' -> 2
    'y' -> 3
    'g' -> 4
    'b' -> 5
    'v' -> 6
    otherwise -> 0

patternLength :: Int
patternLength = 6