local FC=...
local settings=FC.db.filterChat
local keywords,preserve,enabled,scopes=settings.keywords,settings.preserveSpaces,settings.enabled,settings.scopes
settings.keywords={};settings.enabled=true;settings.scopes={}
settings.preserveSpaces=false
assert(FC:AddChatFilterKeyword(" MAGA "))
assert(settings.keywords[1]=="MAGA")
settings.keywords={};settings.preserveSpaces=true
assert(FC:AddChatFilterKeyword(" MAGA "))
assert(settings.keywords[1]==" MAGA ")
assert(FC:IsChatFiltered("a maga rally","CHAT_MSG_SAY"))
assert(not FC:IsChatFiltered("MAGAZINE","CHAT_MSG_SAY"))
assert(not FC:IsChatFiltered("MAGA rally","CHAT_MSG_SAY"))
assert(not FC:IsChatFiltered("a MAGA","CHAT_MSG_SAY"))
assert(not FC:AddChatFilterKeyword("   "))
assert(not FC:AddChatFilterKeyword(" MAGA\t"))
settings.preserveSpaces=false
assert(FC:AddChatFilterKeyword(" another "))
assert(settings.keywords[1]==" MAGA " and settings.keywords[2]=="another","Turning option off never rewrites existing terms")
assert(FC:RemoveChatFilterKeyword(" MAGA "),"Exact deletion works after turning off preservation")
settings.preserveSpaces=true
assert(FC:SetChatFilterKeywords("MAGA \n MAGA\n MAGA "))
assert(#settings.keywords==3 and settings.keywords[1]=="MAGA " and settings.keywords[3]==" MAGA ")
FC.modules[6]:Initialize()
assert(settings.keywords[1]=="MAGA " and settings.keywords[3]==" MAGA ","Reload validation retains whitespace")
settings.keywords,settings.preserveSpaces,settings.enabled,settings.scopes=keywords,preserve,enabled,scopes
FC:RefreshFilterChatSettings()
print("PASS: Optional filter-term edge spaces, literal matching, whitespace-only rejection, exact deletion and reload preservation")
