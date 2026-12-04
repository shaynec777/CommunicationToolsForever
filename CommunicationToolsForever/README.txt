**Too much politics in your chat channels? Too many Murloc movie titles? CommunicationTools can filter those out so you'll never have to see them again!**

## New features and changes

- **0.10.25:** Chat Management lets you hide individual chat types and channels while staying joined, or join and leave public/custom channels. The new opt-in Spam Filter has separate guild-ad and crafting-ad switches, editable phrases, chat choices, and options to hide messages containing `<Guild Name>` tags or profession listings and links. Saved Buff Thanks profiles now have searchable character controls and confirmed deletion of inactive profiles. The menus use consistent WoW controls, and the optional draggable minimap icon offers Square or Round artwork.
- **0.10.18:** Four race-themed starting thank-you messages, per-character message saving, and shared general preferences with Forever character records kept within their ruleset and faction.
- **0.10.9:** Buff Thanks can hold thank-you whispers during combat until afterward, with an instance option that starts off.
- **0.10.8:** Dedicated guild-roster importing, copied website-table support, clearer guild scan progress, and per-guild Scan buttons.

## All features

- **Buff Thanks:** thank the player who buffs you by automatic whisper or a click-to-send /say message.
- **Personal thank-you messages:** save four messages per character, with race-themed defaults and optional `<buffname>` and `<buffername>` substitutions.
- **Thanks timing and exclusions:** delay thanks, buffer whispers during combat, opt into instances, and edit the list of buffs that should not receive thanks.
- **Whisper Conversations:** use tabbed or separate reply windows with saved history, unread counts, detachable chats, remembered positions, and per-conversation deletion.
- **Extended Ignore:** hide a saved player's messages and whispers, with optional custom ignore notifications and a Ctrl+Shift+click shortcut to add names.
- **Do Not Disturb:** send your own whisper auto-response and optionally forward whispers, refer senders to another player, or hide incoming whispers.
- **Name Alerts:** get sound or banner alerts when your full name, first name, or surname appears in your selected chats.
- **Filter Chat:** hide messages containing your blacklisted words or phrases in the chat types you choose.
- **Filter Guild:** block messages from known members of guilds matched by exact or partial guild-name rules, using saved sightings, /who scans, and optional roster imports.
- **Guild member controls:** browse each guild's saved blacklist, allow individual members through, or remove a guild and its saved member list.
- **Guild-ad spam filter:** optionally hide recruitment phrases or any message containing an angle-bracket guild tag such as `<Smooth Operators>`.
- **Crafting-ad spam filter:** optionally hide crafting phrases or messages containing profession listings and links such as `[Enchanting]` or `[Alchemy: Transmute: Arcanite]`.
- **Chat Management:** control incoming chat visibility independently of membership, with separate Join and Leave actions for public and custom channels.
- **Friends List:** approve or decline available friend requests, remove friends, and locally mute or unmute them without removing them.
- **Saved message profiles:** search saved Buff Thanks characters and delete an inactive character's message profile after confirmation, while keeping unrelated settings and history.
- **Minimap launcher:** show or hide a compact radio icon, choose Square or Round artwork, and drag it around the minimap to save its position.
- **Settings and navigation:** open `/ct` or right-click ordinary chat text or blank space for separate tool pages, searchable lists, 80% opaque dark windows, and Save/Cancel controls for staged text edits.
- **Saved preferences:** keep general choices shared locally while saving Buff Thanks messages per character and Forever character records within their verified ruleset and faction.

## Getting started

CommunicationTools Forever is a communication toolbox for every class. Open `/ct`, `/fc`, or `/forevercomms`, or right-click ordinary text or blank space in your chat window. Each established tool has its own Enabled checkbox and Settings page; Chat Management, Spam Filter, and Minimap button are available from the main window header.

Buff Thanks, Extended Ignore, Name Alerts, Whisper Conversations, Filter Chat, Filter Guild, and Friends List start enabled. Do Not Disturb starts disabled. Both spam categories and their broad guild-tag/profession options start off. A new minimap launcher starts hidden, with Square artwork selected.

Buff Thanks chooses randomly from your nonblank messages and waits two seconds before thanking. Restore defaults chooses the current character's race set. Existing customized messages stay yours. Public /say thanks require the on-screen send button. Thanks in instances start off; combat-buffered whispers wait until combat and typing have finished. The editable exclusions include healing effects such as Rejuvenation, Renew, and Regrowth.

## Chat Management and spam filtering

In Chat Management, checked means visible in WoW chat windows; uncheck to hide incoming messages while staying joined. Existing chat-tab subscriptions and other filters still apply. These visibility switches do not disable CommunicationTools whisper history, popups, or name alerts; use those tools' settings to change them.

Join and Leave change public/custom channel membership for the current character. Remembered channel names remain available to rejoin and are kept per character and Forever context. WoW controls channel availability and membership persistence. Use WoW's `/join` command for password-protected channels; the addon does not save passwords. Guild, party, raid, and whisper entries offer visibility controls only.

In Spam Filter, enable Guild ads, Crafting ads, or both, then choose the chats to filter. Public/custom channels are selected by default. Select a category under Edit phrases for, add a phrase with Enter, or remove it with the x. Phrase matching ignores capitalization and includes matches inside longer text.

The broad options also hide ordinary messages containing those listings: the guild option recognizes `<Guild Name>` text, not the sender's actual guild, and the crafting option recognizes native profession links and English bracketed profession labels. These are separate from Filter Guild's saved membership blacklists. Empty phrase lists allow everything only when the corresponding broad option is off.

## Guild filtering and imports

Enter a guild name in Filter Guild, press Add guild or Enter, choose Exact or Partial beside that entry, then click its Scan button. The top Scan works through current rules. Each click sends one /who query; wait while buttons are gray, then click again if searches remain. Open View guild blacklists to choose an actual guild and browse saved members. Use x beside a member to allow that character through the guild filter, including after another scan.

For an optional roster, click Import guild roster at the top of Filter Guild settings. Copy the website link shown there into a browser, choose your region, enter the full guild name and click Find guild. Copy the Character column or roster table rows. Back in the addon, enter the full guild name, paste the roster and click Import / replace roster. This activates the imported guild filter. Click View guild blacklists to see its members. Imports are saved snapshots; repeat the import to refresh a roster.

Scans discover online players returned by /who; saved observations and optional imports supplement that coverage. Memberships persist between sessions. A partial rule such as Olympus matches guild names containing that text. Removing a guild clears its saved member list; other guilds covered by a partial rule remain filtered. Scanning is optional and does not require website work or API setup.

## Saved characters and conversations

Open Buff Thanks > Settings > Saved characters to browse message profiles in the current scope. Delete saved alt opens a named confirmation and removes only that inactive profile's messages. It does not delete a game character, shared histories, guild records, or unrelated preferences. The current profile cannot be deleted here; use Restore defaults for its messages. Logging into a removed character creates a fresh message profile. Older entries may show a GUID until that character next logs in.

Closing a whisper window keeps its history. Remove deletes that conversation and its draft immediately with one click. History limits, window mode, and combat popup behavior are configurable.

## Installation and compatibility

Extract the `CommunicationToolsForever` folder from the ZIP into your Forever client's `Interface/AddOns` folder. The `.toc` file must sit directly inside that folder. Fully restart the game when installing a new addon. For updates, replace the existing addon files and restart or reload the game.

If you previously installed the development folder `ForeverCommunications`, remove that old addon copy so only one runs. Preserve your SavedVariables when updating. See USER-GUIDE.md in the source repository for migration details.

Designed for World of Warcraft: Forever 1.60.1. Whisper Conversations supports character whispers, not Battle.net account conversations. General preferences are shared locally; Buff Thanks messages save per character. Whisper history and other character records stay within their verified Forever ruleset and faction.

## Credits

Created with OpenAI Codex under the author's direction and in-game testing. The radio-and-microphone logo is original AI-generated project artwork. Menu organization was inspired by HunterTools Forever.

Thanks to **Fenty Od** for testing and ideas, **Proba Croisus** and **Nefas Aeternum** for help with testing, and **Garok Shrike** for suggestions.

MIT licensed. No Blizzard affiliation or endorsement is implied.

## Buff Thanks session trace

Buff Thanks always saves a timestamped trace under ForeverCommunicationsDB.buffThanksTraceV1 in CommunicationToolsForever.lua SavedVariables. A fresh character login clears the previous trace; /reload and zone changes retain it. The latest 500 distinct consecutive decisions are kept, with repeats counted. The trace includes buff/caster names and send decisions, not complete whisper text. /ct bufflog displays the latest twenty entries. /ct diagnosis still shows recent decisions; /ct debug off stops live chat printing without stopping the saved trace. WoW writes SavedVariables on logout or UI reload; reload after reproducing a problem to make the trace available on disk, and avoid a fresh login before it is read. A WoW outgoing echo confirms only the outgoing event, not receipt or reading by another player. No echo after ten seconds is recorded as unconfirmed; there is no automatic retry.

Filter Chat: Keep leading and trailing spaces in new terms preserves spaces exactly when checked. It starts off and affects new entries only; existing terms are never rewritten when toggled. Terms appear in display-only brackets, so [MAGA ] shows a trailing space and [ MAGA ] shows both. Re-add an existing term if you want different spacing, then remove the old entry. Literal spaces are not word boundaries: a leading space will not match the beginning of a message, and a trailing space will not match its end or punctuation. Matching still ignores capitalization.

One-click conversation deletion: click Remove beside a tab or in a detached window to delete that conversation, its saved history and draft immediately. Other conversations stay intact. Close only hides a window and keeps history. Clear saved history still asks for confirmation.

Invite Control: open /ct and choose Invite Control in the header. Reject guild invites and Reject party invites are independent and start off. Each has an optional whisper reply with its own text and Save/Cancel. Reply switches start on, but send nothing until rejection is enabled and a matching invite arrives. Rejection includes friends; disable it to accept invitations normally. Replies are plain text (1-255 bytes), limited to once per player per minute and ten replies per ten seconds; ignored players receive no reply. Settings are shared general preferences within each edition. This handles incoming guild/party invitations, not friend requests, existing memberships or dungeon-ready prompts. Test actual invites in game; if a client blocks the native decline API, its normal invite dialog stays available.
