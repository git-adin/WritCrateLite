"""Offline Lua 5.1 checks for WritCrateLite with mocked pricing providers."""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / ".tools"))
from lupa.lua51 import LuaRuntime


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
C_CurrencyInfo = { GetCoinTextureString = tostring }
C_Item = {
    GetItemNameByID = function(id) return "Material " .. id end,
    RequestLoadItemDataByID = function() error("Unexpected item data request") end,
}
C_Timer = { After = function(delay, callback) if delay == 0 then callback() end end }
UISpecialFrames = {}
local callbacks = {}
EventRegistry = {
    RegisterCallback = function(_, name, callback) callbacks[name] = callback end,
    TriggerEvent = function(_, name) if callbacks[name] then callbacks[name]() end end,
}
tooltipHooks = {}
Enum = { TooltipDataType = { Item = 0 }, UIMapType = { Zone = 3 } }
C_QuestLog = {
    ReadyForTurnIn = function(id) return id == readyQuest end,
    GetNextWaypoint = function() return waypointMap end,
}
C_Map = {
    GetMapInfo = function(id)
        if id == 1423 then return { name = "Eastern Plaguelands", mapType = 3 } end
        if id == 1425 then return { name = "The Hinterlands", mapType = 3 } end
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
''')
ns = lua.table()
for line in (ROOT / "WritCrateLite/WritCrateLite.toc").read_text(encoding="utf-8").splitlines():
    if line.endswith(".lua"):
        lua.execute((ROOT / "WritCrateLite" / line).read_text(encoding="utf-8"), "WritCrateLite", ns)
lua.globals().wcl = ns
lua.execute(r'''
assert(#wcl.catalog == 180)
SlashCmdList.WRITCRATELITE("")
local window = WritCrateLiteWindow
assert(window:IsShown() and window.source:GetText() == "Price: None" and not window.source.enabled)

local prices = { [5633] = { 99 } }
local scanTime
local function Quote(itemID)
    local price = prices[itemID]
    if price then return price[1], price[2] end
end
AuctionPriceLite = {
    GetItemPrice = Quote,
    GetScanTime = function() return scanTime, scanTime ~= nil end,
}
EventRegistry:TriggerEvent("AuctionPriceLite.PricesChanged")
assert(window.source:GetText() == "Price: AuctionPriceLite")
assert(window.rows[1].entryID == 264061 and window.rows[1].minimum:GetText() == "99")
assert(window.rows[1].average:GetText():find("—", 1, true))

prices = {
    [5633] = { 100, 250 }, [8069] = { 3, 3 },
    [11137] = { 5, 5 }, [11177] = { 4, 4 }, [11178] = { 100, 100 },
    [248694] = { 60, 60 }, [264061] = { 1000, 1000 },
}
scanTime = 10000
EventRegistry:TriggerEvent("AuctionPriceLite.PricesChanged")
local crate = wcl.byID[248694]
local estimateQuote = wcl.GetPriceProvider().quote
local best, options, priced = wcl.Estimate(crate, estimateQuote)
assert(#options == 4 and priced == 3 and best.minimum == 24 and best.average == 24)
assert(options[1].items[1].count == 20 and options[2].minimum == nil)
assert(options[2].items[1].count == 4 and options[3].items[1].count == 6)
assert(options[4].items[1].count == 2)
assert(wcl.Estimate(crate, estimateQuote, true).minimum == 84)
assert(wcl.Estimate(wcl.byID[264037], estimateQuote).minimum == 600)

window.search:SetText("waylaid crate: expert curiosities")
window.search.scripts.OnTextChanged(window.search)
assert(window.rows[1].entryID == 248694 and window.rows[1].minimum:GetText() == "24")
window.purchase:SetChecked(true)
window.purchase.scripts.OnClick(window.purchase)
assert(window.rows[1].minimum:GetText() == "84")

prices[11135] = { 1 }
EventRegistry:TriggerEvent("AuctionPriceLite.PricesChanged")
assert(window.rows[1].minimum:GetText() == "64")
assert(window.rows[1].average:GetText():find("—", 1, true))

local function TooltipLines(itemID)
    GameTooltip.lines = {}
    GameTooltip.data = { id = itemID }
    for _, hook in ipairs(tooltipHooks) do hook(GameTooltip, GameTooltip.data) end
    return table.concat(GameTooltip.lines, "\n")
end
local writ = TooltipLines(264061)
assert(writ:find("Turn-in zone  Moonglade", 1, true))
assert(writ:find("1 × Material 5633  100", 1, true))
assert(writ:find("Scan average  250", 1, true))
assert(not TooltipLines(248694):find("Turn-in zone", 1, true))

assert(TooltipLines(264129):find("Turn-in zone  Eastern Plaguelands", 1, true))
assert(TooltipLines(264078):find("Turn-in zone  The Hinterlands", 1, true))
assert(TooltipLines(264138):find("Turn-in zone  Eastern Plaguelands", 1, true))
readyQuest, waypointMap = 94278, 1427
assert(TooltipLines(264078):find("Turn-in zone  Searing Gorge", 1, true))
waypointMap = 1414
assert(TooltipLines(264078):find("Turn-in zone  The Hinterlands", 1, true))
readyQuest = 94261
assert(TooltipLines(264061):find("Turn-in zone  Moonglade", 1, true))

-- Read prices without AuctionPriceLite installed, including missing quotes.
local localProvider = AuctionPriceLite
AuctionPriceLite = nil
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
print("WritCrateLite integration checks passed.")
