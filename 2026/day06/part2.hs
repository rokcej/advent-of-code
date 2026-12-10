import Data.Array.Unboxed
import qualified Data.Map.Strict as Map
import qualified Data.Set as Set

type Graph = Map.Map Int (Set.Set Int)
type Grid = UArray (Int, Int) Int

main :: IO ()
main = do
    input <- readFile "input"
    let graph = foldl' parseLine Map.empty (lines input)
        size = floor $ sqrt $ fromIntegral $ length $ Map.keys graph
        (corner, neighbors) = head $ filter (\(a, bs) -> Set.size bs == 2) (Map.toList graph)
        [neigh1, neigh2] = Set.toList neighbors
        gridEmpty = listArray ((0, 0), (size - 1, size - 1)) (repeat (-1)) :: Grid
        gridInit = gridEmpty // [((0, 0), corner), ((0, 1), neigh1), ((1, 0), neigh2)]
        seen = Set.fromList [corner, neigh1, neigh2]
        frontier = Set.fromList [(0, 2), (1, 1), (2, 0)]
        gridFinal = buildGrid graph gridInit seen frontier
        center = gridFinal ! (div size 2, div size 2)
        -- Part 2 --
        targets = [((47, 30), 1), ((29, 59), 2), ((56, 35), 3)]
        rotations = [id, rotateGrid, (rotateGrid . rotateGrid), (rotateGrid . rotateGrid . rotateGrid)]
        transformations = [(rots . flips) | rots <- rotations, flips <- [id, flipGrid]]
        transformedGrids = map (\t -> t gridFinal) transformations
        transformedOffsets = map (getOffset targets) transformedGrids
        (transformedGrid, transformedOffset) = head $ [(g, o) | (g, Just o) <- (zip transformedGrids transformedOffsets)]
        (y2026, x2026) = head [addTuples p transformedOffset | (p, id) <- assocs transformedGrid, id == 2026]
    putStrLn (show y2026 ++ "," ++ show x2026)

parseLine :: Graph -> String -> Graph
parseLine graph line = foldl' (\g n -> insertEdge g node n) graph neighbors
    where
        replaceDelimiter c = if c == '-' || c == ',' then ' ' else c
        (node:neighbors) = map read (words $ map replaceDelimiter line)

insertEdge :: Graph -> Int -> Int -> Graph
insertEdge graph a b =
    Map.insertWith Set.union b (Set.singleton a) $ Map.insertWith Set.union a (Set.singleton b) graph

buildGrid :: Graph -> Grid -> Set.Set Int -> Set.Set (Int, Int) -> Grid
buildGrid graph grid seen frontier
    | Set.null frontier = grid
    | otherwise = buildGrid graph newGrid newSeen newFrontier
        where
            frontierList = Set.toList frontier
            frontierNeighs = map (getGridNeighs grid) frontierList
            getIntersection = (\ns -> Set.difference (foldl1 Set.intersection $ map (graph Map.!) ns) seen)
            intersections = map getIntersection frontierNeighs
            (pos, candidateSet) = head $ filter (\(_, s) -> Set.size s == 1) $ zip frontierList intersections
            candidate = Set.findMin candidateSet
            newGrid = grid // [(pos, candidate)]
            newSeen = Set.insert candidate seen
            frontierAdditions = filter (\p -> (newGrid ! p) < 0) (getGridNeighIdxs grid pos)
            newFrontier = Set.union (Set.delete pos frontier) (Set.fromList frontierAdditions)

getGridNeighs :: Grid -> (Int, Int) -> [Int]
getGridNeighs grid pos = filter (>=0) $ map (grid !) (getGridNeighIdxs grid pos)

getGridNeighIdxs :: Grid -> (Int, Int) -> [(Int, Int)]
getGridNeighIdxs grid (y, x) = filter (inRange (bounds grid)) [(y, x - 1), (y, x + 1), (y - 1, x), (y + 1, x)]

rotateGrid :: Grid -> Grid
rotateGrid grid = ixmap (bounds grid) (\(y, x) -> (maxIdx - x, y)) grid
    where (_, (maxIdx, _)) = bounds grid

flipGrid :: Grid -> Grid
flipGrid grid = ixmap (bounds grid) (\(y, x) -> (y, maxIdx - x)) grid
    where (_, (maxIdx, _)) = bounds grid

getOffset :: [((Int, Int), Int)] -> Grid -> Maybe (Int, Int)
getOffset (target:targets) grid = if matches then Just offset else Nothing
    where
        offset = getOffsetSingle target grid
        matches = all (\t -> (getOffsetSingle t grid) == offset) targets

getOffsetSingle :: ((Int, Int), Int) -> Grid -> (Int, Int)
getOffsetSingle ((yTarget, xTarget), idTarget) grid =  head [(yTarget - y, xTarget - x) | ((y, x), id) <- assocs grid, id == idTarget]

addTuples (a, b) (c, d) = (a + c, b + d)
