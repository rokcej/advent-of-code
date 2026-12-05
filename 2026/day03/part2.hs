import Data.Array.Unboxed

type Grid = UArray (Int, Int) Bool

main :: IO ()
main = do
    input <- readFile "input"
    let grid = parseGrid input
        (_, (yMax, xMax)) = bounds grid
        trees = [(y, x) | y <- [0..yMax], x <- [0..xMax], isTree grid (y, x)]
    print (countSquares grid 0 trees)

parseGrid :: String -> Grid
parseGrid input = listArray ((0, 0), (h - 1, w - 1)) (map (=='#') (concat rows))
    where
        rows = lines input
        h = length rows
        w = length (head rows)

countSquares :: Grid -> Int -> [(Int, Int)] -> Int
countSquares grid count [] = count
countSquares grid count (tree:trees) = countSquares grid (count + deltaCount) trees
    where
        candidates = map (\tree2 -> isSquare grid tree tree2) trees
        deltaCount = length (filter id candidates)

isSquare :: Grid -> (Int, Int) -> (Int, Int) -> Bool
isSquare grid (y, x) (y2, x2) =
    y2 >= y && x2 > x && -- Avoid counting same square multiple times
    all (isTree grid) [(y, x), (y2, x2), (y2 + dx, x2 - dy), (y + dx, x - dy)]
    where
        dy = y2 - y
        dx = x2 - x

isTree :: Grid -> (Int, Int) -> Bool
isTree grid (y, x) = inRange (bounds grid) (y, x) && grid ! (y, x)
