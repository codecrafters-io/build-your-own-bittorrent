import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;

public class Main {
    public static void main(String[] args) {
        if (args.length != 2 || !args[0].equals("magnet_parse") || !args[1].startsWith("magnet:?")) {
            throw new IllegalArgumentException("Usage: magnet_parse <magnet-link>");
        }
        var parameters = new HashMap<String, String>();
        for (String field : args[1].substring(8).split("#", 2)[0].split("&")) {
            String[] pair = field.split("=", 2);
            parameters.put(URLDecoder.decode(pair[0], StandardCharsets.UTF_8), URLDecoder.decode(pair.length == 2 ? pair[1] : "", StandardCharsets.UTF_8));
        }
        String topic = parameters.getOrDefault("xt", "");
        if (!topic.startsWith("urn:btih:") || topic.length() <= 9) throw new IllegalArgumentException("A BitTorrent info hash is required");
        System.out.println("Tracker URL: " + parameters.getOrDefault("tr", ""));
        System.out.println("Info Hash: " + topic.substring(9));
    }
}
