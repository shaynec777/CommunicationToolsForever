# CommunicationTools Forever

A modular WoW: Forever addon with Buff Thanks, Extended Ignore, and Do Not Disturb. Buff Thanks thanks another player when a new helpful aura is applied to you:

> Thanks, Alex, for Arcane Intellect!

## Install

Copy the `CommunicationToolsForever` folder into your Forever client's `Interface/AddOns` directory, then restart the client or run `/reload`. The folder must directly contain `CommunicationToolsForever.toc`. Enable it in the character selection AddOns list. Interface 16001 targets the Forever beta; check ` /dump select(4, GetBuildInfo())` if your build marks it out of date.

## Settings

**Right-click the chat message area** (blank space or ordinary message text), or type `/ct`, to open the CommunicationTools Forever main tool menu. Right-clicking player names, item links, or chat tabs keeps their normal behavior. This shortcut also works in newly opened chat windows and pop-out whispers.

Upgrading from the old folder: remove `ForeverCommunications` from your client's `Interface/AddOns` after copying in `CommunicationToolsForever`, so only one copy loads. To keep existing preferences, exit WoW first, back up the old `WTF/Account/<account>/SavedVariables/ForeverCommunications.lua`, and copy it to `CommunicationToolsForever.lua` in the same SavedVariables directory. The saved-variable identifier inside the file remains compatible. Without that copy, the renamed addon starts with defaults.

The main menu follows HunterTools: a radio logo, version label, and separate tool cards. Each card has an **Enabled** checkbox and a **Settings** button. **Buff Thanks** opens its reply-channel and message-template page; **Extended Ignore** opens its blacklist page. Each page has **Back**; the close button or Escape closes the window. Disabled tools remain configurable. Settings persist account-wide.

You can also use **Esc > Settings > AddOns > CommunicationTools Forever > Open CommunicationTools** to launch the menu.

Use `/ct` to open the settings panel. `/fc` and `/forevercomms` remain aliases. Subcommands are also available:

- `/ct channel whisper` â€” automatic whispers (default), addressed to the caster by full character name, including any surname, without an API realm suffix.
- `/ct channel say` â€” queue thanks for /say; click the on-screen button to send one message. Public chat can require a hardware event. Right-click to discard all queued thanks.
- `/ct on` or `/ct off` â€” enable or disable buff thanks.
- `/ct cooldown 60` â€” minimum seconds between thanks for the same caster and buff (10â€“3600; default 60).
- `/ct status` â€” show current settings.
- `/ct preview` â€” local example; sends nothing to anyone.
- `/ct clear` â€” discard queued messages.
- `/ct debug on` or `/ct debug off` â€” show or stop local buff decision diagnostics for this session.
- `/ct diagnosis` â€” show the last twelve distinct buff decisions (no messages sent).

### Custom thank-you text

Buff Thanks now provides a pool of **four configurable messages**, selected randomly for each thank-you. Your existing message becomes entry 1 on upgrade, with three default alternatives added. Edit the entries under **Buff Thanks > Settings** and click **Save messages**. Each nonblank entry may include `<buffname>` and `<buffername>` (either, both, or neither); blank entries are unused, and at least one must remain. Each entry has its own local preview. **Restore defaults** restores all four defaults.

Each used entry has an equal chance of selection; repeats are possible. Entries exceeding 255 bytes after real buff/player-name substitution are excluded from that selection. The pool works for whispers and /say and saves per character. `/ct preview` previews a random saved entry. Saving clears queued thanks so queued messages don't use obsolete wording.

Put `<buffname>` and `<buffername>` anywhere in each message, including in either order. Click **Save messages** (or press Enter in an entry). The live previews send nothing. For example:

> Much appreciated for <buffname>, my friend <buffername>!

Both labels are optional; use either, both, or plain text such as “Thanks!”. Labels are case-sensitive. Templates are limited to 200 bytes; completed messages over WoW's 255-byte chat limit are skipped without truncating names. Plain text only; line breaks and chat formatting codes are rejected. **Restore defaults** immediately saves the four default messages. Saving or resetting clears queued thanks; message templates save per character. `/ct preview` uses your saved wording.

Settings persist account-wide. Queued messages expire after two minutes and are capped at ten. Existing login/zone buffs, self buffs, NPC/pet buffs, stack changes, and refreshes of existing auras do not trigger thanks. Reapplied buffs can trigger after the cooldown. All new player-cast helpful auras qualify, including short combat buffs; there is no spell allowlist yet.

Buff Thanks does not exclude spells based on your class, spellbook, or ability to cast them. Another player's buff qualifies even if you can cast the same spell yourself. Only buffs actually cast by you are excluded as self buffs; the other timing and identity checks still apply.

### Extended Ignore

Enable or disable **Extended Ignore** independently in the **Tools** list. It defaults to enabled with an empty blacklist. **Ctrl+Shift+left-click** a character's linked name in chat to add that character. This shortcut is inactive when the tool is disabled. Normal chat-link behavior can still occur after adding the name.

Alternatively, choose **Extended Ignore > Settings** from the main menu, enter `Name` or `Name-Realm`, and click **Add to blacklist** or press Enter. A bare name means your current realm; matching ignores letter case and spaces in realm names. Use the full realm name for cross-realm characters. The paged list has a **Remove** button for each character.

Forever multi-part character names are supported, for example `Voljen Mindshaper` or `Voljen Mindshaper-RealmName`. Spaces between character-name parts are preserved, so a first name alone does not match a character with a surname.

The blacklist persists within this Forever ruleset and faction and is kept when the tool is disabled. It hides new incoming character messages from chat frames using Blizzard's message filters: say, yell, character whispers, emotes, guild/officer, party, raid, instance, public channels, and accessible character community messages. It also filters character AFK/DND replies and voice transcription where a matching character sender is supplied. Full character names are matched within this verified ruleset and faction; display-realm labels are not required.

This is a local display filter. It doesn't change Blizzard's ignore list, erase old messages, suppress chat bubbles or messages displayed directly by other addons, or match Battle.net account identities to character names. Client-restricted messages whose sender data cannot be read may bypass addon filters.

**Ignore notification:** blacklisted character whispers receive `[CT Ignore] You're on my ignore list. Your messages are not being read.` by default, at most once per sender per minute. In **Extended Ignore > Settings**, use **Enable auto-ignore reply** at the top to enable or disable notifications immediately. Edit the message below it and click **Save ignore reply** to save the text. Messages remain hidden. Automated CT messages, restricted data, self messages, and GM messages never trigger a notification. DND sends no additional reply or relay for a blacklisted sender. A global cap limits ignore replies to ten per ten seconds. Blizzard-native ignores may prevent whisper events from reaching the addon, in which case it cannot send a notification.

### Do Not Disturb

Open `/ct`, then **Do Not Disturb > Settings**. Enter your auto-response, optionally enable forwarding/referral and enter the other player's full name including their surname, then click **Save DND settings**. Enable the tool using its main-menu checkbox. DND and forwarding default to disabled; general preferences persist account-wide; the forwarding recipient stays within the current ruleset and faction.

- **Relay incoming whispers** sends the other player a copy marked `[CT Forward] From Sender Name: ...`. Long messages split into chat-sized chunks without splitting UTF-8 characters. Chat links and texture markup are converted to plain text.
- **Tell the sender to contact this player instead** appends `Please whisper Player Name.` to your auto-response without relaying the original message.
- **Hide incoming whispers** optionally hides them from chat while DND is enabled. This is off by default; GM messages are never hidden by this tool.

Auto-responses have a `[CT DND]` prefix and are sent at most once per sender per minute. Repeated original whispers can still be relayed. Automated DND/forward messages, self messages, the forwarding recipient, GM messages, and currently blacklisted senders do not trigger replies or relays. Outgoing DND messages share a limit of 20 per ten seconds; blocked or rate-limited sends produce a local notice. A maximum of 230 bytes is allowed for the response, and referrals must fit the full 255-byte message limit.

This tool handles character whispers only. It does not change Blizzard's `/dnd` status, handle Battle.net account messages, or queue messages while offline. Forever's chat restrictions still apply; restricted whisper data is skipped. Disabling DND preserves its configuration.

### Name Alerts

**Suppress popup in combat** is enabled by default. It prevents banners during combat and hides an existing banner when combat begins. Sound and local chat notices still follow their own settings. Disable this checkbox on the Name Alerts page if you want combat popups. The banner also has an X button for manual dismissal and expires after twelve seconds.

Use `/ct` > **Name Alerts > Settings** to select full-name, first-name, or surname matching. The tool starts enabled with sound and an on-screen banner. Public, group, and guild/officer/community chat are monitored by default; character whispers are optional. The tool does not send messages to other players.

Whole-word matching is the default, so `Ann!` matches Ann, but `banner` does not. Enable **Also match inside longer words** for substring matching. Matching uses the client's lowercase function and supports UTF-8 names; non-ASCII case folding depends on the client. Chat-link metadata, texture codes, and color codes are removed before matching.

Each alert plays the chosen sound option, displays a twelve-second banner if enabled, and identifies the channel in both the banner and local chat notice, including numbered public channels such as `2. Trade - English`, and records the sender and message. Alerts share a five-second cooldown. Own messages, Extended Ignore's blocked senders, automated CT responses, restricted messages, and whispers hidden by DND are excluded. Battle.net account messages and NPC/system messages are not monitored. **Test name alert** provides a local preview. All options save immediately, and the main-menu checkbox enables/disables the entire tool.

## Forever limitations

Forever can restrict aura and caster information. The addon skips secret values and unidentified casters; it cannot guarantee a thank-you for every buff. It uses the current `C_UnitAuras` API rather than restricted combat-log access. Casters resolve through the aura's source unit or, when no unit token is available, Forever's per-aura caster GUID lookup. The GUID fallback runs only when the client explicitly reports unrestricted aura access, and it excludes self, pet, and NPC casters. If that lookup errors, further attempts stop for the session; unavailable or restricted identities are skipped. Only timed buffs with a readable application time qualify; permanent or undated buffs are skipped. Automatic whispers remain subject to the client's chat restrictions. /say deliberately requires a click, including inside instances, for consistent behavior.

This version has not been tested inside the Forever client. Validate against your installed beta before relying on it.

Buff Thanks remains silent for the first five seconds after login, reload, or entering the world, while it builds a baseline of existing buffs. Newly synchronized buffs during that interval are also ignored. The addon never enumerates existing auras or calls GetAuraDataByIndex. It only processes incremental UNIT_AURA additions with a readable application time newer than its baseline. Full aura refreshes and recovery from restricted aura data reset the baseline without sending thanks. Late old buffs, permanent buffs, and buffs without a readable application time are skipped. Version 0.6.2 prints its loaded version in chat; /ct status also shows it.

## In-game acceptance checks

1. Run `/ct preview` and `/ct status`; confirm whisper is the default.
2. Have another player apply a new buff. Confirm one whisper includes their name and the actual buff name.
3. Refresh the buff, buff yourself, and reload with existing buffs. Confirm no extra thanks.
4. Remove and reapply the buff within the cooldown, then after it. Confirm only the latter triggers.
5. Select `/ct channel say`, receive a new buff, and click the button. Confirm the thank-you appears in /say. Test right-click dismissal and `/ct off`.
6. Test a cross-realm player and restricted combat contexts; confirm no Lua errors and no guessed caster names.
7. Open Settings > AddOns > CommunicationTools Forever. Disable buff thanks and receive a new buff; confirm no reply. Enable it, select each channel, and confirm the expected delivery. Reopen the panel and reload to check persistence. Confirm selecting one channel deselects the other, and changing settings discards pending /say messages.
8. Edit the message with both labels in either order, check the live preview, save, and receive a new buff in each channel. Confirm the real names replace the labels. Test missing labels, literal percent signs, repeated labels, reload persistence, and Restore default.
9. Add a cooperating player's character through Extended Ignore, then have them send a whisper, say, and party or channel message. Confirm new messages are hidden across chat windows, including a new whisper window. Disable the tool and confirm messages return; re-enable it and remove the name to confirm removal. Test Ctrl+Shift+left-click, duplicate adds, cross-realm names, paging, and reload persistence.
10. Right-click ordinary text or empty chat space; confirm CommunicationTools settings opens at the top. Confirm player-name and item-link menus and chat-tab right-click menus still work. Repeat in a newly opened chat window and a pop-out whisper.
11. Log in and `/reload` while already buffed, wait beyond five seconds, and confirm no thanks for existing buffs. Have another player apply a different buff afterward and confirm one thanks. Test Seal of the Crusader â†’ Judgement â†’ Righteous Fury and inspect BugSack for the actual error trace if its alert plays.
12. Settings and enable DND, then ask a cooperating player to whisper you. Check the custom response and one-minute reply cooldown. Test forwarding with another cooperating player, referral mode, optional hiding, blacklist exclusions, and disabling the tool. Confirm incoming forwarded messages do not bounce between two copies of the addon.

## Automated checks

`tests/test_addon.lua` loads all addon modules under Lua 5.1 with mocked WoW frames and APIs. It checks name matching, invalid input, duplicates, every registered filter, disabled behavior, modifier clicks, saved-list initialization, settings Add/Remove buttons, and thank-you template regressions. Run it with a Lua 5.1 interpreter from the repository root, or use `tests/run-lua.ps1 -LuaDll <path-to-compatible-lua5.1.dll>` in a matching-architecture PowerShell process. These tests do not replace the in-game checks above.

## Extend

`Core.lua` owns saved settings, commands, and delivery. `BuffThanks.lua` registers an independent module in the private addon namespace; `Settings.lua` adds the main tool menu and separate settings pages. Future communication modules can share `FC:Deliver` and add their own configuration. No global namespace is used beyond WoW's saved-variable, slash-command, and named-button registrations.

Tools register their name, description, `IsEnabled` getter and `SetEnabled` callback through `FC:RegisterTool` before the settings module initializes. The main menu builds an independent toggle and Settings button for each registered tool. Tools also provide a `settingsPage` key matching their dedicated page. The install folder is `CommunicationToolsForever`; the legacy saved-variable identifier remains unchanged.

## Acknowledgements

Thanks to **Fenty Od** for help with testing and ideas, **Proba Croisus** and **Nefas Aeternum** for help with testing, and **Garok Shrike** for suggestions.

## Logo

`CommunicationToolsForever/Media/RadioLogo.png` is the full-resolution AI-generated source. `RadioLogo.tga` is the uncompressed 512Ã—256 RGBA game texture, padded to preserve the artwork's proportions and transparency. The built-in image generation tool produced the logo; its prompt is saved in `Media/LogoPrompt.txt`.


## Whisper Conversations (next release)

Open `/ct`, enable **Whisper Conversations**, and choose **Settings**. Choose a tabbed window or a separate window per person. In tabbed mode, **Detach** moves a chat into its own window; **Attach to tabs** returns it. Drag windows to move them and use the bottom-right grip to resize. Enter or **Send** submits a reply. Closing a window keeps its history; **Open conversations** in settings restores access. Incoming messages do not switch tabs while you are typing a reply.

History persists within the current ruleset and faction across reloads/logouts, with 50, 100 (default), 250, or 500 messages per person and up to 40 recent people. The settings page includes a two-click **Clear all saved history** control. Normal chat whispers remain visible. Extended Ignore excludes blocked senders; DND hide suppresses automatic display. Combat suppression (enabled by default) records messages without opening windows. Disabling the tool hides its windows and pauses recording. Character whispers only; Battle.net conversations are not supported.

Buff Thanks settings include **Buffs excluded from thanks**. Enter one exact localized buff name and click **Add buff** or press Enter. Browse with the scrollbar or mouse wheel and use **×** to remove entries. Changes save immediately. Cantation of Manifestation is excluded by default; delete it from the list to allow it again. Whisper windows default to compact sizes with 80% background opacity and remain resizable.

## Filter Chat

Open `/ct`, choose **Filter Chat > Settings**, and enter a word or phrase in **Words to trigger filter**. Click **Add term** or press Enter. Your terms appear below with an **×** button beside each one to delete it. Use the mouse wheel, scrollbar, or arrow buttons to browse longer lists. Adds and deletions save immediately; an empty list allows all messages. The tool card's **Enabled** checkbox pauses filtering while keeping your list.

Matches ignore capitalization and include parts of longer words: `boost` also matches `boosting`. Entries are literal text, so punctuation does not act as a pattern. Select which chats to filter using the channel checkboxes. Trade has its own checkbox; for example, enable Trade and disable Guild and officer to allow the same words in guild chat. Channel selections also save immediately. Incoming messages in selected chats containing any entry are hidden. Matching whispers are excluded from new Whisper Conversations history, Name Alerts, and DND replies or forwarding. Previously saved history stays available. Settings persist account-wide.

## Filter Guild

Open `/ct` and choose **Filter Guild > Settings**. Enter a guild name and click **Add guild** or press Enter. Choose **Exact / Partial** beside it, then click **Scan beside that guild entry** to find its online members. The top Scan button advances the full-list queue. Wait for results and at least five seconds between Scan clicks; continue until the scan reports complete. Browse the scrollable list and use **×** to delete entries; changes save immediately. Messages from identified members of those guilds are hidden across incoming player chat, including new Whisper Conversations messages and Name Alerts. DND replies and forwarding also skip them. Names match exactly by default, ignoring capitalization. Click **Exact / Partial** beside an individual guild entry to choose its matching mode. **Partial** matches literal parts: `Olympus` matches `OLYMPUS IX`, `Olympus II`, and `New Olympus`. This also applies to imported guild rosters. Delete an entry to allow its members again, or pause the tool using its Enabled checkbox.

Membership is learned from players the client exposes, including targets, mouseovers, nameplates and group members, and saved within the current ruleset and faction between sessions without a five-minute expiry. Later observations update the saved guild, including when a character leaves a guild. Until then, the last observed membership is used. **Forget learned guilds** clears this learned data without removing your blacklist or imports. Unknown senders remain visible. WoW does not provide a complete membership roster for arbitrary guilds through this feature.

### Optional Guild Import

Automatic guild detection works without imports. To supplement it, open **Filter Guild > Import guild roster**, enter the full guild name, and paste one full character name per line, including surnames. Copy names from a guild roster website or an external roster tool if you choose; copy character names or supported roster table rows, and use your own region's roster. Click **Import / replace roster** to enable imported rosters and activate filtering for this guild. Open **View guild blacklists** to see its members.

Imported rosters persist within the current ruleset and faction and identify listed senders even when they are not nearby. They are snapshots, not automatic web downloads. Re-import the same guild to replace its old roster as membership changes, or enter its name and click **Remove this guild's import**. Recent in-game guild information overrides imported membership. Up to 1,000 unique character names are accepted per guild. Turning off imported rosters keeps the saved imports and leaves automatic detection active.

## Friends List

Open `/ct` and choose **Friends List > Settings**. Pending requests show their type (WoW-only, BattleTag, or Real ID). **Approve** accepts the selected request and **Decline** rejects it. Approving a Real ID request shares your real name through Battle.net. Existing friends appear below the requests; use Previous/Next to browse either list. **Refresh** reads the current client lists.

**Remove** changes your actual WoW or Battle.net friend list. Click **Confirm remove** on the same friend to complete removal. **Mute** hides incoming player chat and whispers locally while preserving the friendship; **Unmute** allows messages again. CT Name Alerts, new Whisper Conversations history, and DND replies/forwarding also skip muted senders. Battle.net whispers are filtered by account identity, and other player chat is filtered when the client identifies the account or character. This does not change Battle.net blocking, voice chat, or messages in other applications.

Mutes are saved when a stable BattleTag, character GUID, or character name is available. Entries marked **session mute** last for the current login. **Clear all mutes** resets local friend mutes; disabling Friends List pauses them. Requests and removals are sent only when you click their controls.

Ignored players use the same add-box and scrollable list: choose **Extended Ignore**, use **Add player** or Enter, and **×** to delete. The cursor stays in each list input after adding an entry.

### Scan online guild members

Open **Filter Guild**, enter a guild name, and choose Exact or Partial beside it. Click **Scan beside that entry** to search only that guild; further clicks on the same button continue its level ranges. The **Scan** button at the top instead advances the queue across all entries. Each click sends one `/who` search. Wait for the result and at least five seconds before clicking again. An entry set to Partial, such as `Olympus`, searches for that term and checks the actual returned guild names, keeping `Olympus IX` and `Olympus II` as separate guilds. Exact mode saves only exact guild matches. When results are capped, further clicks search smaller level ranges. Offline players and results beyond the client's limits cannot be discovered by a scan.

Found full character names and actual guild names are saved between sessions without requiring imports. Avoid running another `/who` search while waiting for a scan result. A timeout lets you retry the same search; no searches are sent automatically from timers or result events.

### View and edit each guild's member blacklist

Click **View guild blacklists** on Filter Guild. Click a guild in the list to open its saved members. Each guild button shows a member count; scroll the directory to see additional guilds. Use **Back to guild list** to choose another guild. The **×** beside a member allows that person through this guild filter, and that exception remains after rescanning or reloading. **Restore removed names** removes the selected guild's exceptions. Other word/player filters still apply. You can also add a full character name manually to the selected guild.

Deleting a guild entry from **Guild names to filter** clears learned names, imported rosters, and member exceptions that it covered, except where another remaining filter still covers the same guild. For example, removing `Olympus` clears `Olympus II` data but preserves `Olympus IX` if that exact entry remains.

### Import from a roster website

1. Click **Import guild roster** at the top of Filter Guild settings, then copy the website field with Ctrl+C and open it in your browser: https://hyjal.cc/armory/guild .
2. Choose your region. Enter the full guild name and click **Find guild**. Open its roster.
3. Copy full names from the **Character** column, including surnames. Roster rows with tabs or spaces also work: the addon extracts the character name and skips the guild roster title and Character/Name header. Multiword races and Guild master ranks are supported. Do not copy the surrounding webpage. For a multi-page roster, paste each page on new lines into the same draft before importing.
4. Return to the **Import guild roster** page. Enter the exact guild name in **Full guild name**, then paste into **Roster names / table rows**.
5. Click **Import / replace roster** to enable imported rosters and activate this guild filter. Click **View guild blacklists** to see its members. An import replaces that guild's previous roster, so gather all desired pages first. Imports stay optional and need to be refreshed manually when membership changes.

The **×** beside a guild in the guild directory removes that actual guild from filtering and clears its saved member lists. Other guilds matched by a broader partial rule remain filtered. Removed guilds remain exempt from passive sightings. A **Scan** can rediscover removed actual guilds only when they still match a name currently in **Guild names to filter**. Scanning never re-adds deleted filter entries; explicitly add a name again or use **Restore removed guilds** to restore those entries. Individual member exceptions still survive scans. **Restore removed guilds** enables them again; cleared member lists must be learned, scanned, or imported again. Adding the full guild name as a filter also restores that guild.

When the last known guild matched by a partial rule is removed from the guild directory, that partial entry is also removed from **Guild names to filter**. **Restore removed guilds** restores the removed partial entry as well. A partial rule remains while any known matching guild is still listed.

Guild scans keep the standard Who window from opening for their own responses, then restore normal Who behavior. Forever requires a fresh click or key press for each `/who` request; one click cannot run delayed searches for every guild. Each click advances the queued scan after the cooldown. Starting a separate `/who` search pauses the addon scan.

The guild directory also has **Scan beside each actual guild**. It searches only that guild, even when it was found through a partial rule. Both guild pages show a prominent progress panel with searching/ready/complete state, completed and remaining search counts, members found, and a progress bar. Continue clicking the same Scan button after the cooldown when searches remain. The bar reflects the currently known workload; capped results can add narrower searches.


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

## Buff Thanks session trace

Buff Thanks always saves a timestamped trace under ForeverCommunicationsDB.buffThanksTraceV1 in CommunicationToolsForever.lua SavedVariables. A fresh character login clears the previous trace; /reload and zone changes retain it. The latest 500 distinct consecutive decisions are kept, with repeats counted. The trace includes buff/caster names and send decisions, not complete whisper text. /ct bufflog displays the latest twenty entries. /ct diagnosis still shows recent decisions; /ct debug off stops live chat printing without stopping the saved trace. WoW writes SavedVariables on logout or UI reload; reload after reproducing a problem to make the trace available on disk, and avoid a fresh login before it is read. A WoW outgoing echo confirms only the outgoing event, not receipt or reading by another player. No echo after ten seconds is recorded as unconfirmed; there is no automatic retry.

Filter Chat: Keep leading and trailing spaces in new terms preserves spaces exactly when checked. It starts off and affects new entries only; existing terms are never rewritten when toggled. Terms appear in display-only brackets, so [MAGA ] shows a trailing space and [ MAGA ] shows both. Re-add an existing term if you want different spacing, then remove the old entry. Literal spaces are not word boundaries: a leading space will not match the beginning of a message, and a trailing space will not match its end or punctuation. Matching still ignores capitalization.

One-click conversation deletion: click Remove beside a tab or in a detached window to delete that conversation, its saved history and draft immediately. Other conversations stay intact. Close only hides a window and keeps history. Clear saved history still asks for confirmation.

Invite Control: open /ct and choose Invite Control in the header. Reject guild invites and Reject party invites are independent and start off. Each has an optional whisper reply with its own text and Save/Cancel. Reply switches start on, but send nothing until rejection is enabled and a matching invite arrives. Rejection includes friends; disable it to accept invitations normally. Replies are plain text (1-255 bytes), limited to once per player per minute and ten replies per ten seconds; ignored players receive no reply. Settings are shared general preferences within each edition. This handles incoming guild/party invitations, not friend requests, existing memberships or dungeon-ready prompts. Test actual invites in game; if a client blocks the native decline API, its normal invite dialog stays available.

Fortitude combat recovery: after combat, the addon makes bounded targeted queries for known Fortitude/Prayer ranks only if native aura access is unrestricted. Only newly applied buffs from that fight, with readable timing and another player caster, can trigger thanks. Existing cooldowns, exclusions and instance preferences still apply. Recovery never enumerates auras or retries blocked secret queries. The trace records combat start/end and the recovery decision.
