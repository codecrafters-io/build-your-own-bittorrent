require "uri"

unless ARGV.length == 2 && ARGV[0] == "magnet_parse"
  abort "Usage: magnet_parse <link>"
end
uri = URI.parse(ARGV[1])
abort "Expected a magnet URI" unless uri.scheme == "magnet"
parameters = URI.decode_www_form(uri.query || "").to_h
topic = parameters.fetch("xt", "")
abort "A BitTorrent info hash is required" unless topic.start_with?("urn:btih:") && topic.length > 9
puts "Tracker URL: #{parameters.fetch("tr", "")}"
puts "Info Hash: #{topic[9..]}"
