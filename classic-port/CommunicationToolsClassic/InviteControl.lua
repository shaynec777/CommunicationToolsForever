local _,FC=...
local module={}
FC.modules[#FC.modules+1]=module
local defaults={guild="Thanks for the guild invite, but I'm not joining a guild right now.",party="Thanks for the party invite, but I'm not grouping right now."}
local replied,budgetStart,budgetUsed={},0,0
function FC:SetInviteReply(kind,value)
    if not defaults[kind] or not self:IsPublic(value) or type(value)~="string" or not value:find("%S") or #value>255 or value:find("[%c|]") then return false,"Use a plain-text reply of 1-255 bytes." end
    self.db.inviteControl[kind].message=value
    return true,"Reply saved."
end
function FC:RejectIncomingInvite(kind,inviter)
    if not defaults[kind] then return false end
    local settings=self.db and self.db.inviteControl and self.db.inviteControl[kind]
    if not settings or settings.enabled~=true then return false end
    local decline
    if kind=="guild" then decline=DeclineGuild else decline=DeclineGroup end
    if type(decline)~="function" then self.inviteControlStatus="This client does not expose the decline action.";return false end
    local ok=pcall(decline)
    if not ok then self.inviteControlStatus="WoW blocked declining this invite; use its normal dialog.";return false end
    if kind=="party" and StaticPopup_Hide then pcall(StaticPopup_Hide,"PARTY_INVITE") end
    if kind=="guild" and GuildInviteFrame and GuildInviteFrame.Hide then pcall(GuildInviteFrame.Hide,GuildInviteFrame) end
    self.inviteControlStatus=(kind=="guild" and "Guild" or "Party").." invite declined."
    if settings.reply~=true or not self:IsPublic(inviter) or type(inviter)~="string" or inviter=="" or #inviter>160 or inviter:find("[%c|]") then return true end
    if self.IsBlacklisted and self:IsBlacklisted(inviter) then return true end
    local now=GetTime()
    local key=(strlower or string.lower)(inviter)
    if replied[key] and now-replied[key]<60 then return true end
    if now-budgetStart>=10 then budgetStart,budgetUsed=now,0 end
    if budgetUsed>=10 then return true end
    for name,time in pairs(replied) do if now-time>=60 then replied[name]=nil end end
    local send=C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    if type(send)~="function" then return true end
    replied[key],budgetUsed=now,budgetUsed+1
    if not pcall(send,settings.message,"WHISPER",nil,inviter) then self.inviteControlStatus=self.inviteControlStatus.." Reply could not be sent." end
    return true
end
function FC:BuildInviteControlSettings(panel,text)
    text("Automatically decline invitations", "GameFontNormal",12,-8,470)
    text("Choose guild invites, party invites, or both. These choices apply to every inviter, including friends. Both start off. Replies are optional and limited to once per player per minute.","GameFontHighlight",12,-38,470)
    local controls={}
    for index,kind in ipairs({"guild","party"}) do
        local y=-120-(index-1)*230
        local enabled=CreateFrame("CheckButton",nil,panel,"UICheckButtonTemplate")
        enabled:SetPoint("TOPLEFT",12,y);enabled:SetSize(24,24)
        local caption=enabled:CreateFontString(nil,"ARTWORK","GameFontHighlight");caption:SetPoint("LEFT",enabled,"RIGHT",4,0);caption:SetText(kind=="guild" and "Reject guild invites" or "Reject party invites")
        enabled:SetScript("OnClick",function(self) FC.db.inviteControl[kind].enabled=self:GetChecked()==true end)
        local reply=CreateFrame("CheckButton",nil,panel,"UICheckButtonTemplate")
        reply:SetPoint("TOPLEFT",12,y-32);reply:SetSize(24,24)
        local replyLabel=reply:CreateFontString(nil,"ARTWORK","GameFontHighlight");replyLabel:SetPoint("LEFT",reply,"RIGHT",4,0);replyLabel:SetText("Send a whisper reply when declined")
        reply:SetScript("OnClick",function(self) FC.db.inviteControl[kind].reply=self:GetChecked()==true end)
        text("Whisper reply (maximum 255 bytes)","GameFontNormal",12,y-72,470)
        local editor=FC:CreateListEditor(panel,12,y-98,450,64,255)
        local status=text("","GameFontHighlightSmall",12,y-198,470)
        local save=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate");save:SetPoint("TOPLEFT",12,y-170);save:SetSize(100,24);save:SetText("Save");FC:StyleAction(save)
        save:SetScript("OnClick",function() local _,message=FC:SetInviteReply(kind,editor:GetText());status:SetText(message) end)
        local cancel=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate");cancel:SetPoint("LEFT",save,"RIGHT",8,0);cancel:SetSize(100,24);cancel:SetText("Cancel");FC:StyleAction(cancel)
        cancel:SetScript("OnClick",function() editor:SetText(FC.db.inviteControl[kind].message);editor:ClearFocus();status:SetText("Edits cancelled.") end)
        controls[kind]={enabled=enabled,reply=reply,editor=editor,save=save,cancel=cancel}
    end
    self.inviteControlControls=controls
    self:RefreshInviteControlSettings()
    return 610
end
function FC:RefreshInviteControlSettings()
    if not self.inviteControlControls then return end
    for kind,controls in pairs(self.inviteControlControls) do
        local settings=self.db.inviteControl[kind]
        controls.enabled:SetChecked(settings.enabled);controls.reply:SetChecked(settings.reply)
        if not controls.editor:HasFocus() then controls.editor:SetText(settings.message) end
    end
end
function module:Initialize()
    if type(FC.db.inviteControl)~="table" then FC.db.inviteControl={} end
    for kind,message in pairs(defaults) do
        if type(FC.db.inviteControl[kind])~="table" then FC.db.inviteControl[kind]={} end
        local settings=FC.db.inviteControl[kind]
        if type(settings.enabled)~="boolean" then settings.enabled=false end
        if type(settings.reply)~="boolean" then settings.reply=true end
        if type(settings.message)~="string" or not settings.message:find("%S") or #settings.message>255 or settings.message:find("[%c|]") then settings.message=message end
    end
    local events=CreateFrame("Frame")
    events:RegisterEvent("GUILD_INVITE_REQUEST");events:RegisterEvent("PARTY_INVITE_REQUEST")
    events:SetScript("OnEvent",function(_,event,inviter)
        FC:RejectIncomingInvite(event=="GUILD_INVITE_REQUEST" and "guild" or "party",inviter)
    end)
    FC.inviteControlEvents=events
end
