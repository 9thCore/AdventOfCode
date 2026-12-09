module Part1 (main) where

import qualified Board

main :: IO ()
main = readFile "input.txt" >>= \raw -> print . Board.printingCost . Board.repairGuaranteed $ lines raw