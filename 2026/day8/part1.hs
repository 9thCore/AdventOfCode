import Util (break')

data Input = Input { seed :: String, pwdStart :: Int, pwdLen :: Int } deriving (Show)

main :: IO ()
main = readFile "input.txt" >>= \raw -> putStrLn . solve . parse $ (lines raw)
    where
        parse :: [String] -> Input
        parse lines = Input seed (read pwdStart) (read pwdLen)
            where
                [seed, pwdStart, pwdLen] = map (\line -> (drop 1) . snd $ break' (\c -> c == ':') line) lines;

solve :: Input -> String
solve (Input seed pwdStart pwdLen) = take pwdLen $ (drop $ pwdStart - 1) (go 1 seed)
    where
        go step password
            | length password >= pwdStart + pwdLen = password
            | otherwise = go (step + 1) (password ++ reverse (take step $ (drop $ step - 1) password))