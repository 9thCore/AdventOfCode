import Data.List (tails)
import Data.Set (Set, fromList, member)

type TreePosition = (Int, Int)
type TreePositions = [TreePosition]
type TreeSet = Set TreePosition
type TreePair = (TreePosition, TreePosition)
type TreePairs = [TreePair]
type ProgramData = (TreePositions, TreePairs)

main :: IO ()
main = readFile "input.txt" >>= \raw -> print $ findSquares . problemData . keepOnlyTrees . concat $ map indexedCharacters (indexedLines raw)
    where
        keepOnlyTrees :: [(Char, Int, Int)] -> TreePositions
        keepOnlyTrees x = map sndthd (filter (\construct -> fst3 construct == '#') x)
            where
                fst3 (x, _, _) = x
                sndthd (_, y, z) = (y, z)

        indexedLines :: String -> [(String, Int)]
        indexedLines raw = zip (lines raw) [0..]

        indexedCharacters :: (String, Int) -> [(Char, Int, Int)]
        indexedCharacters (line, i) = zip3 line (adInfinitumIndexRepeater i) [0..]
            where
                adInfinitumIndexRepeater :: Int -> [Int]
                adInfinitumIndexRepeater i = let x = i:x in x

findSquares :: ProgramData -> Int
findSquares (positions, pairs) = count True (map (testSquare . fromList $ positions) pairs) `div` 2 -- double-counting fix

testSquare :: TreeSet -> TreePair -> Bool
testSquare positions (corner1, corner2) = member corner3 positions && member corner4 positions
    where
        si = fst corner1
        sj = snd corner1
        di = (fst corner2) - si
        dj = (snd corner2) - sj

        corner3 = (si + dj, sj - di)
        corner4 = (si + dj + di, sj - di + dj)

problemData :: TreePositions -> ProgramData
problemData trees = (trees, pairs $ trees)

-- https://stackoverflow.com/a/34045121
pairs :: [a] -> [(a, a)]
pairs l = [(x, y) | (x:ys) <- tails l, y <- ys]

count :: Eq a => a -> [a] -> Int
count _ [] = 0
count v (x:xs) = (if v == x then 1 else 0) + count v xs