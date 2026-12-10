module Maze where

import Grid (Grid)
import qualified Grid
import qualified StringUtil
import qualified FunctionUtil

data Tile = Empty | Robot | Shelter | Wall deriving Eq

instance Show Tile where
    show Empty = "."
    show Wall = "#"
    show Robot = "@"
    show Shelter = "S"

parse :: [String] -> [Grid Tile]
parse raw = map (\rows -> Grid.parse rows parse') (StringUtil.break'' (\line -> line == "") raw)
    where
        parse' :: Char -> Tile
        parse' '.' = Empty
        parse' '#' = Wall
        parse' '@' = Robot
        parse' 'S' = Shelter
        parse' _ = Empty

findPaths :: Grid Tile -> [[Grid.Direction]]
findPaths grid = FunctionUtil.reverseMap pathFunctions grid
    where
        robots = Grid.findAll (\(tile, _, _) -> tile == Robot) grid
        shelters = Grid.findAll (\(tile, _, _) -> tile == Shelter) grid
        pathFunctions = map (\(r, s) -> Grid.findShortestPathBetween canTraverse r s) (zip robots shelters)

        canTraverse (tile, _, _) = tile /= Wall