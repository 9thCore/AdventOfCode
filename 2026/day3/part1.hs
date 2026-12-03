main :: IO ()
main = readFile "input.txt" >>= \raw -> print . answer . map (map inputAsTree) $ lines raw
    where
        inputAsTree :: Char -> Bool
        inputAsTree '#' = True
        inputAsTree '.' = False
        inputAsTree _ = False

answer :: [[Bool]] -> Int
answer = (foldr (+) 0) . answer'
    where
        answer' :: [[Bool]] -> [Int]
        answer' treeMap = map (squareCornerAmount treeMap) [(i, j) | i <- [0..(n-2)], j <- [0..(n-2)]]
            where n = length(treeMap)

squareCornerAmount :: [[Bool]] -> (Int, Int) -> Int
squareCornerAmount treeMap (i, j) = case treeMap!!i!!j of
    False -> 0
    True -> countSuccess $ map squareCornerAmount' [dist | dist <- [1..maxSquareSide]]
    where
        n = length(treeMap)
        maxSquareSide = n - 1 - max i j
        squareCornerAmount' :: Int -> Bool
        squareCornerAmount' dist = treeMap!!(i+dist)!!j && treeMap!!(i+dist)!!(j+dist) && treeMap!!i!!(j+dist)

countSuccess :: [Bool] -> Int
countSuccess = (foldr (+) 0) . map operationResultAsAdditive

operationResultAsAdditive :: Bool -> Int
operationResultAsAdditive False = 0
operationResultAsAdditive True = 1