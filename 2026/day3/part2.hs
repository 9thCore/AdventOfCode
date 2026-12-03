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
        answer' treeMap = map (squareCornerAmount treeMap) [(i, j) | i <- [0..(n-1)], j <- [0..(n-1)]]
            where n = length(treeMap)

squareCornerAmount :: [[Bool]] -> (Int, Int) -> Int
squareCornerAmount treeMap (i, j) = case treeMap!!i!!j of
    False -> 0
    True -> countSuccess $ map squareCornerAmount' offsetGenerator
    where
        n = length(treeMap)
        squareCornerAmount' :: (Int, Int) -> Bool
        squareCornerAmount' (0, 0) = False -- ignore if the current tested square is of sides 0
        squareCornerAmount' (di, dj) = treeMap!!(i+di)!!(j+dj) && treeMap!!(i+dj)!!(j-di) && treeMap!!(i+dj+di)!!(j-di+dj)
        
        offsetGenerator :: [(Int, Int)]
        offsetGenerator = filter offsetFilter [(i, j) | i <- boundsI, j <- boundsJ]

        -- 0 <= i + dj + di < n ~> -i - di <= dj < n - i - di
        -- 0 <= j - di + dj < n ~> -j + di <= dj < n - j + di
        offsetFilter :: (Int, Int) -> Bool
        offsetFilter (di, dj) = (-i - di) <= dj && dj < (n - i - di) && (-j + di) <= dj && dj < (n - j + di)

        -- di >= 0, dj >= 1 (always target the top-most corner of the square and look for the next one, clockwise)
        -- all coordinates must be in the bounds of the map, in other words they must be in [0, n-1], therefore:
        -- 0 <= i + di <= n-1 ~> -i <= di <- n-1-i
        -- 0 <= j + dj <= n-1 ~> -j <= dj <- n-1-j
        -- 0 <= i + dj <= n-1 ~> -i <= dj <= n-1-i
        -- 0 <= j - di <= n-1 ~> -n + 1 + j <= di <= j
        -- 0 <= i + dj + di <= n-1 ~> -i - di <= dj <= n - 1 - i - di
        -- 0 <= j - di + dj <= n-1 ~> -j + di <= dj <= n - 1 - i + dj
        leftBoundI = max 0 (max (-i) (-n + 1 + j))
        rightBoundI = min (n - 1 - i) j
        boundsI = [leftBoundI..rightBoundI]

        leftBoundJ = max 1 (max (-j) (-i))
        rightBoundJ = min (n - 1 - j) (n - 1 - i)
        boundsJ = [leftBoundJ..rightBoundJ]

countSuccess :: [Bool] -> Int
countSuccess = (foldr (+) 0) . map operationResultAsAdditive

operationResultAsAdditive :: Bool -> Int
operationResultAsAdditive False = 0
operationResultAsAdditive True = 1