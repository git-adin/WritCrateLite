"""Check WritCrateLite against an explicit AuctionPriceLite checkout in offline Lua."""
import argparse
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / ".tools"))
from lupa.lua51 import LuaRuntime

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--auction-checkout", type=Path, required=True,
                    help="AuctionPriceLite repository root")
args = parser.parse_args()
auction_dir = args.auction_checkout / "AuctionPriceLite"
auction_toc = auction_dir / "AuctionPriceLite.toc"
if not auction_toc.is_file():
    parser.error(f"Missing AuctionPriceLite manifest at {auction_toc}")


def load_addon(lua, folder):
    name = folder.name
    ns = lua.table()
    for line in (folder / f"{name}.toc").read_text(encoding="utf-8").splitlines():
        entry = line.strip()
        if not entry.startswith("#") and entry.endswith(".lua"):
            path = folder / entry.replace("\\", "/")
            lua.execute(path.read_text(encoding="utf-8"), name, ns, name=f"@{path}")
    return ns


lua = LuaRuntime()
lua.execute((ROOT / "tests/wow_mock.lua").read_text(encoding="utf-8"))
lua.execute(r'''
local create = CreateFrame
function CreateFrame(kind, name, parent, template)
    local frame = create(kind, name)
    function frame:SetEnabled(value) self.enabled = value end
    function frame:Enable() self:SetEnabled(true) end
    function frame:Disable() self:SetEnabled(false) end
    function frame:SetShown(value)
        if self.shown == value then return end
        self.shown = value
        local handler = self.scripts[value and "OnShow" or "OnHide"]
        if handler then handler(self) end
    end
    if template == "BasicFrameTemplateWithInset" then frame.TitleText = frame:CreateFontString() end
    return frame
end

date = os.date
GetServerTime = function() return 10000 end
IsShiftKeyDown = function() return false end
GetCurrentRegion = function() return 1 end
UnitFactionGroup = function() return "Horde" end
C_GameRules = { GetCurrentGameModeRecordID = function() return 15 end }
C_CurrencyInfo = { GetCoinTextureString = tostring }
C_Item = {
    GetItemNameByID = function(id) return "Material " .. id end,
    RequestLoadItemDataByID = function() error("Unexpected item data request") end,
}
C_Timer = { After = function(delay, callback) if delay == 0 then callback() end end }
DEFAULT_CHAT_FRAME = { AddMessage = function() end }
UISpecialFrames = {}
AuctionHouseFrame = CreateFrame()
local callbacks = {}
EventRegistry = {
    RegisterCallback = function(_, name, callback) callbacks[name] = callback end,
    TriggerEvent = function(_, name) if callbacks[name] then callbacks[name]() end end,
}
local rows = {
    {5633, 1, 100}, {5633, 3, 900}, {5633, 10, 0},
    {8069, 3000, 1200000}, {8069, 40, 8000}, {8069, 5, 1000},
    {11137, 50, 250}, {11177, 8, 32}, {11178, 1, 1}, {11178, 1, 200},
    {248694, 1, 60}, {264061, 1, 1000},
}
C_AuctionHouse = {
    GetNumReplicateItems = function() return #rows end,
    ReplicateItems = function() Fire("REPLICATE_ITEM_LIST_UPDATE") end,
    IsThrottledMessageSystemReady = function() return true end,
    GetReplicateItemInfo = function(index)
        local row = rows[index + 1]
        return nil, nil, row[2], nil, nil, nil, nil, nil, nil, row[3],
            nil, nil, nil, nil, nil, nil, row[1]
    end,
    GetItemKeyInfo = function() return { isCommodity = true } end,
}

tooltipHooks = {}
Enum = { TooltipDataType = { Item = 0 }, UIMapType = { Zone = 3 } }
C_QuestLog = {
    ReadyForTurnIn = function(id) return id == readyQuest end,
    GetNextWaypoint = function() return waypointMap end,
}
C_Map = {
    GetMapInfo = function(id)
        if id == 1450 then return { name = "Moonglade", mapType = 3 } end
        if id == 1427 then return { name = "Searing Gorge", mapType = 3 } end
        if id == 1414 then return { name = "Kalimdor", mapType = 2 } end
    end,
}
TooltipDataProcessor = {
    AddTooltipPostCall = function(_, callback) table.insert(tooltipHooks, callback) end,
}
GameTooltip = CreateFrame()
function GameTooltip:GetPrimaryTooltipData() return self.data end
function GameTooltip:GetPrimaryTooltipInfo() return nil end

AuctionPriceLiteDB = { snapshots = {
    ["1:15:Horde"] = { prices = { [5633] = 99 }, count = 1, scannedAt = 100 },
    ["1:15:Alliance"] = { prices = { [5633] = 1 }, count = 1 },
} }
''')
load_addon(lua, auction_dir)
lua.execute('Fire("ADDON_LOADED", "AuctionPriceLite")')
lua.globals().wcl = load_addon(lua, ROOT / "WritCrateLite")
lua.execute(r'''
Fire("PLAYER_ENTERING_WORLD")
local quote = AuctionPriceLite.GetItemPrice
local low, avg = quote(5633)
assert(low == 99 and avg == nil)
assert(wcl.Estimate(wcl.byID[264061], wcl.GetPriceProvider().quote).minimum == 99)
assert(#wcl.catalog == 180)
SlashCmdList.WRITCRATELITE("")
local window = WritCrateLiteWindow
assert(window:IsShown() and window.rows[1].entryID == 264061)
assert(window.status:GetText():find("Stock unverified", 1, true))

SlashCmdList.AUCTIONPRICELITE("scan")
Tick(1)
low, avg = quote(5633)
assert(low == 100 and avg == 250)
local crate = wcl.byID[248694]
local estimateQuote = wcl.GetPriceProvider().quote
local best, options, priced = wcl.Estimate(crate, estimateQuote)
assert(#options == 4 and priced == 3 and best.minimum == 24 and best.unitAverage == 4)
assert(options[1].items[1].count == 20 and options[2].minimum == nil)
assert(options[2].items[1].count == 4 and options[3].items[1].count == 6)
assert(options[4].items[1].count == 2 and options[4].minimum == 201)
assert(wcl.Estimate(crate, estimateQuote, true).minimum == 84)
local shot = wcl.Estimate(wcl.byID[264037], estimateQuote)
assert(shot.minimum == 71000 and shot.unitAverage == 355)
local forty = wcl.Estimate({ bundles = { { { itemID = 8069, count = 40 } } } }, estimateQuote)
assert(forty.minimum == 8000 and forty.unitAverage == 200)
local short = wcl.Estimate({ bundles = { { { itemID = 5633, count = 5 } } } }, estimateQuote)
assert(short.minimum == nil and short.unitAverage == nil and wcl.EstimateLabel(short) == "Stock 4/5")

window.search:SetText("264037")
window.search.scripts.OnTextChanged(window.search)
assert(window.averageLabel:GetText() == "Avg. per unit")
assert(window.rows[1].minimum:GetText() == "71000" and window.rows[1].average:GetText() == "355")
window.purchase:SetChecked(true)
window.purchase.scripts.OnClick(window.purchase)
assert(window.rows[1].minimum:GetText() == "Short stock")
assert(window.details[1].minimum:GetText() == "Purchase 0/1")
window.purchase:SetChecked(false)

window.search:SetText("waylaid crate: expert curiosities")
window.search.scripts.OnTextChanged(window.search)
assert(window.rows[1].entryID == 248694 and window.rows[1].minimum:GetText() == "24")
assert(window.details[2].minimum:GetText() == "Stock 0/4")
window.purchase:SetChecked(true)
window.purchase.scripts.OnClick(window.purchase)
assert(window.rows[1].minimum:GetText() == "84")

Fire("AUCTION_HOUSE_BROWSE_RESULTS_ADDED", { { itemKey = { itemID = 11135 }, minPrice = 1 } })
assert(quote(11135) == 1)
assert(window.rows[1].minimum:GetText() == "84")
assert(window.rows[1].average:GetText() == "4")
assert(window.details[2].minimum:GetText() == "Stock 0/4")

local function TooltipLines(itemID)
    GameTooltip.lines = {}
    GameTooltip.data = { id = itemID }
    for _, hook in ipairs(tooltipHooks) do hook(GameTooltip, GameTooltip.data) end
    return table.concat(GameTooltip.lines, "\n")
end
local writ = TooltipLines(264061)
assert(writ:find("Turn-in zone  Moonglade", 1, true))
assert(writ:find("AH buyout (each)  1000", 1, true))
assert(writ:find("1 × Material 5633  100", 1, true))
assert(writ:find("Avg. per unit  100", 1, true))
assert(TooltipLines(248694):find("Stock 0/4", 1, true))
assert(TooltipLines(5633) == "AH buyout (each)  100 · 1 available")
assert(not TooltipLines(248694):find("Turn-in zone", 1, true))

assert(TooltipLines(264078):find("Turn-in zone  Unknown", 1, true))
readyQuest, waypointMap = 94278, 1427
assert(TooltipLines(264078):find("Turn-in zone  Searing Gorge", 1, true))
waypointMap = 1414
assert(TooltipLines(264078):find("Turn-in zone  Unknown", 1, true))
readyQuest = 94261
assert(TooltipLines(264061):find("Turn-in zone  Moonglade", 1, true))

UnitFactionGroup = function() return "Alliance" end
Fire("PLAYER_ENTERING_WORLD")
assert(quote(5633) == 1)
assert(not quote(248694))
assert(select(2, AuctionPriceLite.GetItemCost(5633, 1)) == nil)

-- Read prices without AuctionPriceLite installed, including missing quotes.
local localProvider = AuctionPriceLite
AuctionPriceLite = nil
table.remove(tooltipHooks, 1)
wcl.QueueRefresh()
assert(window.source:GetText() == "Price: None" and not window.source.enabled)
assert(window.rows[1].entryID == 248694 and window.rows[1].minimum:GetText():find("—", 1, true))
assert(TooltipLines(264061):find("Turn-in zone  Moonglade", 1, true))

Auctionator = { API = { v1 = { GetAuctionPriceByItemID = function(caller, id)
    assert(caller == "WritCrateLite")
    if id == 5633 then return 300 end
    error("Missing quote")
end } } }
TSM_API = { GetCustomPriceValue = function(source, item)
    if item == "i:5633" then
        if source == "DBMinBuyout" then return 200 end
        if source == "DBMarket" then return 400 end
    elseif item == "i:248694" or item == "i:11135" then
        return source == "DBMarket" and 10 or 0
    end
    return nil
end }
wcl.QueueRefresh()
assert(window.source:GetText() == "Price: Auctionator" and window.source.enabled)
writ = TooltipLines(264061)
assert(writ:find("Material 5633  300", 1, true))
assert(not writ:find("Scan average", 1, true))
window.source.scripts.OnClick(window.source)
assert(WritCrateLiteDB.priceProvider == "tsm")
assert(window.source:GetText() == "Price: TradeSkillMaster")
assert(window.averageLabel:GetText() == "Market value")
assert(window.rows[1].average:GetText() == "50")
writ = TooltipLines(264061)
assert(writ:find("Material 5633  200", 1, true))
assert(writ:find("Market value  400", 1, true))
AuctionPriceLite = localProvider
assert(wcl.GetPriceProvider().id == "tsm")
TSM_API = nil
assert(wcl.GetPriceProvider().id == "auctionpricelite")
assert(WritCrateLiteDB.priceProvider == "tsm")
''')
print("WritCrateLite and AuctionPriceLite integration checks passed.")
