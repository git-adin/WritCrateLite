-- Minimal offline client surface. Tests drive events and frames explicitly.
frames, messages, settings, writes = {}, {}, {}, {}
now, combat, clockMS = 0, false, 0
function print(value) messages[#messages + 1] = value end
function GetTime() return now end
function debugprofilestop() clockMS = clockMS + .02; return clockMS end
function InCombatLockdown() return combat end
function issecretvalue() return false end
function strlower(s) return s:lower() end
function wipe(t) for k in pairs(t) do t[k] = nil end end
function CreateFromMixins(...)
    local result = {}
    for i = 1, select('#', ...) do for k,v in pairs(select(i,...)) do result[k] = v end end
    return result
end
local methods = {}
function methods:RegisterEvent(e) self.events[e] = true end
function methods:UnregisterEvent(e) self.events[e] = nil end
function methods:SetScript(e,f) self.scripts[e] = f end
function methods:GetScript(e) return self.scripts[e] end
function methods:HookScript(e,f)
    local old=self.scripts[e]
    self.scripts[e]=function(...) if old then old(...) end; f(...) end
end
function methods:RegisterForClicks(...) self.clicks={...} end
function methods:RegisterForDrag(...) self.drags={...} end
function methods:SetHighlightTexture(value) self.highlight=value end
function methods:GetOwner() return self.owner end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:IsShown() return self.shown end
function methods:IsVisible() return self.shown end
function methods:SetShown(value) self.shown = value end
function methods:SetTexture(value) self.texture = value; return true end
function methods:SetAtlas(value) self.atlas = value end
function methods:GetTexture() return self.texture end
function methods:GetAtlas() return nil end
function methods:SetText(value) self.text = value end
function methods:GetText() return self.text or '' end
function methods:SetWordWrap(value) self.wordWrap=value end
function methods:SetJustifyH(value) self.justifyH=value end
function methods:SetHitRectInsets(...) self.hitRectInsets={...} end
function methods:SetChecked(value) self.checked=value end
function methods:GetChecked() return self.checked end
function methods:SetMovable(value) self.movable=value end
function methods:StartMoving() self.moving=true end
function methods:StopMovingOrSizing() self.moving=false end
function methods:SetAutoFocus(value) self.autoFocus=value end
function methods:ClearFocus() self.focused=false end
function methods:SetFont() end
function methods:SetTextColor() end
function methods:SetBackdrop() end
function methods:SetBackdropColor() end
function methods:SetBackdropBorderColor() end
function methods:SetClampedToScreen() end
function methods:SetWidth() end
function methods:SetOwner(owner,anchor) self.owner=owner; self.anchor=anchor; self.lines={} end
function methods:AddLine(text) self.lines[#self.lines+1]=text end
function methods:AddDoubleLine(left,right) self.lines[#self.lines+1]=left..'  '..right end
function methods:NumLines() return #(self.lines or {}) end
function AddNativeTooltipLine(tooltip,text)
    tooltip:AddLine(text)
    local index=#tooltip.lines
    tooltip['TextLeft'..index]={
        GetText=function() return tooltip.lines[index] end,
        SetText=function(_,value) tooltip.lines[index]=value end,
    }
end
function methods:CreateTexture() return CreateFrame('Texture') end
function methods:CreateFontString() return CreateFrame('FontString') end
function methods:SetPoint(...) self.point={...} end
function methods:SetAllPoints() end
function methods:GetWidth() return self.width or 140 end
function methods:GetHeight() return self.height or 140 end
function methods:SetSize(width,height) self.width,self.height=width,height end
function methods:SetRotation() end
function methods:SetVertexColor(...) self.vertexColor={...} end
function methods:SetDesaturated(value) self.desaturated=value end
function methods:SetBlendMode() end
function methods:ClearAllPoints() end
function methods:SetParent() end
function methods:SetFrameLevel() end
function methods:GetFrameLevel() return 10 end
function methods:SetIgnoreParentAlpha() end
function methods:EnableMouse(value) self.mouseClick=value; self.mouseMotion=value end
function methods:IsMouseClickEnabled() return self.mouseClick==true end
function methods:IsMouseMotionEnabled() return self.mouseMotion==true end
function methods:SetFrameStrata(value) self.strata=value end
function methods:UseFrameLevelType(value) self.frameLevelType=value end
function methods:EnableMouseWheel() end
function methods:SetScalingLimits() end
function methods:SetPosition(x,y) self.x,self.y=x,y end
function CreateFrame(kind,name)
    local frame = setmetatable({events={}, scripts={}, shown=true}, {__index=methods})
    if name then _G[name]=frame end
    frames[#frames+1] = frame
    return frame
end
UIParent = CreateFrame()
SlashCmdList = {}
function Fire(event,...)
    for _,frame in ipairs(frames) do
        if frame.events[event] and frame.scripts.OnEvent then frame.scripts.OnEvent(frame,event,...) end
    end
end
function Tick(count)
    for i=1,count do
        now=now+.05
        for _,frame in ipairs(frames) do
            if frame.shown and frame.scripts.OnUpdate then frame.scripts.OnUpdate(frame,.05) end
        end
    end
end
