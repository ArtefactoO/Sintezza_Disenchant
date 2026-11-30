local assertions = 0
local function Check(condition, message)
    assertions = assertions + 1
    assert(condition, message)
end

local combat, modified, targeting, cursor, focus
local callbacks, frames = {}, {}
local function Frame()
    local frame = {scripts = {}}
    function frame:IsVisible() return self.visible end
    function frame:Show()
        self.visible = true
        if self.scripts.OnShow then self.scripts.OnShow(self) end
    end
    function frame:Hide()
        self.visible = false
        if self.scripts.OnHide then self.scripts.OnHide(self) end
    end
    function frame:SetScript(key, callback) self.scripts[key] = callback end
    frame.HookScript = frame.SetScript
    function frame:RegisterEvent() end
    function frame:RegisterForClicks(...) self.clicks = {...} end
    function frame:SetPassThroughButtons(...)
        assert(not combat, "protected mouse input was changed in combat")
        self.passed = {...}
    end
    function frame:SetMouseClickEnabled(value) self.mouseClick = value end
    function frame:SetMouseMotionEnabled(value) self.mouseMotion = value end
    function frame:SetParent(parent) self.parent = parent end
    function frame:ClearAllPoints() end
    function frame:SetAllPoints(target) self.target = target end
    function frame:SetFrameStrata() end
    function frame:SetFrameLevel() end
    return frame
end
local function CreateFrame()
    local frame = Frame()
    frames[#frames + 1] = frame
    return frame
end
local ns = {}
local env = setmetatable({
    CreateFrame = CreateFrame,
    UIParent = Frame(),
    InCombatLockdown = function() return combat end,
    IsModifierKeyDown = function() return modified end,
    SpellIsTargeting = function() return targeting end,
    GetCursorInfo = function() return cursor end,
    GetMouseFoci = function() return { focus } end,
    EventRegistry = {RegisterCallback = function(_, key, callback) callbacks[key] = callback end},
}, {__index = _G})
local chunk = assert(loadstring(AddonModules.Style, "@Style.lua"))
setfenv(chunk, env)
chunk("Sintezza_Disenchant", ns)

local main, compact = Frame(), Frame()
local slot, picks = 1, {}
local item = {key = "first", link = "item:7"}
local bagButton = {
    GetBagID = function() return 0 end,
    GetID = function() return slot end,
    GetFrameStrata = function() return "MEDIUM" end,
    GetFrameLevel = function() return 3 end,
}
local function FindItem(bag, index) if bag == 0 and index == 1 then return item end end
ns.Style.InstallBagQueueClick(main, compact, FindItem, function(pick) picks[#picks + 1] = pick end)
local function Enter() callbacks["ContainerFrameItemButton.EnterButton"](nil, bagButton) end
local function Exit() callbacks["ContainerFrameItemButton.ExitButton"](nil, bagButton) end
local function Notify(event) frames[1].scripts.OnEvent(frames[1], event) end

focus = bagButton
Enter()
Check(#frames == 1, "there is no mouse overlay while the queue windows are closed")
main:Show()
local overlay = frames[2]
Check(overlay.visible and overlay.target == bagButton and overlay.mouseClick and not overlay.mouseMotion,
    "showing the queue arms a click-only overlay on the hovered bag slot")
Check(#overlay.clicks == 1 and overlay.clicks[1] == "RightButtonUp"
    and table.concat(overlay.passed, ",") == "LeftButton,MiddleButton,Button4,Button5",
    "left click and the other buttons still reach the bag")
overlay.scripts.OnClick()
Check(#picks == 1 and picks[1] == item, "right click chooses the exact item")
item = {key = "replacement", link = "item:7"}
overlay.scripts.OnClick()
Check(#picks == 1, "a same-link replacement cannot be queued by a stale mouse target")
Notify("BAG_UPDATE_DELAYED")
overlay.scripts.OnClick()
Check(#picks == 2 and picks[2] == item, "layout refresh picks up the new identity")
Exit()
Check(not overlay.visible, "leaving the item gives click handling back to the bag")
Enter()
modified = true
Notify("MODIFIER_STATE_CHANGED")
Check(not overlay.visible, "modified clicks use the bag's normal handling")
modified, cursor = false, "item"
Notify("CURSOR_CHANGED")
Check(not overlay.visible, "held items retain normal drag behavior")
cursor, targeting = nil, true
Notify("CURSOR_CHANGED")
Check(not overlay.visible, "spell targeting retains normal clicks")
targeting = false
Notify("CURSOR_CHANGED")
Check(overlay.visible, "regular right click returns when there is no targeting cursor")
combat = true
Notify("PLAYER_REGEN_DISABLED")
overlay.scripts.OnClick()
Check(not overlay.visible and #picks == 2, "combat disables the right-click handler")
combat = false
Notify("PLAYER_REGEN_ENABLED")
Check(overlay.visible, "leaving combat restores the handler if the queue is visible")
main:Hide()
Check(not overlay.visible, "closing the queue restores the original bag behavior")
compact:Show()
Check(overlay.visible, "the compact bar also accepts bag clicks")
slot = 2
Notify("BAG_UPDATE_DELAYED")
Check(not overlay.visible, "slots outside the item list retain their normal right click")

return assertions
