main :: IO ()
main = do
    input <- readFile "input"
    let grid = lines input
        h = length grid
        w = length (head grid)
        points = [(x, y) | y <- [0..h-1], x <- [0..w-1]]
    print (countSquares (grid, w, h) 0 points)

countSquares :: ([String], Int, Int) -> Int -> [(Int, Int)] -> Int
countSquares (grid, w, h) count [] = count
countSquares (grid, w, h) count ((x,y):points) = countSquares (grid, w, h) (count + deltaCount) points
    where
        maxSize = min (w - 1 - x) (h - 1 - y)
        candidates = map (\size -> isSquare grid (x, y) size) [1..maxSize]
        deltaCount = length (filter id candidates)

isSquare :: [String] -> (Int, Int) -> Int -> Bool
isSquare grid (x, y) size = all (isTree grid) [(x, y), (x + size, y), (x, y + size), (x + size, y + size)]

isTree :: [String] -> (Int, Int) -> Bool
isTree grid (x, y) = (grid !! y !! x) == '#'
