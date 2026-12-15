local _, FC = ...
local module = {}
FC.modules[#FC.modules+1] = module
local defaults = {
    guild={"guild is recruiting", "guild recruiting", "is recruiting", "join our guild", "looking for guild members", "recruiting members", "recruiting for our guild", "social guild", "leveling guild", "levelling guild", "raiding guild", "casual guild"},
    crafting={"crafting services", "enchanting services", "selling enchants", "looking for work", "can craft", "will craft", "wts craft"},
}
local scopes={{"channels","Public and custom channels"},{"guild","Guild and officer"},{"group","Party, raid and instance"},{"localChat","Say, yell and emotes"},{"whispers","Whispers"},{"community","Community chat"}}
local professions={"alchemy","blacksmithing","enchanting","engineering","leatherworking","tailoring","cooking","first aid","jewelcrafting","inscription","archaeology","mining","skinning","herbalism","fishing"}
local function professionListing(message,body)
    if message:find("|Htrade:",1,true) then return true end
    for listing in body:gmatch("%[([^%[%]]+)%]") do
        listing=listing:match("^%s*(.-)%s*$")
        for _,name in ipairs(professions) do
            if listing==name or listing:sub(1,#name+1)==name..":" then return true end
        end
    end
    return false
end
local function phrase(value)
    if not FC:IsPublic(value) or type(value)~="string" then return end
    value=value:match("^%s*(.-)%s*$")
    if value~="" and #value<=200 and not value:find("[%c|]") then return value end
end
function FC:IsSpamFiltered(message,event)
    local settings=self.db and self.db.spamFilter
    if not settings or not self:IsPublic(message) or type(message)~="string" then return false end
    local scope=self:ChatFilterScope(event)
    if scope=="trade" then scope="channels" end
    if settings.scopes[scope]~=true then return false end
    local body=(strlower or string.lower)(message:gsub("|H.-|h(.-)|h","%1"):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""))
    if settings.guild.enabled and settings.guild.blockGuildNames and body:find("<%s*[^<>%s][^<>]*>") then return true end
    if settings.crafting.enabled and settings.crafting.blockProfessionListings and professionListing(message,body) then return true end
    for _,category in ipairs({"guild","crafting"}) do
        if settings[category].enabled then
            for _,value in ipairs(settings[category].phrases) do
                if body:find((strlower or string.lower)(value),1,true) then return true end
            end
        end
    end
    return false
end
function FC:ChangeSpamPhrase(category,value,remove)
    local entry=phrase(value)
    if not defaults[category] or not entry then return false,"Enter a plain word or phrase (up to 200 bytes)." end
    local entries=self.db.spamFilter[category].phrases
    local key=(strlower or string.lower)(entry)
    for index,existing in ipairs(entries) do
        if (strlower or string.lower)(existing)==key then
            if not remove then return false,"That phrase is already listed." end
            table.remove(entries,index); self:RefreshSpamFilterSettings(); return true,"Removed: "..existing
        end
    end
    if remove then return false,"That phrase is no longer listed." end
    if #entries>=100 then return false,"Use at most 100 phrases per category." end
    entries[#entries+1]=entry; self:RefreshSpamFilterSettings(); return true,"Added: "..entry
end
function FC:BuildSpamFilterSettings(panel,text)
    text("Filter advertising messages", "GameFontNormal",12,-8,470)
    text("Enable ad categories, then choose broad matching below or edit trigger phrases. Broad matching also hides ordinary messages with those listings. Changes save immediately.","GameFontHighlight",12,-38,470)
    local checks={}
    local function checkbox(caption,x,y,changed)
        local check=CreateFrame("CheckButton",nil,panel,"UICheckButtonTemplate")
        check:SetPoint("TOPLEFT",x,y);check:SetSize(24,24)
        local label=check:CreateFontString(nil,"ARTWORK","GameFontHighlight");label:SetPoint("LEFT",check,"RIGHT",4,0);label:SetText(caption)
        check:SetScript("OnClick",function(self) changed(self:GetChecked()==true) end)
        return check
    end
    for index,category in ipairs({"guild","crafting"}) do
        checks[category]=checkbox(category=="guild" and "Guild ads" or "Crafting ads",12+(index-1)*230,-120,function(enabled) FC.db.spamFilter[category].enabled=enabled end)
    end
    local broad={}
    broad.guild=checkbox("Block any message with <Guild Name>",12,-156,function(enabled) FC.db.spamFilter.guild.blockGuildNames=enabled end)
    broad.crafting=checkbox("Block any profession listing or link",12,-188,function(enabled) FC.db.spamFilter.crafting.blockProfessionListings=enabled end)
    text("Filter these chats", "GameFontNormal",12,-228,470)
    local scopeChecks={}
    for index,scope in ipairs(scopes) do
        local key=scope[1]
        scopeChecks[key]=checkbox(scope[2],12+((index-1)%2)*240,-258-math.floor((index-1)/2)*32,function(enabled) FC.db.spamFilter.scopes[key]=enabled end)
    end
    text("Edit phrases for", "GameFontNormal",12,-368,150)
    local selected="guild"
    local dropdown
    dropdown=self:CreateInlineDropdown(panel,160,-362,220,{{key="guild",label="Guild ads"},{key="crafting",label="Crafting ads"}},function(key)
        selected=key; dropdown:SetSelected(key); if FC.spamPhraseEditor then FC.spamPhraseEditor.Refresh() end
    end)
    dropdown:SetSelected("guild")
    local editorPanel=CreateFrame("Frame",nil,panel)
    editorPanel:SetPoint("TOPLEFT",0,-406);editorPanel:SetSize(500,470)
    local function editorText(value,font,x,y,width) return text(value,font,x,y-406,width) end
    local editor=self:CreateEntryEditor(editorPanel,editorText,{
        caption="Words and phrases that trigger this ad filter",addLabel="Add phrase",countLabel="Phrases",
        help="Add a phrase and press Enter. Remove unwanted phrases with the x. Scroll or search to browse the list.",
        GetEntries=function() return FC.db.spamFilter[selected].phrases end,
        Add=function(value) return FC:ChangeSpamPhrase(selected,value,false) end,
        Remove=function(value) return FC:ChangeSpamPhrase(selected,value,true) end,
    })
    self.spamPhraseEditor=editor
    self.spamFilterControls={categories=checks,scopes=scopeChecks,broad=broad,dropdown=dropdown}
    self:RefreshSpamFilterSettings()
    return 878
end
function FC:RefreshSpamFilterSettings()
    local controls=self.spamFilterControls
    if not controls then return end
    for key,check in pairs(controls.categories) do check:SetChecked(self.db.spamFilter[key].enabled==true) end
    for key,check in pairs(controls.scopes) do check:SetChecked(self.db.spamFilter.scopes[key]==true) end
    controls.broad.guild:SetChecked(self.db.spamFilter.guild.blockGuildNames==true)
    controls.broad.crafting:SetChecked(self.db.spamFilter.crafting.blockProfessionListings==true)
    if self.spamPhraseEditor then self.spamPhraseEditor.Refresh() end
end
function module:Initialize()
    if type(FC.db.spamFilter)~="table" then FC.db.spamFilter={} end
    local settings=FC.db.spamFilter
    for category,entries in pairs(defaults) do
        if type(settings[category])~="table" then settings[category]={} end
        local data=settings[category]
        if type(data.enabled)~="boolean" then data.enabled=false end
        local broadKey=category=="guild" and "blockGuildNames" or "blockProfessionListings"
        if type(data[broadKey])~="boolean" then data[broadKey]=false end
        if type(data.phrases)~="table" then data.phrases={};for _,value in ipairs(entries) do data.phrases[#data.phrases+1]=value end
        else local valid={};for _,value in ipairs(data.phrases) do local entry=phrase(value);if entry and #valid<100 then valid[#valid+1]=entry end end;data.phrases=valid end
    end
    if type(settings.scopes)~="table" then settings.scopes={} end
    for _,scope in ipairs(scopes) do if type(settings.scopes[scope[1]])~="boolean" then settings.scopes[scope[1]]=scope[1]=="channels" end end
    local addFilter=ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter or ChatFrame_AddMessageEventFilter
    if addFilter then
        local function filter(_,event,message) return FC:IsSpamFiltered(message,event) end
        for _,event in ipairs({"CHANNEL","SAY","YELL","EMOTE","TEXT_EMOTE","WHISPER","GUILD","OFFICER","PARTY","PARTY_LEADER","RAID","RAID_LEADER","RAID_WARNING","INSTANCE_CHAT","INSTANCE_CHAT_LEADER","BATTLEGROUND","BATTLEGROUND_LEADER","COMMUNITIES_CHANNEL","GUILD_DISCORD","VOICE_TEXT"}) do addFilter("CHAT_MSG_"..event,filter) end
    end
end
