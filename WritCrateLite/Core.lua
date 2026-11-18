-- SPDX-License-Identifier: GPL-3.0-or-later
local _, ns = ...

local function GetTurnInZone(itemID)
    local destination = ns.turnIns[itemID]
    if not destination then return end

    local questID, knownMapID = unpack(destination)
    -- Only use a live waypoint when the quest is ready, so an objective
    -- waypoint cannot be mistaken for the delivery destination.
    if C_QuestLog.ReadyForTurnIn(questID) then
        local mapID = C_QuestLog.GetNextWaypoint(questID)
        if not issecretvalue(mapID) and mapID and mapID > 0 then
            local map = C_Map.GetMapInfo(mapID)
            if map and map.mapType == Enum.UIMapType.Zone then return map.name end
        end
    end
    local map = knownMapID and C_Map.GetMapInfo(knownMapID)
    return map and map.name
end

local function AddTooltipCost(tooltip, data)
    if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip then return end
    if not data or issecretvalue(data) or issecretvalue(data.id) or type(data.id) ~= "number" then return end
    if tooltip:GetPrimaryTooltipData() ~= data then return end

    local entry = ns.byID[data.id]
    if not entry then return end
    if entry.kind == "writ" then
        tooltip:AddDoubleLine("Turn-in zone", GetTurnInZone(entry.itemID) or "Unknown",
            0.39, 0.84, 0.73, 1, 1, 1)
    end
    local provider = ns.GetPriceProvider()
    if not provider then return end

    local best, options, priced = ns.Estimate(entry, provider.quote)
    tooltip:AddLine("AH completion estimate · " .. provider.name, 0.39, 0.84, 0.73)
    if entry.kind == "writ" then
        tooltip:AddDoubleLine(ns.MaterialLabel(best.items), ns.Money(best.minimum))
    else
        for _, option in ipairs(options) do
            local label = ns.MaterialLabel(option.items)
            if option == best and best.minimum then label = label .. " (lowest priced)" end
            tooltip:AddDoubleLine(label, ns.Money(option.minimum))
        end
        if priced < #options then tooltip:AddLine("Some bundles lack price quotes.", 0.7, 0.7, 0.7) end
    end
    if provider.averageLabel then
        tooltip:AddDoubleLine(provider.averageLabel, ns.Money(best.average))
    end
end

TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, AddTooltipCost)
local itemEvents = CreateFrame("Frame")
itemEvents:RegisterEvent("ITEM_DATA_LOAD_RESULT")
itemEvents:SetScript("OnEvent", function(_, _, itemID, success)
    if not ns.itemNameRequests[itemID] then return end
    ns.itemNameRequests[itemID] = false
    if success then ns.QueueRefresh() end
end)

SLASH_WRITCRATELITE1 = "/wcl"
SlashCmdList.WRITCRATELITE = ns.ToggleWindow
EventRegistry:RegisterCallback("AuctionPriceLite.PricesChanged", ns.QueueRefresh, ns)
