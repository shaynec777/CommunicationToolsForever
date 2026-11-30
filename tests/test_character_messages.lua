local FC, uiFrame = ...
local oldCreateFrame = CreateFrame
CreateFrame = uiFrame or CreateFrame
local oldRoot, oldScope, oldKey, oldPending, oldTime, oldGUID, oldName = FC.buffMessagesRoot, FC.buffMessagesScope, FC.buffMessagesCharacterKey, FC.pendingThanksCharacterDelete, GetTime, UnitGUID, UnitNameUnmodified
local clock = 100
GetTime = function() return clock end
local scope, here, alt, foreign = "SurveyScope", "SurveyScope\nPlayer-Current", "SurveyScope\nPlayer-Alt", "OtherScope\nPlayer-Alt"
local history, prefs = {kept = true}, {kept = true}
local current, inactive, other = {ownerName = "Same Name", thanksTemplates = {"Current"}}, {ownerName = "Same Name", thanksTemplates = {"Alt"}}, {thanksTemplates = {"Foreign"}}
local root = {buffMessagesByCharacterV1 = {[here] = current, [alt] = inactive, [foreign] = other}, whisperConversations = history, filterGuild = prefs}
local aliasKey = "OtherScope\nPlayer-Shared"
root.buffMessagesByCharacterV1[aliasKey] = inactive
FC.buffMessagesRoot, FC.buffMessagesScope, FC.buffMessagesCharacterKey = root, scope, here
local list = FC:ListThanksCharacters()
assert(#list == 2 and list[1].current and list[1].guid ~= list[2].guid, "Directory contains only current scope, distinguishing identical names by GUID")
assert(not FC:RequestThanksCharacterDelete(here), "Cannot delete the active profile")
assert(not FC:RequestThanksCharacterDelete(foreign), "Cannot delete another scope")
assert(not FC:ConfirmThanksCharacterDelete(alt), "Confirmation required")
assert(FC:RequestThanksCharacterDelete(alt)); clock = 111
assert(not FC:ConfirmThanksCharacterDelete(alt) and root.buffMessagesByCharacterV1[alt], "Expired confirmation preserves data")
assert(FC:RequestThanksCharacterDelete(alt)); FC.buffMessagesScope = "OtherScope"
assert(not FC:ConfirmThanksCharacterDelete(alt)); FC.buffMessagesScope = scope
assert(FC:RequestThanksCharacterDelete(alt)); root.buffMessagesByCharacterV1[alt] = {thanksTemplates = {"Replacement"}}
assert(not FC:ConfirmThanksCharacterDelete(alt), "Stale confirmation cannot delete a replacement record")
root.buffMessagesByCharacterV1[alt] = inactive
FC.thanksCharacterManageButton.scripts.OnClick()
assert(FC.currentSettingsPage == "thanksCharacters", "Buff Thanks opens its saved-character directory")
local row
for _, item in ipairs(FC.thanksCharacterControls.rows) do if item.key == alt then row = item end end
assert(row, "Offline profile listed")
row.remove.scripts.OnClick()
assert(root.buffMessagesByCharacterV1[alt] and FC.confirmation.title.text:find("Same Name", 1, true), "Delete opens a named confirmation")
FC.confirmation.cancel.scripts.OnClick()
assert(root.buffMessagesByCharacterV1[alt], "Cancel preserves the profile")
row.remove.scripts.OnClick()
FC.confirmation.accept.scripts.OnClick()
assert(root.buffMessagesByCharacterV1[alt] == nil and root.buffMessagesByCharacterV1[here] == current and root.buffMessagesByCharacterV1[foreign] == other)
assert(root.whisperConversations == history and root.filterGuild == prefs and inactive.thanksTemplates[1] == "Alt" and root.buffMessagesByCharacterV1[aliasKey] == inactive, "Deleting a key never mutates shared snapshots, histories or settings")
-- A new login creates its own fresh profile without restoring deleted wording.
UnitGUID = function() return "Player-Alt" end
UnitNameUnmodified = function() return "Returned", "Alt" end
local fresh = FC:SelectThanksCharacter(root, root, scope)
assert(fresh.thanksTemplates == nil or fresh.thanksTemplates[1] ~= "Alt", "Later login recreates defaults, not removed wording")
assert(root.buffMessagesByCharacterV1[foreign] == other)
FC.buffMessagesRoot, FC.buffMessagesScope, FC.buffMessagesCharacterKey = root, scope, here
assert(FC:RequestThanksCharacterDelete(alt))
FC.settingsPages.thanksCharacters.content.scripts.OnHide()
assert(not FC.pendingThanksCharacterDelete, "Leaving the page cancels pending deletion")
FC.buffMessagesRoot, FC.buffMessagesScope, FC.buffMessagesCharacterKey, FC.pendingThanksCharacterDelete = oldRoot, oldScope, oldKey, oldPending
GetTime, UnitGUID, UnitNameUnmodified = oldTime, oldGUID, oldName
FC:RefreshThanksCharactersSettings()
CreateFrame = oldCreateFrame
print("PASS: saved-character directory, two-click deletion, scope/active/stale guards, retention and safe recreation")
