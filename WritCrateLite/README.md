# WritCrateLite

Since the December 8 Forever hotfix, each Craftsman's Writ quest can be
completed once per character. Check your quest completion before buying
materials for another copy of a writ. The add-on shows the delivery
requirements and turn-in location for the writ you are viewing.

[Blizzard's December 8 Forever hotfixes](https://worldofwarcraft.blizzard.com/en-us/news/24315281)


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

| Provider | Estimate | Second column |
| --- | --- | --- |
| AuctionPriceLite with a current stock snapshot | Cheapest scanned units up to the required quantity | Average cost per required material unit |
| AuctionPriceLite with older scan or lookup data | Saved minimum unit buyout × required quantity | Total at the saved scan-wide average, when available |
| Auctionator | Last scanned unit price | Unavailable |
| TradeSkillMaster | `DBMinBuyout` | `DBMarket`, TSM's weighted historical market value |

Writ tooltips also show the turn-in zone. For a quest ready to turn in, the
tooltip uses the game's destination waypoint when it identifies a zone.
Other writs use the bundled turn-in data and display **Unknown** when a
destination is unavailable.

The comparison sorts by estimated completion cost. Each crate accepts one
bundle. Its row shows the cheapest priced bundle and the average or market
value of that same bundle. If only average or market quotes are available, it
shows the cheapest bundle using those quotes. The details pane shows all
alternatives. **Short stock** means the scan could not cover the order. A
detail such as **Stock 3/4** gives the scanned and required quantities for
that bundle. A dash marks a missing estimate or metric.

Costs assume you already have the writ or crate. Check **Include writ or crate
purchase** in the comparison window to add the Auction House cost of one writ
or crate. The average per material unit excludes that purchase. The stock
estimate prorates stack buyouts, so the actual cost can vary with stack sizes,
listing availability and price changes.

Run **Scan Prices** after updating AuctionPriceLite to capture stock. Until
then, WritCrateLite marks stock as unverified and uses saved price quotes.
The addon uses AuctionPriceLite's active region, ruleset and faction market.

## Data and license

Writ requirements come from [Craftman's Helper's Forever writ catalog](https://github.com/emsw0rth/craftmanshelper/blob/8f2958cfa7002276aa9fe7d72408a429b1fb3f37/CraftmansHelper/Data/Writs.lua)
(GPL-3.0). Crate data from [ForeverDB.net](https://foreverdb.net), client build
1.60.1.70938. See [NOTICE.txt](NOTICE.txt) and [LICENSE](LICENSE).

Turn-in maps were checked against [QuestieDB Forever 1.1.2](https://www.curseforge.com/wow/addons/questiedb),
the [Wowhead Forever writ guide and player reports](https://www.wowhead.com/forever/guide/professions/craftsmans-writs-overview-recipes-rewards),
and [Craftman's Helper's recorded turn-ins](https://github.com/emsw0rth/craftmanshelper/blob/8f2958cfa7002276aa9fe7d72408a429b1fb3f37/CraftmansHelper/Data/TurnIns.lua).

The November 21 review confirmed all 150 writ requirements, all quest IDs,
and the turn-in maps supplied by [Craftman's Helper 1.10.3](https://www.curseforge.com/wow/addons/craftmans-writ-helper/files/9700639).
Four maps from that release supplement the earlier references. All 30 crate item IDs and
their bundle requirements also matched [ForeverDB 0.72.0](https://www.curseforge.com/wow/addons/foreverdb/files/all),
build 1.60.1.70959.

The November 27 review added 24 delivery zones from Craftman's Helper 2.1.0.
QuestieDB Forever 1.1.6 and Wowhead Forever corroborate those destinations,
including the Injured Soldier in Eastern Plaguelands for Imperial Plate Chest.
A follow-up comparison added Eastern Plaguelands for the Goblin Jumper Cables
XL writ, which Craftman's Helper links to Caretaker Alen. All 150 writ requirements
and 30 crate bundles matched the current source data.
