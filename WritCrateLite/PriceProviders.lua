-- SPDX-License-Identifier: GPL-3.0-or-later
local addonName, ns = ...

local function ValidPrice(value)
    if not issecretvalue(value) and type(value) == "number" and value > 0 and value < math.huge then return value end
end

local function ReadPrice(fn, ...)
    local ok, value = pcall(fn, ...)
    if ok then return ValidPrice(value) end
end

local function AuctionatorAPI()
    return Auctionator and Auctionator.API and Auctionator.API.v1
end

local providers = {
    {
        id = "auctionpricelite",
        name = "AuctionPriceLite",
        averageLabel = "Scan average",
        available = function() return AuctionPriceLite and type(AuctionPriceLite.GetItemPrice) == "function" end,
        quote = function(itemID)
            local low, average = AuctionPriceLite.GetItemPrice(itemID)
            return ValidPrice(low), ValidPrice(average)
        end,
        status = function()
            local scanTime, hasAverage
            if type(AuctionPriceLite.GetScanTime) == "function" then
                scanTime, hasAverage = AuctionPriceLite.GetScanTime()
            end
            if scanTime and hasAverage then
                return "Last full scan  " .. date("%Y-%m-%d %H:%M", scanTime)
                    .. "   ·   — means a saved price is missing"
            end
            return "Run Scan Prices in AuctionPriceLite to populate scan averages."
        end,
    },
    {
        id = "auctionator",
        name = "Auctionator",
        available = function()
            local api = AuctionatorAPI()
            return api and type(api.GetAuctionPriceByItemID) == "function"
        end,
        quote = function(itemID)
            return ReadPrice(AuctionatorAPI().GetAuctionPriceByItemID, addonName, itemID)
        end,
        status = function() return "Auctionator quotes use last scanned prices. Average prices are unavailable." end,
    },
    {
        id = "tsm",
        name = "TradeSkillMaster",
        averageLabel = "Market value",
        available = function() return TSM_API and type(TSM_API.GetCustomPriceValue) == "function" end,
        quote = function(itemID)
            local item = "i:" .. itemID
            local fn = TSM_API.GetCustomPriceValue
            return ReadPrice(fn, "DBMinBuyout", item), ReadPrice(fn, "DBMarket", item)
        end,
        status = function() return "TradeSkillMaster quotes use DBMinBuyout and DBMarket for your active market." end,
    },
}

function ns.GetPriceProvider()
    local preferred = type(WritCrateLiteDB) == "table" and WritCrateLiteDB.priceProvider
    local first
    for _, provider in ipairs(providers) do
        if provider.available() then
            if provider.id == preferred then return provider end
            first = first or provider
        end
    end
    return first
end

function ns.GetAvailablePriceProviders()
    local available = {}
    for _, provider in ipairs(providers) do
        if provider.available() then available[#available + 1] = provider end
    end
    return available
end

function ns.SelectPriceProvider(provider)
    if type(WritCrateLiteDB) ~= "table" then WritCrateLiteDB = {} end
    WritCrateLiteDB.priceProvider = provider.id
end
