# WritCrateLite

Compare the Auction House cost of completing Craftsman's Writs and Waylaid
Crates in **World of Warcraft: Forever**.

1. Close WoW and extract the ZIP into `_forever_/Interface/AddOns/`.
2. Enable WritCrateLite and update prices in your preferred Auction House addon.
3. Type `/wcl` to open the comparison. Filter by Writs or Crates, search by
   English name or item ID, and select a row to see its requirements. Hover a
   supported item in your bags or open its chat link for a quick estimate.

Click **Price** in the comparison window to switch between available providers.
WritCrateLite remembers your choice and uses one provider per comparison.
When your preferred provider is unavailable, it checks AuctionPriceLite,
Auctionator, then TradeSkillMaster. With no price provider, you can still
browse requirements and see known turn-in zones. Click **Refresh** or reopen
the window after updating prices in an external addon.

| Provider | Estimate | Average column |
| --- | --- | --- |
| AuctionPriceLite 0.2.0+ | Saved minimum unit buyout | Quantity-weighted unit asking price from the last full scan |
| Auctionator | Last scanned unit price | Unavailable |
| TradeSkillMaster | `DBMinBuyout` | `DBMarket`, TSM's weighted historical market value |

Writ tooltips also show the turn-in zone. For a quest ready to turn in, the
tooltip uses the game's destination waypoint when it identifies a zone.
Other writs use the bundled turn-in data and display **Unknown** when a
destination is unavailable.

The comparison multiplies each unit quote by the required quantity and sorts
by estimated completion cost. Each crate accepts one bundle. Its row shows
the cheapest priced bundle and the average or market value of that same
bundle. If only average or market quotes are available, it shows the cheapest
bundle using those quotes. The details pane shows all alternatives. A dash
means a required quote is missing or the provider lacks that metric.

Costs assume you already have the writ or crate. Check **Include writ or crate
purchase** in the comparison window to add its saved Auction House price.
Estimates price the full required quantity at the saved unit rate. Actual
buyouts can vary with listing availability, stack size and newer prices.

Existing AuctionPriceLite scans and lookups keep supplying minimum prices.
A fresh full scan supplies the averages. The addon uses AuctionPriceLite's
active region, ruleset and faction market.

## Data and license

Writ requirements come from [Craftman's Helper's Forever writ catalog](https://github.com/emsw0rth/craftmanshelper/blob/main/CraftmansHelper/Data/Writs.lua)
(GPL-3.0). Crate data from [ForeverDB.net](https://foreverdb.net), client build
1.60.1.70938. See [NOTICE.txt](NOTICE.txt) and [LICENSE](LICENSE).

Turn-in maps were checked against [QuestieDB Forever 1.1.2](https://www.curseforge.com/wow/addons/questiedb),
the [Wowhead Forever writ guide and player reports](https://www.wowhead.com/forever/guide/professions/craftsmans-writs-overview-recipes-rewards),
and [Craftman's Helper's recorded turn-ins](https://github.com/emsw0rth/craftmanshelper/blob/main/CraftmansHelper/Data/TurnIns.lua).
