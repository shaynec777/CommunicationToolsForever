local _, FC = ...
local module = {}
FC.modules[#FC.modules + 1] = module
local fallback = {SAY={"CHAT_MSG_SAY"}, YELL={"CHAT_MSG_YELL"}, EMOTE={"CHAT_MSG_EMOTE", "CHAT_MSG_TEXT_EMOTE"}, GUILD={"CHAT_MSG_GUILD"}, OFFICER={"CHAT_MSG_OFFICER"}, PARTY={"CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER"}, RAID={"CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID_WARNING"}, INSTANCE_CHAT={"CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER"}, WHISPER={"CHAT_MSG_WHISPER", "CHAT_MSG_AFK", "CHAT_MSG_DND"}, BN_WHISPER={"CHAT_MSG_BN_WHISPER"}, COMMUNITIES_CHANNEL={"CHAT_MSG_COMMUNITIES_CHANNEL"}, SYSTEM={"CHAT_MSG_SYSTEM"}, LOOT={"CHAT_MSG_LOOT"}}
local labels = {SAY="Say", YELL="Yell", EMOTE="Emotes", GUILD="Guild", OFFICER="Officer", PARTY="Party", RAID="Raid", INSTANCE_CHAT="Instance", WHISPER="Whispers", BN_WHISPER="Battle.net whispers", COMMUNITIES_CHANNEL="Communities", SYSTEM="System", LOOT="Loot"}
local function clean(value)
    if not FC:IsPublic(value) or type(value) ~= "string" then return end
    value = value:match("^%s*(.-)%s*$")
    if value == "" or #value > 128 or value:find("[%c|]") then return end
    return value
end
local function channelKey(value)
    value = clean(value)
    if value then return (strlower or string.lower)(value:gsub("%s+%-%s+.*$", "")) end
end
function FC:ChatManagementChannels()
    local found, result = {}, {}
    local function add(name, id, disabled)
        name = clean(name); local key = channelKey(name)
        if not key then return end
        local row = found[key]
        if not row then row = {key=key, name=name}; found[key]=row; result[#result+1]=row end
        if id then
            row.id, row.disabled = id, disabled
            if self.chatManagementCharacterNames then self.chatManagementCharacterNames[key] = name end
        end
    end
    if GetChannelList then
        local ok, values = pcall(function() return {GetChannelList()} end)
        if ok then for index=1,#values,3 do
            local id, name, disabled = values[index], values[index+1], values[index+2]
            if self:IsPublic(id) and type(id)=="number" and id>0 and self:IsPublic(disabled) then add(name,id,disabled==true) end
        end end
    end
    for _, name in pairs(self.chatManagementCharacterNames or {}) do add(name) end
    table.sort(result, function(a,b) return a.key<b.key end)
    return result
end
function FC:SetChatVisibility(kind, key, enabled)
    local settings = self.db.chatManagement
    if kind == "group" then
        if not self.chatManagementGroups[key] then return false end
        settings.hiddenGroups[key] = not enabled or nil
    elseif kind == "channel" and channelKey(key) then
        settings.hiddenChannels[channelKey(key)] = not enabled or nil
    else return false end
    self:RefreshChatManagementSettings()
    return true
end
function FC:IsManagedChatHidden(event, channelName)
    if not self:IsPublic(event) or type(event)~="string" then return false end
    local settings = self.db and self.db.chatManagement
    if not settings then return false end
    if event=="CHAT_MSG_CHANNEL" then
        local key = channelKey(channelName)
        return key ~= nil and settings.hiddenChannels[key]==true
    end
    for _, group in ipairs(self.chatManagementEventGroups[event] or {}) do
        if settings.hiddenGroups[group]==true then return true end
    end
    return false
end
function FC:ChangeChatMembership(name, join)
    name = clean(name)
    if not name then return false, "Enter a plain channel name." end
    name = name:gsub("%s+%-%s+.*$", "")
    if InCombatLockdown and InCombatLockdown() then return false, "Join or leave channels after combat." end
    local action
    if join then action = JoinPermanentChannel or JoinChannelByName else action = LeaveChannelByName end
    if not action then return false, "Channel membership is unavailable on this client." end
    local ok, zoneChannel, canonical
    if join then
        -- Match Blizzard's /join path, including display in the primary chat window.
        local frame = DEFAULT_CHAT_FRAME
        local frameID = frame and frame.GetID and frame:GetID() or 1
        ok, zoneChannel, canonical = pcall(action, name, "", frameID, 1)
        if ok and action == JoinPermanentChannel then
            if not zoneChannel then return false, "WoW could not join that channel here. Check its name, zone or password." end
            canonical = clean(canonical) or name
            if frame and type(frame.channelList)=="table" and type(frame.zoneChannelList)=="table" then
                local exists=false
                for _, existing in pairs(frame.channelList) do if channelKey(existing)==channelKey(canonical) then exists=true end end
                if not exists then local index=#frame.channelList+1; frame.channelList[index]=canonical; frame.zoneChannelList[index]=zoneChannel end
            end
        end
    else ok = pcall(action, name) end
    if not ok then return false, "WoW could not request that channel change." end
    name = clean(canonical) or name
    self.chatManagementCharacterNames[channelKey(name)] = name
    self:RefreshChatManagementSettings()
    return true, (join and "Join requested: " or "Leave requested: ") .. name .. ". WoW may restrict channels by zone or require a password; use /join for password-protected channels."
end
function FC:BuildChatManagementSettings(panel, text)
    text("Chat visibility and membership", "GameFontNormal", 12, -8, 470)
    text("Checked means visible in WoW chat windows. Uncheck to hide messages while staying joined. Existing chat-tab settings and filters still apply. These switches do not disable whisper history or popups.", "GameFontHighlight", 12, -38, 470)
    text("Join / Leave changes public or custom channel membership for this character. Guild, party and raid membership are managed by WoW.", "GameFontHighlight", 12, -112, 470)
    text("Channel name", "GameFontNormal", 12, -168, 470)
    local input = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
    input:SetPoint("TOPLEFT", 18, -194); input:SetSize(312,24); input:SetAutoFocus(false); input:SetMaxBytes(128)
    local status = text("", "GameFontHighlightSmall", 12, -230, 470)
    local join = CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
    join:SetPoint("TOPLEFT",342,-194); join:SetSize(100,24); join:SetText("Join"); self:StyleAction(join)
    local function request()
        local ok, message = FC:ChangeChatMembership(input:GetText(),true)
        status:SetText(message); if ok then input:SetText("") end; input:SetFocus()
    end
    join:SetScript("OnClick",request); input:SetScript("OnEnterPressed",request)
    input:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    local search = self:CreateSearch(panel,12,-292,310,function(value)
        FC.chatManagementQuery = (strlower or string.lower)(value or "")
        FC:RefreshChatManagementSettings()
    end)
    local refresh = CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
    refresh:SetPoint("TOPLEFT",342,-292); refresh:SetSize(100,24); refresh:SetText("Refresh"); self:StyleAction(refresh)
    refresh:SetScript("OnClick",function() FC:RefreshChatManagementSettings() end)
    self.chatManagementUI={panel=panel,text=text,rows={},status=status,input=input,join=join,search=search}
    self:RefreshChatManagementSettings()
    return self.chatManagementUI.height
end
function FC:RefreshChatManagementSettings()
    local ui = self.chatManagementUI
    if not ui then return end
    for _, row in ipairs(ui.rows) do row.check:Hide(); row.action:Hide() end
    local entries = {}
    for key in pairs(self.chatManagementGroups) do entries[#entries+1]={kind="group",key=key,name=labels[key] or (type(_G[key])=="string" and _G[key]) or key:gsub("_"," ")} end
    table.sort(entries,function(a,b) return a.name<b.name end)
    for _, row in ipairs(self:ChatManagementChannels()) do row.kind="channel"; entries[#entries+1]=row end
    local index=0
    for _, entry in ipairs(entries) do
        if (strlower or string.lower)(entry.name):find(self.chatManagementQuery or "",1,true) then
            index=index+1
            local row=ui.rows[index]
            if not row then
                row={check=CreateFrame("CheckButton",nil,ui.panel,"UICheckButtonTemplate"),action=CreateFrame("Button",nil,ui.panel,"UIPanelButtonTemplate")}
                row.check:SetSize(24,24); row.label=row.check:CreateFontString(nil,"ARTWORK","GameFontHighlight"); row.label:SetPoint("LEFT",row.check,"RIGHT",4,0); row.label:SetWidth(300); row.label:SetJustifyH("LEFT")
                row.action:SetSize(84,24); self:StyleAction(row.action); ui.rows[index]=row
            end
            row.entry=entry
            row.check:ClearAllPoints(); row.check:SetPoint("TOPLEFT",12,-354-(index-1)*32)
            row.action:ClearAllPoints(); row.action:SetPoint("TOPLEFT",374,-354-(index-1)*32)
            row.label:SetText(entry.name .. (entry.kind=="channel" and (entry.id and (entry.disabled and " (unavailable here)" or " (joined)") or " (not joined)") or ""))
            local hidden=entry.kind=="group" and self.db.chatManagement.hiddenGroups or self.db.chatManagement.hiddenChannels
            row.check:SetChecked(not hidden[entry.key]); row.check:Show()
            row.check:SetScript("OnClick",function(button) FC:SetChatVisibility(entry.kind,entry.key,button:GetChecked()) end)
            if entry.kind=="channel" then
                row.action:SetText(entry.id and "Leave" or "Join")
                row.action:SetScript("OnClick",function() local _,message=FC:ChangeChatMembership(entry.name,not entry.id); ui.status:SetText(message) end)
                row.action:Show()
                if InCombatLockdown and InCombatLockdown() then row.action:Disable() else row.action:Enable() end
            end
        end
    end
    ui.height=math.max(460,386+index*32)
    ui.panel:SetHeight(ui.height)
    if InCombatLockdown and InCombatLockdown() then ui.join:Disable() else ui.join:Enable() end
end
function module:Initialize()
    if type(FC.db.chatManagement)~="table" then FC.db.chatManagement={} end
    local settings=FC.db.chatManagement
    for _, key in ipairs({"hiddenGroups","hiddenChannels","channelNamesByCharacter"}) do if type(settings[key])~="table" then settings[key]={} end end
    local owner=FC.buffMessagesCharacterKey
    if type(owner)=="string" then
        if type(settings.channelNamesByCharacter[owner])~="table" then settings.channelNamesByCharacter[owner]={} end
        FC.chatManagementCharacterNames=settings.channelNamesByCharacter[owner]
    else FC.chatManagementCharacterNames={} end
    FC.chatManagementGroups, FC.chatManagementEventGroups = {}, {}
    local addFilter=ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter or ChatFrame_AddMessageEventFilter
    local registered={}
    local function filter(_,event,_,_,_,_,_,_,_,_,channelName) return FC:IsManagedChatHidden(event,channelName) end
    local function register(event)
        if addFilter and not registered[event] then addFilter(event,filter); registered[event]=true end
    end
    local groups={}; for key,events in pairs(fallback) do groups[key]=events end
    for key,events in pairs(ChatTypeGroup or {}) do if type(events)=="table" then groups[key]=events end end
    for key,events in pairs(groups) do
        if key~="CHANNEL" then for _,event in pairs(events) do
            if type(event)=="string" and event:match("^CHAT_MSG_") and event~="CHAT_MSG_CHANNEL" and not event:find("_INFORM",1,true) then
                FC.chatManagementGroups[key]=true
                FC.chatManagementEventGroups[event]=FC.chatManagementEventGroups[event] or {}
                table.insert(FC.chatManagementEventGroups[event],key); register(event)
            end
        end end
    end
    register("CHAT_MSG_CHANNEL")
    local events=CreateFrame("Frame")
    for _,event in ipairs({"CHANNEL_UI_UPDATE","PLAYER_ENTERING_WORLD","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED"}) do events:RegisterEvent(event) end
    events:SetScript("OnEvent",function() FC:RefreshChatManagementSettings() end)
end
