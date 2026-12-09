use std::env;

fn main() -> anyhow::Result<()> {
    let args: Vec<String> = env::args().collect();
    anyhow::ensure!(args.len() == 3 && args[1] == "magnet_parse", "Usage: magnet_parse <link>");
    let uri = reqwest::Url::parse(&args[2])?;
    anyhow::ensure!(uri.scheme() == "magnet", "Expected a magnet URI");
    let parameters: Vec<_> = uri.query_pairs().collect();
    let topic = parameters.iter().find(|(key, _)| key == "xt").map(|(_, value)| value.as_ref()).unwrap_or("");
    let hash = topic.strip_prefix("urn:btih:").filter(|hash| !hash.is_empty()).ok_or_else(|| anyhow::anyhow!("A BitTorrent info hash is required"))?;
    let tracker = parameters.iter().find(|(key, _)| key == "tr").map(|(_, value)| value.as_ref()).unwrap_or("");
    println!("Tracker URL: {tracker}");
    println!("Info Hash: {hash}");
    Ok(())
}
