local addonName, addon = ...
local suite = ToolsAltDeletion or { providers = {} }
ToolsAltDeletion = suite

local function guid(value)
    return (not issecretvalue or not issecretvalue(value))
        and type(value) == "string" and value:match("^Player%-%d+%-%x+$") and value
end

local function tableOrNil(value)
    return type(value) == "table" and value or nil
end

local function snapshotScope()
    local snapshots = WoWToolsSnapshots
    return snapshots and snapshots.Scope()
end

local function record(target, list, key)
    local saved = list and list[key]
    if tableOrNil(saved) then target[#target + 1] = { list = list, key = key, saved = saved } end
end

local function remove(records)
    for _, entry in ipairs(records) do entry.list[entry.key] = nil end
end

if addonName == "HunterTools" then
    suite.providers[addonName] = {
        collect = function(add)
            for _, entry in pairs(HunterToolsAccountDB and HunterToolsAccountDB.profiles or {}) do
                if addon.FindOfflineAccountProfile(entry.guid) == entry then add(entry.guid, entry.name, entry.realm) end
            end
        end,
        plan = function(key)
            local entry = addon.FindOfflineAccountProfile(key)
            if entry then return function() return addon.DeleteOfflineAccountProfile(key, entry) end, entry end
        end,
    }
elseif addonName == "CommunicationToolsForever" or addonName == "CommunicationToolsClassic" then
    suite.providers[addonName] = {
        collect = function(add)
            for _, entry in ipairs(addon:ListThanksCharacters()) do add(entry.guid, entry.name) end
        end,
        plan = function(key)
            for _, entry in ipairs(addon:ListThanksCharacters()) do
                if entry.guid == key and not entry.current then
                    local records = addon.buffMessagesRoot.buffMessagesByCharacterV1
                    return function()
                        if not addon:RequestThanksCharacterDelete(entry.key) then return false end
                        local ok = addon:ConfirmThanksCharacterDelete(entry.key)
                        if ok and addon.RefreshThanksCharactersSettings then addon:RefreshThanksCharactersSettings() end
                        return ok
                    end, records[entry.key]
                end
            end
        end,
    }
elseif addonName == "CraftingTools" then
    suite.providers[addonName] = {
        collect = function(add)
            for key, entry in pairs(addon.savedData and addon.savedData.characters or {}) do
                add(key, entry.mailName or entry.firstName)
            end
        end,
        plan = function(key)
            local db = addon.savedData
            local saved = db and db.characters and db.characters[key]
            if saved and addon.foreverScope then
                return function() return addon.DeleteSuiteAlt(key, saved) end, saved
            end
        end,
    }
elseif addonName == "MailToolsForever" then
    suite.providers[addonName] = {
        collect = function(add)
            for name, entry in pairs(addon.db and addon.db.alts or {}) do add(entry.toolsCharacterGUID, name) end
        end,
        plan = function(key)
            if addon.active or addon.batch then return end
            for name, entry in pairs(addon.db and addon.db.alts or {}) do
                if entry.toolsCharacterGUID == key and name ~= addon.player then
                    return function() return addon:DeleteAlt(name) ~= nil end, entry
                end
            end
        end,
    }
elseif addonName == "MiniMapTools" then
    suite.providers[addonName] = {
        collect = function(add)
            local scope = snapshotScope()
            for name, entry in pairs(MiniMapToolsDB and MiniMapToolsDB.characters or {}) do
                if scope and entry.toolsScope == scope then add(entry.toolsCharacterGUID, name) end
            end
        end,
        plan = function(key)
            local scope = snapshotScope()
            local records = MiniMapToolsDB and MiniMapToolsDB.characters
            for name, entry in pairs(records or {}) do
                if scope and entry.toolsScope == scope and entry.toolsCharacterGUID == key and name ~= addon.character then
                    return function() records[name] = nil; return true end, entry
                end
            end
        end,
    }
elseif addonName == "AltTools" or addonName == "BagTools" then
    local function lists()
        local scope = snapshotScope()
        local stored = scope and WoWToolsSnapshotsDB and WoWToolsSnapshotsDB[scope]
        local scoped = scope and AltToolsDB and AltToolsDB.foreverScopes and AltToolsDB.foreverScopes[scope]
        return stored, scoped
    end
    suite.providers[addonName] = {
        collect = function(add)
            local stored, scoped = lists()
            for key, entry in pairs(stored or {}) do add(key, entry.name, entry.realm) end
            for key, entry in pairs(scoped and rawget(scoped, "characters") or {}) do add(key, entry.name, entry.realm) end
        end,
        plan = function(key)
            local stored, scoped = lists()
            local records = {}
            record(records, stored, key)
            record(records, scoped and rawget(scoped, "characters"), key)
            if #records == 0 then return end
            return function()
                remove(records)
                if scoped then
                    if scoped.setupShown then scoped.setupShown[key] = nil end
                    if scoped.selectedCharacter == key then scoped.selectedCharacter = nil end
                    if scoped.compare == key then scoped.compare = nil end
                end
                return true
            end, records[1].saved
        end,
    }
end

local slash = ({
    AltTools = "ALTTOOLS", BagTools = "BAGTOOLS", CommunicationToolsForever = "FOREVERCOMMUNICATIONS", CommunicationToolsClassic = "FOREVERCOMMUNICATIONS",
    CraftingTools = "CRAFTINGTOOLS", HunterTools = "HUNTERTOOLSFOREVER",
    MailToolsForever = "MAILTOOLSFOREVER", MiniMapTools = "MINIMAPTOOLS",
})[addonName]
local function installCommand()
    local current = guid(UnitGUID("player"))
    if addonName == "MailToolsForever" then
        local entry = addon.db and addon.db.alts and addon.db.alts[addon.player]
        if current and entry and not entry.toolsCharacterGUID then entry.toolsCharacterGUID = current end
    elseif addonName == "MiniMapTools" then
        local scope = snapshotScope()
        local entry = MiniMapToolsDB and MiniMapToolsDB.characters and MiniMapToolsDB.characters[addon.character]
        if current and scope and entry and not entry.toolsCharacterGUID then
            entry.toolsCharacterGUID, entry.toolsScope = current, scope
        end
    end
    local previous = slash and SlashCmdList[slash]
    if previous then
        SlashCmdList[slash] = function(message, ...)
            if (message or ""):lower():match("^%s*deletealt%s*$") then return suite.Open() end
            return previous(message, ...)
        end
    end
end

if not suite.Open then
    local function candidates()
        local current, entries = guid(UnitGUID("player")), {}
        if not current then return entries end
        local function add(key, name, realm)
            if not guid(key) or key == current then return end
            if type(name) ~= "string" or name == "" then name = key end
            if type(realm) == "string" and realm ~= "" then name = name .. " (" .. realm .. ")" end
            if not entries[key] or entries[key] == key then entries[key] = name end
        end
        for _, provider in pairs(suite.providers) do provider.collect(add) end
        return entries
    end

    local function plan(key)
        local result = {}
        for name, provider in pairs(suite.providers) do
            local action, saved = provider.plan(key)
            if action then result[name] = { action = action, saved = saved } end
        end
        return result
    end

    StaticPopupDialogs.TOOLS_DELETE_OFFLINE_ALT = {
        text = "Delete saved data for %s?\n\nMatching records in: %s\n\nRecords without a verified character identity are kept.",
        button1 = DELETE,
        button2 = CANCEL,
        timeout = 0,
        hideOnEscape = true,
        OnAccept = function(_, request)
            if InCombatLockdown() or not candidates()[request.key] then return end
            local updated = plan(request.key)
            for name, entry in pairs(updated) do
                if not request.plan[name] or request.plan[name].saved ~= entry.saved then
                    print("Tools: The saved records changed. Open the deletion menu again.")
                    return
                end
            end
            for name in pairs(request.plan) do
                if not updated[name] then
                    print("Tools: The saved records changed. Open the deletion menu again.")
                    return
                end
            end
            local deleted = {}
            for name, entry in pairs(updated) do
                local ok, result = pcall(entry.action)
                if ok and result then
                    deleted[#deleted + 1] = name
                else
                    print("Tools: Could not delete the record in " .. name .. ".")
                end
            end
            table.sort(deleted)
            if #deleted > 0 then print("Tools: Removed saved data from " .. table.concat(deleted, ", ") .. ".") end
        end,
    }

    function suite.Menu(menu)
        menu:CreateTitle("Delete from all Tools")
        local keys, entries = {}, candidates()
        for key in pairs(entries) do keys[#keys + 1] = key end
        table.sort(keys, function(a, b)
            if entries[a] == entries[b] then return a < b end
            return entries[a] < entries[b]
        end)
        for _, key in ipairs(keys) do
            menu:CreateButton(entries[key] .. " [" .. key .. "]", function()
                local actions, names = plan(key), {}
                for name in pairs(actions) do names[#names + 1] = name end
                table.sort(names)
                if #names > 0 then
                    StaticPopup_Show("TOOLS_DELETE_OFFLINE_ALT", entries[key], table.concat(names, ", "),
                        { key = key, plan = actions })
                end
            end)
        end
        if #keys == 0 then menu:CreateTitle("No matching offline characters") end
        if menu.SetScrollMode then menu:SetScrollMode(300) end
    end

    function suite.Open(owner)
        if InCombatLockdown() or not MenuUtil or not MenuUtil.CreateContextMenu then return end
        MenuUtil.CreateContextMenu(owner or UIParent, function(_, menu) suite.Menu(menu) end)
    end
end

if IsLoggedIn() then
    installCommand()
else
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("PLAYER_LOGIN")
    frame:SetScript("OnEvent", installCommand)
end
