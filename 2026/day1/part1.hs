import Data.List (sortBy, nub)
import Data.Ord (comparing)

main :: IO ()
main = readFile "input.txt" >>= \raw -> print . answer . findMostCommon3 . readLinesAsInt $ raw

answer :: (Int, Int, Int) -> Int
answer x = firstElement x * secondElement x * thirdElement x

findMostCommon3 :: [Int] -> (Int, Int, Int)
findMostCommon3 x = asResultTuple $ map fst (take 3 $ countResultSort $ countOccurences x)

countResultSort = sortBy $ comparing (\(x, y) -> -y)

countOccurences :: [Int] -> [(Int, Int)]
countOccurences l = map (\x -> (x, countOccurencesOf l x)) (nub l)

countOccurencesOf :: [Int] -> Int -> Int
countOccurencesOf l x = length $ filter (\y -> y == x) l

readLinesAsInt :: String -> [Int]
readLinesAsInt = map readAsInt . lines

readAsInt :: String -> Int
readAsInt = read

firstElement :: (Int, Int, Int) -> Int
firstElement (x, _, _) = x

secondElement :: (Int, Int, Int) -> Int
secondElement (_, x, _) = x

thirdElement :: (Int, Int, Int) -> Int
thirdElement (_, _, x) = x

asResultTuple :: [Int] -> (Int, Int, Int)
asResultTuple [x, y, z] = (x, y, z)