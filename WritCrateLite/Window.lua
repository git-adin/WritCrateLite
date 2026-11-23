-- SPDX-License-Identifier: GPL-3.0-or-later
local _, ns = ...

local pageSize = 13
local window, refreshQueued
local filter, page, selectedID = "all", 1, nil
local filters = { { "All", "all" }, { "Writs", "writ" }, { "Crates", "crate" } }

local function Text(parent, font, width, x, y, justification)
    local label = parent:CreateFontString(nil, "OVERLAY", font)
    label:SetPoint("TOPLEFT", x, y)
    label:SetWidth(width)
    label:SetJustifyH(justification or "LEFT")
    label:SetWordWrap(false)
    return label
end

local function Button(parent, title, width, x, y, action)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(width, 22)
    button:SetPoint("TOPLEFT", x, y)
    button:SetText(title)
    button:SetScript("OnClick", action)
    return button
end

local function MakeRow(parent, x, y, width, nameWidth, clickable)
    local row = CreateFrame(clickable and "Button" or "Frame", nil, parent)
    row:SetPoint("TOPLEFT", x, y)
    row:SetSize(width, 24)
    row.name = Text(row, "GameFontHighlightSmall", nameWidth, 6, -6)
    row.minimum = Text(row, "GameFontHighlightSmall", 101, width - 208, -6, "RIGHT")
    row.average = Text(row, "GameFontHighlightSmall", 101, width - 105, -6, "RIGHT")
    return row
end

local function SetRow(row, label, option, highlighted, summary)
    row.name:SetText(label)
    row.minimum:SetText(summary and option.shortage and "Short stock" or ns.EstimateLabel(option))
    row.average:SetText(ns.Money(option.unitAverage or option.average))
    if highlighted then
        row.name:SetTextColor(1, 0.82, 0)
    else
        row.name:SetTextColor(1, 1, 1)
    end
    row:Show()
end

local function RenderDetails(result)
    for _, row in ipairs(window.details) do row:Hide() end
    if not result then
        window.detailTitle:SetText("")
        window.detailHint:SetText("")
        return
    end

    local entry = result.entry
    local isCrate = entry.kind == "crate"
    window.detailTitle:SetText(entry.name)
    if isCrate then
        window.detailHint:SetText(("Choose one bundle · %d of %d priced"):format(result.priced, #result.options))
    else
        window.detailHint:SetText(entry.tier .. " writ")
    end

    for index, option in ipairs(result.options) do
        SetRow(window.details[index], ns.MaterialLabel(option.items), option,
            isCrate and option == result.best and option.minimum ~= nil)
    end
end

local function Refresh()
    if not window or not window:IsShown() then return end
    local provider = ns.GetPriceProvider()
    local quotes = {}
    local function Quote(itemID, count)
        if not provider then return end
        local itemQuotes = quotes[itemID]
        if not itemQuotes then
            itemQuotes = {}
            quotes[itemID] = itemQuotes
        end
        if not itemQuotes[count] then itemQuotes[count] = { provider.quote(itemID, count) } end
        return unpack(itemQuotes[count], 1, 3)
    end
    window.source:SetText("Price: " .. (provider and provider.name or "None"))
    window.source:SetEnabled(#ns.GetAvailablePriceProviders() > 1)
    local averageLabel = ns.GetEstimateAverageLabel(provider) or "Average"
    window.averageLabel:SetText(averageLabel)
    window.detailAverageLabel:SetText(averageLabel)

    for _, row in ipairs(filters) do window.filterButtons[row[2]]:SetEnabled(filter ~= row[2]) end

    local query = window.search:GetText():match("^%s*(.-)%s*$"):lower()
    local includePurchase = window.purchase:GetChecked()
    local results = {}
    for _, entry in ipairs(ns.catalog) do
        if (filter == "all" or entry.kind == filter)
            and (entry.searchName:find(query, 1, true) or tostring(entry.itemID) == query) then
            local best, options, priced = ns.Estimate(entry, Quote, includePurchase)
            results[#results + 1] = { entry = entry, best = best, options = options, priced = priced }
        end
    end
    table.sort(results, function(a, b)
        local lowA, lowB = a.best.minimum or math.huge, b.best.minimum or math.huge
        if lowA ~= lowB then return lowA < lowB end
        local avgA, avgB = a.best.average or math.huge, b.best.average or math.huge
        if avgA ~= avgB then return avgA < avgB end
        if a.entry.name ~= b.entry.name then return a.entry.name < b.entry.name end
        return a.entry.itemID < b.entry.itemID
    end)

    local pages = math.max(1, math.ceil(#results / pageSize))
    page = math.min(page, pages)
    local first = (page - 1) * pageSize + 1
    local selected
    for index = first, first + pageSize - 1 do
        local result = results[index]
        if result and result.entry.itemID == selectedID then selected = result end
    end
    selected = selected or results[first]
    selectedID = selected and selected.entry.itemID

    for index, row in ipairs(window.rows) do
        local result = results[first + index - 1]
        row.entryID = result and result.entry.itemID
        if result then
            SetRow(row, result.entry.name, result.best, result == selected, true)
        else
            row:Hide()
        end
    end

    RenderDetails(selected)
    window.previous:SetEnabled(page > 1)
    window.next:SetEnabled(page < pages)
    window.page:SetText(("%d results · Page %d of %d"):format(#results, page, pages))
    window.status:SetText(provider and provider.status()
        or "Enable AuctionPriceLite, Auctionator, or TradeSkillMaster to show prices.")
end

function ns.QueueRefresh()
    if not window or not window:IsShown() or refreshQueued then return end
    refreshQueued = true
    C_Timer.After(0, function()
        refreshQueued = nil
        Refresh()
    end)
end

local function ResetPage()
    page, selectedID = 1, nil
    Refresh()
end

local function CyclePriceProvider()
    local active = ns.GetPriceProvider()
    local providers = ns.GetAvailablePriceProviders()
    for index, provider in ipairs(providers) do
        if provider == active then
            ns.SelectPriceProvider(providers[index % #providers + 1])
            ResetPage()
            return
        end
    end
end

local function CreateWindow()
    window = CreateFrame("Frame", "WritCrateLiteWindow", UIParent, "BasicFrameTemplateWithInset")
    window:SetSize(870, 485)
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    window:SetMovable(true)
    window:SetClampedToScreen(true)
    window:EnableMouse(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", window.StopMovingOrSizing)
    window.TitleText:SetText("Writ & Crate Costs")
    table.insert(UISpecialFrames, "WritCrateLiteWindow")
    window:Hide()

    window.filterButtons = {}
    for index, row in ipairs(filters) do
        local label, kind = unpack(row)
        window.filterButtons[kind] = Button(window, label, 64, 16 + (index - 1) * 67, -34, function()
            filter = kind
            ResetPage()
        end)
    end

    Text(window, "GameFontNormalSmall", 43, 230, -40):SetText("Search")
    local search = CreateFrame("EditBox", nil, window, "InputBoxTemplate")
    search:SetPoint("TOPLEFT", 280, -35)
    search:SetSize(164, 22)
    search:SetAutoFocus(false)
    search:SetScript("OnEscapePressed", search.ClearFocus)
    search:SetScript("OnEnterPressed", search.ClearFocus)
    search:SetScript("OnTextChanged", ResetPage)
    window.search = search

    local purchase = CreateFrame("CheckButton", nil, window, "UICheckButtonTemplate")
    purchase:SetPoint("TOPLEFT", 472, -29)
    purchase:SetSize(26, 26)
    purchase:SetHitRectInsets(0, -180, 0, 0)
    purchase:SetScript("OnClick", ResetPage)
    Text(purchase, "GameFontNormalSmall", 180, 28, -8):SetText("Include writ or crate purchase")
    window.purchase = purchase
    window.source = Button(window, "Price: None", 166, 680, -34, CyclePriceProvider)

    Text(window, "GameFontNormalSmall", 200, 22, -73):SetText("Writ or crate")
    Text(window, "GameFontNormalSmall", 101, 223, -73, "RIGHT"):SetText("Lowest est.")
    window.averageLabel = Text(window, "GameFontNormalSmall", 101, 326, -73, "RIGHT")
    window.detailTitle = Text(window, "GameFontNormal", 370, 472, -73)
    window.detailHint = Text(window, "GameFontHighlightSmall", 370, 472, -95)
    Text(window, "GameFontNormalSmall", 160, 472, -123):SetText("Required items")
    Text(window, "GameFontNormalSmall", 101, 639, -123, "RIGHT"):SetText("Lowest est.")
    window.detailAverageLabel = Text(window, "GameFontNormalSmall", 101, 742, -123, "RIGHT")

    window.rows, window.details = {}, {}
    for index = 1, pageSize do
        local row = MakeRow(window, 16, -88 - (index - 1) * 24, 415, 199, true)
        row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        row:SetScript("OnClick", function(self)
            selectedID = self.entryID
            Refresh()
        end)
        window.rows[index] = row
    end
    local maxOptions = 0
    for _, entry in ipairs(ns.catalog) do maxOptions = math.max(maxOptions, #entry.bundles) end
    for index = 1, maxOptions do
        window.details[index] = MakeRow(window, 466, -138 - (index - 1) * 24, 381, 169, false)
    end

    window.previous = Button(window, "Previous", 75, 16, -411, function()
        page = page - 1
        Refresh()
    end)
    window.next = Button(window, "Next", 75, 94, -411, function()
        page = page + 1
        Refresh()
    end)
    window.page = Text(window, "GameFontHighlightSmall", 244, 183, -418)
    window.status = Text(window, "GameFontHighlightSmall", 730, 22, -455)
    Button(window, "Refresh", 82, 764, -448, Refresh)
    window:SetScript("OnShow", Refresh)
    window:SetScript("OnHide", function() search:ClearFocus() end)
end

function ns.ToggleWindow()
    if not window then CreateWindow() end
    window:SetShown(not window:IsShown())
end
