if (args.Length != 2 || args[0] != "magnet_parse" || !args[1].StartsWith("magnet:?", StringComparison.Ordinal))
    throw new ArgumentException("Usage: magnet_parse <magnet-link>");
var parameters = new Dictionary<string, string>();
foreach (var field in args[1][8..].Split('#', 2)[0].Split('&'))
{
    var pair = field.Split('=', 2);
    parameters[Uri.UnescapeDataString(pair[0].Replace('+', ' '))] = Uri.UnescapeDataString((pair.Length == 2 ? pair[1] : "").Replace('+', ' '));
}
var topic = parameters.GetValueOrDefault("xt", "");
if (!topic.StartsWith("urn:btih:", StringComparison.Ordinal) || topic.Length <= 9)
    throw new ArgumentException("A BitTorrent info hash is required");
Console.WriteLine("Tracker URL: " + parameters.GetValueOrDefault("tr", ""));
Console.WriteLine("Info Hash: " + topic[9..]);
