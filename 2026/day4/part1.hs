import Data.List (tails)

type ColorId = Char
type ColorIndex = Int
type StaticColor = (ColorId, ColorIndex)

main :: IO ()
main = readFile "input.txt" >>= \raw -> print . sum $ map findBestMatchLength (map findStaticColors (lines raw))
    where
        findStaticColors :: String -> [StaticColor]
        findStaticColors x = filter (\(ch, _) -> ch /= '?') $ zip x [0..]

findBestMatchLength :: [StaticColor] -> Int
findBestMatchLength [] = 1
findBestMatchLength groups = findBestMatchLength' 1
    where
        findBestMatchLength' :: Int -> Int
        findBestMatchLength' len = if validSolution then len else findBestMatchLength' (len + 1)
            where
                -- repetition <=> modular arithmetic: idx MOD length
                -- two different colors must not have the same index MOD length (as a barcode cannot have two colors in the same spot at once)
                -- (but the same color can have different indices, e.g. rgbry)
                validSolution :: Bool
                validSolution = not $ any overlappingColor (pairs (map toRelativePosition groups))
                    where
                        toRelativePosition :: StaticColor -> StaticColor
                        toRelativePosition (ch, i) = (ch, i `mod` len)

                        overlappingColor :: (StaticColor, StaticColor) -> Bool
                        overlappingColor ((c1, i1), (c2, i2)) = c1 /= c2 && i1 == i2

pairs :: [a] -> [(a, a)]
pairs l = [(x, y) | (x:ys) <- tails l, y <- ys]