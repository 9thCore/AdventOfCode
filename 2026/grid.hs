module Grid (Grid (Grid), Direction (UpDir, DownDir, RightDir, LeftDir), (!), parse, findAll, findShortestPathBetween) where

import Data.Set (Set)
import qualified Data.Set as Set

class GridValue value
instance Show value => GridValue value

type Element value = (value, Int, Int)
type ElementValidator value = Element value -> Bool
data Grid value = Grid { elements :: [[Element value]], height :: Int, width :: Int }

data Direction = UpDir | DownDir | RightDir | LeftDir deriving (Show)

instance Show value => Show (Grid value) where
    show (Grid elements height width) = foldl' outerFold ("(width, height) = (" ++ show width ++ ", " ++ show height ++ ")") (map (foldl' innerFold "") elements) ++ "\n"
        where
            outerFold b a = b ++ '\n':show a
            innerFold b (value, _, _) = b ++ show value

(!) :: Grid value -> Int -> Int -> value
(!) grid i j = let (element, _, _) = (_at grid i j) in element

parse :: GridValue value => [String] -> (Char -> value) -> Grid value
parse rows f = Grid (map (\(i, row) -> map (\(j, x) -> (f x, i, j)) (zip [0..] row)) (zip [0..] rows)) height width
    where
        height = length rows
        width = length (rows !! 0)

findAll :: GridValue value => ElementValidator value -> Grid value -> [(Int, Int)]
findAll validator (Grid elements _ _) = reverse $ foldl' (\b (x, i, j) -> if validator (x, i, j) then ((i, j):b) else b) [] (concat elements)

findShortestPathBetween :: GridValue value => ElementValidator value -> (Int, Int) -> (Int, Int) -> Grid value -> [Direction]
findShortestPathBetween canTraverse (iStart, jStart) endPoint grid = reverse $ bfs [(iStart, jStart, [])] Set.empty
    where
        bfs :: [(Int, Int, [Direction])] -> Set (Int, Int) -> [Direction]
        bfs [] _ = []
        bfs ((i, j, path):queue) visited
            | (i, j) == endPoint = path
            | otherwise = bfs (queue ++ next) (Set.insert (i, j) visited)
            where
                next = filter (\(i', j', _) -> Set.notMember (i', j') visited && canTraverse (_at grid i' j')) adjacents
                adjacents = [(i + 1, j, DownDir:path), (i - 1, j, UpDir:path), (i, j - 1, LeftDir:path), (i, j + 1, RightDir:path)]

_at :: Grid value -> Int -> Int -> Element value
_at (Grid elements _ _) i j = (elements !! i) !! j