import qualified Data.Map.Strict as Map
import qualified Data.Set as Set

data Instruction = At (Int, Int) | From (Int, Int) String | Between String String deriving (Show)
type InstructionMap = Map.Map String Instruction
type PositionMap = Map.Map String (Int, Int)

main :: IO ()
main = do
    input <- readFile "input"
    let instructions = Map.fromList (map parseLine (lines input))
        ((i, j), _) = search instructions "SHOVEL" Map.empty
    putStrLn $ (show i ++ "," ++ show j)

parseLine :: String -> (String, Instruction)
parseLine line = case words line of
    [id, "is", "at", posStr] -> (id, At (parsePosition posStr))
    [id, "is", offStr, "from", id2] -> (id, From (parsePosition offStr) id2)
    [id, "is", "between", id2, "and", id3] -> (id, Between id2 id3)
    otherwise -> error ("Error parsing: " ++ line)

parsePosition :: String -> (Int, Int)
parsePosition str = (read a, read b)
    where (a, _:b) = break (==',') $ filter (/='+') str

search :: InstructionMap -> String -> PositionMap -> ((Int, Int), PositionMap)
search instructions id positions = case Map.lookup id positions of
    Just pos -> (pos, positions)
    Nothing -> case instructions Map.! id of
        At pos -> (pos, Map.insert id pos positions)
        From (di, dj) id2 -> (pos, Map.insert id pos positions2)
            where
                ((i2, j2), positions2) = search instructions id2 positions
                pos = (i2 + di, j2 + dj)
        Between id2 id3 -> (pos, Map.insert id pos positions3)
            where
                ((i2, j2), positions2) = search instructions id2 positions
                ((i3, j3), positions3) = search instructions id3 positions2
                pos = (div (i2 + i3) 2, div (j2 + j3) 2)
