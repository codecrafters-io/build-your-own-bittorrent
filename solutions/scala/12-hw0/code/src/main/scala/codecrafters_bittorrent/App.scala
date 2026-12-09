package codecrafters_bittorrent

import java.net.URLDecoder
import java.nio.charset.StandardCharsets

@main def main(args: String*): Unit =
  require(args.length == 2 && args(0) == "magnet_parse" && args(1).startsWith("magnet:?"), "Usage: magnet_parse <magnet-link>")
  val parameters = args(1).substring(8).takeWhile(_ != '#').split("&").map { field =>
    val pair = field.split("=", 2)
    URLDecoder.decode(pair(0), StandardCharsets.UTF_8) -> URLDecoder.decode(if pair.length == 2 then pair(1) else "", StandardCharsets.UTF_8)
  }.toMap
  val topic = parameters.getOrElse("xt", "")
  require(topic.startsWith("urn:btih:") && topic.length > 9, "A BitTorrent info hash is required")
  println("Tracker URL: " + parameters.getOrElse("tr", ""))
  println("Info Hash: " + topic.substring(9))
