local _, FC = ...

local function safeLabel(value)
    return type(value) == "string" and #value > 0 and #value <= 160 and not value:find("[%c|]")
end
function FC:NoteThanksCharacterOwner(messages)
    local getter = UnitNameUnmodified or UnitName
    if type(getter) ~= "function" then return end
    local ok, first, second = pcall(getter, "player")
    if not ok or not self:IsPublic(first) or not safeLabel(first) then return end
    local name = first
    if self.contextKey and self:IsPublic(second) and safeLabel(second)
        and first:sub(-#second - 1):lower() ~= (" " .. second):lower() then name = first .. " " .. second end
    if self:IsPublic(second) and safeLabel(second) then name = first .. "-" .. second end
    if safeLabel(name) then messages.ownerName = name end
end
function FC:ListThanksCharacters()
    local root, scope = self.buffMessagesRoot, self.buffMessagesScope
    local records = root and root.buffMessagesByCharacterV1
    local result = {}
    if type(records) ~= "table" or type(scope) ~= "string" then return result end
    local prefix = scope .. "\n"
    for key, record in pairs(records) do
        if type(key) == "string" and key:sub(1, #prefix) == prefix and type(record) == "table" then
            local guid = key:sub(#prefix + 1)
            if #guid <= 160 and guid:match("^Player%-%w[%w%-]*$") then
                result[#result + 1] = {key = key, guid = guid,
                    name = safeLabel(record.ownerName) and record.ownerName or "Unlabeled character",
                    current = key == self.buffMessagesCharacterKey}
            end
        end
    end
    table.sort(result, function(a, b)
        if a.current ~= b.current then return a.current end
        if a.name:lower() ~= b.name:lower() then return a.name:lower() < b.name:lower() end
        return a.key < b.key
    end)
    return result
end
local function deletable(self, key)
    if key == self.buffMessagesCharacterKey then return false, "The current character cannot be deleted here. Use Restore defaults to reset its messages." end
    for _, entry in ipairs(self:ListThanksCharacters()) do if entry.key == key then return true end end
    return false, "That saved character is no longer available in this scope."
end
function FC:RequestThanksCharacterDelete(key)
    self.pendingThanksCharacterDelete = nil
    local ok, reason = deletable(self, key)
    if not ok then return false, reason end
    self.pendingThanksCharacterDelete = {key = key, scope = self.buffMessagesScope, root = self.buffMessagesRoot, record = self.buffMessagesRoot.buffMessagesByCharacterV1[key], expires = GetTime() + 10}
    return true, "Click Confirm delete within ten seconds to remove only this character's saved Buff Thanks messages."
end
function FC:ConfirmThanksCharacterDelete(key)
    local pending = self.pendingThanksCharacterDelete
    self.pendingThanksCharacterDelete = nil
    if not pending or pending.key ~= key or pending.scope ~= self.buffMessagesScope or pending.root ~= self.buffMessagesRoot or GetTime() >= pending.expires then
        return false, "Confirmation expired or changed. Click Delete again."
    end
    local ok, reason = deletable(self, key)
    if not ok then return false, reason end
    if self.buffMessagesRoot.buffMessagesByCharacterV1[key] ~= pending.record then return false, "That profile changed. Click Delete again." end
    self.buffMessagesRoot.buffMessagesByCharacterV1[key] = nil
    return true, "Saved Buff Thanks messages deleted. Logging into that character will create a fresh profile."
end
function FC:BuildThanksCharactersSettings(panel, text)
    text("Remove an inactive character's saved Buff Thanks messages. This does not remove a WoW character, whisper history, shared settings, or records in other scopes. A future login creates a fresh message profile.", "GameFontHighlightSmall", 20, -8, 440)
    text("Older profiles show their GUID until that character next logs in to record its name.", "GameFontHighlightSmall", 20, -90, 440)
    local status = text("", "GameFontHighlightSmall", 20, -164, 440)
    local search
    search = FC:CreateSearch(panel, 20, -126, 415, function() if FC.RefreshThanksCharactersSettings then FC:RefreshThanksCharactersSettings() end end)
    FC.thanksCharacterSearch = search
    local count = text("", "GameFontNormal", 20, -210, 246)
    if ToolsAltDeletion and MenuUtil and MenuUtil.CreateContextMenu then
        local deleteAll = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        deleteAll:SetSize(158, 24)
        deleteAll:SetPoint("TOPLEFT", 277, -203)
        deleteAll:SetText("Delete from all Tools")
        deleteAll:SetScript("OnClick", function(self) ToolsAltDeletion.Open(self) end)
    end
    local scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 20, -244); scroll:SetSize(415, 270)
    local child = CreateFrame("Frame", nil, scroll); child:SetSize(410, 270); scroll:SetScrollChild(child)
    local rows = {}
    local function refresh()
        local entries = FC:FilterNamedEntries(FC:ListThanksCharacters(), (search:GetText() or ""):lower())
        count:SetText("Character (" .. #entries .. ") - " .. (FC.buffMessagesScope or ""))
        child:SetHeight(math.max(270, #entries * 66))
        local maximum = math.max(0, #entries * 66 - 270)
        local currentScroll = scroll:GetVerticalScroll()
        if type(currentScroll) == "number" then scroll:SetVerticalScroll(math.min(maximum, currentScroll)) end
        for i, entry in ipairs(entries) do
            local row = rows[i]
            if not row then
                row = {frame = CreateFrame("Frame", nil, child, "BackdropTemplate")}; rows[i] = row
                row.frame:SetPoint("TOPLEFT", 0, -(i - 1) * 66); row.frame:SetSize(410, 62)
                local function label(font, y)
                    local f = row.frame:CreateFontString(nil, "ARTWORK", font)
                    f:SetPoint("TOPLEFT", 0, y); f:SetWidth(250); f:SetJustifyH("LEFT"); f:SetWordWrap(false); return f
                end
                row.name = label("GameFontHighlight", -4); row.guid = label("GameFontHighlightSmall", -25)
                row.remove = CreateFrame("Button", nil, row.frame, "UIPanelButtonTemplate")
                row.remove:SetPoint("TOPRIGHT", -2, -4); row.remove:SetSize(146, 24); if FC.StyleAction then FC:StyleAction(row.remove) end
                row.remove:SetScript("OnClick", function()
                    local key = row.key
                    if FC.confirmation then FC.confirmation.root:Hide() end
                    local ok, reason = FC:RequestThanksCharacterDelete(key)
                    status:SetText(reason or "")
                    if not ok then return end
                    FC:ConfirmAction("Delete saved alt: " .. row.owner, "Character: " .. row.owner .. "\n" .. row.guidValue .. "\nOnly this alt's Buff Thanks messages in " .. (FC.buffMessagesScope or "") .. " will be deleted. Shared settings and history are kept. A future login creates a fresh profile. Confirm within ten seconds.", function()
                        local _, message = FC:ConfirmThanksCharacterDelete(key); status:SetText(message); refresh()
                    end, function() FC.pendingThanksCharacterDelete = nil; status:SetText("Deletion cancelled."); refresh() end, "Delete")
                end)
            end
            row.key, row.owner, row.guidValue = entry.key, entry.name, entry.guid
            row.name:SetText(entry.name .. (entry.current and " (current)" or ""))
            row.guid:SetText(entry.guid)
            local pending = FC.pendingThanksCharacterDelete
            row.remove:SetText(entry.current and "Current character" or "Delete saved alt")
            row.remove:SetEnabled(not entry.current)
            row.frame:EnableMouse(true)
            row.frame:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8X8"})
            row.frame:SetBackdropColor(0.2, 0.3, 0.4, (FC.selectedThanksCharacterKey or FC.buffMessagesCharacterKey) == entry.key and 0.45 or 0)
            row.frame:SetScript("OnMouseDown", function() FC.selectedThanksCharacterKey = row.key; refresh() end)
            row.frame:Show()
        end
        for i = #entries + 1, #rows do rows[i].frame:Hide() end
    end
    panel:SetScript("OnHide", function() FC.pendingThanksCharacterDelete = nil; status:SetText(""); refresh() end)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local position = self:GetVerticalScroll()
        if type(position) == "number" then self:SetVerticalScroll(math.max(0, math.min(math.max(0, #FC:ListThanksCharacters() * 66 - 270), position - delta * 40))) end
    end)
    self.thanksCharacterControls = {rows = rows, status = status, scroll = scroll}
    self.RefreshThanksCharactersSettings = refresh
    refresh()
    return 540
end
