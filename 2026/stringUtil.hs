module StringUtil where

break'spaces :: Int -> String -> (String, String)
break'spaces n = break'N ((take n) . repeat $ (==) ' ')

matchSubstring :: String -> String -> Bool
matchSubstring [] [] = True
matchSubstring [] _ = False
matchSubstring text sub
    | prefix text sub = True
    | True = let (_:rest) = text in matchSubstring rest sub

break'N :: [(a -> Bool)] -> [a] -> ([a], [a])
break'N [] _ = error "no"
break'N (f:fs) l = let (x, y) = break' f l in (x, break'N' fs y)
    where
        break'N' :: [(a -> Bool)] -> [a] -> [a]
        break'N' [] l = l
        break'N' (f:fs) l = break'N' fs (snd $ break' f l)

break' :: (a -> Bool) -> [a] -> ([a], [a])
break' f l = let (a, b) = break f l in (a, drop 1 b)

break'' :: Eq a => (a -> Bool) -> [a] -> [[a]]
break'' f = go
    where
        go l' = let (x, rest) = break' f l' in if rest == [] then [x] else x:go rest

prefix :: (Eq a) => [a] -> [a] -> Bool
prefix [] [] = True
prefix [] _ = False
prefix _ [] = True
prefix (a:as) (b:bs)
    | a /= b = False
    | True = prefix as bs