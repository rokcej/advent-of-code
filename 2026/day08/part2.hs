main :: IO ()
main = do
    input <- readFile "input"
    let (seed, passStartRaw, passLen) = parseInput input
        passStart = passStartRaw + 100000000000000
        passIndices = [passStart .. passStart + passLen - 1]
        seedIndices = map (getSeedIndex (length seed)) passIndices
    putStrLn $ map (seed !!) seedIndices

parseInput :: String -> (String, Int, Int)
parseInput input = (seed, read startStr - 1, read lenStr)
    where [seed, startStr, lenStr] = map (last . words) (take 3 (lines input))

getStep :: Int -> Int -> Int
getStep seedLen i 
    | i < seedLen = 0
    | otherwise = ceiling $ arithmeticSumInv (i - seedLen + 1)

arithmeticSumInv :: Int -> Double
arithmeticSumInv s = (sqrt (8 * fromIntegral s + 1) - 1) / 2

arithmeticSum :: Int -> Int
arithmeticSum n = div (n * (n + 1)) 2

getSeedIndex :: Int -> Int -> Int
getSeedIndex seedLen i
    | i < seedLen = i
    | otherwise = getSeedIndex seedLen (step - 1 + stepOffset)
        where
            step = getStep seedLen i
            stepOffset = (arithmeticSum step) - i + seedLen - 1
