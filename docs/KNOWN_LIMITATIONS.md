# Known Limitations

Status: `CURRENT`

This is the sole current list of evidence and architecture blockers. Green
offline tests do not remove these limitations. Keep entries current and short;
dated debugging logs belong in the archive. The September 2026
training-library expansion log was moved verbatim to
[the training-library archive](archive/training-library/KNOWN_LIMITATIONS_LOG_2026-09.md)
on 2026-10-09.

## Blocker Summary

| Limitation | Current state | Consequence |
| --- | --- | --- |
| Production authority | `Legacy` | No Runtime consumer may claim M5 or `MoveResolver` production authority. |
| M5 | Shadow only | Candidate results are diagnostic and `production_result` remains Legacy. |
| Frozen V2 | Unchanged | The `xt.combo_trial/2.0.0` schema and existing field meanings cannot be changed. |
| Human review | 179 stable-Move batches remain | No batch is approved automatically; ambiguous identities remain provisional. |
| Real-game smoke | Required; blocked pending a reviewed shadow harness; not complete | Current Main does not wire live MoveResolver shadow capture. Offline tests cannot prove REFramework callback order, live game observations, input injection, or visible playback. |
| Legacy OFF | Blocked | Legacy exception loading and compatibility behavior remain required. |
| Sealed oracle | 633 cases, independence `LOW` | It proves historical snapshot integrity, not independent Runtime truth. Runtime consumers execute `0 / 633` oracle cases. |
| Real-game golden | Unavailable | There is no current high-independence golden captured from live game truth. |
| Current corpus | 965 frozen current-build files | Strong serialization and offline-consumer evidence, but not a live-game end-to-end proof. |
| Historical corpus | Latest accessible storage has 2,510 exact-unique cases | Contains mixed-build data; October 13 audit has 76 display failures (66 unresolved command cases and 10 incomplete character cases). Roundtrip and detection checks pass; the compatibility gate is not closed. |
| Frozen archive | Loose source passes; archive unavailable | Current local status is `LOOSE_SOURCE_PASS_ARCHIVE_UNAVAILABLE`; no archive PASS may be claimed. |
| External tester storage | Retention not fully adjudicated | Historical packages under local `release/tester_packages` are not current source and must not be redistributed without provenance review. |
| Training library capacity | Native eight recording slots; the 80-slot expansion is retired (tag `training-library-v1.1.18-native8`) | More than eight concurrently enabled recordings is unavailable. Banks or files with more than eight recordings stay read-only until restored to native eight. |

## Ranked-match Performance

A user reports stuttering with the latest MOD and normal performance after
uninstalling. The cause is not reproduced or isolated. The 1.2.0 packaged
REFramework binary matches the local build reporting commit
`0a07faae46a6fc1c51cd1699a0cf99a3f9c2679f`; that source skips Lua frame,
method-hook and application-entry bodies online. Do not attribute whole-match
stutter to Lua polling from a standalone simulation alone. Native hook wrappers,
the base renderer and plugin callbacks still require controlled real-game A/B
measurement. Supplemental online-denial, input-hook and KO/result guards have
offline regressions; they are not a verified fix for the tester report.
See the [scoped audit](research/ONLINE_PERFORMANCE_AUDIT_2026-10-18.md).

## Training Library (Native Eight Slots)

Runtime scope: the startup entry uses the read-only `NativeEightRuntime`. It
does not mount an expanded recording bank, rebuild native record/play rows,
expand the reversal picker, or offer page reload. The independent Wood Library
tab keeps configuration selection, save, save-as, import, clear, note editing
and information. Only the game's native eight recording slots can be read or
changed. Files containing more than eight recordings stay visible in the
catalog but cannot be imported or overwritten by an eight-slot save. Entering
training never imports a configuration: native recordings, reversals and
training settings persist in the game's own data, and an import on entry could
only overwrite unsaved changes. Slot descriptions, which the game does not
store, are kept per P2 fighter for the Lua session and read from the
remembered configuration only the first time a fighter appears.

Live evidence (user, October 9, 2026): on the deployed `e8d0338` runtime a
cold start showed the tab and the "number - description" names on the record
and play lists, no import ticker on entry, a silent per-fighter configuration
switch on P2 change, no import after matchmaking or match return, and list
names updating after a rename. Earlier the same day the user confirmed a new
configuration, save/save-as/rename, a ranked match with return to training,
and the matchmaking hold. This is one live session, not a long-run stability
certification. Not yet confirmed live: legacy restore, 1P switching, and the
reversal picker/overview names.

Matchmaking hold: while searching for a match from training,
`BattleRule.GameMode` switches between 14 and 0 for about a second per attempt
while FlowMap stays 3. The gate treats this as an `online` hold (queue paused,
session kept) instead of leaving training. List reads check `get_Count` first,
because reading an empty `FighterDataList` during scene load previously raised
two engine ArgumentOutOfRangeException per frame.

Crash root cause and ownership rule (October 8): the 00:47 REFramework dump and
log show a freshly created playback menu row dying (refs 2 to 0) while the next
row was created, then an access violation in the engine's UpdateVM cycle
collector on a destroyed object, the same site as the September 15-16 expansion
crashes. REFramework Lua references are keyed by address and deduplicated, so
Lua cannot reliably own objects that game structures reference. Every injected
object therefore receives one permanent engine reference through
`NativeOwnership` and is never released from Lua; `create_*_global` is not
used; one root page is reused per Lua state; hook strings are cached permanent
strings; recording inputs are read and written in raw memory instead of boxing
one object per frame. Reintroducing per-session native allocation or Lua-side
release reopens this crash class.

Legacy 80-slot banks: an October 8 live read found Mai's bank still at 80 slots
from the old build. For such a fighter the tab stays visible, but the catalog is
read-only (save, import, clear and rename disabled) until the bank is eight
slots. A double-confirmed restore keeps slots 1-8, drops the rest, and clears
recording reversals pointing past slot 8. It never runs automatically and has
not been exercised live (Mai was already eight slots by October 9).

Configuration queue: closed-menu jobs wait for 30 update callbacks after a new
session, for SaveManager idle and for the training manager's save request to
clear, and refuse to run during native Release. This prevents confirmed
control-flow overlaps; the October 5 tester crash that prompted it still has no
crash report. Native Release and configuration snapshot reads remain outside
Lua exception handling for process-level access violations.

Script reset: reloading scripts inside training is not certified for the
native-eight runtime. Deploy updated files with the game closed and cold start.

Remaining WTT audit gaps: DYNAMIC dispatch still relies on owned object identity
instead of delegate ownership; stable menu GUID reuse, existing native object
lifetimes and dialog closing are not certified against the upstream contracts.
Data row creation is not GUI control creation. The upstream OptionManager dialog
recipe and C++ /EHa rule must not be blindly applied to Lua UITextInputDialog.
Absence of a Lua frame in a collector crash is not proof of plugin innocence.

Expansion beyond eight slots is deferred (user decision, October 9, 2026). Any
revival must meet the user's earlier functional floor: more than eight
recordings concurrently enabled, individual weights, and full enabled-pool
access for random playback and all three reversal triggers, without manual
rotation; swapping eight recordings at a time is not equivalent. Engine
constraints found during the September research: `FighterData.Init` allocates
eight slots, the `UpdateReversalCheck` candidate loop is fixed at ten entries,
`ChangeRecordSlot` does not range-check, the native save persisted an 80-slot
bank, an earlier save substitution relabeled a fighter's bank, and ownership
across the asynchronous save completion is unproven. Research notes live in the
ignored local `exam/native-training-library/` directory.

## Combo Trials Recording

ComboTrials recording remains available in training. In CFN replay, the legacy
recording entry, its hotkeys and remote recording commands are disabled
(`ComboTrials/RecordingPolicy.lua`), and the replay bottom recording bar is
hidden. Existing training/demo playback and training-library recordings are
unchanged. Recording in the new replay-analysis UI is planned, not yet
implemented. The training/replay recording scope has a focused regression, but
real-game acceptance is still required.

## AC+BCM Single Truth (branch `feature/acbcm-single-truth`, 2026-10-09)

Detection rules, display and the data guard now derive from AC+BCM where the
dumps allow it; the rest is blocked on evidence, not on code:

- **Current generated data uses the 2026-10-13 v2 export.** All 32 fighters
  (including Arjun, fighter 34) have paired AC/BCM exports with both v2 markers,
  no truncation and passing hard gates. The originals and SHA-256 manifests
  are backed up under ignored `release/tester_packages/acbcm-2026-10-13_*/`;
  current official snapshots are backed up in its `official/` subdirectory.
  Runtime tables are regenerated from these sources, not manually patched.
  Real-game acceptance remains required. Every earlier 2026-08-03 dump lost
  the dictionary keys at or above `Count` (7–39 trigger groups per fighter) and
  every key's frame window. A rehearsal with exporter v2 on 2026-10-10 (Ryu,
  Luke, Kimberly, Lily, Jamie, Ingrid in `acbcm/2026-10-09`, local only) shows:
  complete trigger groups; frame windows from the
  `via.fighter.ActionKey.get_StartFrame/get_EndFrame` getters (the base has no
  TDB fields); BCM fingerprints and regenerated tables identical to production
  (the game data has not changed since 08-03); and recovered base fields such as
  `DynamicTriggerKey` (a BranchKey subclass the generator does not read).
- **Follow-up rules are not trigger-group relations.** On the rehearsal data the
  AC TriggerKey → BCM trigger group chain explains 19 of 34 hand-written
  `optional_parent_ids`/follow-up pairs (Jamie 9/10, Luke 6/14, Kimberly 4/10),
  direct BranchKeys 2 more. The rest name a different parent than the Actions
  that enable the child's group (Luke 667 is enabled by 665/666/668, its rule
  names 606): `optional_parent_ids` is a matching tolerance for Actions observed
  before a follow-up, not the enabling relation, so it cannot be replaced
  wholesale.
- **Hold thresholds are window boundaries with per-fighter conventions.** With
  the full v2 export (31 fighters, 2026-10-10) 77 of the 82 `is_holdable`
  entries have classic Type 20 windows. Five boundary formulas together
  reproduce 47 entries exactly and 15 within one frame, but no single formula
  fits: which outcomes count as Instant / Partial / Maxed is a per-move choice
  (Ryu and Dhalsim use "second window start − 1", Ed "first window start",
  Ingrid and JP "window end − 1"), and 20 entries match none (Lily 900/907/912
  thresholds exceed the Action's 48 frames, C. Viper 982/993, Cammy 904/947).
  Each Type 20 window also names the frame the target Action starts at
  (`ActionFrame`), so the engine's hold outcome is the pair (target Action,
  entry frame); judging that pair instead of counted frames would replace the
  thresholds, but needs a runtime change and a live capture. Until then the
  curated values stay.
- **Most remaining curated rules correct the runtime's step decision.** The
  exception derivation audit (`exception_derivation_audit.js`, 2026-10-10) maps
  all 310 curated entries to AC+BCM structure. Seven command-table ownership
  rules derive 53 of the 94 `force` entries; since 2026-10-10 they generate 51
  of them (curated 290→239). A live transition capture (2026-10-10) released
  Yasmine 717, Akuma 1004 and Alex 716; still withheld: Jamie 1011/1015 (force
  confirmed, kept curated for their hold rule), Zangief 1211 (forcing only the
  neutral SA2 state would be asymmetric), Ingrid 1479-1481 (taunt stance) and
  Ingrid 975/976/980 (214+LP held: the engine does not count 975 as a step and
  969 already absorbs it, so forcing would only add a duplicate step). The
  capture also showed that `Branch.BranchType` is a bit set rather than the
  BranchKey Type (a back throw reads 0, Alex 716 reads bit 63) and that a throw
  switching to its back-throw variant on frame 0 is never sampled as 715; the
  mapping needs larger captures. The structural rules for `absorb_ids`,
  `ignore_prev`, transient precursors and follow-up tolerance reproduce the
  curated entries but would add hundreds to thousands more: those rules only
  apply where the runtime would otherwise count an Action as a player step,
  which it decides from engine values at each Action change
  (`mParam.state_flags`, `KeyInput.Action`, `Branch.BranchType`). Deriving them
  needs a live capture (`SF6CC_Transition_Probe.lua` + `transition_report.js`)
  that links each AC entry mechanism to those values.
- **Full v2 export rehearsal (2026-10-10).** All 31 fighters were exported with
  the v2 exporter (no truncation; the six fighters exported before are
  byte-identical). Generating every table from it reproduces the shipped
  tables for 30 fighters (only the generation date and source hashes differ).
  Zangief has one more BCM trigger than the August dump (an assist-only route
  of Action 903, slot 116), so its fingerprint changed 74→75 and the table was
  redeployed. Of the 322 curated rule items, 180 correct the runtime's step
  decision (absorb 65, force 43, ignore 25, alias 15, transient precursor 15,
  ignore_prev 14, other 3), 82 are hold thresholds and 60 follow-up
  tolerances; 29 of the 60 tolerances are trigger-group parents, 25 are the
  plain normal of the follow-up's own button (Luke HP 606 before 6+HP > HP
  667), which only a live capture can explain.
- **Generator gaps.** 34 overridden Actions have no BCM trigger and are absent
  from the generated tables (hold/phase/follow-up targets); about 13 would be
  covered by inheriting the source command, but counterexamples of the same
  branch type exist (Marisa 672/687, Mai 604, Guile 922), so they stay curated.
  Five overrides fix decode differences (Blanka 926/931 support-profile
  alternative buttons, C. Viper 1037, Cammy 979, Mai 907).
- **Runtime BCM fallback** shows only classic notation, and only while a fighter
  has no usable table; follow-up splitting, phase suppression and modern
  commands need the generated table.
- **The BCM data guard is not a full semantic digest.** Its current fingerprint
  hashes the multiset of trigger Action IDs only. Changed command conditions or
  AC branches may keep that fingerprint (as Dhalsim and Terry do in 10.13).
  A match is not proof that all game data is unchanged; explicit versioned
  export, generation and comparison remain necessary.
- **Not live-verified:** the data guard and recording fingerprint warnings, the
  BCM fallback display, fallback-key combo migration, the `_charge_policy`
  move and the 10 fighters whose air normals gained landing phases (AKI, Alex,
  C. Viper, Ingrid, Ken, Lily, Luke, Manon, Ryu, Yasmine).
- **10.13 update validation:** the structural comparison against the complete
  10.09 export detects changes in ChunLi, Dhalsim and Terry, plus new Arjun.
  No existing Action IDs are removed and no curated reference is marked
  impacted by that comparison. Its signatures are limited to frame/branch
  types/trigger groups, not a proof of all gameplay conditions or move identity.
  Do not apply its Dhalsim 1051→1052 suggestion automatically: both IDs still
  exist. Arjun has 15 novel branch/trigger shapes; their runtime behavior and
  REFramework compatibility need game smoke.
- **Legacy Combo migration remains required.** The frozen 965-case August
  corpus roundtrips unchanged, but 18 display cases (Blanka and EHonda) rely
  on `action_compatibility` maps scoped to 2026-08-03. Those maps correctly
  do not load for 2026-10-13. Do not extend their target version or alter the
  sealed fixtures to pass the gate; migrate user Combo copies offline with
  current-build evidence before release. A generated-table check alone does
  not close this compatibility gate.
- `MoveResolver`/`CurrentMoveGraph` remain unwired (see Blocker Summary).

## Dummy Guard Persistence

Dummy guard persistence has focused offline coverage but still requires a
real-game smoke. New training-library saves include the five verified native
guard fields; older v2 files intentionally leave the current guard state alone.
The shared training-mode guard override now restores the captured full state
when a mode closes, training becomes unavailable, replay/Battle Hub is entered,
or scripts reset. This fixes the proven old control-flow gap where leaving
training returned before restoration and the old fallback assumed no guard.
Offline tests do not yet prove native menu text refresh or persistence across a
full game restart.

---

The active review procedures are [Human Review](review/HUMAN_REVIEW.md) and
[Real-game Smoke](testing/REAL_GAME_SMOKE.md). Do not close a limitation by
editing this file alone; close the underlying evidence or architecture gate
first.
