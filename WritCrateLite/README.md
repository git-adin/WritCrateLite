# WritCrateLite

Compare the Auction House cost of completing Craftsman's Writs and Waylaid
Crates in **World of Warcraft: Forever**.

1. Close WoW and extract the ZIP into `_forever_/Interface/AddOns/`.
   The ZIP includes WritCrateLite and AuctionPriceLite 0.2.2. Keep your
   installed AuctionPriceLite if it is newer than the bundled version.
2. Enable both addons. Open the Auction House and click **Scan Prices** on the
   **Buy** tab. Keep the Auction House open until the scan finishes.
3. Type `/wcl` to open the comparison. Filter by Writs or Crates, search by
   English name or item ID, and select a row to see its requirements. Hover a
   supported item in your bags or open its chat link for a quick estimate.

Writ tooltips also show the turn-in zone. For a quest ready to turn in, the
tooltip uses the game's destination waypoint when it identifies a zone.
Other writs use the bundled turn-in data and display **Unknown** when a
destination is unavailable.

The comparison sorts by the lowest estimated completion cost. Each crate
accepts one of the listed bundles. Its row shows the cheapest bundle with a
saved buyout and the scan-based average for that same bundle. The details pane
shows all alternatives and highlights the cheapest priced one.

| Column | Calculation |
| --- | --- |
| Lowest est. | Required quantities × the latest saved minimum unit buyouts. |
| Scan avg. | Required quantities × quantity-weighted average unit asking prices from the last full scan. |
| — | One or more required quotes are missing. |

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
