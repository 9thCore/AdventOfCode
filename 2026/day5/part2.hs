import Data.Set (Set)
import qualified Data.Set as Set
import qualified Microwave

main :: IO ()
main = readFile "input.txt" >>= \raw -> print . sum . solution $ map Microwave.asButton (words raw)

solution :: [Microwave.Button] -> Set Int
solution btns = explore (Set.singleton 0) 0
    where
        explore :: Set Int -> Int -> Set Int
        explore prev x = if null filtered then prev else foldl' explore nextIterSet filtered
            where
                values = map (Microwave.applyl x) btns
                filtered = filter (\v -> not $ Set.member v prev) values
                nextIterSet = Set.union prev (Set.fromList filtered)