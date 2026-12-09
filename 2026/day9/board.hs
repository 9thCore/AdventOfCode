module Board where

data ConnectionStatus = Connects | DoesNotConnect | EmptyTile deriving (Eq)

printingCost :: [String] -> Integer
printingCost rows = sum (map printingCost' (zip rows [0..]))
    where
        printingCost' :: (String, Integer) -> Integer
        printingCost' (row, i) = sum (map (tileCost' i) (zip row [0..]))

        tileCost' :: Integer -> (Char, Integer) -> Integer
        tileCost' i (ch, j) = (1 + i + j * 1000) * tileCost ch

        tileCost :: Char -> Integer
        tileCost '|' = 2
        tileCost '-' = 3
        tileCost 'F' = 5
        tileCost '7' = 7
        tileCost 'L' = 11
        tileCost 'J' = 13
        tileCost _ = 0

repairGuaranteed :: [String] -> [String]
repairGuaranteed rows = backToNormal (go initialIndexedMap)
    where
        backToNormal indexedMap = dropFirstAndLast $ map (\(row, _) -> map (\(ch, _) -> ch) (dropFirstAndLast row)) indexedMap

        dropFirstAndLast :: [a] -> [a]
        dropFirstAndLast x = take (length x - 2) $ drop 1 x

        initialIndexedMap = zip (map (\r -> zip r [0..]) withEnclosingWalls) [0..]

        go indexedMap
            | indexedMap == nextIteration = indexedMap
            | otherwise = go nextIteration
            where
                nextIteration = go' indexedMap

                go' :: [([(Char, Int)], Int)] -> [([(Char, Int)], Int)]
                go' indexedMap' = map repair indexedMap'
                    where
                        repair :: ([(Char, Int)], Int) -> ([(Char, Int)], Int)
                        repair (row, i) = (map repair' row, i)
                            where
                                repair' :: (Char, Int) -> (Char, Int)
                                repair' ('.', j)
                                    | withAbove DoesNotConnect && withLeft DoesNotConnect || withBelow Connects && withRight Connects = ('F', j)
                                    | withAbove DoesNotConnect && withRight DoesNotConnect || withBelow Connects && withLeft Connects = ('7', j)
                                    | withBelow DoesNotConnect && withLeft DoesNotConnect || withAbove Connects && withRight Connects = ('L', j)
                                    | withBelow DoesNotConnect && withRight DoesNotConnect || withAbove Connects && withLeft Connects = ('J', j)
                                    | withAbove DoesNotConnect && withBelow DoesNotConnect || withLeft Connects && withRight Connects = ('-', j)
                                    | withLeft DoesNotConnect && withRight DoesNotConnect || withAbove Connects && withBelow Connects = ('|', j)
                                    | otherwise = ('.', j)
                                    where
                                        withAbove status = connectsDown' (i - 1) j == status
                                        withBelow status = connectsUp' (i + 1) j == status
                                        withLeft status = connectsRight' i (j - 1) == status
                                        withRight status = connectsLeft' i (j + 1) == status

                                repair' (ch, j) = (ch, j)

                        indexerFunction f i j = f $ fst $ (fst $ indexedMap' !! i) !! j
                        connectsUp' = indexerFunction connectsUp
                        connectsDown' = indexerFunction connectsDown
                        connectsLeft' = indexerFunction connectsLeft
                        connectsRight' = indexerFunction connectsRight

        withEnclosingWalls :: [String]
        withEnclosingWalls = wallRow:(map (\row -> ('#':row) ++ "#") rows) ++ [wallRow]
            where
                width = 2 + length (rows !! 0)
                wallRow = take width (repeat '#')

connectsUp :: Char -> ConnectionStatus
connectsUp '|' = Connects
connectsUp 'L' = Connects
connectsUp 'J' = Connects
connectsUp '.' = EmptyTile
connectsUp _ = DoesNotConnect

connectsDown :: Char -> ConnectionStatus
connectsDown '|' = Connects
connectsDown 'F' = Connects
connectsDown '7' = Connects
connectsDown '.' = EmptyTile
connectsDown _ = DoesNotConnect

connectsLeft :: Char -> ConnectionStatus
connectsLeft '-' = Connects
connectsLeft '7' = Connects
connectsLeft 'J' = Connects
connectsLeft '.' = EmptyTile
connectsLeft _ = DoesNotConnect

connectsRight :: Char -> ConnectionStatus
connectsRight '-' = Connects
connectsRight 'F' = Connects
connectsRight 'L' = Connects
connectsRight '.' = EmptyTile
connectsRight _ = DoesNotConnect