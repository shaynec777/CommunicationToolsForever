# CommunicationTools Classic

A configurable communication toolbox for World of Warcraft Classic Era. Open `/ct` or right-click ordinary text or blank space in chat. Enable each tool independently from the main menu and configure it on its own settings page.

## Tools

- **Buff Thanks:** thank another player for a new buff. Choose automatic whispers or click-to-send /say. Configure up to four randomized messages with optional `<buffname>` and `<buffername>` labels, repeat cooldowns, a two-second delay, and buff exclusions. Thanks wait until you finish typing in a chat reply box.
- **Whisper Conversations:** tabbed or separate windows, detachable chats, saved history, unread counts, reply boxes, individual conversation deletion, and saved window positions. New detached windows tile into available space. Settings automatic opening, combat suppression, and history limits.
- **Extended Ignore:** filter character chat and whispers from your blacklist. Ctrl+Shift+click a linked name to add it, or type a name in settings. Optional configurable ignore notifications.
- **Do Not Disturb:** customizable whisper replies, optional forwarding or referral to another player, and optional incoming-whisper hiding.
- **Name Alerts:** notifications when your character name is mentioned in chosen channels, with sound and a dismissible popup showing the channel. Configure name matching and combat popup suppression.

- **Filter Chat:** hide messages containing your keywords or phrases, with separate switches for Trade, Guild, group chat, whispers and other chat types.
- **Filter Guild:** exact or partial matching for each guild entry, click-driven /who scans, saved memberships between sessions, per-guild member lists and individual member exceptions. Optional website roster imports have a dedicated page and activate the imported guild filter.
- **Friends List:** approve or decline available friend requests, remove friends, and locally mute or unmute friends without removing them.

- **Chat Management:** show or hide chat types while staying joined, or join/leave named public and custom channels.
- **Spam Filter:** independently enable guild and crafting ad filters, optional guild-name/profession-listing detection, and chat scopes.
- **Invite Control:** independently reject guild and party invitations, with optional custom whispered replies for each.
- **Minimap launcher:** show/hide, Square or Round icon, and left-drag positioning.
- **Saved character messages:** race defaults and per-character message profiles; delete inactive profiles with confirmation. Optional suite deletion is available when the client supports its context menu.
- **Buff Thanks trace:** `/ct bufflog` shows recent decisions and outgoing confirmation. The bounded trace survives `/reload` and resets on a fresh character login. Combat-log detection keeps working during fights; queued whispers wait until combat and typing end. Instance thanks defaults off.

## Install and configure

Extract `CommunicationToolsClassic` into Classic Era's `Interface/AddOns` folder. Restart the game for a new installation, then open `/ct`. Buff Thanks, Whisper Conversations, Extended Ignore, Name Alerts, Filter Chat, Filter Guild, and Friends List start enabled; Do Not Disturb starts disabled.

Designed for **Classic Era 1.15.9**, interface 11509. Addressing uses Name-Realm; thank-you text uses the character name. Character whispers are supported; Battle.net account conversations are not. History and preferences are saved locally, account-wide, separately from CommunicationTools Forever. Public /say thanks use an on-screen send button.

## Credits

Thanks to **Fenty Od** for testing and ideas, **Proba Croisus** and **Nefas Aeternum** for testing, and **Garok Shrike** for suggestions. Created with OpenAI Codex under the author's direction. Original AI-generated radio-and-microphone artwork; menu organization inspired by HunterTools Forever.

MIT licensed. No Blizzard affiliation or endorsement is implied.

Buff Thanks message templates save separately for each character. New character profiles start with four race-themed messages when the race is recognized. Existing customized messages are kept; Restore defaults loads your current race preset. Generic messages cover unknown races. Subsequent edits affect only that character. Other Buff Thanks preferences remain shared.

Saved Buff Thanks characters: open /ct > Buff Thanks > Settings > Saved characters. The list shows message profiles in the current scope. Click Delete saved alt beside an inactive character, then review its named confirmation and choose Delete within ten seconds or Cancel. This removes only that profile's Buff Thanks messages; it does not delete a game character or unrelated settings/history. The current profile cannot be removed here; use Restore defaults for its messages. Logging into a removed toon creates a fresh profile. Older entries display a GUID until their next login records a name.

Shared UI: tool cards use Settings; page Back navigation is beside the header. Exclusive choices use radio controls. Staged message/DND/reply text has Save and Cancel. Search filters list views without changing saved records. Destructive actions open a named confirmation with Cancel and an action-specific button. Guild-member Remove still creates an allow-through exception. Conversation Close retains history; Remove deletes that conversation immediately. Existing slash commands and combat safeguards remain in effect.

Minimap launcher: the main window header has a Minimap button page. Show minimap button controls visibility; The dark inline shape dropdown offers Square and Round independently of the map; its anchored radio menu closes on selection, outside click or Escape. Square is the default and a new launcher starts hidden. Click either mouse button to open the main menu; drag the launcher around the minimap to save its position. Visibility, angle and shape are shared general preferences within that edition. Clicks/dragging pause during combat. Both shapes use an icon-only frameless appearance. Round masks the icon/highlight where supported and rejects corner clicks; unsupported mask APIs retain the unframed icon.

The launcher matches CraftingTools' compact 30x30 footprint with a 20x20 branded icon. Ordinary left-button drag repositions it; Shift is not required. Release saves the rim position without opening the menu. Saved visibility and position remain intact.

Chat Management and Spam Filter: open /ct and use the header buttons. Visibility checkboxes keep you joined; Join/Leave changes public or custom channel membership. Spam filters for guild/crafting ads are opt-in with editable phrases and chat scopes.

Filter Chat: Keep leading and trailing spaces in new terms preserves spaces exactly when checked. It starts off and affects new entries only; existing terms are never rewritten when toggled. Terms appear in display-only brackets, so [MAGA ] shows a trailing space and [ MAGA ] shows both. Re-add an existing term if you want different spacing, then remove the old entry. Literal spaces are not word boundaries: a leading space will not match the beginning of a message, and a trailing space will not match its end or punctuation. Matching still ignores capitalization.

One-click conversation deletion: click Remove beside a tab or in a detached window to delete that conversation, its saved history and draft immediately. Other conversations stay intact. Close only hides a window and keeps history. Clear saved history still asks for confirmation.

Invite Control: open /ct and choose Invite Control in the header. Reject guild invites and Reject party invites are independent and start off. Each has an optional whisper reply with its own text and Save/Cancel. Reply switches start on, but send nothing until rejection is enabled and a matching invite arrives. Rejection includes friends; disable it to accept invitations normally. Replies are plain text (1-255 bytes), limited to once per player per minute and ten replies per ten seconds; ignored players receive no reply. Settings are shared general preferences within each edition. This handles incoming guild/party invitations, not friend requests, existing memberships or dungeon-ready prompts. Test actual invites in game; if a client blocks the native decline API, its normal invite dialog stays available.
