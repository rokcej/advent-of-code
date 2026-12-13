main :: IO ()
main = do
    input <- readFile "input"
    let (seed, passStart, passLen) = parseInput input
        stringMinLen = passStart + passLen
        string = expand seed stringMinLen 1
        password = take passLen $ drop passStart string
    putStrLn password

parseInput :: String -> (String, Int, Int)
parseInput input = (seed, read startStr - 1, read lenStr)
    where [seed, startStr, lenStr] = map (last . words) (take 3 (lines input))

expand :: String -> Int -> Int -> String
expand string minLen step
    | length string >= minLen = string
    | otherwise = expand (string ++ suffix) minLen (step + 1)
        where suffix = reverse $ take step $ drop (step - 1) string
