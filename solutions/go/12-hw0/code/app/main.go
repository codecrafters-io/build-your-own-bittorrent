package main

import (
	"fmt"
	"net/url"
	"os"
	"strings"
)

func main() {
	if len(os.Args) != 3 || os.Args[1] != "magnet_parse" {
		panic("Usage: magnet_parse <link>")
	}
	uri, err := url.Parse(os.Args[2])
	if err != nil {
		panic(err)
	}
	if uri.Scheme != "magnet" {
		panic("Expected a magnet URI")
	}
	parameters, err := url.ParseQuery(uri.RawQuery)
	if err != nil {
		panic(err)
	}
	topic := parameters.Get("xt")
	if !strings.HasPrefix(topic, "urn:btih:") || len(topic) <= 9 {
		panic("A BitTorrent info hash is required")
	}
	fmt.Println("Tracker URL:", parameters.Get("tr"))
	fmt.Println("Info Hash:", strings.TrimPrefix(topic, "urn:btih:"))
}
