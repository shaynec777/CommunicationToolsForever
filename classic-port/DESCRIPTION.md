**Too much politics in your chat channels? Too many Murloc movie titles? CommunicationTools can filter those out so you'll never have to see them again!**

# CommunicationTools Classic

**This Classic build has had less testing than the Forever version. If anything is broken or behaves unexpectedly, please let me know.**

## New features and changes — 0.10.33 Beta

Chat Management controls message visibility and channel membership. Spam Filter can independently hide guild and crafting ads, including optional guild-name and profession-listing detection. Invite Control can reject guild or party invitations with optional custom replies. Saved Buff Thanks traces, per-character message controls, one-click conversation deletion and updated launcher controls are included.

A configurable communication toolbox for World of Warcraft Classic Era. Open `/ct` or right-click ordinary text or blank space in chat. Enable each tool independently from the main menu and configure it on its own settings page.

## Tools

- **Buff Thanks:** thank another player for a new buff. Choose automatic whispers or click-to-send /say. Configure up to four randomized messages with optional `<buffname>` and `<buffername>` labels, repeat cooldowns, a two-second delay, and buff exclusions. Thanks wait until combat and typing end; instance thanks defaults off. Four messages are saved per character, with race-themed defaults. `/ct bufflog` shows a bounded trace that survives reload and resets on a new character login.
- **Whisper Conversations:** tabbed or separate windows, detachable chats, saved history, unread counts, reply boxes, individual conversation deletion, and saved window positions. New detached windows tile into available space. Configure automatic opening, combat suppression, and history limits.
- **Extended Ignore:** filter character chat and whispers from your blacklist. Ctrl+Shift+click a linked name to add it, or type a name in settings. Optional configurable ignore notifications.
- **Do Not Disturb:** customizable whisper replies, optional forwarding or referral to another player, and optional incoming-whisper hiding.
- **Name Alerts:** notifications when your character name is mentioned in chosen channels, with sound and a dismissible popup showing the channel. Configure name matching and combat popup suppression.

- **Filter Chat:** hide messages containing your keywords or phrases, with separate switches for Trade, Guild, group chat, whispers and other chat types.
- **Filter Guild:** exact or partial matching for each guild entry, click-driven /who scans, saved memberships between sessions, per-guild member lists and individual member exceptions. Optional website roster imports have a dedicated page and activate the imported guild filter.
- **Friends List:** approve or decline available friend requests, remove friends, and locally mute or unmute friends without removing them.

## Guild filtering and imports

Enter a guild name in Filter Guild, press Add guild or Enter, choose Exact or Partial beside that entry, then click its Scan button. The top Scan works through current rules. Each click sends one /who query; wait while buttons are gray, then click again if searches remain. Open Guild blacklists to choose an actual guild and browse saved members. Use x beside a member to allow that character through the guild filter, including after another scan.

For an optional roster, click Import guild roster at the top of Filter Guild settings. Use a roster source for your Classic Era realm and find the correct realm and guild. Optional imports do not require an API or any external setup for ordinary in-game scans. Copy the Character column or roster table rows. Back in the addon, enter the full guild name, paste the roster and click Import / replace roster. This activates the imported guild filter. Click View guild blacklists to see its members. Imports are saved snapshots; repeat the import to refresh a roster.

Scans discover online players returned by /who; saved observations and optional imports supplement that coverage. Memberships persist between sessions. A partial rule such as Olympus matches guild names containing that text. Removing a guild clears its saved member list; other guilds covered by a partial rule remain filtered.

- **Chat Management:** hide/show chat types while staying joined, or join/leave public/custom channels.
- **Spam Filter:** opt-in guild/crafting ad detection and optional guild-name/profession-listing matching, separate from your keyword and guild-member blacklists.
- **Invite Control:** independently reject guild and party invites with optional custom whispered replies.
- **Saved character messages:** search profiles and delete an inactive alt's messages with confirmation. Shared settings and unrelated history are retained.
- **Minimap launcher:** optional visibility, Square/Round artwork, left-drag placement and saved position.

## Install and configure

Extract `CommunicationToolsClassic` into Classic Era's `Interface/AddOns` folder. Restart the game for a new installation, then open `/ct`. Buff Thanks, Whisper Conversations, Extended Ignore, Name Alerts, Filter Chat, Filter Guild, and Friends List start enabled; Do Not Disturb starts disabled.

Designed for **Classic Era 1.15.9**, interface 11509. Addressing uses Name-Realm; thank-you text uses the character name. Character whispers are supported; Battle.net account conversations are not. History and preferences are saved locally, account-wide, separately from CommunicationTools Forever. Public /say thanks use an on-screen send button.

## Credits

Thanks to **Fenty Od** for testing and ideas, **Proba Croisus** and **Nefas Aeternum** for testing, and **Garok Shrike** for suggestions. Created with OpenAI Codex under the author's direction. Original AI-generated radio-and-microphone artwork; menu organization inspired by HunterTools Forever.

MIT licensed. No Blizzard affiliation or endorsement is implied.
