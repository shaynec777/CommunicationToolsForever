local FC=...
local oldGuild,oldParty,oldSend,oldHide,oldFrame=DeclineGuild,DeclineGroup,C_ChatInfo,StaticPopup_Hide,GuildInviteFrame
local oldSettings=FC.db.inviteControl
assert(not oldSettings.guild.enabled and not oldSettings.party.enabled)
FC.db.inviteControl={guild={enabled=false,reply=true,message="Guild reply"},party={enabled=false,reply=true,message="Party reply"}}
local guild,party,sent,hidden=0,0,{},{}
DeclineGuild=function() guild=guild+1 end
DeclineGroup=function() party=party+1 end
StaticPopup_Hide=function(key) hidden[#hidden+1]=key end
GuildInviteFrame={Hide=function() hidden[#hidden+1]="guild" end}
C_ChatInfo={SendChatMessage=function(message,channel,language,target) assert(channel=="WHISPER");sent[#sent+1]={message,target} end}
assert(not FC:RejectIncomingInvite("guild","Inviter A") and guild==0)
FC.db.inviteControl.guild.enabled=true
FC.inviteControlEvents.scripts.OnEvent(nil,"GUILD_INVITE_REQUEST","Inviter A","Guild")
assert(guild==1 and party==0 and sent[1][1]=="Guild reply" and hidden[1]=="guild")
FC:RejectIncomingInvite("guild","Inviter A")
assert(guild==2 and #sent==1,"Repeated invites decline but replies are throttled")
FC.db.inviteControl.party.enabled=true
FC:RejectIncomingInvite("party","Inviter B")
assert(party==1 and sent[2][1]=="Party reply" and hidden[#hidden]=="PARTY_INVITE")
FC.db.inviteControl.party.reply=false
FC:RejectIncomingInvite("party","Inviter C")
assert(party==2 and #sent==2)
assert(FC:SetInviteReply("guild","Custom reply"))
assert(not FC:SetInviteReply("guild","Bad\nreply"))
assert(not FC:SetInviteReply("guild",string.rep("x",256)))
FC:RefreshInviteControlSettings()
local editor=FC.inviteControlControls.guild
editor.editor:SetText("Draft reply");editor.cancel.scripts.OnClick()
assert(editor.editor:GetText()=="Custom reply")
editor.editor:SetText("Saved reply");editor.save.scripts.OnClick()
assert(FC.db.inviteControl.guild.message=="Saved reply")
DeclineGuild=nil
assert(not FC:RejectIncomingInvite("guild","Inviter D") and party==2,"Missing guild API never declines a party")
DeclineGroup=function() error("restricted") end
assert(not FC:RejectIncomingInvite("party","Inviter E"))
assert(FC.settingsPages.inviteControl and FC.inviteControlButton)
FC.db.inviteControl=oldSettings
DeclineGuild,DeclineGroup,C_ChatInfo,StaticPopup_Hide,GuildInviteFrame=oldGuild,oldParty,oldSend,oldHide,oldFrame
FC:RefreshInviteControlSettings()
print("PASS: Independent opt-in invite rejection, optional per-type replies, rate limits, native dismissal, validation, save/cancel and API failure guards")
