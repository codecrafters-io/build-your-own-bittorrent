import Data.Char (chr)
import Data.List (stripPrefix)
import qualified Data.ByteString.Char8 as B
import Numeric (readHex)
import System.Environment (getArgs)
import System.Exit (die)

split :: Char -> String -> [String]
split delimiter text = case break (== delimiter) text of
    (part, []) -> [part]
    (part, _:rest) -> part : split delimiter rest

decode :: String -> String
decode [] = []
decode ('+':rest) = ' ' : decode rest
decode ('%':a:b:rest) = case readHex [a,b] of
    [(value, "")] -> chr value : decode rest
    _ -> error "Invalid percent escape"
decode (character:rest) = character : decode rest

main :: IO ()
main = do
    args <- getArgs
    case args of
        ["magnet_parse", link] -> case stripPrefix "magnet:?" link of
            Nothing -> die "Expected a magnet URI"
            Just query -> do
                let fields = map (\field -> let (key, value) = break (== '=') field in (decode key, decode (drop 1 value))) (split '&' (takeWhile (/= '#') query))
                let topic = maybe "" id (lookup "xt" fields)
                case stripPrefix "urn:btih:" topic of
                    Just hash | not (null hash) -> do
                        B.putStrLn (B.pack ("Tracker URL: " ++ maybe "" id (lookup "tr" fields)))
                        B.putStrLn (B.pack ("Info Hash: " ++ hash))
                    _ -> die "A BitTorrent info hash is required"
        _ -> die "Usage: magnet_parse <link>"
