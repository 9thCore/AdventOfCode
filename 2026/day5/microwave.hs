module Microwave (Button (Identity, Append, Multiply, Divide, Replace, Octal, Backspace), apply, asButton) where

import Data.Char

data Button = Identity | Append Int | Multiply Int | Divide Int | Replace Int Int | Octal | Backspace deriving (Show)

asButton :: String -> Button
asButton ('[' : a : "]") = Append (digitToInt a)
asButton ('[' : '*' : a : "]") = Multiply (digitToInt a)
asButton ('[' : '/' : a : "]") = Divide (digitToInt a)
asButton ('[' : a : '-' : '>' : b : "]") = Replace (digitToInt a) (digitToInt b)
asButton "[oct]" = Octal
asButton "[bksp]" = Backspace
asButton _ = Identity

apply :: Button -> Int -> Int
apply Identity x = x
apply (Append v) x = x * 10 + v
apply (Multiply v) x = x * v
apply (Divide v) x = x `div` v
apply (Replace a b) x = replace a b x
apply Octal x = octal x
apply Backspace x = x `div` 10

octal :: Int -> Int
octal 0 = 0
octal x = octal' [] x
    where
        octal' :: [Int] -> Int -> Int
        octal' acc 0 = foldl' (\a b -> a * 10 + b) 0 acc
        octal' acc x = octal' ((x `mod` 8):acc) (x `div` 8)

replace :: Int -> Int -> Int -> Int
replace 0 b 0 = b
replace _ b 0 = 0
replace a b x = replace' [] x
    where
        replace' :: [Int] -> Int -> Int
        replace' acc 0 = foldl' (\a b -> a * 10 + b) 0 acc
        replace' acc x = replace' ((transform $ x `mod` 10):acc) (x `div` 10)

        transform :: Int -> Int
        transform x = if x == a then b else x