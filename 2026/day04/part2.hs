main :: IO ()
main = do
    input <- readFile "input"
    print $ getCost $ concat $ lines input

-- red (r), orange (o), yellow (y), green (g), blue (b), violet (v)
colors :: String
colors = "roygbv"

getCost :: String -> Int
getCost barcode = head (costs ++ [maxSize])
    where
        maxSize = length barcode
        testSizes = [1..maxSize - 1]
        costs = dropWhile (\s -> not $ test s (drop s barcode) (take s barcode)) testSizes

test :: Int -> String -> String -> Bool
test size "" pattern = True
test size barcode pattern =
    case merged of
        Just newPattern -> test size (drop size barcode) newPattern
        Nothing -> False
    where
        pairs = zip (take size barcode) pattern
        merged = sequence $ map (uncurry merge) pairs

merge :: Char -> Char -> Maybe Char
merge '?' c = Just c
merge c '?' = Just c
merge c1 c2 = if c1 == c2 then Just c1 else Nothing
