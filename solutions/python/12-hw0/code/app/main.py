import argparse
from urllib.parse import parse_qs, urlsplit

parser = argparse.ArgumentParser()
parser.add_argument("command", choices=["magnet_parse"])
parser.add_argument("link")
args = parser.parse_args()
uri = urlsplit(args.link)
if uri.scheme != "magnet":
    raise ValueError("Expected a magnet URI")
parameters = parse_qs(uri.query)
topic = parameters.get("xt", [""])[0]
if not topic.startswith("urn:btih:") or not topic[9:]:
    raise ValueError("A BitTorrent info hash is required")
print("Tracker URL:", parameters.get("tr", [""])[0])
print("Info Hash:", topic[9:])
