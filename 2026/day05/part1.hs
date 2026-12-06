import Data.Char (digitToInt)
import qualified Data.Set as Set

main :: IO ()
main = do
    input <- readFile "input"
    let buttons = map parseButton (words input)
    print $ sum $ getUniqueStates buttons 3 0

data Button = Append Int | Multiply Int | Divide Int | Replace Char Char | Octal | Backspace

parseButton :: String -> Button
parseButton ['[', a, ']'] = Append (digitToInt a)
parseButton ['[', '*', a, ']'] = Multiply (digitToInt a)
parseButton ['[', '/', a, ']'] = Divide (digitToInt a)
parseButton ['[', a, '-', '>', b, ']'] = Replace a b
parseButton "[oct]" = Octal
parseButton "[bksp]" = Backspace
parseButton button = error $ "Unknown button: " ++ button

getUniqueStates :: [Button] -> Int -> Int -> Set.Set Int
getUniqueStates buttons 0 state = Set.singleton state
getUniqueStates buttons remaining state = foldl' Set.union (Set.singleton state) recursive
    where
        newStates = map (pressButton state) buttons
        recursive = map (getUniqueStates buttons (remaining - 1)) newStates

pressButton :: Int -> Button -> Int
pressButton state button =
    case button of
        Append a -> (state * 10) + a
        Multiply a -> state * a
        Divide a -> div state a
        Replace a b -> getReplaced state a b
        Octal -> getOctal state 0 0
        Backspace -> div state 10

getReplaced :: Int -> Char -> Char -> Int
getReplaced state a b = read $ map (\c -> if c == a then b else c) (show state)

getOctal :: Int -> Int -> Int -> Int
getOctal 0 output depth = output
getOctal input output depth = getOctal quotient (output + remainder * (10 ^ depth)) (depth + 1)
    where
        remainder = mod input 8
        quotient = div input 8
