# CommunicationTools Forever 0.10.29

- Add Invite Control: independently reject incoming guild and party invitations, both off by default.
- Give each invite type an optional custom 1-255-byte whisper reply with Save/Cancel; rate-limit replies to once per player per minute and ten per ten seconds.
- Add one-click Remove for individual tabbed and detached conversations; keep confirmation for clearing all history.
- Add optional leading/trailing-space preservation for new Filter Chat terms, with visible bracket boundaries and unchanged existing entries.
- Save a bounded Buff Thanks trace that clears on character login and survives UI reload, plus outgoing-whisper confirmation tracking and /ct bufflog.

Validation: Forever regression, legacy-data retention, invite/reply API mocks, filter spacing, conversation deletion and trace tests passed. Actual invite handling and the cause of the previously reported missing Buff Thanks whisper still require in-game confirmation.

Stable Forever release. Classic is not part of this publication.
