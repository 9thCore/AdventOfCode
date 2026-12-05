import Data.List (concat, nub)
import qualified Microwave

main :: IO ()
main = readFile "input.txt" >>= \raw -> print . sum . possibleValues $ map Microwave.asButton (words raw)

possibleValues :: [Microwave.Button] -> [Int]
possibleValues btns = nub $ concat3 (map solve1 btns) (map solveN (pairs2 btns)) (map solveN (pairs3 btns))
    where
        solve1 :: Microwave.Button -> Int
        solve1 btn = Microwave.apply btn 0

        solveN :: [Microwave.Button] -> Int
        solveN = foldl' (flip Microwave.apply) 0

concat3 :: [a] -> [a] -> [a] -> [a]
concat3 a b = (++) (a ++ b)

pairs2 :: [a] -> [[a]]
pairs2 l = [[x, y] | x <- l, y <- l]

pairs3 :: [a] -> [[a]]
pairs3 l = [[x, y, z] | x <- l, y <- l, z <- l]