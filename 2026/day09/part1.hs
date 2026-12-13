import Data.Array
import Data.Maybe (fromMaybe)

data Dir = L | R | U | D deriving(Show, Eq)
data Trace = LeftRight | UpDown | LeftUp | LeftDown | RightUp | RightDown deriving(Show, Eq)
data Cell = Obstruction | Damaged | Trace Trace deriving(Show)

type Grid = Array (Int, Int) Cell

main :: IO ()
main = do
    input <- readFile "input"
    let grid = parseInput input
        damagedPositions = [pos | (pos, Damaged) <- assocs grid]
        newGrid = deduceGrid grid damagedPositions
    print $ getGridCost newGrid

parseInput :: String -> Grid
parseInput input = listArray ((0, 0), (h - 1, w - 1)) (map parseCell (concat rows))
    where
        rows = lines input
        h = length rows
        w = length (head rows)

parseCell :: Char -> Cell
parseCell '#' = Obstruction
parseCell '.' = Damaged
parseCell '|' = Trace UpDown
parseCell '-' = Trace LeftRight
parseCell 'F' = Trace RightDown
parseCell '7' = Trace LeftDown
parseCell 'L' = Trace RightUp
parseCell 'J' = Trace LeftUp

deduceGrid :: Grid -> [(Int, Int)] -> Grid
deduceGrid grid [] = grid
deduceGrid grid damagedPositions
    | length deduced == 0 = grid
    | otherwise = deduceGrid (grid // deduced) undeduced
    where
        candidates = [(pos, deduceTrace grid pos) | pos <- damagedPositions]
        deduced = [(pos, Trace trace) | (pos, Just trace) <- candidates]
        undeduced = [pos | (pos, Nothing) <- candidates]

deduceTrace :: Grid -> (Int, Int) -> Maybe Trace
deduceTrace grid (i, j)
    | [dir1, dir2] <- definite   = Just $ getTrace dir1 dir2
    | [dir1, dir2] <- indefinite = Just $ getTrace dir1 dir2
    | otherwise                  = Nothing
    where
        connections = [(dir, isConnected grid (i + di, j + dj) (invertDir dir))
            | dir <- [L, R, U, D], let (di, dj) = getDirOffset dir]
        definite = map fst $ filter (fromMaybe False . snd) connections
        indefinite = map fst $ filter (fromMaybe True . snd) connections

isConnected :: Grid -> (Int, Int) -> Dir -> Maybe Bool
isConnected grid pos dir
    | not $ inRange (bounds grid) pos = Just False
    | otherwise = case grid ! pos of
        Obstruction -> Just False
        Damaged -> Nothing
        Trace trace -> Just $ containsDir trace dir

containsDir :: Trace -> Dir -> Bool
containsDir trace L = trace == LeftRight || trace == LeftUp || trace == LeftDown
containsDir trace R = trace == LeftRight || trace == RightUp || trace == RightDown
containsDir trace U = trace == UpDown || trace == LeftUp || trace == RightUp
containsDir trace D = trace == UpDown || trace == LeftDown || trace == RightDown

invertDir :: Dir -> Dir
invertDir L = R
invertDir R = L
invertDir U = D
invertDir D = U

getDirOffset :: Dir -> (Int, Int)
getDirOffset L = ( 0, -1)
getDirOffset R = ( 0,  1)
getDirOffset U = (-1,  0)
getDirOffset D = ( 1,  0)

getTrace :: Dir -> Dir -> Trace
getTrace L R = LeftRight
getTrace U D = UpDown
getTrace L U = LeftUp
getTrace L D = LeftDown
getTrace R U = RightUp
getTrace R D = RightDown
getTrace a b
    | a == b = error ("Invalid trace: " ++ show a ++ ", " ++ show b)
    | otherwise = getTrace b a

getGridCost :: Grid -> Int
getGridCost grid = sum [(1 + i + 1000 * j) * (getTraceCost t) | ((i, j), Trace t) <- assocs grid]

getTraceCost :: Trace -> Int
getTraceCost UpDown = 2
getTraceCost LeftRight = 3
getTraceCost RightDown = 5
getTraceCost LeftDown = 7
getTraceCost RightUp = 11
getTraceCost LeftUp = 13
