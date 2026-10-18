local source = "autorun/func/SharedHooks.lua"
local function scenario()
    local hooks, application = {}, {}
    local metrics = { player_reads = 0, addresses = 0, callbacks = 0 }
    local allowed = false
    local globals = {}
    local players = {
        [0] = { get_address = function() return 101 end },
        [1] = { get_address = function() return 102 end },
    }
    local field = { get_data = function()
        metrics.player_reads = metrics.player_reads + 1
        return { mcPlayer = players }
    end }
    local battle = { get_field = function() return field end }
    local player_type = { get_method = function(_, name) return name end }
    local runtime = { can_inject_input = function() return allowed end }
    local env = setmetatable({
        _G = globals,
        require = function(name) assert(name == "func/RuntimeSafety"); return runtime end,
        sdk = {
            find_type_definition = function(name)
                if name == "gBattle" then return battle end
                if name == "nBattle.cPlayer" then return player_type end
            end,
            to_int64 = function(value)
                metrics.addresses = metrics.addresses + 1
                return value
            end,
            hook = function(name, pre, post) hooks[name] = { pre = pre, post = post } end,
        },
        re = {
            on_application_entry = function(_, fn) application[#application + 1] = fn end,
            on_script_reset = function() end,
        },
        collectgarbage = function() end,
    }, { __index = _G })
    assert(loadfile(source, "t", env))()
    local function subscribe()
        globals._shared_input_pre[1] = function(id)
            assert(id == 0 or id == 1)
            metrics.callbacks = metrics.callbacks + 1
        end
        globals._shared_input_post[1] = globals._shared_input_pre[1]
    end
    subscribe()
    return hooks.pl_input_sub, metrics, globals, function(value, address_offset)
        allowed = value
        if address_offset then
            players[0].get_address = function() return 101 + address_offset end
            players[1].get_address = function() return 102 + address_offset end
        end
    end, application
end

local hook, metrics, globals, allow, application = scenario()
for _ = 1, 1200 do
    hook.pre({ [2] = 101 })
    assert(hook.post(77) == 77)
    hook.pre({ [2] = 102 })
    assert(hook.post(77) == 77)
end
for _, update in ipairs(application) do update() end
print("online hooks: address conversions=" .. metrics.addresses .. ", player lookups=" .. metrics.player_reads)
assert(metrics.addresses == 0 and metrics.player_reads == 0,
    "denied native input hooks must not resolve player addresses")
assert(metrics.callbacks == 0, "online input callbacks must remain blocked")

allow(true)
hook.pre({ [2] = 101 })
hook.pre({ [2] = 102 })
assert(hook.post(77) == 77 and hook.post(88) == 88)
assert(metrics.callbacks == 4, "offline nested pre/post dispatch must be preserved")
hook.pre({ [2] = 101 })
allow(false)
assert(hook.post(99) == 99 and metrics.callbacks == 5,
    "mid-hook online transition must block the post callback")
allow(true)
hook.pre({ [2] = 101 })
hook.post(99)
assert(metrics.callbacks == 7, "denied calls must not corrupt the next offline dispatch")
allow(false)
hook.pre({ [2] = 101 })
hook.post(99)
allow(true, 100)
hook.pre({ [2] = 201 })
hook.post(99)
assert(metrics.callbacks == 9, "returning from matchmaking must refresh changed player addresses")
print("PASS online input-hook budget, nested dispatch and mid-hook safety transition")
