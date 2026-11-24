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

local function AuctionPriceLiteScan()
    if type(AuctionPriceLite.GetScanTime) == "function" then
        local scanTime, _, hasStock = AuctionPriceLite.GetScanTime()
        return scanTime, hasStock and type(AuctionPriceLite.GetItemCost) == "function"
    end
end

local providers = {
    {
        id = "auctionpricelite",
        name = "AuctionPriceLite",
        averageLabel = "Scan average",
        scan = AuctionPriceLiteScan,
        available = function() return AuctionPriceLite and type(AuctionPriceLite.GetItemPrice) == "function" end,
        quote = function(itemID, count)
            if type(AuctionPriceLite.GetItemCost) == "function" then
                local cost, found = AuctionPriceLite.GetItemCost(itemID, count)
                if found ~= nil then return cost, nil, found end
            end
            local low, average = AuctionPriceLite.GetItemPrice(itemID)
            low, average = ValidPrice(low), ValidPrice(average)
            return low and low * count, average and average * count
        end,
        status = function()
            local scanTime, hasStock = AuctionPriceLiteScan()
            if hasStock then
                return "Last full scan  " .. date("%Y-%m-%d %H:%M", scanTime)
                    .. "   ·   Average per unit covers required materials."
            end
            return "Stock unverified. Run Scan Prices with the updated AuctionPriceLite."
        end,
    },
    {
        id = "auctionator",
        name = "Auctionator",
        available = function()
            local api = AuctionatorAPI()
            return api and type(api.GetAuctionPriceByItemID) == "function"
        end,
        quote = function(itemID, count)
            local low = ReadPrice(AuctionatorAPI().GetAuctionPriceByItemID, addonName, itemID)
            return low and low * count
        end,
        status = function() return "Auctionator quotes use last scanned prices. Average prices are unavailable." end,
    },
    {
        id = "tsm",
        name = "TradeSkillMaster",
        averageLabel = "Market value",
        available = function() return TSM_API and type(TSM_API.GetCustomPriceValue) == "function" end,
        quote = function(itemID, count)
            local item = "i:" .. itemID
            local fn = TSM_API.GetCustomPriceValue
            local low = ReadPrice(fn, "DBMinBuyout", item)
            local average = ReadPrice(fn, "DBMarket", item)
            return low and low * count, average and average * count
        end,
        status = function() return "TradeSkillMaster quotes use DBMinBuyout and DBMarket for your active market." end,
    },
}

function ns.GetEstimateAverageLabel(provider)
    if not provider then return end
    if provider.scan then
        local _, hasStock = provider.scan()
        if hasStock then return "Avg. per unit", true end
    end
    return provider.averageLabel, false
end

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
