# 0.10.33 — December 15, 2026 (local test build)

- Include Classic or Forever in the minimap launcher tooltip title.
- Keep existing addon folder, TOC and SavedVariables identifiers; no settings migration required.

# 0.10.32 — December 15, 2026 (local test build)

- Pair Classic Era and Forever versions at 0.10.32.
- Classic: saved Buff Thanks trace and outgoing confirmation tracking, preserving realm-qualified identities and combat-log detection.
- Classic: normalize preserved member exceptions and muted-character records using Classic identity rules.
- Forever: version alignment only; gameplay unchanged from 0.10.31.

# 0.10.31 - December 4, 2026

- Recover known Fortitude/Prayer ranks after combat when incremental aura events were missing. Query only those known spell IDs, outside combat and only when the client explicitly reports unrestricted aura access.
- Require a readable helpful aura, another player caster, and an application time newer than the start of the completed fight. Keep cooldown, exclusions, instance policy and duplicate protection.
- Do not enumerate auras, query secret values, or thank old buffs. Disable targeted recovery queries until reload after an API failure. Add combat/recovery decisions to the saved trace.
- This is a targeted Fortitude recovery fix; actual event behavior still needs live validation.

# 0.10.30 - December 4, 2026

- Publish Invite Control and changes since 0.10.25 while retaining the remote suite saved-alt deletion integration.

# 0.10.29 - December 3, 2026

- Add Invite Control to the main header, with independent Reject guild invites and Reject party invites switches, both off by default.
- Provide separate editable 1-255-byte auto-whisper replies, optional per invite type, with Save/Cancel. Enabled rejection applies to all inviters, including friends.
- Limit replies to once per inviter per minute and ten per ten seconds; decline actions do not send group/guild chat or alter existing memberships.
- Use the native decline actions and dismiss the matching invite UI only after an action request succeeds. Missing/blocked actions leave the normal dialog available.

# 0.10.28 - December 2, 2026

- Delete a single whisper conversation with one click on Remove beside its tab, without a confirmation dialog.
- Add the same Remove action to detached conversation windows. Remove deletes only that conversation's history and draft; Close retains history.
- Keep confirmation for clearing all saved conversations, along with existing scope, combat and unrelated-data behavior.

# 0.10.27 - December 2, 2026

- Add Filter Chat > Keep leading and trailing spaces in new terms, off by default. Preserve the exact spaces when enabled, including after reload.
- Show terms inside display-only brackets so leading/trailing spaces are visible. Keep existing entries unchanged when switching the option, and remove entries by their exact saved text.
- Reject whitespace-only entries and retain literal case-insensitive matching and existing chat scopes.

# 0.10.26 - November 30, 2026

- Save a bounded 500-entry Buff Thanks decision trace in buffThanksTraceV1, with timestamps and repeat counts. Clear the trace on fresh character login; retain it across UI reload and zone/instance transitions.
- Track WoW outgoing-whisper confirmations, matching recipient and message; report a missing echo after ten seconds without automatically retrying.
- Add /ct bufflog to show the latest twenty saved trace entries. WoW writes SavedVariables at logout or reload; the addon does not write arbitrary standalone files.
- Keep tracing quiet during normal use and preserve existing settings, histories and character records. Outgoing confirmation is not proof of recipient receipt or reading; the cause of the reported missing live whisper remains unproven.

# 0.10.25 - November 30, 2026

- Fix inline dropdown selection inside scrolling settings pages by hosting the anchored popup outside the scroll child, retaining parent-close, outside-click and Escape dismissal.
- Add opt-in broad guild-ad matching for any message containing a <Guild Name> tag.
- Add opt-in broad crafting-ad matching for profession links and bracketed profession listings such as [Enchanting] or [Alchemy: Transmute: Arcanite]. Ordinary item links and unbracketed profession mentions do not match this rule.
- Broad rules require their ad category to be enabled and follow the same selected chat scopes. Existing phrases, switches and settings are preserved.

# 0.10.24 - November 30, 2026

- Align minimap launcher placement with the installed LibDBIcon reference: per-axis raw minimap half-size plus radius 5 by default, or an available public LibDBIcon radius.
- Match round, square and all mixed-shape quadrant curves, including the reference corner inset and center anchors. Launcher artwork remains independent.
- Use the reference raw cursor angle after effective-scale conversion during drag; retain saved angles, frameless branding, visibility and shape preferences.

# 0.10.23 - November 30, 2026

- Add Chat Management beside the main menu's minimap settings, with searchable chat-type and channel visibility switches.
- Keep channel membership independent: join or leave public/custom channels directly, and remember channel names per character and ruleset/faction so they remain available to rejoin.
- Add a Spam Filter page with independent opt-in Guild ads and Crafting ads switches, editable phrase lists, and chat-scope choices (public channels by default).
- Preserve existing chat-tab settings, keyword/guild filters, whisper histories, and SavedVariables. Spam filtering also follows the existing whisper-popup and name-alert exclusion path.
- Keep menus independent when multiple inline dropdowns are present.

# 0.10.22 - November 30, 2026

- Match CraftingTools' compact frameless minimap launcher: 30x30 hit footprint, 20x20 branded icon, no decorative border, ring or background in either shape.
- Keep Square as default and Round as an icon/highlight crop where masks are supported. Preserve visibility and saved ring positions.
- Explicitly enable mouse input/movement and ordinary left-button dragging. Track cursor movement from mouse-down as a fallback, save final position on release, and suppress opening after drag.
- Standardize Show minimap button followed by Minimap button shape with a 24px dark inline dropdown, anchored Square/Round radio menu, gold hover, selection-to-close and outside/Escape dismissal. No separate modal or cycling button.
- Retain combat guards, scale-aware positioning and normal click-to-open behavior.

# 0.10.21 - November 30, 2026

- Add a branded minimap launcher to both editions, opening the normal CommunicationTools main menu.
- Add persistent Show minimap button and Square/Round radio settings on the main header's Minimap button page. Square is the default; new launchers start hidden.
- Save ring position while dragging, preserve existing visibility/position fields, and keep launcher artwork independent of minimap shape.
- Use square artwork/hit bounds or round artwork with masking when available and corner-click rejection. Pause click/drag during combat; no new dependency.

# 0.10.20 - November 29, 2026

- Align both editions with the shared native WoW UI: dark panels, gold headings, secondary versions, header Back navigation, 24-pixel native actions and consistent tooltips/selection states.
- Use radio controls for mutually exclusive channel, matching, DND, conversation mode and history-limit choices; add Save/Cancel to staged message, DND and ignore-reply edits.
- Add literal Search to saved-character, friend, guild, conversation and reusable entry lists. Searching does not change saved data.
- Replace second-click destructive actions with named Cancel/confirm dialogs for saved-alts, friends, conversations, bulk clears and roster replacements/removals. Keep the current-alt, scope and stale-record safeguards.
- Retain chat access, race presets, drag/resize, scanning, secure/combat behavior and existing data boundaries. Add a visible Clear action for pending thanks while keeping its existing right-click shortcut.

# 0.10.19 - November 29, 2026

- Add Buff Thanks > Saved characters to browse per-character message profiles in the current scope and delete inactive profiles with a second confirmation click.
- Keep current-character data, other scopes, shared preferences, whisper histories and guild records intact. A future login creates a fresh message profile for a removed character.
- Record the active character name for easier identification; older profiles show a GUID until that toon next logs in.

# 0.10.18 - November 25, 2026

- Add four race-themed Buff Thanks messages for 27 recognized races, including Night Elf and High Order Skyborne. New profiles choose their race automatically; Restore defaults reloads that race set. Existing customized messages remain intact.
- Save Buff Thanks messages per character. Other general preferences stay shared; original account messages remain preserved.
- Separate Forever whisper histories, player-name lists, forwarding targets and guild membership records by verified ruleset and faction, including RP-PvP, while preserving shared settings, filter words and guild rules.
- Add Renew and Regrowth to healing exclusions and repair migrated exclusion lists without removing custom entries.
- Fix Forever whisper-name handling when display-realm APIs are unavailable. Preserve Classic's realm-qualified name handling.
- Add /ct whisperdiagnosis for session-only popup decisions without message text or sender names. /ct, /fc and /forevercomms open CommunicationTools.

# 0.10.17 - November 24, 2026

- Save Buff Thanks message templates per character using the public player GUID, retaining the Forever ruleset/faction boundary.
- Initialize each character from the preserved shared messages once; later edits affect only that character. Other preferences remain shared.
- Wait for a verified character identity before initialization and preserve safe world-entry buff handling in both editions.

# 0.10.16 - November 24, 2026

- Repair the Forever migration case where healing-exclusion completion flags were copied without their exclusion list, allowing Renew/Regrowth thanks again.
- Restore missing healing exclusions from preserved profiles once, retain custom exclusions, and respect later manual removals.
- Keep exclusion lists and completion flags together in future migrations. Classic remains behaviorally unchanged with the synchronized version.

# 0.10.15 - November 23, 2026

- Restore /ct at user request; CraftingTools will change its shortcut separately. /fc and /forevercomms remain available.
- Fix Forever whisper popups rejecting valid sender names when display-realm APIs return no value. Player-name matching now uses full names within the verified ruleset/faction context.
- Preserve scoped ignored names, friend mutes, guild imports and member exceptions by normalizing legacy realm suffixes during initialization.
- Classic retains realm-qualified name matching; both editions use version 0.10.15.

# 0.10.14 - November 23, 2026

- Use /comms to open CommunicationTools and /comms whisperdiagnosis for whisper popup diagnostics. Keep /fc and /forevercomms aliases.
- Stop claiming /ct, which CraftingTools also uses, and update the setup guides.

# 0.10.13 - November 23, 2026

- Add /ct whisperdiagnosis to report the last incoming-whisper decision and popup preferences without including message text or sender names.
- Diagnostic state is session-only; whisper filtering and popup preferences are unchanged.

# 0.10.12 - November 21, 2026

- Restore shared general settings, filter words and guild-name rules while preserving existing account preferences.
- Scope whisper histories, player-name lists, forwarding recipients and guild membership records by verified Forever ruleset and faction.
- Retain known 0.10.11 context records and preserve unassigned older records without guessing their context.

# 0.10.11 - November 21, 2026

- Forever settings, whisper histories and guild/member lists now use separate profiles for each verified ruleset and faction, including RP-PvP.
- Existing unassigned account data remains preserved; new profiles start with defaults rather than guessing its original context.
- Wait for native identity APIs when needed and retain safe buff startup behavior.
- Includes the Renew and Regrowth healing exclusions from 0.10.10.

# 0.10.10 - November 20, 2026

- Add Renew and Regrowth to Buff Thanks healing exclusions. Existing saved settings receive these entries once without losing custom exclusions.
- Correct the missing Renew exclusion reported in game; ordinary buffs remain eligible for thanks.

Classic and Forever passed Lua 5.1 regression tests and package checks, including existing-settings migration and suppression of these healing effects.

# 0.10.9 beta - November 18, 2026

- Hold up to ten distinct buff thank-you messages during combat, then release whispers half a second apart after combat and typing finish.
- Keep public /say thanks click-to-send after combat. Clear pending thanks when disabled, cleared, the reply channel changes, or the player leaves the world.
- Add **Thank players in instances**, off by default. Enable it on the Buff Thanks page to allow thanks in dungeons, raids and other instances.
- Recheck the instance setting before delayed delivery; changing the option clears pending thanks.
- Keep Classic and Forever on version 0.10.9.

Both editions passed Lua 5.1 regression and package checks. Tests cover long fights, duplicate suppression, queue limits, paced draining, re-entering combat, typing, cancellation, public clicks and instance opt-in/out. Live confirmation of combat buffering and the new instance option remains pending.

# 0.10.8 beta - November 17, 2026

- Exclude Rejuvenation and Healing from Buff Thanks by default, including existing saved settings.
- Apply the new exclusions once; later manual changes to the exclusion list are preserved across reloads.
- Keep Classic and Forever version numbers synchronized.

Both editions passed Lua 5.1 regression tests, including checks that these effects do not schedule thank-you messages while ordinary buffs remain eligible. Package checks verify version metadata, TOC references, ZIP integrity and source/archive equality.

# 0.10.7 beta - November 15, 2026

- Roster page imports now activate the guild filter and imported rosters, with a direct View guild blacklists button.

- Move roster importing to a dedicated page with a visible Import guild roster button atop Filter Guild, keeping the form above website instructions.

- Accept copied roster tables whose columns arrive as spaces or nonbreaking spaces, including multiword races and Guild master ranks; verified against the 16-name Grumpy Gamers sample.

- Parse copied guild roster titles, column headers and table rows into member names; support quoted roster blocks with line-ending backslashes.

- Match HunterTools window styling with rounded tooltip borders, inset backgrounds and 80% background opacity across settings, whisper windows and Name Alerts.

- Gray out all guild Scan buttons while waiting for results, during cooldown, in combat, or when scanning is unavailable; automatically re-enable them when ready.

- Fix Scan resurrecting unrelated deleted guild rules; scan only current entries and require explicit restore/re-add for deleted rules.

- Add exact-guild Scan buttons to the guild directory and prominent progress panels on both guild pages, with state, search counts and found-member counts.

- Add a Scan button beside each guild rule to search that guild independently, with guild-entry instructions updated to explain the workflow.

- Keep guild scans from opening Blizzard's Who window, restoring normal result handling after completion, timeout or cancellation; explain the per-request click requirement.

- Search every guild once before subdividing capped results, preventing large first-guild scans from delaying later entries; show the next guild in scan status.

- Let an explicit guild Scan restore and rediscover removed guilds, including emptied partial families, while preserving individual member exceptions.

- Explain the Scan step beside the guild-name entry box.

- Remove a partial guild filter when its last known matching guild is deleted from the directory; repair previously emptied families on reload and preserve restore behavior.

- Guild scanning, guild-message filtering, and partial guild-name rules reported working in-game by the user on November 15, 2026. Cross-session persistence and scan edge cases remain unconfirmed.

- Compact the main toolbox into two columns of four cards so all eight tools and credits fit without scrolling.

- Add delete buttons beside guilds in the member directory, with persistent exact-guild exemptions for partial rules and a restore control.

- Thank Nefas Aeternum for help with testing.

- Move Scan, its progress message, and View guild blacklists to the top of Filter Guild.

- Replace previous/next guild navigation with a clickable guild directory showing member counts and opening individual blacklists.

- Word filtering confirmed working in-game by the user on November 15, 2026.

- Make Exact / Partial guild-name matching independent for each blacklist entry, with existing global preferences migrated per entry.

- Add click-driven /who guild scans with a cooldown, capped-result level splitting, and saved name-based membership.
- Add per-guild member blacklists with persistent member exceptions and cleanup when a guild rule is removed.
- Add a copyable roster website link, step-by-step import guidance, and support for tab-separated roster rows.

- Persist learned guild memberships between sessions, refresh them on later sightings, and add a Forget learned guilds control.

- Standardize guild, ignored-player and excluded-buff editors with Add/Enter, persistent input focus, scrollbars, and individual delete buttons.
- Add optional case-insensitive partial guild-name matching, including imported rosters, for names such as Olympus and OLYMPUS IX.

- Add a visible draggable scrollbar, arrow controls and mouse-wheel scrolling to the Filter Chat term list.

- Keep focus in the Filter Chat input after adding a term so repeated typing and Enter works.

- Replace the Filter Chat text editor with a Words to trigger filter input, Add term button, paged term list, and individual delete buttons; changes save immediately.

- Add Friends List with pending request approval/decline, confirmed removal, and local friend mutes.
- Fix multiline filter editors with bordered scrollable viewports and compact chat-channel options.

- Fix startup and /ct settings access by removing the unsupported UNIT_GUILD_UPDATE event registration.

- Add Filter Chat with an account-wide keyword/phrase blacklist, case-insensitive matching, and channel selections including separate Trade and guild controls.
- Add Filter Guild with an exact-name guild blacklist and filtering for members identified from available players or recent sightings.
- Add optional guild roster imports, off by default, with paste instructions, replacement/removal controls, and recent in-game membership taking priority.

- Defer automatic buff-thank whispers while a chat or conversation reply editor has focus; cancel stale queued requests when the queue is cleared.
- Include the separate Classic Era source and laptop installation instructions in Git.

# Changelog

## 0.10.4 — 2026-10-21

- Fix detached chat layering, tile new windows, make detached backgrounds opaque, and thank Garok Shrike for suggestions. Includes optional thank-you labels from 0.10.3.

## 0.10.3 — 2026-10-21

- Allow thank-you templates with either label, both labels, or neither. Clarify settings-page guidance. Confirmed working in-game.

## 0.10.2 — 2026-10-21

- Save main and detached conversation positions; stagger new windows; add per-conversation deletion and fix settings/chat overlap.

- Add editable exact-name buff exclusions, with Cantation of Manifestation excluded by default.
- Make whisper windows smaller and their backgrounds translucent (55% opacity).

- Add Whisper Conversations with tabbed or separate windows, detachable/reattachable chats, reply boxes, unread counts, saved history, retention controls, and a dedicated settings page.

- Wait two seconds before delivering buff thanks. Pending thanks are cancelled when the tool is disabled or the player leaves the world.

## 0.10.1 — 2026-10-20

Initial public beta. Includes Buff Thanks with four randomized templates, Extended Ignore and notifications, Do Not Disturb with forwarding/referral, Name Alerts with channel labels and combat popup suppression, separate tool pages, and credits for Fenty Od and Proba Croisus.

Includes the development fixes for Forever surnames, whisper recipients, existing-buff suppression, restricted aura access, and same-class buffs. See RELEASE-NOTES.md for validation and limitations.
