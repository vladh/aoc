import Data.Function (on)
import Data.List (sortBy)
import Data.Map (Map)
import qualified Data.Map as Map

main :: IO ()
main = do
    contents <- readFile "data/01"
    let labels = map read . words $ contents :: [Int]
    let freqs = sortTuples $ Map.toList $ getFreqs $ labels
    let top = map fst . take 3 $ freqs
    print $ product $ top

getFreqs :: Ord a => [a] -> Map a Int
getFreqs = foldr considerOccurence Map.empty
  where
    considerOccurence = Map.alter inc
    inc Nothing = Just 1
    inc (Just n) = Just $ n + 1

sortTuples :: Ord b => [(a, b)] -> [(a, b)]
sortTuples = sortBy (flip compare `on` snd)
