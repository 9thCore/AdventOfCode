import Data.Map (Map)
import Data.Set (Set)
import qualified Data.Map as Map (fromList, toList, mapWithKey, foldrWithKey, findWithDefault, empty, member, insert, elems, singleton, assocs)
import qualified Data.List as List (nub, maximum, elem, tails)
import qualified Data.Set as Set (insert, member, fromList)

main :: IO ()
main = do
    raw <- readFile "input.txt"
    let lightList = (map parse) . lines $ raw
    let lightMap = Map.fromList lightList
    let fullLightList = List.nub $ foldr (\(id, conn) -> (++) (id:conn)) [] lightList
    let fullLightMap = completeConnections $ Map.fromList (map (\id -> (id, Map.findWithDefault [] id lightMap)) fullLightList)
    let distanceMap = constructDistanceMap fullLightMap [(findCorner fullLightMap)]
    let positionMap = getPositionMap fullLightMap (findCorner fullLightMap)
    let [p1, p2, p3, pDesired] = map (\id -> Map.findWithDefault (-1, -1) id positionMap) [1, 2, 3, 2026]
    let (angle, scale) = findAngleAndXYFlip (p1, p2, p3)
    let (x, y) = transform pDesired p1 (requiredCoordinates 1) angle scale
    putStrLn $ show (round y) ++ "," ++ show (round x)
    where
        parse :: String -> (Int, [Int])
        parse = parse' . (split '-')
            where
                parse' :: [String] -> (Int, [Int])
                parse' (id:conn:_) = (asInt id, map asInt (split ',' conn))
                parse' _ = (0, [])

completeConnections :: Map Int [Int] -> Map Int [Int]
completeConnections incompleteLightMap = Map.mapWithKey completor incompleteLightMap
    where
        completor :: Int -> [Int] -> [Int]
        completor key list = Map.foldrWithKey (\k x ks -> if List.elem key x then k:ks else ks) list incompleteLightMap

-- corners will have exactly two neighbours: one vertical and one horizontal
-- but find only one
findCorner :: Map Int [Int] -> Int
findCorner lightMap = (Map.foldrWithKey (\k x ks -> if length x == 2 then k:ks else ks) [] lightMap) !! 0

requiredCoordinates :: Int -> (Int, Int)
requiredCoordinates 1 = (30, 47)
requiredCoordinates 2 = (59, 29)
requiredCoordinates 3 = (35, 56)
-- requiredCoordinates 1 = (20, 11)
-- requiredCoordinates 2 = (22, 10)
-- requiredCoordinates 3 = (20, 12)
requiredCoordinates _ = error "-"

distance :: Int -> Int -> (Int, Int)
distance i j = (abs (fst x - fst y), abs (snd x - snd y))
    where
        x = requiredCoordinates i
        y = requiredCoordinates j

transform :: (Int, Int) -> (Int, Int) -> (Int, Int) -> Double -> (Int, Int) -> (Double, Double)
transform (x, y) (anchorx, anchory) (realx, realy) angle (sx, sy) = (fromIntegral realx + rotx, fromIntegral realy + roty)
    where
        (vecx, vecy) = (fromIntegral (x - anchorx), fromIntegral (y - anchory))
        (sinx, cosx) = (sin angle, cos angle)
        (rsx, rsy) = (fromIntegral sx, fromIntegral sy)
        (rotx, roty) = (rsx * vecx * cosx - rsy * vecy * sinx, rsx * vecx * sinx + rsy * vecy * cosx)

findAngleAndXYFlip :: ((Int, Int), (Int, Int), (Int, Int)) -> (Double, (Int, Int))
findAngleAndXYFlip (p1, p2, p3)
    | isScaleValid (1, 1) = solution (1, 1)
    | isScaleValid (1, -1) = solution (1, -1)
    | isScaleValid (-1, 1) = solution (-1, 1)
    | isScaleValid (-1, -1) = solution (-1, -1)
    | True = error "uhoh"
    where
        tangentFor :: (Int, Int) -> (Int, Int) -> (Int, Int) -> Int -> Int -> (Int, Int)
        tangentFor (sx, sy) (x1, y1) (x2, y2) idx1 idx2 = ((-y * sy * targetX + x * sx * targetY), (x * sx * targetX + y * sy * targetY))
            where
                (x, y) = (x1 - x2, y1 - y2)
                ((targetX1, targetY1), (targetX2, targetY2)) = (requiredCoordinates idx1, requiredCoordinates idx2)
                (targetX, targetY) = (targetX1 - targetX2, targetY1 - targetY2)
        
        solution :: (Int, Int) -> (Double, (Int, Int))
        solution scale = (atan2 y x, scale)
            where
                (yi, xi) = tangentFor scale p1 p2 1 2
                (y, x) = (fromIntegral yi, fromIntegral xi)
                
        isScaleValid :: (Int, Int) -> Bool
        isScaleValid scale = all fracEquals (pairs tangents)
            where
                tangents = [tangentFor scale p1 p2 1 2, tangentFor scale p1 p3 1 3, tangentFor scale p2 p3 2 3]

                fracEquals :: ((Int, Int), (Int, Int)) -> Bool
                fracEquals ((0, _), (0, _)) = True
                fracEquals ((_, 0), (_, 0)) = True
                fracEquals ((_, 0), _) = False
                fracEquals ((0, _), _) = False
                fracEquals (_, (_, 0)) = False
                fracEquals (_, (0, _)) = False
                fracEquals ((x1, y1), (x2, y2)) = (x1 `div` gcd1, y1 `div` gcd1) == (x2 `div` gcd2, y2 `div` gcd2)
                    where (gcd1, gcd2) = (gcd x1 y1, gcd x2 y2)

constructDistanceMap :: Map Int [Int] -> [Int] -> Map Int Int
constructDistanceMap lightMap epicenters = constructDistanceMap' (map (\i -> (i, 0)) epicenters) Map.empty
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

getPositionMap :: Map Int [Int] -> Int -> Map Int (Int, Int)
getPositionMap lightMap epicenter = Map.fromList (map (\(k, v) -> (v, k)) (Map.assocs (foldl' (flip populate) edgePopulatedMap iterator)))
    where
        iterator = [(x, y) | x <- [1..50], y <- [1..50]]

        next :: Int -> [Int]
        next id = Map.findWithDefault [] id lightMap

        edgePopulatedMap :: Map (Int, Int) Int
        edgePopulatedMap = go initialQueue initialSet (Map.singleton (0, 0) epicenter)
            where
                initialQueue = zip [(0, 1), (1, 0)] (next epicenter)
                initialSet = Set.fromList (epicenter:(next epicenter))

                go :: [((Int, Int), Int)] -> Set Int -> Map (Int, Int) Int -> Map (Int, Int) Int
                go []  _ m = m
                go (((x, y), id):q) s m
                    | Map.member (x, y) m = go q s m
                    | length (next id) == 2 = go q (Set.insert id s) (Map.insert (x, y) id m)
                    | True = go (q ++ nextQueueValues) (Set.insert id s) (Map.insert (x, y) id m)
                    where
                        adjacentLights = next id
                        edgeLights = filter validLight adjacentLights
                        unexploredEdgeLights = filter (\id -> not $ Set.member id s) edgeLights
                        nextQueueValues = map nextPosition unexploredEdgeLights
                        nextPosition id
                            | x == 0 = ((x, y + 1), id)
                            | True = ((x + 1, y), id)
                        validLight id' = let adjacency = length (next id') in adjacency == 3 || adjacency == 2

        populate :: (Int, Int) -> Map (Int, Int) Int -> Map (Int, Int) Int
        populate (x, y) m
            | null potential = m
            | True = Map.insert (x, y) (potential !! 0) m
            where
                above = next $ Map.findWithDefault (-1) (x, y - 1) m
                left = next $ Map.findWithDefault (-1) (x - 1, y) m
                potential = filter (\id -> List.elem id left && (not $ List.elem id (Map.elems m))) above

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

pairs :: [a] -> [(a, a)]
pairs l = [(x, y) | (x:ys) <- List.tails l, y <- ys]