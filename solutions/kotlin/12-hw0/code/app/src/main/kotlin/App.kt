import java.net.URLDecoder
import java.nio.charset.StandardCharsets

fun main(args: Array<String>) {
    require(args.size == 2 && args[0] == "magnet_parse" && args[1].startsWith("magnet:?")) { "Usage: magnet_parse <magnet-link>" }
    val parameters = args[1].substring(8).substringBefore('#').split('&').associate { field ->
        val pair = field.split('=', limit = 2)
        URLDecoder.decode(pair[0], StandardCharsets.UTF_8) to URLDecoder.decode(pair.getOrElse(1) { "" }, StandardCharsets.UTF_8)
    }
    val topic = parameters["xt"] ?: ""
    require(topic.startsWith("urn:btih:") && topic.length > 9) { "A BitTorrent info hash is required" }
    println("Tracker URL: ${parameters["tr"] ?: ""}")
    println("Info Hash: ${topic.substring(9)}")
}
