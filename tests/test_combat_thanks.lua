local corePath = ... or "CommunicationToolsForever/Core.lua"
local keys = {"CreateFrame", "UIParent", "SlashCmdList", "GetTime", "InCombatLockdown", "IsInInstance", "C_Timer", "C_ChatInfo", "ChatEdit_GetActiveWindow", "SLASH_FOREVERCOMMUNICATIONS1", "SLASH_FOREVERCOMMUNICATIONS2", "SLASH_FOREVERCOMMUNICATIONS3"}
local saved = {}; for _, k in ipairs(keys) do saved[k] = _G[k] end
local frames, timers, sent = {}, {}, {}
local now, combat, typing, inside = 100, false, false, false
CreateFrame = function()
    local f = {events = {}, scripts = {}}
    setmetatable(f, {__index = function() return function() end end})
    function f:RegisterEvent(e) self.events[e] = true end
    function f:SetScript(e, fn) self.scripts[e] = fn end
    function f:Hide() self.shown = false end
    function f:Show() self.shown = true end
    frames[#frames + 1] = f; return f
end
UIParent, SlashCmdList = {}, {}
GetTime = function() return now end
InCombatLockdown = function() return combat end
IsInInstance = function() return inside, inside and "party" or "none" end
C_Timer = {After = function(delay, fn) assert(delay == 0.5); timers[#timers + 1] = fn end}
C_ChatInfo = {SendChatMessage = function(message, channel, _, target)
    assert(not combat, "Never send a thank-you in combat")
    sent[#sent + 1] = {message, channel, target}
end}
ChatEdit_GetActiveWindow = nil
local FC = {}
assert(loadfile(corePath))("test", FC)
FC.db = {enabled = true, channel = "WHISPER"}
FC.IsConversationReplyFocused = function() return typing end
FC.Print = function() end
local events, button
for _, f in ipairs(frames) do
    if f.events.PLAYER_REGEN_ENABLED then events = f end
    if f.scripts.OnClick then button = f end
end
button = FC.thanksQueueControls and FC.thanksQueueControls.send or button
local function fire(e) events.scripts.OnEvent(events, e) end
local function tick() local fn = table.remove(timers, 1); assert(fn); fn() end
combat = true; fire("PLAYER_REGEN_DISABLED")
assert(FC:Deliver("Thanks A", "Alice") == "queued")
FC:Deliver("Thanks A", "Alice"); FC:Deliver("Thanks B", "Bob")
assert(#sent == 0 and #FC.combatThanks == 2, "Duplicate combat thanks are combined")
now = 1000; typing = true; combat = false; fire("PLAYER_REGEN_ENABLED")
assert(#sent == 0, "Long fights retain thanks and typing still delays them")
typing = false; tick()
assert(#sent == 1 and sent[1][3] == "Alice", "Release oldest thanks first")
combat = true; tick(); assert(#sent == 1, "Re-entering combat pauses the remaining queue")
combat = false; fire("PLAYER_REGEN_ENABLED")
assert(#sent == 2 and sent[2][3] == "Bob", "Resume without duplicates")
-- A whisper waiting on typing must move into the combat buffer if a fight starts.
typing = true; FC:Deliver("Thanks C", "Carol")
combat = true; tick(); assert(#FC.combatThanks == 1 and #sent == 2)
FC:ClearQueue(); combat = false; typing = false; fire("PLAYER_REGEN_ENABLED")
assert(#sent == 2 and #FC.combatThanks == 0, "Clear cancels combat thanks")
combat = true; FC:Deliver("Thanks D", "Dave"); FC:SetBuffThanksEnabled(false)
combat = false; fire("PLAYER_REGEN_ENABLED"); assert(#sent == 2, "Disable cancels buffered thanks")
FC.db.enabled = true; FC.db.channel = "SAY"; combat = true
FC:Deliver("Public thanks", "Alice"); assert(#FC.pending == 0 and not button.shown)
combat = false; fire("PLAYER_REGEN_ENABLED")
assert(#FC.pending == 1 and button.shown and #sent == 2, "Public thanks wait for an out-of-combat click")
combat = true; fire("PLAYER_REGEN_DISABLED"); button.scripts.OnClick(button, "LeftButton")
assert(#FC.pending == 1 and not button.shown and #sent == 2)
now = 2000; combat = false; fire("PLAYER_REGEN_ENABLED"); button.scripts.OnClick(button, "LeftButton")
assert(#sent == 3 and sent[3][2] == "SAY", "Public click works after a long fight")
FC.db.channel = "WHISPER"; combat = true
for i = 1, 20 do FC:Deliver("Thanks " .. i, "Caster" .. i) end
assert(#FC.combatThanks == 10, "Combat buffer stays bounded")
FC:ClearQueue()
combat = false; inside = true
assert(not FC:BuffThanksAllowedHere() and FC:Deliver("Instance thanks", "Alice") == "cancelled", "Instance thanks default off")
local before = #sent
FC:SetThanksInInstances(true)
assert(FC:Deliver("Instance thanks", "Alice") == "requested" and #sent == before + 1, "Opt in permits instance thanks")
combat = true; FC:Deliver("Buffered instance thanks", "Bob")
FC:SetThanksInInstances(false); combat = false; fire("PLAYER_REGEN_ENABLED")
assert(#sent == before + 1 and #FC.combatThanks == 0, "Turning instance thanks off clears pending work")
inside = false; typing = true; FC:Deliver("Outside thanks", "Carol")
inside = true; typing = false; tick()
assert(#sent == before + 1, "Recheck instance state after a typing delay")
FC.db.channel = "SAY"
assert(FC:Deliver("Public instance thanks", "Alice") == "cancelled" and #FC.pending == 0)
inside = false; FC:Deliver("Outside public thanks", "Alice"); inside = true
button.scripts.OnClick(button, "LeftButton")
assert(#FC.pending == 0 and #sent == before + 1, "Public click respects instance opt-out")
local receiptFrame
for _,frame in ipairs(frames) do if frame.events.CHAT_MSG_WHISPER_INFORM then receiptFrame=frame end end
if receiptFrame then
    inside=false;combat=false;typing=false;FC.db.channel="WHISPER";now=3000
    assert(FC:Deliver("Receipt test","Monty Emberweave")=="requested")
    receiptFrame.scripts.OnEvent(receiptFrame,"CHAT_MSG_WHISPER_INFORM","Different message","Monty Emberweave")
    receiptFrame.scripts.OnEvent(receiptFrame,"CHAT_MSG_WHISPER_INFORM","Receipt test","Other Person")
    assert(receiptFrame.scripts.OnUpdate,"Unrelated outgoing whispers do not confirm thanks")
    if corePath:find("Classic",1,true) then
        receiptFrame.scripts.OnEvent(receiptFrame,"CHAT_MSG_WHISPER_INFORM","Receipt test","Monty Emberweave-WrongRealm")
        assert(receiptFrame.scripts.OnUpdate,"Classic must not confirm another realm's character")
        receiptFrame.scripts.OnEvent(receiptFrame,"CHAT_MSG_WHISPER_INFORM","Receipt test","Monty Emberweave")
    else
        receiptFrame.scripts.OnEvent(receiptFrame,"CHAT_MSG_WHISPER_INFORM","Receipt test","Monty Emberweave-LegacyRealm")
    end
    local confirmed=false
    for _,value in ipairs(FC.buffThanksDiagnostics) do if value:find("WoW confirmed outgoing thank-you whisper to Monty Emberweave",1,true) then confirmed=true end end
    assert(confirmed)
    local sendsBefore=#sent
    FC:Deliver("No echo","No Echo");now=3011;receiptFrame.scripts.OnUpdate()
    assert(not receiptFrame.scripts.OnUpdate and #sent==sendsBefore+1,"Timeout stops tracking without duplicate retries")
    assert(FC.buffThanksDiagnostics[#FC.buffThanksDiagnostics]:find("Delivery is unconfirmed",1,true))
    C_ChatInfo.SendChatMessage=function(message,_,_,target) receiptFrame.scripts.OnEvent(receiptFrame,"CHAT_MSG_WHISPER_INFORM",message,target) end
    assert(FC:Deliver("Immediate echo","Immediate Person")=="confirmed","Synchronous confirmation is retained")
    assert(not receiptFrame.scripts.OnUpdate)
    C_ChatInfo.SendChatMessage=function() error("rejected") end
    assert(FC:Deliver("Failed request","Failure Person")=="failed" and not receiptFrame.scripts.OnUpdate)
    print("PASS: Buff Thanks outgoing confirmation matching, deferred and immediate echoes, timeout without retry, and rejected-request cleanup")
end
for _, k in ipairs(keys) do _G[k] = saved[k] end
print("PASS: combat thanks buffer, long fights, typing, paced drain, re-entry, cancellation, cap and public click")
