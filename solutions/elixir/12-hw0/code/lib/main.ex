defmodule CLI do
  def main(["magnet_parse", link]) do
    uri = URI.parse(link)
    unless uri.scheme == "magnet" && is_binary(uri.query), do: raise("Expected a magnet URI")
    parameters = URI.decode_query(uri.query)
    "urn:btih:" <> hash = Map.fetch!(parameters, "xt")
    if hash == "", do: raise("A BitTorrent info hash is required")
    IO.puts("Tracker URL: #{Map.get(parameters, "tr", "")}")
    IO.puts("Info Hash: #{hash}")
  end

  def main(_), do: raise("Usage: magnet_parse <link>")
end
