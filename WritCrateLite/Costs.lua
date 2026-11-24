-- SPDX-License-Identifier: GPL-3.0-or-later
local _, ns = ...

ns.catalog, ns.byID = {}, {}
ns.itemNameRequests = {}

local function Add(entry)
    local prefix = entry.kind == "writ" and "Craftsman's Writ: " or "Waylaid Crate: "
    entry.searchName = (prefix .. entry.name):lower()
    ns.catalog[#ns.catalog + 1] = entry
    ns.byID[entry.itemID] = entry
end

for _, row in ipairs(ns.writs) do
    local itemID, materialID, count, tier, name = unpack(row)
    Add({ itemID = itemID, kind = "writ", name = name, tier = tier,
        bundles = { { { itemID = materialID, count = count } } } })
end

for _, row in ipairs(ns.crates) do
    local bundles = {}
    for index = 1, #row[3], 2 do
        bundles[#bundles + 1] = { { itemID = row[3][index], count = row[3][index + 1] } }
    end
    Add({ itemID = row[1], kind = "crate", name = row[2], bundles = bundles })
end

local function AddCost(total, cost)
    if total and cost then return total + cost end
end

-- Quotes are for the requested quantity. The optional third result is scanned stock.
function ns.Estimate(entry, quote, includePurchase)
    local purchase, purchaseAverage, purchaseFound = 0, 0, nil
    if includePurchase then purchase, purchaseAverage, purchaseFound = quote(entry.itemID, 1) end

    local options, best, bestAverage, priced = {}, nil, nil, 0
    for _, bundle in ipairs(entry.bundles) do
        local option = { items = bundle }
        local materials, average, units, stockKnown = 0, purchaseAverage, 0, true
        for _, item in ipairs(bundle) do
            local cost, mean, found = quote(item.itemID, item.count)
            materials = AddCost(materials, cost)
            average = AddCost(average, mean)
            units = units + item.count
            stockKnown = stockKnown and found ~= nil
            if found and found < item.count and not option.shortage then
                option.shortage = { found = found, needed = item.count }
            end
        end
        if purchaseFound == 0 and not option.shortage then
            option.shortage = { found = 0, needed = 1, purchase = true }
        end
        option.minimum = AddCost(purchase, materials)
        option.average = average
        if stockKnown and option.minimum then option.unitAverage = materials / units end
        options[#options + 1] = option
        if option.minimum then
            priced = priced + 1
            if not best or option.minimum < best.minimum then best = option end
        end
        if option.average and (not bestAverage or option.average < bestAverage.average) then
            bestAverage = option
        end
    end

    return best or bestAverage or options[1], options, priced
end

function ns.EstimateLabel(option)
    local shortage = option.shortage
    if shortage then
        local label = shortage.purchase and "Purchase" or "Stock"
        return ("%s %d/%d"):format(label, shortage.found, shortage.needed)
    end
    return ns.Money(option.minimum)
end

function ns.Money(copper)
    if not copper then return "|cff9d9d9d—|r" end
    return C_CurrencyInfo.GetCoinTextureString(math.floor(copper + 0.5))
end

function ns.MaterialLabel(bundle)
    local labels = {}
    for _, item in ipairs(bundle) do
        local name = C_Item.GetItemNameByID(item.itemID)
        if not name then
            if ns.itemNameRequests[item.itemID] == nil then
                ns.itemNameRequests[item.itemID] = true
                C_Item.RequestLoadItemDataByID(item.itemID)
            end
            name = "Item " .. item.itemID
        end
        labels[#labels + 1] = ("%d × %s"):format(item.count, name)
    end
    return table.concat(labels, " + ")
end
