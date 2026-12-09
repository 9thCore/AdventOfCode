import Util (break')

data Input = Input { seed :: String, pwdStart :: Integer, pwdLen :: Integer } deriving (Show)

main :: IO ()
main = readFile "input.txt" >>= \raw -> putStrLn . solve . parse $ (lines raw)
    where
        extraValue = 100000000000000

        parse :: [String] -> Input
        parse lines = Input seed (extraValue + read pwdStart) (read pwdLen)
            where
                [seed, pwdStart, pwdLen] = map (\line -> (drop 1) . snd $ break' (\c -> c == ':') line) lines

solve :: Input -> String
solve (Input seed pwdStart pwdLen) = map pwdChar [pwdStart .. pwdStart + pwdLen - 1]
    where
        seedLen = fromIntegral . length $ seed :: Integer

        pwdChar :: Integer -> Char
        pwdChar idx
            | idx <= seedLen = seed !! (fromInteger idx - 1)
            | otherwise = pwdChar $ 2 * s - subIndex
            where
                s = stepFor idx
                subIndex = idx - seedLen - s * (s - 1) `div` 2

        stepFor :: Integer -> Integer
        stepFor idx = stepFor' 0 idx'
            where
                stepFor' a b
                    | idx' <= s * (s - 1) = stepFor' a (s - 1)
                    | idx' > s * (s + 1) = stepFor' (s + 1) b
                    | otherwise = s
                    where
                        s = (a + b) `div` 2

                idx' = 2 * (idx - seedLen)