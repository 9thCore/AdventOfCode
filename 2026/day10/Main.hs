module Main (main) where

import qualified Maze

main :: IO ()
main = do
    readFile "day10/input.txt" >>= part1
    readFile "day10/input.txt" >>= part2

part1 :: String -> IO ()
part1 raw = print . product $ map (sum . map length) (map Maze.findPaths (Maze.parse $ lines raw))

part2 :: String -> IO ()
part2 _ = putStrLn "[-]"