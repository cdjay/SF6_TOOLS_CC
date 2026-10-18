local function new_runtime()
    local metrics = { network = 0, fields = 0, writes = 0 }
    local function object(fields)
        local value = fields or {}
        function value:get_field(name)
            metrics.fields = metrics.fields + 1
            return rawget(self, name)
        end
        function value:call() return true end
        return value
    end
    local rule = object({ GameMode = 1 })
    local network = object({ ["<Session>k__BackingField"] = object({
        ["<FGBattle>k__BackingField"] = object({ ["<BattleRule>k__BackingField"] = rule }),
    }) })
    local widget = { get_type_definition = function()
        return { get_full_name = function() return "app.training.TrainingWidget" end }
    end }
    local widgets = { call = function(_, name)
        if name == "get_Count" then return 1 end
        return widget
    end }
    local entries = { call = function(_, name)
        if name == "get_Count" then return 1 end
        return object({ value = widgets })
    end }
    local tm = object({ _GameMode = 1, _tData = object({
        SelectMenu = {}, ParameterSetting = {}, GuardSetting = {},
    }), _ViewUIWigetDict = object({ _entries = entries }) })
    local globals = { CurrentTrainerMode = 4 }
    local env = setmetatable({
        _G = globals,
        log = { info = function() end },
        sdk = { get_managed_singleton = function(name)
            if name == "app.network.NetworkManager" then
                metrics.network = metrics.network + 1
                return network
            end
            if name == "app.training.TrainingManager" then return tm end
        end },
    }, { __index = _G })
    local runtime = assert(loadfile("autorun/func/RuntimeSafety.lua", "t", env))()
    return runtime, metrics, rule, globals
end

local function query_all(runtime)
    assert(not runtime.is_allowed())
    assert(not runtime.can_inject_input())
    assert(not runtime.is_training_allowed())
end

-- Stress the supplemental gate without relying on REFramework's separate
-- online stop. A frozen publisher must never grant permission via a stale
-- offline result, even if a transition/custom runner still calls a gate.
local runtime, metrics = new_runtime()
runtime.begin_frame(4, true, false, false)
runtime.allow_training()
assert(runtime.can_inject_input(), "offline training must remain usable")
runtime.set_battle_input_type(1)
metrics.network = 0
for _ = 1, 1200 do query_all(runtime) end
print("known online: network reads for 3600 gate calls = " .. metrics.network)
assert(metrics.network == 0, "known online input must deny without repeated network reflection")

runtime, metrics = new_runtime()
runtime.set_battle_input_type(4)
for _ = 1, 1200 do query_all(runtime) end
assert(metrics.network == 0, "online CPU input must have the same constant-time denial")

local rule, globals
runtime, metrics, rule, globals = new_runtime()
runtime.begin_frame(4, true, false, false)
runtime.allow_training()
assert(runtime.can_inject_input())
rule.GameMode = 14
metrics.network = 0
query_all(runtime)
assert(globals.SF6CC_RuntimeAllowed == false and globals.TrainingModeActive == false)
for _ = 1, 1200 do query_all(runtime) end
print("network-only online: network reads for 3603 gate calls = " .. metrics.network)
assert(metrics.network == 1, "online discovery must latch denial while the publisher frame is frozen")
rule.GameMode = 1
query_all(runtime)
assert(metrics.network == 1, "frozen-frame hooks must not grant offline permission")
runtime.begin_frame(4, true, false, false)
runtime.allow_training()
assert(runtime.can_inject_input(), "a fresh offline frame must recover after matchmaking")

runtime, metrics, rule = new_runtime()
runtime.begin_frame(4, true, false, false)
runtime.allow_training()
assert(runtime.is_allowed())
rule.GameMode = 15
assert(not runtime.is_allowed(), "an offline result must not hide a same-frame online transition")

for _, mode in ipairs({ 14, 15, 16, 17, 18 }) do
    runtime, metrics, rule = new_runtime()
    rule.GameMode = mode
    runtime.begin_frame(4, true, false, false)
    runtime.allow_training()
    query_all(runtime)
    assert(metrics.network == 1, "every online game mode must latch fail-closed")
end

runtime, metrics, rule = new_runtime()
runtime.begin_frame(4, true, false, false)
runtime.allow_training()
runtime.set_battle_input_type(1)
rule.GameMode = 14
runtime.begin_frame(4, true, false, false)
runtime.allow_training()
query_all(runtime)
runtime.set_battle_input_type(0)
runtime.allow_training()
query_all(runtime)
rule.GameMode = 1
runtime.begin_frame(4, true, false, false)
runtime.allow_training()
assert(runtime.can_inject_input(), "offline setup must still verify the network rule before recovery")

runtime, metrics, rule = new_runtime()
runtime.begin_frame(10, false, true, false)
runtime.allow_replay()
assert(runtime.is_allowed() and not runtime.can_inject_input())
rule.GameMode = 14
query_all(runtime)
print("PASS online denial budget, frozen-frame transitions, offline recovery and replay safety")
