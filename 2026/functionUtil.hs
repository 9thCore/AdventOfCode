module FunctionUtil where

reverseMap :: [a -> b] -> a -> [b]
reverseMap [] _ = []
reverseMap functions a = reverse $ reverseMap' functions []
    where
        reverseMap' [] acc = acc
        reverseMap' (f:fs) acc = reverseMap' fs ((f a):acc)