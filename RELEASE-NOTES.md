# CommunicationTools Forever 0.10.31

- Recover known Fortitude/Prayer ranks after combat when incremental aura events were missing. Query only those known spell IDs, outside combat and only when the client explicitly reports unrestricted aura access.
- Require a readable helpful aura, another player caster, and an application time newer than the start of the completed fight. Keep cooldown, exclusions, instance policy and duplicate protection.
- Do not enumerate auras, query secret values, or thank old buffs. Disable targeted recovery queries until reload after an API failure. Add combat/recovery decisions to the saved trace.
- This is a targeted Fortitude recovery fix; actual event behavior still needs live validation.

Stable Forever release. Automated regression and package checks passed; live Fortitude recovery validation remains pending. Classic is not part of this publication.
