local FC, uiFrame, edition = ...
local savedCreate, savedGUID, savedName, savedRoot, savedScope, savedKey = CreateFrame, UnitGUID, UnitNameUnmodified, FC.buffMessagesRoot, FC.buffMessagesScope, FC.buffMessagesCharacterKey
CreateFrame = uiFrame
local function copy(value, seen)
    if type(value) ~= "table" then return value end
    seen = seen or {}; if seen[value] then return seen[value] end
    local result = {}; seen[value] = result
    for k, v in pairs(value) do result[k] = copy(v, seen) end
    return result
end
local function equal(a, b, seen)
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end
    seen = seen or {}; if seen[a] == b then return true end; seen[a] = b
    for k, v in pairs(a) do if not equal(v, b[k], seen) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end
-- Named, reusable dialogs: no implicit execution, Cancel/Close/Escape-hide cancel,
-- accepting executes once, and opening a replacement safely cancels the old one.
local accepted, cancelled = 0, 0
FC:ConfirmAction("Delete saved alt: Fixture", "Only the selected message profile.", function() accepted = accepted + 1 end, function() cancelled = cancelled + 1 end)
local dialog = FC.confirmation
assert(accepted == 0 and dialog.title.text:find("Fixture", 1, true))
dialog.cancel.scripts.OnClick(); assert(accepted == 0 and cancelled == 1)
FC:ConfirmAction("Clear fixture", "Fixture only", function() accepted = accepted + 1 end, function() cancelled = cancelled + 1 end, "Clear")
assert(FC.confirmation == dialog and dialog.accept.text == "Clear")
dialog.close.scripts.OnClick(); assert(cancelled == 2)
FC:ConfirmAction("Fixture", "Fixture", function() accepted = accepted + 1 end, function() cancelled = cancelled + 1 end)
dialog.root:Hide(); assert(cancelled == 3, "Escape/parent hide follows Cancel")
FC:ConfirmAction("Fixture", "Fixture", function() accepted = accepted + 1 end)
dialog.accept.scripts.OnClick(); dialog.accept.scripts.OnClick(); assert(accepted == 1, "Execution occurs once")
-- Save and Cancel are scoped to staged edits; independent toggles remain independent.
local messages = copy(FC.db.thanksTemplates)
local edits = FC.messageEditorControls
edits.editors[1]:SetText("Unsaved fixture text")
edits.cancel.scripts.OnClick(); assert(equal(FC.db.thanksTemplates, messages) and edits.editors[1]:GetText() == messages[1])
edits.editors[1]:SetText("Saved fixture <buffname>")
edits.save.scripts.OnClick(); assert(FC.db.thanksTemplates[1] == "Saved fixture <buffname>")
assert(FC:SetThanksTemplates(messages))
local response = FC.db.doNotDisturb.response
FC.dndEditorControls.response:SetText("Unsaved response")
FC.dndEditorControls.cancel.scripts.OnClick(); assert(FC.db.doNotDisturb.response == response and FC.dndEditorControls.response:GetText() == response)
local reply = FC.db.extendedIgnore.replyMessage
FC.ignoreReplyControls.reply:SetText("Unsaved ignore response")
FC.ignoreReplyControls.cancel.scripts.OnClick(); assert(FC.db.extendedIgnore.replyMessage == reply and FC.ignoreReplyControls.reply:GetText() == reply)
assert(FC.buffChannelChoices.whisper.template == "UIRadioButtonTemplate" and FC.buffChannelChoices.say.template == "UIRadioButtonTemplate")
local channel = FC.db.channel
FC.buffChannelChoices.say.scripts.OnClick(); assert(FC.db.channel == "SAY" and FC.buffChannelChoices.say:GetChecked() and not FC.buffChannelChoices.whisper:GetChecked())
FC:SetBuffThanksChannel(channel)
assert(FC.dndEditorControls.relay.template == "UIRadioButtonTemplate" and FC.dndEditorControls.refer.template == "UIRadioButtonTemplate")
FC.dndEditorControls.refer.scripts.OnClick(); assert(FC.dndEditorControls.refer:GetChecked() and not FC.dndEditorControls.relay:GetChecked())
FC.dndEditorControls.cancel.scripts.OnClick()
assert(FC.whisperSettingsControls.modes.tabbed.template == "UIRadioButtonTemplate" and FC.whisperSettingsControls.modes.separate.template == "UIRadioButtonTemplate")
assert(FC.whisperSettingsControls.limits[50]:GetChecked() == (FC.db.whisperConversations.limit == 50))
local editorValue = FC.db.thanksTemplates[1]
edits.editors[1]:SetText("Unsaved Escape fixture")
edits.editors[1].scripts.OnEscapePressed(edits.editors[1])
assert(edits.editors[1]:GetText() == editorValue and FC.db.thanksTemplates[1] == editorValue)
for name, page in pairs(FC.settingsPages) do
    assert(page.close and page.root.width and page.root.height)
    if name ~= "main" then assert(page.back.text == "Back" and page.back.height == 24) end
end
-- Literal search changes only the visible rows, including removal under a filter.
local keywords = FC.db.filterChat.keywords
FC.db.filterChat.keywords = {"Fixture Alpha", "Fixture Beta", "Fixture a.b"}
local editor = FC.chatFilterEditor; editor.Refresh()
editor.search:SetText("a.b"); assert(editor.rows[1].keyword == "Fixture a.b" and editor.rows[2].keyword == nil)
assert(#FC.db.filterChat.keywords == 3)
editor.rows[1].remove.scripts.OnClick(); assert(#FC.db.filterChat.keywords == 2 and FC.db.filterChat.keywords[2] == "Fixture Beta")
editor.search.scripts.OnEscapePressed(editor.search); assert(editor.search:GetText() == "" and editor.rows[2].keyword == "Fixture Beta")
FC.db.filterChat.keywords = keywords; editor.Refresh()
assert(edits.save.height == 24 and edits.cancel.height == 24 and edits.reset.height == 24, "Standard action geometry")
-- Navigation and page closure cannot leave an actionable orphan confirmation.
FC:ShowSettingsPage("buffThanks")
FC:ConfirmAction("Fixture", "Fixture", function() error("Cancelled dialog executed") end)
FC.settingsPages.buffThanks.root:Hide(); assert(not dialog.root.shown)
-- Search/selection leaves friend identities stable; removal waits for named approval.
local oldSocial, oldRemove = FC.GetSocialEntries, FC.RemoveSocialFriend
local removed = {}
FC.GetSocialEntries = function() return {{key = "fixture-a", name = "Alpha Fixture", detail = "WoW"}, {key = "fixture-b", name = "Beta Fixture", detail = "WoW"}}, {} end
FC.RemoveSocialFriend = function(_, entry) removed[#removed + 1] = entry.key; return true, "Fixture removal" end
FC.friendsSearch:SetText("beta")
local friendRow = FC.friendManagementControls.friends[1]
assert(friendRow.entry.key == "fixture-b")
friendRow.remove.scripts.OnClick(); dialog.cancel.scripts.OnClick(); assert(#removed == 0)
friendRow.remove.scripts.OnClick(); dialog.accept.scripts.OnClick(); assert(#removed == 1 and removed[1] == "fixture-b")
local muted = FC.db.friendsList.muted
FC.db.friendsList.muted = {fixture = true}
FC.friendManagementControls.clear.scripts.OnClick(); dialog.cancel.scripts.OnClick(); assert(FC.db.friendsList.muted.fixture)
FC.friendManagementControls.clear.scripts.OnClick(); dialog.accept.scripts.OnClick(); assert(next(FC.db.friendsList.muted) == nil)
FC.db.friendsList.muted = muted
FC.GetSocialEntries, FC.RemoveSocialFriend = oldSocial, oldRemove
FC.friendsSearch:SetText("")
-- Import review captures the intended guild and never replaces/removes on Cancel.
local oldImport, oldRemoveImport, oldImports = FC.ImportGuildRoster, FC.RemoveImportedGuildRoster, FC.db.filterGuild.imports
local imported, removedImport = {}, {}
FC.db.filterGuild.imports = {["ui fixture guild"] = {name = "UI Fixture Guild", count = 1, members = {fixture = true}, labels = {fixture = "Fixture"}}}
FC.ImportGuildRoster = function(_, guild, roster) imported[#imported + 1] = {guild, roster}; return true, "Fixture imported" end
FC.RemoveImportedGuildRoster = function(_, guild) removedImport[#removedImport + 1] = guild; return true, "Fixture removed" end
local imports = FC.guildImportControls
imports.guild:SetText("UI Fixture Guild"); imports.roster:SetText("Fixture Person")
imports.import.scripts.OnClick(); dialog.cancel.scripts.OnClick(); assert(#imported == 0 and imports.roster:GetText() == "Fixture Person")
imports.import.scripts.OnClick(); imports.guild:SetText("Another Guild"); dialog.accept.scripts.OnClick()
assert(#imported == 1 and imported[1][1] == "UI Fixture Guild" and imported[1][2] == "Fixture Person")
imports.guild:SetText("UI Fixture Guild"); imports.remove.scripts.OnClick(); dialog.cancel.scripts.OnClick(); assert(#removedImport == 0)
imports.remove.scripts.OnClick(); imports.guild:SetText("Another Guild"); dialog.accept.scripts.OnClick(); assert(removedImport[1] == "UI Fixture Guild")
FC.ImportGuildRoster, FC.RemoveImportedGuildRoster, FC.db.filterGuild.imports = oldImport, oldRemoveImport, oldImports
imports.guild:SetText(""); imports.roster:SetText("")
-- Both guild choices are radio controls; selecting one cannot leave both active.
local guilds, partial = FC.db.filterGuild.guilds, FC.db.filterGuild.partialGuilds
FC.db.filterGuild.guilds, FC.db.filterGuild.partialGuilds = {"UI Fixture Guild"}, {}
FC.guildFilterEditor.Refresh()
local rule = FC.guildFilterEditor.rows[1]
assert(rule.mode.template == "UIRadioButtonTemplate" and rule.exact.template == "UIRadioButtonTemplate")
rule.mode.scripts.OnClick(); assert(FC:IsGuildFilterPartial("UI Fixture Guild") and rule.mode:GetChecked() and not rule.exact:GetChecked())
rule.exact.scripts.OnClick(); assert(not FC:IsGuildFilterPartial("UI Fixture Guild") and rule.exact:GetChecked() and not rule.mode:GetChecked())
FC.db.filterGuild.guilds, FC.db.filterGuild.partialGuilds = guilds, partial
FC.guildFilterEditor.Refresh()
-- Queue Clear is a labelled action and never sends a message on review/cancel.
local queue = FC.pending
FC.pending = {{message = "Fixture", channel = "SAY", time = GetTime()}}
FC.thanksQueueControls.clear.scripts.OnClick(); dialog.cancel.scripts.OnClick(); assert(#FC.pending == 1)
FC.thanksQueueControls.clear.scripts.OnClick(); dialog.accept.scripts.OnClick(); assert(#FC.pending == 0)
FC.pending = queue

-- Exercise a representative pre-change, multi-character legacy fixture.
local fixtures = {{contextProfilesV1 = {['PvE:Alliance'] = {enabled = false}}, characterDataV2 = {['PvE:Horde'] = {whisperConversations = {history = {fixture = {draft = "keep"}}}}}, thanksTemplates = {"Legacy <buffname>", "", "", ""}, filterChat = {keywords = {"keep"}}}}
local path = "releases/private-fixtures/" .. edition .. ".lua"
local file = io.open(path, "r")
if file then
    file:close()
    local global = edition == "Forever" and "ForeverCommunicationsDB" or "ClassicCommunicationsDB"
    local previous = _G[global]
    dofile(path); fixtures[#fixtures + 1] = _G[global]; _G[global] = previous
end
for _, root in ipairs(fixtures) do
    local before = copy(root)
    local originalMap = root.buffMessagesByCharacterV1
    local scope = "UIFixtureScope"
    UnitGUID = function() return "Player-UIFixtureActive" end
    UnitNameUnmodified = function() return "UIFixture", "Active" end
    assert(FC:SelectThanksCharacter(root, root, scope))
    local active = FC.buffMessagesCharacterKey
    local alt = scope .. "\nPlayer-UIFixtureAlt"
    root.buffMessagesByCharacterV1[alt] = {ownerName = "UIFixture Alt", thanksTemplates = {"Delete only this fixture"}}
    assert(FC:RequestThanksCharacterDelete(alt))
    FC:ConfirmAction("Delete saved alt: UIFixture", "Fixture data only", function() assert(FC:ConfirmThanksCharacterDelete(alt)) end, function() FC.pendingThanksCharacterDelete = nil end)
    dialog.cancel.scripts.OnClick(); assert(root.buffMessagesByCharacterV1[alt])
    assert(FC:RequestThanksCharacterDelete(alt))
    assert(FC:ConfirmThanksCharacterDelete(alt) and root.buffMessagesByCharacterV1[active])
    root.buffMessagesByCharacterV1[active] = nil
    if originalMap == nil then root.buffMessagesByCharacterV1 = nil end
    assert(equal(root, before), "All original characters, legacy scopes, settings and histories remain intact")
end
CreateFrame, UnitGUID, UnitNameUnmodified = savedCreate, savedGUID, savedName
FC.buffMessagesRoot, FC.buffMessagesScope, FC.buffMessagesCharacterKey = savedRoot, savedScope, savedKey
FC:RefreshThanksCharactersSettings()
print("PASS: " .. edition .. " shared UI, save/cancel, named confirm/cancel/close, radios, literal search, navigation, action geometry and " .. #fixtures .. " synthetic/private legacy data fixtures")
