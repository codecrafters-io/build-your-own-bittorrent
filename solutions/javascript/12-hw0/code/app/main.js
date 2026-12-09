const [, , command, link] = process.argv;
if (command !== "magnet_parse" || !link) throw new Error("Usage: magnet_parse <link>");
const uri = new URL(link);
if (uri.protocol !== "magnet:") throw new Error("Expected a magnet URI");
const topic = uri.searchParams.get("xt") ?? "";
if (!topic.startsWith("urn:btih:") || !topic.slice(9)) throw new Error("A BitTorrent info hash is required");
console.log(`Tracker URL: ${uri.searchParams.get("tr") ?? ""}`);
console.log(`Info Hash: ${topic.slice(9)}`);
