local file = assert(io.open("autorun/TrainingComboTrials_v1.0.lua", "rb"))
local source = file:read("*a")
file:close()
local first = assert(source:find('setup_hook("app.battle.bBattleFlow", "updateKO"', 1, true))
local last = assert(source:find("-- HOISTED HOT-PATH HELPERS", first, true))
local hooks, online, reads = {}, true, 0
local env = setmetatable({
    setup_hook = function(_, name, _, after) hooks[name] = after end,
    RuntimeSafety = { is_training_allowed = function() return not online end },
    trial_state = { is_playing = true, is_recording = true, success_timer = 1 },
    demo_state = { is_playing = true },
    sdk = { to_ptr = function(value) reads = reads + 1; return value end },
}, { __index = _G })
assert(load(source:sub(first, last - 1), "combo-end-hooks", "t", env))()
local original = {}
for _, name in ipairs({ "updateKO", "updateRoundResult" }) do
    assert(hooks[name](original) == original, name .. " changed an online battle with stale training flags")
end
assert(reads == 0, "online end hooks must not create replacement return values")
online = false
assert(hooks.updateKO(original) == 2 and hooks.updateRoundResult(original) == 2,
    "offline trial KO/result skip must remain functional")

first = assert(source:find('local bf_type = sdk.find_type_definition("app.BattleFlow")', 1, true))
last = assert(source:find("-- Register with shared pl_input_sub hook", first, true))
local before
env.sdk = {
    find_type_definition = function() return { get_method = function() return {} end } end,
    hook = function(_, pre) before = pre end,
}
env.tick_done_this_frame, env.p_id_stack = true, { 1 }
local prior_stack = env.p_id_stack
assert(load(source:sub(first, last - 1), "combo-frame-hook", "t", env))()
online = true
before({})
assert(env.tick_done_this_frame and env.p_id_stack == prior_stack,
    "online frame hook must not allocate/reset Demo state")
online = false
before({})
assert(env.tick_done_this_frame == false and #env.p_id_stack == 0,
    "offline frame hook must still reset the Demo frame")
print("PASS frozen training state cannot alter online KO/result/frame hooks")
