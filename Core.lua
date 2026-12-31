local frame = CreateFrame("Frame")
local ef, db
local slots = {13, 10, 8} -- Never swap the Insignia in trinket 2.
local mountEnchant = {[10] = 930, [8] = 464} -- Riding Skill, Mithril Spurs
local world, hovering, hoverTimer, scheduled, testing
local manual, failures = {}, {}
local update

local ore = {}
for _, name in ipairs({
    "Copper Vein", "Poor Copper Vein", "Tin Vein", "Silver Vein", "Iron Deposit",
    "Gold Vein", "Mithril Deposit", "Truesilver Deposit", "Dark Iron Deposit",
    "Small Thorium Vein", "Rich Thorium Vein", "Thorium Vein", "Hakkari Thorium Vein",
    "Incendicite Mineral Vein", "Lesser Bloodstone Deposit", "Indurium Mineral Vein",
    "Small Obsidian Chunk", "Large Obsidian Chunk",
}) do ore[name] = true end

local function known(value)
    if not (issecretvalue and issecretvalue(value)) then return value end
end

local function schedule(delay)
    if not world or scheduled then return end
    scheduled = true
    C_Timer.After(delay or 0, function()
        scheduled = nil
        if world then update() end
    end)
end

-- Only world objects, never bag items, map pins or chat links. A short grace
-- period spans tooltip refreshes and the click that starts a mining cast.
local function leaveOre()
    if not hovering or hoverTimer then return end
    hoverTimer = C_Timer.NewTimer(0.65, function()
        hovering, hoverTimer = nil, nil
        schedule()
    end)
end

local function onObject(tip, data)
    if tip ~= GameTooltip or not world or not db.mining or InCombatLockdown() then return end
    local lines = data and known(data.lines)
    local name = lines and lines[1] and known(lines[1].leftText)
    if not name or not ore[(name:gsub("^Ooze Covered ", ""))] then
        leaveOre()
        return
    end
    if hoverTimer then hoverTimer:Cancel() hoverTimer = nil end
    if not hovering then hovering = true schedule() end
end

local function target(setName, slot)
    local set = C_EquipmentSet.GetEquipmentSetID(setName)
    if not set then return end
    local items, ignored = ef:GetEquipmentSetItems(set)
    local id = items[slot]
    if ignored[slot] or not id or id <= 0 then return end
    local guid = ef:GetEquipmentSetSlotGUID(set, slot)
    if guid and setName == "Mount" and mountEnchant[slot] then
        -- Read the actual saved pair each time. It can be enchanted in trade
        -- without changing its GUID or re-saving the equipment set.
        local kind, a, b = ef:GetEquipmentSetSlotLocation(set, slot)
        local link
        if kind == "bag" then link = known(C_Container.GetContainerItemLink(a, b))
        elseif kind == "equipment" then link = known(GetInventoryItemLink("player", a)) end
        if not link or tonumber(link:match("item:%d+:(%d+)") or "0") ~= mountEnchant[slot] then
            return nil, nil, id
        end
    end
    if guid then return id, guid end
end

local function retry(slot)
    failures[slot] = (failures[slot] or 0) + 1
    if failures[slot] < 6 then
        schedule(0.35)
    elseif failures[slot] == 6 then
        print("Hunter Mount Set: check your bags for the item for slot", slot)
    end
end

local function swap(slot, setName)
    local previous = db.saved[slot]
    if not setName then manual[slot] = nil end
    if manual[slot] or (not setName and not previous) then return end
    local current = ef:GetEquippedItemGUID(slot)
    local currentID = ef:GetEquippedItemID(slot)
    if not current or not currentID then return end
    if previous and current ~= previous.applied and current ~= previous.original then
        -- Another set or a manual change took over. Leave that choice alone.
        db.saved[slot], manual[slot] = nil, setName ~= nil
        return
    end
    if previous and current == previous.original and previous.confirmed then
        db.saved[slot], manual[slot] = nil, setName ~= nil
        return
    end
    if previous then previous.confirmed = current == previous.applied end
    local id, guid
    if setName then id, guid = target(setName, slot) end
    if not guid and previous then id, guid = previous.id, previous.original end
    if not guid then return end
    if guid == current then
        if previous and guid == previous.original then db.saved[slot] = nil end
        failures[slot] = nil
        return
    end
    local bag, index = ef:FindBagItemByGUID(guid, id)
    if not bag then retry(slot) return end
    local loc = ItemLocation:CreateFromBagAndSlot(bag, index)
    if C_Item.IsLocked(loc) or C_Item.IsLocked(ItemLocation:CreateFromEquipmentSlot(slot)) then
        retry(slot)
        return
    end
    -- Do not bind a new item, touch a dragged item or interrupt an equipment edit.
    local restoring = previous and guid == previous.original
    if not restoring and not C_Item.IsBound(loc) then return end
    if GetCursorInfo() or InCombatLockdown() then return end
    ef:SuppressEquipmentChangePrompts(0.6)
    if not ef:SwapBagItemIntoEquipmentSlot(bag, index, slot) then retry(slot) return end
    previous = previous or {id = currentID, original = current}
    if restoring then
        -- PvE may already use the Mining gloves. While still riding,
        -- switching to this pair is intentional and must not pin the slot.
        previous.confirmed = false
    else
        previous.applied, previous.confirmed = guid, false
    end
    db.saved[slot] = previous
    schedule(0.2)
    return true
end

update = function()
    if InCombatLockdown() or UnitIsDeadOrGhost("player") then return end
    local mounted = db.mount and IsMounted() and not UnitOnTaxi("player")
    local mining = db.mining and hovering
    if testing then mounted, mining = db.mount, db.mining end
    if not mounted and not mining and not next(db.saved) then
        manual, failures = {}, {}
        return
    end
    if GetCursorInfo() or known(UnitCastingInfo("player")) or known(UnitChannelInfo("player"))
        or ef.gearUpdateWorkflow or ef.nativeSetSwapInProgress then
        schedule(0.25)
        return
    end
    for _, slot in ipairs(slots) do
        local setName = slot == 10 and mining and "Mining" or mounted and "Mount" or nil
        if ef.gearPinned then setName = nil end
        if swap(slot, setName) then return end
    end
end

local function status(label)
    local count = 0
    for _ in pairs(db.saved) do count = count + 1 end
    print("Hunter Mount Set", label, "Mount (incl. BG)", db.mount and "on" or "off",
        "Mining", db.mining and "on" or "off", "saved", count)
    print("Feet, gloves, trinkets:", ef:GetEquippedItemID(8), ef:GetEquippedItemID(10),
        ef:GetEquippedItemID(13), ef:GetEquippedItemID(14))
    if label == "status" and not InCombatLockdown() then
        for _, slot in ipairs({10, 8}) do
            local id, _, pending = target("Mount", slot)
            if id or pending then
                print(slot == 10 and "Riding Skill" or "Mithril Spurs", id or pending,
                    id and "ready" or "waiting for enchant")
            end
        end
    end
end

local function command(text)
    local cmd = text:lower():match("^%s*(.-)%s*$")
    if cmd == "test" then
        if testing or IsMounted() or InCombatLockdown() or IsInInstance() or next(db.saved) then
            print("Test outside instances, unmounted and out of combat.")
            return
        end
        testing = true
        status("before")
        C_Timer.After(2, function()
            status("test")
            testing = nil
            schedule()
            C_Timer.After(2, function() status("after") end)
        end)
    elseif cmd == "on" or cmd == "off" then
        db.mount, db.mining = cmd == "on", cmd == "on"
    elseif cmd == "mining on" or cmd == "mining off" then
        db.mining = cmd == "mining on"
    elseif cmd == "mount on" or cmd == "mount off" then
        db.mount = cmd == "mount on"
    else
        status("status")
        print("/mountkit on | off | mount on/off | mining on/off | test")
        return
    end
    if not db.mining then hovering = nil end
    if cmd ~= "test" then status("settings") end
    schedule()
end

frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        ef = EquipmentForever
        -- Enable per character with /mountkit on. UnitName can omit the surname.
        HunterMountSetDB = HunterMountSetDB or {mount = false, mining = false, saved = {}}
        db = HunterMountSetDB
        SLASH_HUNTERMOUNTSET1 = "/mountkit"
        SlashCmdList.HUNTERMOUNTSET = command
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Object, onObject)
        GameTooltip:HookScript("OnTooltipCleared", leaveOre)
        GameTooltip:HookScript("OnHide", leaveOre)
        for _, name in ipairs({"PLAYER_MOUNT_DISPLAY_CHANGED", "PLAYER_REGEN_ENABLED",
            "PLAYER_ENTERING_WORLD", "PLAYER_LEAVING_WORLD", "PLAYER_ALIVE", "PLAYER_UNGHOST",
            "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED"}) do frame:RegisterEvent(name) end
        return
    elseif event == "PLAYER_LEAVING_WORLD" then
        world, hovering = nil, nil
        return
    elseif event == "PLAYER_ENTERING_WORLD" then
        world = true
    elseif event == "BAG_UPDATE_DELAYED" or event == "PLAYER_EQUIPMENT_CHANGED" then
        if not next(db.saved) then return end
    end
    schedule(event == "PLAYER_ENTERING_WORLD" and 0.4 or 0)
end)
