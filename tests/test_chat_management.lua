local FC, base = ...
local oldList,oldJoin,oldLeave,oldCombat=GetChannelList,JoinPermanentChannel,LeaveChannelByName,InCombatLockdown
local previous=FC.db.chatManagement
local owner=FC.chatManagementCharacterNames
FC.db.chatManagement={hiddenGroups={},hiddenChannels={},channelNamesByCharacter={}}
FC.chatManagementCharacterNames={}
local joined=true
GetChannelList=function() if joined then return 2,"Trade - City",false,7,"TestChannel",false end end
local calls={}
JoinPermanentChannel=function(name,password,frame,permanent) calls[#calls+1]={"join",name,password,frame,permanent}; joined=true; return 2,name end
LeaveChannelByName=function(name) calls[#calls+1]={"leave",name}; joined=false end
InCombatLockdown=function() return false end
assert(FC.settingsPages.chatManagement and FC.chatManagementButton)
FC:RefreshChatManagementSettings()
local channels=FC:ChatManagementChannels()
assert(#channels==2 and FC.chatManagementCharacterNames.trade=="Trade - City")
assert(FC:SetChatVisibility("channel","Trade - City",false))
assert(FC:IsManagedChatHidden("CHAT_MSG_CHANNEL","Trade - Stormwind"))
assert(not FC:IsManagedChatHidden("CHAT_MSG_CHANNEL","TestChannel"))
assert(FC:SetChatVisibility("channel","Trade",true))
assert(not FC:IsManagedChatHidden("CHAT_MSG_CHANNEL","Trade - City"))
assert(FC:SetChatVisibility("group","PARTY",false))
assert(FC:IsManagedChatHidden("CHAT_MSG_PARTY_LEADER"))
assert(not FC:IsManagedChatHidden("CHAT_MSG_GUILD"))
assert(not FC:IsManagedChatHidden({},{}))
assert(not FC:SetChatVisibility("group","DOES_NOT_EXIST",false))
assert(FC:ChangeChatMembership("Trade - City",false));assert(#calls==1 and calls[1][1]=="leave")
channels=FC:ChatManagementChannels();assert(#channels==2 and not channels[2].id,"Left channels remain available to rejoin")
assert(FC:ChangeChatMembership("TestChannel",true));assert(calls[2][1]=="join" and calls[2][3]=="" and calls[2][5]==1)
InCombatLockdown=function() return true end
assert(not FC:ChangeChatMembership("TestChannel",false));assert(#calls==2)
assert(not FC:ChangeChatMembership("Bad|Hchannel",true))
InCombatLockdown=function() return false end
JoinPermanentChannel=function() error("unavailable") end
assert(not FC:ChangeChatMembership("TestChannel",true))
JoinPermanentChannel=function() return nil end
assert(not FC:ChangeChatMembership("BadChannel",true))
FC.chatManagementUI.search:SetText("TestChannel")
assert(FC.chatManagementUI.rows[1].entry.key=="testchannel")
FC.chatManagementUI.search:SetText("")
FC.db.chatManagement=previous;FC.chatManagementCharacterNames=owner
GetChannelList,JoinPermanentChannel,LeaveChannelByName,InCombatLockdown=oldList,oldJoin,oldLeave,oldCombat
FC:RefreshChatManagementSettings()
local savedUtil,savedGroups=ChatFrameUtil,ChatTypeGroup
local filters={}
ChatFrameUtil={AddMessageEventFilter=function(event,callback) filters[event]=callback end}
ChatTypeGroup={CUSTOM={"CHAT_MSG_CUSTOM_TEST"},WHISPER={"CHAT_MSG_WHISPER","CHAT_MSG_WHISPER_INFORM"}}
local sentinel={keep=true}
local db={unrelated=sentinel,chatManagement={hiddenGroups={CUSTOM=true},hiddenChannels={trade=true},channelNamesByCharacter={other={private="OtherChannel"}}}}
local instance={modules={},db=db,buffMessagesCharacterKey="scopeA\nPlayer-A",IsPublic=FC.IsPublic}
assert(loadfile(base.."/ChatManagement.lua"))("Fixture",instance)
instance.modules[1]:Initialize()
assert(filters.CHAT_MSG_CUSTOM_TEST({},"CHAT_MSG_CUSTOM_TEST","hello"))
assert(filters.CHAT_MSG_CHANNEL({},"CHAT_MSG_CHANNEL","hello","author","language","2. Trade - City",nil,nil,2,7,"Trade - City"))
assert(not filters.CHAT_MSG_CHANNEL({},"CHAT_MSG_CHANNEL","hello","author","language","2. Trade - City",nil,nil,2,7,"Another"),"Filter uses base name, not volatile local channel number")
assert(not filters.CHAT_MSG_WHISPER_INFORM,"Outgoing whispers stay visible")
instance.chatManagementCharacterNames.mine="MyChannel"
instance.buffMessagesCharacterKey="scopeB\nPlayer-A";instance.modules[1]:Initialize()
assert(not instance.chatManagementCharacterNames.mine and db.chatManagement.channelNamesByCharacter.other.private=="OtherChannel")
instance.buffMessagesCharacterKey="scopeA\nPlayer-A";instance.modules[1]:Initialize()
assert(instance.chatManagementCharacterNames.mine=="MyChannel" and db.unrelated==sentinel and db.chatManagement.hiddenGroups.CUSTOM)
ChatFrameUtil,ChatTypeGroup=savedUtil,savedGroups
print("PASS: Chat Management visibility, zone-stable names, membership, search, combat and API failure guards")
