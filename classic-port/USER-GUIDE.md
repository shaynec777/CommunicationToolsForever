# CommunicationTools Classic 0.10.33 Beta

Open `/ct` or right-click chat text or blank space. Each of the eight tools has its own enable switch and Settings button. Settings are account-wide and separate from Forever.

Classic names use Name-Realm; a bare name uses your current realm. Buff Thanks uses Classic combat-log events and keeps realm names out of the message text.

## Filter Chat

Enter a keyword or phrase in Words to trigger filter, then press Enter or Add term. Enter keeps focus for the next term. Scroll the list and use x to delete. Matching ignores case and includes matches inside longer words. Choose which chat types to filter; for example, enable Trade and disable Guild.

## Filter Guild

Enter a guild name, press Add guild or Enter, and choose Exact or Partial beside that entry. Click its Scan button to search that rule, or the top Scan button to work through all current rules. Each click sends one /who query; wait while buttons are gray, then click again if searches remain. The progress panel shows the active search and remaining work. Large results are split into level ranges. Only online characters returned by /who can be found this way.

Open Guild blacklists to choose an actual guild and view its saved members. Scanned and observed memberships persist between sessions. Use x beside a member to allow that character through the guild filter, including after another scan. Restore removed names reverses these exceptions. Other player and word filters still apply.

Use x beside a guild to remove it and its saved member list. Other guilds covered by a partial rule remain filtered. Scans can rediscover removed guilds covered by current rules; scanning never re-adds a deleted rule. Restore removed guilds or explicitly add a guild name again when needed.

## Optional website roster imports

1. Click Import guild roster at the top of Filter Guild settings.
2. Copy the website link shown on that page into a browser. Choose the correct region, enter the guild name and click Find guild.
3. Copy the roster Character column, or the roster rows with their class/race/level/rank columns. Do not include unrelated page text. Gather all desired pages into one draft.
4. Enter the full guild name and paste the roster into Roster names / table rows. Use Name-Realm when characters are on another realm.
5. Click Import / replace roster. This enables imported rosters and activates filtering for that guild. Click View guild blacklists to see the names.

Imports are saved snapshots, not automatic website connections. Re-import the same guild to replace its roster, or enter its name and click Remove this guild's import. Turning off Use imported guild rosters keeps the saved data. Live observed membership takes precedence over an import. Imports are optional; scanning and observed membership work without them.

## Friends List

Approve or decline available friend requests, remove friends using the confirmation button, and mute or unmute friends locally. Muting keeps the friendship and hides incoming messages; it does not block the person on Battle.net. Request types and controls depend on the client APIs available.

## Other tools

Buff Thanks supports four randomized templates, optional <buffname>/<buffername> labels, a two-second delay, repeat cooldowns, and a scrolling exclusion list. Automatic whispers wait while typing; public /say uses a send button.

Extended Ignore supports typed names or Ctrl+Shift+click on a linked name, with optional editable ignore notifications. Do Not Disturb supports a custom reply, forwarding or referral, and incoming whisper hiding. Name Alerts supports channel choices, sound, a dismissible banner and combat suppression. Whisper Conversations supports tabbed/separate windows, saved history, detachable chats, unread counts, deletion and saved positions. It handles character whispers rather than Battle.net account conversations.


Buff Thanks holds up to ten distinct thank-you messages during combat, keeping them through long fights. After combat it waits for typing to finish and releases queued whispers half a second apart. Public /say thanks still require individual clicks after combat. Entering combat again pauses delivery. Changing the channel, disabling Buff Thanks, clearing the queue, or leaving the world discards pending thanks. Only buffs whose identity and caster are available to the client can be queued.


**Thank players in instances** on the Buff Thanks page starts off. Enable it to allow thanks in instanced areas, including dungeons and raids. Outside instances, thanks continue normally. Changing this option clears pending thanks; queued delivery also checks the current instance setting before sending.

Buff Thanks message templates save separately for each character. New character profiles start with four race-themed messages when the race is recognized. Existing customized messages are kept; Restore defaults loads your current race preset. Generic messages cover unknown races. Subsequent edits affect only that character. Other Buff Thanks preferences remain shared.

Saved Buff Thanks characters: open /ct > Buff Thanks > Settings > Saved characters. The list shows message profiles in the current scope. Click Delete saved alt beside an inactive character, then review its named confirmation and choose Delete within ten seconds or Cancel. This removes only that profile's Buff Thanks messages; it does not delete a game character or unrelated settings/history. The current profile cannot be removed here; use Restore defaults for its messages. Logging into a removed toon creates a fresh profile. Older entries display a GUID until their next login records a name.

Shared UI: tool cards use Settings; page Back navigation is beside the header. Exclusive choices use radio controls. Staged message/DND/reply text has Save and Cancel. Search filters list views without changing saved records. Destructive actions open a named confirmation with Cancel and an action-specific button. Guild-member Remove still creates an allow-through exception. Conversation Close retains history; Remove deletes that conversation immediately. Existing slash commands and combat safeguards remain in effect.

Minimap launcher: the main window header has a Minimap button page. Show minimap button controls visibility; The dark inline shape dropdown offers Square and Round independently of the map; its anchored radio menu closes on selection, outside click or Escape. Square is the default and a new launcher starts hidden. Click either mouse button to open the main menu; drag the launcher around the minimap to save its position. Visibility, angle and shape are shared general preferences within that edition. Clicks/dragging pause during combat. Both shapes use an icon-only frameless appearance. Round masks the icon/highlight where supported and rejects corner clicks; unsupported mask APIs retain the unframed icon.

The launcher matches CraftingTools' compact 30x30 footprint with a 20x20 branded icon. Ordinary left-button drag repositions it; Shift is not required. Release saves the rim position without opening the menu. Saved visibility and position remain intact.

## Chat Management and Spam Filter

Open `/ct` and choose **Chat Management** at the top of the toolbox. Checked means visible; uncheck a chat type or channel to hide its incoming messages in WoW chat windows while remaining joined. Existing chat-tab subscriptions and other filters still apply; checking a box does not override them. These visibility switches do not disable CommunicationTools whisper history, popups, or alerts. Use their individual settings for those features.

**Join** and **Leave** change public/custom channel membership for the current character. Enter a channel name to join, or use its row button. Left channels remain listed so you can rejoin; remembered names are isolated by character and, in Forever, ruleset/faction. WoW handles actual membership persistence and channel availability. Joining does not uncheck a saved hidden setting. Password-protected channels can be joined with WoW's `/join` command; passwords are not stored by this addon. Guild, party, raid and whisper rows only offer visibility. Search finds both chat types and remembered channels; scroll to reach the full list.

Choose **Spam Filter** at the top of the toolbox. Enable **Guild ads**, **Crafting ads**, or both. Both start off. Public/custom channels are selected by default; opt into guild, group, local, whisper or community filtering separately. Select an ad category in **Edit phrases for**, then add a phrase with Enter or remove it with the x. Phrases match literal text without regard to capitalization, including inside longer text. Review them for your community's wording; this is phrase matching, not automatic understanding of every advertisement. Empty phrase lists hide nothing. Spam filtering also prevents matching whispers/name alerts from opening through the existing filter checks.

Spam Filter broad matching: enable Guild ads and optionally Block any message with <Guild Name> to hide tagged messages like <Smooth Operators>. Enable Crafting ads and optionally Block any profession listing or link to hide trade links and bracketed profession labels, including [Enchanting] and [Alchemy: Transmute: Arcanite]. Bracket-label matching recognizes English profession names; native trade links are language independent. Both broad options start off, obey the selected chat scopes, and can hide ordinary discussion containing those listings. Empty phrase lists allow everything only when the broad option is also off.

Filter Chat: Keep leading and trailing spaces in new terms preserves spaces exactly when checked. It starts off and affects new entries only; existing terms are never rewritten when toggled. Terms appear in display-only brackets, so [MAGA ] shows a trailing space and [ MAGA ] shows both. Re-add an existing term if you want different spacing, then remove the old entry. Literal spaces are not word boundaries: a leading space will not match the beginning of a message, and a trailing space will not match its end or punctuation. Matching still ignores capitalization.

One-click conversation deletion: click Remove beside a tab or in a detached window to delete that conversation, its saved history and draft immediately. Other conversations stay intact. Close only hides a window and keeps history. Clear saved history still asks for confirmation.

Invite Control: open /ct and choose Invite Control in the header. Reject guild invites and Reject party invites are independent and start off. Each has an optional whisper reply with its own text and Save/Cancel. Reply switches start on, but send nothing until rejection is enabled and a matching invite arrives. Rejection includes friends; disable it to accept invitations normally. Replies are plain text (1-255 bytes), limited to once per player per minute and ten replies per ten seconds; ignored players receive no reply. Settings are shared general preferences within each edition. This handles incoming guild/party invitations, not friend requests, existing memberships or dungeon-ready prompts. Test actual invites in game; if a client blocks the native decline API, its normal invite dialog stays available.
