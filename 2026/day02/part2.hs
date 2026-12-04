import Data.List (sort, group, maximumBy, elemIndex)
import Data.Ord (comparing)

main :: IO ()
main = do
    input <- readFile "input"
    let program = head (lines input)
        ids = map parseColor program
        groups = group (sort ids)
        counts = map (\xs -> (head xs, length xs)) groups
    print (reorder 0 counts)

-- red (r), orange (o), yellow (y), green (g), blue (b), violet (v)
colors :: String
colors = "roygbv"

parseColor :: Char -> Int
parseColor c = case elemIndex c colors of
    Just i -> i
    Nothing -> error ("Invalid color: " ++ [c])

cycleSize :: Int
cycleSize = length colors

distance :: Int -> Int -> Int
distance i j = 1 + mod (j - i - 1) cycleSize

reorder :: Int -> [(Int, Int)] -> Int
reorder pos [] = pos
reorder pos counts = reorder newPos (filter ((>0) . snd) newCounts)
    where
        i = mod pos cycleSize
        jBest = fst $ maximumBy (comparing ((distance i) . fst)) counts
        newPos = pos + (distance i jBest)
        newCounts = map (\(j, c) -> if j == jBest then (j, c - 1) else (j, c)) counts
