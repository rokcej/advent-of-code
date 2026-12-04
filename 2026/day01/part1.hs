import Data.List (sort, sortOn, group)

main :: IO ()
main = do
    input <- readFile "input"

    let ids = map read (lines input) :: [Int]
        groups = group (sort ids)
        counts = map (\xs -> (head xs, length xs)) groups
        descendingCounts = reverse $ sortOn snd counts
        result = product (map fst (take 3 descendingCounts))

    print result
