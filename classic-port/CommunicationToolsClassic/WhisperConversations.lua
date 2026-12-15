local _, FC = ...
local module = {}
FC.modules[#FC.modules + 1] = module
local settings, history, main, active
local detached, tabButtons = {}, {}
local tabOffset = 0
local MAX_CONVERSATIONS = 40

local function nameOf(value)
    local key, full = FC:NormalizeBlacklistName(value)
    if not key then return end
    local name = full
    return (strlower or string.lower)(name), name
end
local function clean(value)
    return value:gsub("|H.-|h(.-)|h", "%1"):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        :gsub("|T.-|t", "[icon]"):gsub("|A.-|a", "[icon]"):gsub("[%c]", " "):gsub("|", "")
end
local function ordered()
    local keys = {}
    for key in pairs(history) do keys[#keys + 1] = key end
    table.sort(keys, function(a, b)
        if history[a].updated == history[b].updated then return a < b end
        return history[a].updated > history[b].updated
    end)
    return keys
end
local function label(parent, text, x, y, width)
    local font = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    font:SetPoint("TOPLEFT", x, y)
    font:SetWidth(width)
    font:SetJustifyH("LEFT")
    font:SetText(text)
    return font
end
local function button(parent, text, width, x, y, callback)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, 24); if FC.StyleAction then FC:StyleAction(b) end
    b:SetPoint("TOPLEFT", x, y)
    b:SetText(text)
    b:SetScript("OnClick", callback)
    return b
end
local function visible(key)
    return (detached[key] and detached[key]:IsShown()) or (active == key and main and main:IsShown())
end
local function render(window, key)
    window.messages:Clear()
    local conversation = history[key]
    if not conversation then return end
    window.title:SetText(conversation.name)
    for _, entry in ipairs(conversation.messages) do
        local stamp = date and date("%H:%M", entry.time) or ""
        window.messages:AddMessage("[" .. stamp .. "] " .. (entry.outgoing and "You" or conversation.name) .. ": " .. entry.text,
            entry.outgoing and 0.65 or 1, entry.outgoing and 0.85 or 0.7, 1)
    end
    window.messages:ScrollToBottom()
end
function FC:RefreshWhisperTabs()
    if not main then return end
    local keys = ordered()
    if FC.conversationSearch and FC.conversationSearch ~= "" then
        local filtered = {}
        for _, key in ipairs(keys) do if history[key].name:lower():find(FC.conversationSearch, 1, true) then filtered[#filtered + 1] = key end end
        keys = filtered
    end
    tabOffset = math.max(0, math.min(tabOffset, math.max(0, #keys - 6)))
    for index, b in ipairs(tabButtons) do
        local key = keys[tabOffset + index]
        b.key = key
        b.deleteButton.key = key
        if key then
            local c = history[key]
            b:SetText((key == active and "> " or "") .. c.name .. ((c.unread or 0) > 0 and " (" .. c.unread .. ")" or ""))
            if FC.SetActionSelected then FC:SetActionSelected(b, key == active) end
            b:Show(); b.deleteButton:Show()
        else b:Hide(); b.deleteButton:Hide() end
    end
end
function FC:IsConversationReplyFocused()
    if main and main:IsShown() and main.reply:HasFocus() then return true end
    for _, window in pairs(detached) do
        if window:IsShown() and window.reply:HasFocus() then return true end
    end
    return false
end
function FC:SendConversationWhisper(key, message)
    local c = history[key]
    if not settings.enabled or not c or FC:IsBlacklisted(c.name) then return false end
    if type(message) ~= "string" or not message:find("%S") or #message > 255 or message:find("[%c|]") then
        self:Print("Use a plain-text whisper of 1-255 bytes."); return false
    end
    local api = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    if not api then return false end
    local ok = pcall(api, message, "WHISPER", nil, c.name)
    if not ok then self:Print("Whisper could not be submitted. Your draft is still in the reply box.") end
    -- Only CHAT_MSG_WHISPER_INFORM records outgoing messages, avoiding duplicate echoes.
    return ok
end
local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < 100000
end
function FC:SaveWhisperWindowPosition(key, window)
    if key and not history[key] then return end
    local x, y = window:GetCenter()
    local width, height = UIParent:GetWidth(), UIParent:GetHeight()
    if finite(x) and finite(y) and finite(width) and finite(height) then
        local position = {x = x - width / 2, y = y - height / 2}
        if key then history[key].position = position else settings.position = position end
    end
end
local windowLevel = 100
local function bringForward(window)
    windowLevel = windowLevel + 20
    window:SetFrameLevel(windowLevel)
end
local function placeDetached(window, key)
    local saved = history[key] and history[key].position
    local x, y = 40, -40
    if type(saved) == "table" and finite(saved.x) and finite(saved.y) then
        x, y = saved.x, saved.y
    else
        local width, height = UIParent:GetWidth(), UIParent:GetHeight()
        if finite(width) and finite(height) then
            local ww, wh = window:GetWidth(), window:GetHeight()
            ww, wh = finite(ww) and ww or 360, finite(wh) and wh or 280
            local function overlap(other, cx, cy)
                if not other or other == window or not other:IsShown() then return 0 end
                local ox, oy = other:GetCenter()
                if not finite(ox) or not finite(oy) then return 0 end
                local ow, oh = other:GetWidth(), other:GetHeight()
                ow, oh = finite(ow) and ow or 360, finite(oh) and oh or 280
                local dx = math.min(cx + ww/2 + 6, ox + ow/2 + 6) - math.max(cx - ww/2 - 6, ox - ow/2 - 6)
                local dy = math.min(cy + wh/2 + 6, oy + oh/2 + 6) - math.max(cy - wh/2 - 6, oy - oh/2 - 6)
                return math.max(0, dx) * math.max(0, dy)
            end
            local best = math.huge
            local rows = math.max(1, math.floor(height / (wh + 12)))
            local columns = math.max(1, math.floor(width / (ww + 12)))
            for row = 0, rows - 1 do
                for col = 0, columns - 1 do
                    local cx = math.max(ww/2, width - 12 - ww/2 - col * (ww + 12))
                    local cy = math.max(wh/2, height - 12 - wh/2 - row * (wh + 12))
                    local area = overlap(main, cx, cy)
                    for _, other in pairs(detached) do area = area + overlap(other, cx, cy) end
                    if area < best then x, y, best = cx - width/2, cy - height/2, area end
                end
            end
        end
    end
    window:ClearAllPoints()
    window:SetPoint("CENTER", UIParent, "CENTER", x, y)
end
local function windowFor(key)
    local w = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    w:SetSize(key and 360 or 540, 280)
    local saved = not key and settings.position
    if type(saved) == "table" and finite(saved.x) and finite(saved.y) then
        w:SetPoint("CENTER", UIParent, "CENTER", saved.x, saved.y)
    else
        w:SetPoint("CENTER", UIParent, "CENTER", key and 40 or 0, key and -40 or 0)
    end
    w:SetFrameStrata("HIGH")
    bringForward(w)
    w:SetScript("OnShow", function(self) bringForward(self) end)
    w:SetScript("OnMouseDown", function(self) bringForward(self) end)
    w:SetClampedToScreen(true)
    w:SetMovable(true)
    w:EnableMouse(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", function(self) bringForward(self); self:StartMoving() end)
    w:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); FC:SaveWhisperWindowPosition(key, self) end)
    w:SetResizable(true)
    if w.SetResizeBounds then w:SetResizeBounds(key and 320 or 500, 260, 1100, 800) end
    FC:StyleWindow(w)
    w.title = label(w, "Whisper Conversations", 12, -12, key and 250 or 430)
    local close = CreateFrame("Button", nil, w, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -4, -4)
    close:SetScript("OnClick", function()
        if key and history[key] then history[key].draft = w.reply:GetText() end
        w:Hide()
    end)
    local left = key and 16 or 212
    local messages = CreateFrame("ScrollingMessageFrame", nil, w)
    messages:SetPoint("TOPLEFT", left, -66)
    messages:SetPoint("BOTTOMRIGHT", -16, 52)
    messages:SetFontObject(GameFontHighlight)
    messages:SetJustifyH("LEFT")
    messages:SetFading(false)
    messages:SetMaxLines(500)
    messages:EnableMouseWheel(true)
    messages:SetScript("OnMouseWheel", function(self, delta)
        if delta > 0 then self:ScrollUp() else self:ScrollDown() end
    end)
    w.messages = messages
    local reply = CreateFrame("EditBox", nil, w, "InputBoxTemplate")
    reply:SetPoint("BOTTOMLEFT", left + 4, 24)
    reply:SetPoint("BOTTOMRIGHT", -84, 24)
    reply:SetHeight(28)
    reply:SetAutoFocus(false)
    reply:SetMaxBytes(255)
    w.reply = reply
    local function send()
        if FC:SendConversationWhisper(key or active, reply:GetText()) then reply:SetText(""); reply:ClearFocus() end
    end
    reply:SetScript("OnEnterPressed", send)
    reply:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    local sendButton = CreateFrame("Button", nil, w, "UIPanelButtonTemplate")
    sendButton:SetSize(60, 24); if FC.StyleAction then FC:StyleAction(sendButton) end
    sendButton:SetPoint("BOTTOMRIGHT", -18, 24)
    sendButton:SetText("Send")
    sendButton:SetScript("OnClick", send)
    local grip = CreateFrame("Button", nil, w)
    grip:SetSize(18, 18)
    grip:SetPoint("BOTTOMRIGHT", -2, 2)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetScript("OnMouseDown", function() w:StartSizing("BOTTOMRIGHT") end)
    grip:SetScript("OnMouseUp", function() w:StopMovingOrSizing(); FC:SaveWhisperWindowPosition(key, w) end)
    if key then
        button(w, "Attach to tabs", 130, 20, -43, function()
            w:Hide(); FC:OpenWhisperConversation(key, true)
        end)
        w.removeButton = button(w, "Remove", 80, 158, -43, function() FC:DeleteWhisperConversation(key) end)
        w.removeButton.key = key
        w.removeButton.tooltipText = "Delete this conversation, its draft and saved history immediately. Other conversations are kept."

    else
        button(w, "Detach", 80, 212, -36, function()
            if active then FC:DetachWhisperConversation(active) end
        end)
        button(w, "Settings", 80, 300, -36, function() FC:ShowSettingsPage("whisperConversations") end)
        if FC.CreateSearch then FC:CreateSearch(w, 388, -36, 136, function(value) FC.conversationSearch = value; tabOffset = 0; FC:RefreshWhisperTabs() end) end
        for i = 1, 6 do
            local b = button(w, "", 122, 16, -66 - (i - 1) * 25, function(self)
                if self.key then FC:OpenWhisperConversation(self.key) end
            end)
            b.deleteButton = button(w, "Remove", 58, 146, -66 - (i - 1) * 25, function(self)
                if self.key then FC:DeleteWhisperConversation(self.key) end
            end)
            b.deleteButton:SetScript("OnEnter", function(self)
                if GameTooltip then
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetText("Delete this conversation and its saved history")
                    GameTooltip:Show()
                end
            end)
            b.deleteButton:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
            tabButtons[i] = b
        end
        button(w, "Previous", 72, 16, -36, function() tabOffset = tabOffset - 6; FC:RefreshWhisperTabs() end)
        button(w, "Next", 72, 94, -36, function() tabOffset = tabOffset + 6; FC:RefreshWhisperTabs() end)
    end
    w:Hide()
    return w
end
function FC:OpenWhisperConversationsFromSettings()
    if not settings.enabled then self:Print("Enable Whisper Conversations on the tool menu first."); return end
    for _, page in pairs(self.settingsPages or {}) do page.root:Hide() end
    self.currentSettingsPage = nil
    self:OpenWhisperConversation()
end
function FC:OpenWhisperConversation(key, attach)
    if not settings.enabled then self:Print("Enable Whisper Conversations on the tool menu first."); return end
    key = key or ordered()[1]
    if key and history[key] and self:IsBlacklisted(history[key].name) then return end
    if key and settings.mode == "separate" and not attach then
        if detached[key] and detached[key]:IsShown() then
            history[key].unread = 0; render(detached[key], key); self:RefreshWhisperTabs()
        else self:DetachWhisperConversation(key) end
        return
    end
    if attach and key and detached[key] then
        history[key].draft = detached[key].reply:GetText()
        detached[key]:Hide(); detached[key].attached = true
    end
    if key and detached[key] and not detached[key].attached and not attach then
        if not detached[key]:IsShown() then placeDetached(detached[key], key) end
    detached[key].attached = false
    detached[key]:Show(); history[key].unread = 0; render(detached[key], key)
    else
        if not main then main = windowFor() end
        if active and history[active] then history[active].draft = main.reply:GetText() end
        active = key
        main.reply:SetText(key and history[key] and history[key].draft or "")
        main:Show()
        main.messages:Clear()
        if key and history[key] then history[key].unread = 0; render(main, key)
        else main.title:SetText("Whisper Conversations â€” no saved messages") end
    end
    self:RefreshWhisperTabs()
end
function FC:DetachWhisperConversation(key)
    if not history[key] or not settings.enabled then return end
    if not detached[key] then detached[key] = windowFor(key) end
    if main and active == key then
        history[key].draft = main.reply:GetText()
        main.reply:SetText(""); active = nil; main.messages:Clear(); main.title:SetText("Whisper Conversations")
    end
    if not detached[key]:IsShown() then detached[key].reply:SetText(history[key].draft or "") end
    if not detached[key]:IsShown() then placeDetached(detached[key], key) end
    detached[key].attached = false
    detached[key]:Show(); history[key].unread = 0
    render(detached[key], key); self:RefreshWhisperTabs()
end
function FC:SetWhisperConversationsEnabled(value)
    settings.enabled = value == true
    if not settings.enabled then
        if main then main:Hide() end
        for _, w in pairs(detached) do w:Hide() end
    end
    if self.RefreshSettings then self:RefreshSettings() end
end
function FC:SetWhisperConversationMode(mode)
    if mode ~= "tabbed" and mode ~= "separate" then return end
    if active and main and history[active] then history[active].draft = main.reply:GetText() end
    if main then main:Hide() end
    for key, w in pairs(detached) do
        if history[key] then history[key].draft = w.reply:GetText() end
        w:Hide(); w.attached = mode == "tabbed"
    end
    settings.mode = mode
    if self.RefreshWhisperConversationSettings then self:RefreshWhisperConversationSettings() end
end
function FC:DeleteWhisperConversation(key)
    if not key or not history[key] then return end
    history[key] = nil
    if detached[key] then
        detached[key].reply:SetText("")
        detached[key].messages:Clear()
        detached[key]:Hide()
    end
    if active == key then
        active = nil
        if main then
            main.reply:SetText("")
            main.messages:Clear()
            main.title:SetText("Whisper Conversations — no conversation selected")
            local nextKey = ordered()[1]
            if nextKey and main:IsShown() then self:OpenWhisperConversation(nextKey, true) end
        end
    end
    self:RefreshWhisperTabs()
end
function FC:ClearWhisperHistory()
    for key in pairs(history) do history[key] = nil end
    active = nil
    if main then main.reply:SetText(""); main.messages:Clear(); main.title:SetText("Whisper Conversations") end
    for _, w in pairs(detached) do w.reply:SetText(""); w:Hide() end
    self:RefreshWhisperTabs()
end
local function prune(protectedKey)
    for _, c in pairs(history) do
        while #c.messages > settings.limit do table.remove(c.messages, 1) end
    end
    local keys = ordered()
    local remaining = #keys
    for i = #keys, 1, -1 do
        if remaining <= MAX_CONVERSATIONS then break end
        local key = keys[i]
        if key ~= protectedKey then
            if detached[key] then detached[key]:Hide(); detached[key] = nil end
            if active == key then active = nil; if main then main.messages:Clear(); main.reply:SetText("") end end
            history[key] = nil
            remaining = remaining - 1
        end
    end
end
function FC:RecordConversationWhisper(event, message, author, flags, guid)
    local incoming = event == "CHAT_MSG_WHISPER"
    local function decision(reason)
        if incoming then FC.whisperLastDecision = reason end
    end
    decision("Checking friend mute")
    if event == "CHAT_MSG_WHISPER" and self.IsFriendMuted and self:IsFriendMuted(author, guid) then decision("Friend muted"); return end
    decision("Checking word filter")
    if event == "CHAT_MSG_WHISPER" and self.IsChatFiltered and self:IsChatFiltered(message, event) then decision("Word filter matched"); return end
    decision("Checking guild filter")
    if event == "CHAT_MSG_WHISPER" and self.IsGuildFiltered and self:IsGuildFiltered(author, guid) then decision("Guild filter matched"); return end
    if not settings.enabled then decision("Whisper Conversations disabled"); return end
    if not self:IsPublic(message) then decision("Message restricted by game"); return end
    if not self:IsPublic(author) then decision("Sender restricted by game"); return end
    if not self:IsPublic(flags) then decision("Sender flags restricted by game"); return end
    if type(message) ~= "string" or type(author) ~= "string" then decision("Missing message or sender"); return end
    if flags == "GM" then decision("GM whisper excluded"); return end
    decision("Checking player blacklist")
    if self:IsBlacklisted(author) then decision("Player blacklisted"); return end
    decision("Normalizing sender name")
    local key, name = nameOf(author)
    if not key then decision("Sender name or realm unavailable"); return end
    local outgoing = event == "CHAT_MSG_WHISPER_INFORM"
    local c = history[key] or {name = name, messages = {}, unread = 0}
    history[key] = c
    c.updated = time()
    c.messages[#c.messages + 1] = {text = clean(message):sub(1, 2048), time = c.updated, outgoing = outgoing}
    local dnd = self.db.doNotDisturb
    local hidden = dnd and dnd.enabled and dnd.hide
    if not outgoing and not visible(key) then c.unread = math.min(999, (c.unread or 0) + 1) end
    prune(key)
    if hidden and not outgoing then decision("DND hides incoming whispers"); self:RefreshWhisperTabs(); return end
    if not outgoing and not visible(key) and settings.autoOpen and not hidden
        and not (main and main:IsShown() and main.reply:HasFocus())
        and not (settings.suppressInCombat and InCombatLockdown and InCombatLockdown()) then
        decision("Opening conversation window")
        self:OpenWhisperConversation(key)
        decision("Conversation window opened")
    elseif visible(key) then
        decision("Conversation already visible")
        c.unread = 0
        if detached[key] and detached[key]:IsShown() then render(detached[key], key) end
        if active == key and main and main:IsShown() then render(main, key) end
    else
        if not settings.autoOpen then decision("Automatic opening disabled")
        elseif main and main:IsShown() and main.reply:HasFocus() then decision("Kept current reply focused")
        else decision("Combat suppression active") end
    end
    self:RefreshWhisperTabs()
end
function FC:PrintWhisperDiagnosis()
    self:Print("Whisper Conversations: " .. (settings.enabled and "enabled" or "disabled")
        .. "; auto-open " .. (settings.autoOpen and "on" or "off")
        .. "; combat suppression " .. (settings.suppressInCombat and "on" or "off") .. ".")
    self:Print("Last incoming whisper: " .. (self.whisperLastDecision or "No event received since reload") .. ".")
end
function FC:BuildWhisperConversationSettings(panel, text)
    text("Tabbed character whispers with detachable windows. History is saved on this computer across reloads and logouts. Normal chat whispers remain available.", "GameFontHighlightSmall", 20, -8, 440)
    local checks = {}
    for i, item in ipairs({{"autoOpen", "Open conversations on incoming whispers"}, {"suppressInCombat", "Do not open windows in combat"}}) do
        local key = item[1]
        local c = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
        c:SetPoint("TOPLEFT", 16, -80 - (i - 1) * 40); c:SetSize(28, 28)
        label(c, item[2], 34, -6, 400)
        c:SetScript("OnClick", function(self) settings[key] = self:GetChecked() == true end)
        checks[key] = c
    end
    local modes = {}
    for i, item in ipairs({{"tabbed", "Tabbed window (individual chats can detach)"}, {"separate", "Separate window for each person"}}) do
        local mode = item[1]
        local c = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
        c:SetPoint("TOPLEFT", 16, -175 - (i - 1) * 36); c:SetSize(28, 28)
        label(c, item[2], 34, -6, 400)
        c:SetScript("OnClick", function() FC:SetWhisperConversationMode(mode) end)
        modes[mode] = c
    end
    text("Messages saved per person (maximum 40 recent people)", "GameFontNormal", 20, -270, 440)
    local limits = {}
    for i, limit in ipairs({50, 100, 250, 500}) do
        limits[limit] = FC:CreateRadio(panel, tostring(limit), 20 + (i - 1) * 105, -300, 50, function()
            settings.limit = limit; prune(); FC:RefreshWhisperConversationSettings()
            if active and main then render(main, active) end
            for key, w in pairs(detached) do if history[key] then render(w, key) end end
        end)
    end
    local retention = text("", "GameFontHighlightSmall", 20, -338, 440)
    button(panel, "Open conversations", 200, 20, -375, function() FC:OpenWhisperConversationsFromSettings() end)
    button(panel, "Clear saved history", 200, 20, -420, function()
        FC:ConfirmAction("Clear saved whisper history", "Clear all conversations in this history scope? Other scopes and general settings are kept.", function() FC:ClearWhisperHistory() end, nil, "Clear")
    end)
    text("Drag a window to move it; drag its bottom-right corner to resize. Use Detach or Attach to tabs to move a conversation. Closing a window keeps its history. Reply with Enter or Send. Scroll over messages to read older entries.", "GameFontHighlightSmall", 20, -480, 440)
    text("Ignored players are excluded. DND's hide option suppresses automatic opening. Combat suppression keeps recording history without opening windows. Battle.net whispers are not supported. Disabling this tool pauses recording and hides its windows.", "GameFontHighlightSmall", 20, -570, 440)
    function FC:RefreshWhisperConversationSettings()
        for key, c in pairs(checks) do c:SetChecked(settings[key]) end
        for mode, c in pairs(modes) do c:SetChecked(settings.mode == mode) end
        for limit, radio in pairs(limits) do radio:SetChecked(settings.limit == limit) end
        retention:SetText("Currently saving " .. settings.limit .. " messages per person.")
    end
    FC.whisperSettingsControls = {modes = modes, limits = limits, checks = checks}
    self:RefreshWhisperConversationSettings()
    return 700
end
function module:Initialize()
    if type(FC.db.whisperConversations) ~= "table" then FC.db.whisperConversations = {} end
    settings = FC.db.whisperConversations
    for _, key in ipairs({"enabled", "autoOpen", "suppressInCombat"}) do if type(settings[key]) ~= "boolean" then settings[key] = true end end
    if settings.mode ~= "tabbed" and settings.mode ~= "separate" then settings.mode = "tabbed" end
    if settings.limit ~= 50 and settings.limit ~= 100 and settings.limit ~= 250 and settings.limit ~= 500 then settings.limit = 100 end
    if type(settings.history) ~= "table" then settings.history = {} end
    history = settings.history
    -- Validate saved data before using it in frames or sorting it.
    for key, c in pairs(history) do
        if type(c) ~= "table" or type(c.name) ~= "string" or nameOf(c.name) ~= key or type(c.messages) ~= "table" then history[key] = nil
        else
            c.updated = type(c.updated) == "number" and c.updated or 0
            c.unread = type(c.unread) == "number" and math.max(0, math.min(999, c.unread)) or 0
            c.draft = nil
            local valid = {}
            for _, entry in ipairs(c.messages) do
                if type(entry) == "table" and type(entry.text) == "string" and type(entry.time) == "number" then
                    valid[#valid + 1] = {text = clean(entry.text):sub(1, 2048), time = entry.time, outgoing = entry.outgoing == true}
                end
            end
            c.messages = valid
        end
    end
    prune()
    FC:RegisterTool({name = "Whisper Conversations", settingsPage = "whisperConversations",
        description = "Tabbed whispers, detachable windows, and saved history.",
        IsEnabled = function() return settings.enabled end,
        SetEnabled = function(value) FC:SetWhisperConversationsEnabled(value) end})
    local listener = CreateFrame("Frame")
    listener:RegisterEvent("CHAT_MSG_WHISPER")
    listener:RegisterEvent("CHAT_MSG_WHISPER_INFORM")
    listener:SetScript("OnEvent", function(_, event, message, author, _, _, _, flags, channelID, channelIndex, channelBase, languageID, lineID, guid)
        FC:RecordConversationWhisper(event, message, author, flags, guid)
    end)
end
