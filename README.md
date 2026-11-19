# WritCrateLite

WritCrateLite ranks Craftsman's Writs and Waylaid Crates by estimated Auction House completion cost in **World of Warcraft: Forever**. Item tooltips show the costs, and writ tooltips show the turn-in zone when available.

[Download WritCrateLite.zip](https://github.com/git-adin/WritCrateLite/releases/latest/download/WritCrateLite.zip) and extract it into `_forever_/Interface/AddOns/`. The ZIP contains WritCrateLite. Type `/wcl` to browse. For prices, install any supported provider separately and use the **Price** button to switch between available providers.

See the [addon guide](WritCrateLite/README.md) for pricing, settings and data sources.

## Development

```sh
python -m pip install --target .tools -r tests/requirements.txt
python tests/test_writ_crate.py
python tests/test_package.py
python tools/package.py
```

The standalone tests use mocked providers. To test the pricing API and refresh
events against the real AuctionPriceLite source, provide its checkout path.

```sh
python tests/check_pricing_integration.py --auction-checkout ../AuctionPriceLite
```

The package command writes a versioned ZIP, a byte-identical `WritCrateLite.zip`,
and `SHA256SUMS.txt` under `dist/`. To check a release tag, pass
`--tag v<version>` using the version in the TOC.
