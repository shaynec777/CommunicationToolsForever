local FC=...
local root,db,key,trace,reset=FC.buffMessagesRoot,FC.db,FC.buffMessagesCharacterKey,FC.buffThanksTrace,FC.buffThanksTraceLoginReset
local privateRoot={keep={settings=true}}
FC.buffMessagesRoot=privateRoot;FC.buffMessagesCharacterKey="scope\nPlayer-Trace";FC.buffThanksTraceLoginReset=nil
local first=FC:StartBuffThanksTrace(true)
FC:BuffThanksNote("Test buff queued")
FC:BuffThanksNote("Test buff queued")
assert(#first.entries==1 and first.entries[1].count==2)
local previous=#first.entries
FC:BuffThanksNote({})
assert(#first.entries==previous,"Never save a restricted/non-text diagnostic value")
-- Reload restores the prior trace, while a fresh login discards only the trace.
FC.buffThanksTrace=nil;FC.buffThanksTraceLoginReset=nil
assert(FC:StartBuffThanksTrace(false)==first and #first.entries==1)
FC:StartBuffThanksTrace(true)
assert(privateRoot.buffThanksTraceV1~=first and #privateRoot.buffThanksTraceV1.entries==0 and privateRoot.keep.settings)
local second=privateRoot.buffThanksTraceV1
FC:BuffThanksNote("After login")
assert(FC:StartBuffThanksTrace(true)==second and #second.entries==1,"Duplicate world entry never clears current login trace twice")
for i=1,510 do FC:BuffThanksNote("Trace decision "..i) end
assert(#second.entries==500 and second.entries[1].message=="Trace decision 11" and second.entries[500].message=="Trace decision 510")
FC.buffMessagesCharacterKey="otherScope\nPlayer-Other"
assert(FC:StartBuffThanksTrace(false)~=second and #privateRoot.buffThanksTraceV1.entries==0,"Never carry another character's trace into this login")
FC.buffMessagesRoot,FC.db,FC.buffMessagesCharacterKey,FC.buffThanksTrace,FC.buffThanksTraceLoginReset=root,db,key,trace,reset
print("PASS: Persisted Buff Thanks trace, fresh-login-only clearing, reload retention, repeated-entry guard, owner isolation, bounded deduplication and unrelated-data preservation")
