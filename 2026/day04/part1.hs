main :: IO ()
main = do
    input <- readFile "input"
    print $ sum $ map getCost (lines input)

-- red (r), orange (o), yellow (y), green (g), blue (b), violet (v)
colors :: String
colors = "roygbv"

getCost :: String -> Int
getCost barcode = head (costs ++ [length barcode])
    where
        sizes = [1..(length barcode) - 1]
        costs = dropWhile (\size -> not $ any (isValid barcode) (matchTokens (take size barcode))) sizes

matchTokens :: String -> [String]
matchTokens tokens = getCombinations [""] (map matchToken tokens)

getCombinations :: [String] -> [String] -> [String]
getCombinations prefixes [] = prefixes
getCombinations prefixes (pool:pools) = getCombinations newPrefixes pools
    where newPrefixes = [prefix ++ [color] | prefix <- prefixes, color <- pool]

matchToken :: Char -> [Char]
matchToken '?' = colors
matchToken token = [token]

isValid :: String -> String -> Bool
isValid barcode "" = False
isValid barcode instructions = and (zipWith (\b p -> b == '?' || b == p) barcode print)
    where print = take (length barcode) (cycle instructions)

