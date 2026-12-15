local previous=ToolsAltDeletion
ToolsAltDeletion=nil
local record={messages={"keep"}}
local current="Player-1-AAAA"
local offline="Player-1-BBBB"
local entries={{guid=current,key="current",current=true,name="Current-Realm"},{guid=offline,key="offline",name="Alt-Realm"}}
local addon={buffMessagesRoot={buffMessagesByCharacterV1={offline=record}},ListThanksCharacters=function() return entries end}
function addon:RequestThanksCharacterDelete(key) assert(key=="offline");self.requested=true;return true end
function addon:ConfirmThanksCharacterDelete(key) assert(self.requested and key=="offline");self.deleted=true;return true end
assert(loadfile("classic-port/CommunicationToolsClassic/SuiteAltDeletion.lua"))("CommunicationToolsClassic",addon)
local provider=ToolsAltDeletion.providers.CommunicationToolsClassic
assert(provider and not provider.plan(current),"Current character is protected")
local action,saved=provider.plan(offline)
assert(saved==record and action() and addon.deleted,"Classic suite action uses scoped confirmed profile deletion")
assert(not provider.plan("Player-1-CCCC"),"Unknown character is not deletable")
ToolsAltDeletion=previous
print("PASS: Classic optional suite provider, scoped identity, current/unknown protection and existing confirmed deletion path")
