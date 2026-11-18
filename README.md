# WritCrateLite

WritCrateLite ranks Craftsman's Writs and Waylaid Crates by estimated Auction House completion cost in **World of Warcraft: Forever**. Item tooltips show the costs, and writ tooltips show the turn-in zone when available.

[Download WritCrateLite.zip](https://github.com/git-adin/WritCrateLite/releases/latest/download/WritCrateLite.zip) and extract it into `_forever_/Interface/AddOns/`. Type `/wcl` to browse. For prices, enable AuctionPriceLite, Auctionator, or TradeSkillMaster and use the **Price** button to switch between available providers.

See the [addon guide](WritCrateLite/README.md) for pricing, settings and data sources.

## Development

```sh
python -m pip install --target .tools -r tests/requirements.txt
python tests/test_writ_crate.py
```
