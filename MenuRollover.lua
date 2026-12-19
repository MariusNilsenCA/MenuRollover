--[[ MenuRollover: controller menus wrap around

Up on the first entry of a menu goes to the last one, down on the last goes to the first.

The game's controller cursor (SmartNavigation) announces when a press finds nothing further up or
down ("HitTopEdge" / "HitBottomEdge"). This listens for that and moves the cursor to the other end
with SetTargetButtonForFrame, which the game opened to addons. Nothing is written into the game's
own tables. (The game also has a wrapping switch, SetWrapping, but that one wraps left and right
too, and in a one-column menu a left or right press would then jump to a nearby entry.)

Limits:
- the game refuses addons' cursor moves in combat, so menus don't wrap then;
- menus too long to fit, which scroll, are left alone: their far entries don't exist until scrolled to.
]]

local nav = _G.SmartNavigation
if not (nav and nav.RegisterCallback and nav.SetTargetButtonForFrame and nav.GetActiveGroup
    and nav.IsButtonValid) then
    return
end

local MIN_ENTRIES = 2

local function InCombat()
    return InCombatLockdown()
end

-- Menus only, never ordinary windows: the game's own menus (a target's menu, right-click menus,
-- dropdowns) and Sorted's item menu
local function IsMenu(frame)
    return frame.isMenuProxy == true or frame == _G.SortedGamepadItemMenu
end

local function Scrolls(scrollFrame)
    local range
    if scrollFrame:IsObjectType("ScrollFrame") then
        range = scrollFrame:GetVerticalScrollRange()
    elseif scrollFrame.GetDerivedScrollRange then
        range = scrollFrame:GetDerivedScrollRange()
    end
    return (range or 0) > 0.5
end

-- The buttons the cursor can reach, as { button, x, y }; nil if part of the window scrolls
local function ReachableButtons(group)
    local list = {}
    local function Add(buttons, scrollFrame)
        for _, button in ipairs(buttons or {}) do
            local valid, x, y = nav:IsButtonValid(button, scrollFrame)
            if valid and x and y then
                list[#list + 1] = { button = button, x = x, y = y }
            end
        end
    end
    Add(group.buttons)
    for _, info in ipairs(group.scrollFrames or {}) do
        if info.scrollFrame:IsVisible() and Scrolls(info.scrollFrame) then
            return nil
        end
        Add(info.buttons, info.scrollFrame)
    end
    return list
end

-- The button at the other end of the menu, or nil. toBottom: the lowest one, else the highest.
local function OtherEnd(current, toBottom)
    local group = nav:GetActiveGroup(nav.activeInfo)
    local list = group and ReachableButtons(group)
    if not list or #list < MIN_ENTRIES then
        return nil
    end
    local left, _, width = current:GetScaledRect()
    if not left then
        return nil
    end
    local right = left + width
    local best
    for _, entry in ipairs(list) do
        if entry.x >= left and entry.x <= right then
            if not best or (toBottom and entry.y < best.y) or (not toBottom and entry.y > best.y) then
                best = entry
            end
        end
    end
    if best and best.button ~= current then
        return best.button
    end
end

local function Wrap(toBottom)
    -- Holding the direction stops at the end; a new press goes around
    if InCombat() or nav.isRepeating or not nav.activeInfo then
        return
    end
    local frame, current = nav.activeInfo.frame, nav.currentButton
    if not frame or not current or not IsMenu(frame) then
        return
    end
    local target = OtherEnd(current, toBottom)
    if target then
        nav:SetTargetButtonForFrame(frame, target)
    end
end

local owner = {}
nav:RegisterCallback("HitTopEdge", function() Wrap(true) end, owner)
nav:RegisterCallback("HitBottomEdge", function() Wrap(false) end, owner)
