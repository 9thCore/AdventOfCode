import Data.Map (Map)
import Data.Set (Set)
import qualified Data.Map as Map (fromList, toList, mapWithKey, foldrWithKey, findWithDefault, empty, member, insert)
import qualified Data.List as List (nub, maximum, elem)

main :: IO ()
main = do
    raw <- readFile "input.txt"
    let lightList = (map parse) . lines $ raw
    let lightMap = Map.fromList lightList
    let fullLightList = List.nub $ foldr (\(id, conn) -> (++) (id:conn)) [] lightList
    let fullLightMap = completeConnections $ Map.fromList (map (\id -> (id, Map.findWithDefault [] id lightMap)) fullLightList)
    print $ findCenterElement fullLightMap
    where
        parse :: String -> (Int, [Int])
        parse = parse' . (split '-')
            where
                parse' :: [String] -> (Int, [Int])
                parse' (id:conn:_) = ((asInt id), (map asInt (split ',' conn)))
                parse' _ = (0, [])

completeConnections :: Map Int [Int] -> Map Int [Int]
completeConnections incompleteLightMap = Map.mapWithKey completor incompleteLightMap
    where
        completor :: Int -> [Int] -> [Int]
        completor key list = Map.foldrWithKey (\k x ks -> if List.elem key x then k:ks else ks) list incompleteLightMap

findCenterElement :: Map Int [Int] -> Int
findCenterElement lightMap = findCenterElement' (constructDistanceMap findCorners)
    where
        -- corners will have exactly two neighbours: one vertical and one horizontal
        findCorners :: [Int]
        findCorners = Map.foldrWithKey (\k x ks -> if length x == 2 then k:ks else ks) [] lightMap

        findCenterElement' :: Map Int Int -> Int
        findCenterElement' distanceMap = fst ((filter (\(_, v) -> v == maxValue) (Map.toList distanceMap)) !! 0) -- guaranteed to exist so go my partial `!!` (lol)
            where
                maxValue = List.maximum . values $ distanceMap

                values :: Map Int Int -> [Int]
                values m = map snd (Map.toList m)

        constructDistanceMap :: [Int] -> Map Int Int
        constructDistanceMap epicenters = constructDistanceMap' (map (\i -> (i, 0)) epicenters) Map.empty
            where
                constructDistanceMap' :: [(Int, Int)] -> Map Int Int -> Map Int Int
                constructDistanceMap' [] m = m
                constructDistanceMap' ((id, distance):q) m 
                    | Map.member id m = constructDistanceMap' q m
                    | True = constructDistanceMap' (q ++ nextQueueValues) (Map.insert id distance m)
                    where
                        adjacentLights = Map.findWithDefault [] id lightMap
                        adjacentUnexploredLights = filter (\id -> not $ Map.member id m) adjacentLights
                        nextQueueValues = map (\id -> (id, distance + 1)) adjacentUnexploredLights

split :: Eq a => a -> [a] -> [[a]]
split a b = reverse . (map reverse) $ (split' False [] a b)
    where
        split' :: Eq a => Bool -> [[a]] -> a -> [a] -> [[a]]
        split' _ result _ [] = result
        split' next result rule (current:others)
            | current == rule = split' True result rule others
            | True = split' False resultManipulator rule others
            where
                resultManipulator = if next then [current]:result
                    else let (first, rest) = unpack result in (current:first):rest
                        where
                            unpack :: [[a]] -> ([a], [[a]])
                            unpack (x:xs) = (x, xs)
                            unpack _ = ([], [])

asInt :: String -> Int
asInt x = read x :: Int