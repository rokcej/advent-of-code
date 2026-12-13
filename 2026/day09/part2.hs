import Data.Array
import Data.Maybe (fromMaybe, listToMaybe)
import qualified Data.Set as Set
import qualified Data.Binary.Get as Set
import Data.List (tails)

data Dir = L | R | U | D deriving(Show, Eq)
data Trace = LeftRight | UpDown | LeftUp | LeftDown | RightUp | RightDown deriving(Show, Eq)
data Cell = Obstruction | Damaged | Trace Trace deriving(Show, Eq)

type Grid = Array (Int, Int) Cell

main :: IO ()
main = do
    input <- readFile "input"
    let grid = parseInput input
        damagedPositions = [pos | (pos, Damaged) <- assocs grid]
        deducedGrid = deduceGrid grid damagedPositions

        (startPos, startDir) = head [(pos, head $ traceDirs t) | (pos, Trace t) <- assocs deducedGrid]
        secondPos = (iStart + di, jStart + dj)
            where (iStart, jStart) = startPos
                  (di, dj) = getDirOffset startDir
        unseen = Set.fromList [pos | (pos, cell) <- assocs deducedGrid, cell /= Obstruction, pos /= startPos]
        Just traversedGrid = traverseGrid deducedGrid startPos secondPos (invertDir startDir) unseen
    print $ getGridCost traversedGrid

traverseGrid :: Grid -> (Int, Int) -> (Int, Int) -> Dir -> Set.Set (Int, Int) -> Maybe Grid
traverseGrid grid startPos pos prevDir unseen
    | pos == startPos = if Set.null unseen then Just grid else Nothing
    | otherwise = case grid ! pos of
        Trace trace -> traverseGrid grid startPos (i+di, j+dj) (invertDir nextDir) (Set.delete pos unseen)
            where
                [nextDir] = filter (/=prevDir) $ traceDirs trace
                (di, dj) = getDirOffset nextDir
        Damaged -> listToMaybe [traversal | Just traversal <- traversals]
            where
                traces = filter (\t -> containsDir t prevDir) $ deduceTraces grid pos
                traversals = [traverseGrid nextGrid startPos (i+di, j+dj) (invertDir nextDir) (Set.delete pos unseen) 
                    | trace <- traces,
                    let [nextDir] = filter (/=prevDir) $ traceDirs trace
                        (di, dj) = getDirOffset nextDir
                        nextGrid = grid // [(pos, Trace trace)]]
    where
        (i, j) = pos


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

deduceTraces :: Grid -> (Int, Int) -> [Trace]
deduceTraces grid (i, j)
    | [dir1, dir2] <- definite   = [getTrace dir1 dir2]
    | [dir1] <- definite, length indefinite >=1 = [getTrace dir1 dir2 | dir2 <- indefinite, dir2 /= dir1]
    | length indefinite >= 2 = [getTrace dir1 dir2 | (dir1:rest) <- tails indefinite, dir2 <- rest]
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

traceDirs :: Trace -> [Dir]
traceDirs LeftRight = [L, R]
traceDirs UpDown    = [U, D]
traceDirs LeftUp    = [L, U]
traceDirs LeftDown  = [L, D]
traceDirs RightUp   = [R, U]
traceDirs RightDown = [R, D]

containsDir :: Trace -> Dir -> Bool
containsDir trace dir = elem dir (traceDirs trace)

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
