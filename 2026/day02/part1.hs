import Data.List (elemIndex)

main :: IO ()
main = do
    input <- readFile "input"
    let program = head (lines input)
        ids = map parseColor program
    print (simulate 0 ids)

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

simulate :: Int -> [Int] -> Int
simulate pos [] = pos
simulate pos (j:js) = simulate (pos + distance i j) js
    where i = mod pos cycleSize
