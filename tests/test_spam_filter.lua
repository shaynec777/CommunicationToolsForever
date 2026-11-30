local FC = ...
local settings=FC.db.spamFilter
assert(FC.settingsPages.spamFilter and FC.spamFilterButton)
assert(not settings.guild.enabled and not settings.crafting.enabled,"New ad filters start opt-in")
settings.guild.enabled=true
assert(FC:IsSpamFiltered("Our GUILD IS RECRUITING members!","CHAT_MSG_CHANNEL"))
assert(not FC:IsSpamFiltered("Our guild is recruiting members!","CHAT_MSG_GUILD"))
assert(not FC:IsSpamFiltered("Hello everyone","CHAT_MSG_CHANNEL"))
assert(FC:IsChatFiltered("Our guild is recruiting members!","CHAT_MSG_CHANNEL"),"Existing popup/alert filter path honors spam settings")
assert(not FC:IsSpamFiltered({},"CHAT_MSG_CHANNEL"))
settings.crafting.enabled=true
assert(FC:IsSpamFiltered("|cffffffffCan craft|r armor","CHAT_MSG_CHANNEL"))
assert(not FC:IsSpamFiltered("can craft armor","CHAT_MSG_WHISPER"))
settings.scopes.whispers=true
assert(FC:IsSpamFiltered("can craft armor","CHAT_MSG_WHISPER"))
assert(FC:ChangeSpamPhrase("guild","Custom recruitment phrase",false))
assert(FC:IsSpamFiltered("custom recruitment phrase","CHAT_MSG_CHANNEL"))
assert(not FC:ChangeSpamPhrase("guild","CUSTOM recruitment phrase",false))
assert(FC:ChangeSpamPhrase("guild","Custom recruitment phrase",true))
assert(not FC:ChangeSpamPhrase("guild","Bad|rtext",false))
assert(not FC:ChangeSpamPhrase("unknown","hello",false))
FC.spamFilterControls.dropdown.rows[2].button.scripts.OnClick()
assert(FC.spamFilterControls.dropdown.selectedKey=="crafting")
assert(FC.spamFilterControls.dropdown.menu.parent==FC.settingsPages.spamFilter.root.parent,"Popup escapes scroll-child clipping and mouse interception")
assert(not settings.guild.blockGuildNames and not settings.crafting.blockProfessionListings,"Broad rules are opt-in")
FC.spamFilterControls.broad.guild:SetChecked(true)
FC.spamFilterControls.broad.guild.scripts.OnClick(FC.spamFilterControls.broad.guild)
assert(FC:IsSpamFiltered("<Smooth Operators> is a chill, respectful guild where you level and raid at your own pace.","CHAT_MSG_CHANNEL"))
assert(not FC:IsSpamFiltered("Is Carlos Sainz in your guild?","CHAT_MSG_CHANNEL"))
assert(not FC:IsSpamFiltered("< >","CHAT_MSG_CHANNEL"))
assert(not FC:IsSpamFiltered("<Smooth Operators> hello","CHAT_MSG_GUILD"),"Broad rules honor chat scope")
FC.spamFilterControls.broad.crafting:SetChecked(true)
FC.spamFilterControls.broad.crafting.scripts.OnClick(FC.spamFilterControls.broad.crafting)
for _,listing in ipairs({"LFW [Enchanting] 300 - Stormwind City", "One [Alchemy: Transmute: Arcanite] Available.","|cffffd000|Htrade:Player-123:7411:0:0|h[Enchanting]|h|r", "|Hspell:11479|h[Alchemy: Transmute: Arcanite]|h"}) do
    assert(FC:IsSpamFiltered(listing,"CHAT_MSG_CHANNEL"),listing)
end
assert(not FC:IsSpamFiltered("I enjoy enchanting and alchemy.","CHAT_MSG_CHANNEL"))
assert(not FC:IsSpamFiltered("[Healing Potion]","CHAT_MSG_CHANNEL"))
settings.crafting.enabled=false
assert(not FC:IsSpamFiltered("[Enchanting]","CHAT_MSG_CHANNEL"),"Broad option still requires category enabled")
settings.crafting.enabled=true
assert(FC.spamFilterControls.dropdown.menu.name~=FC.minimapControls.shape.menu.name,"Dropdown frame names are unique")
local phrases=settings.guild.phrases;settings.guild.phrases={}
assert(not FC:IsSpamFiltered("guild is recruiting","CHAT_MSG_CHANNEL"))
settings.guild.phrases=phrases
settings.guild.enabled=false;settings.crafting.enabled=false;settings.scopes.whispers=false
settings.guild.blockGuildNames=false;settings.crafting.blockProfessionListings=false
FC:RefreshSpamFilterSettings()
print("PASS: Opt-in guild/crafting ad filters, literal phrases, channel scope, popup integration and independent dropdowns")
