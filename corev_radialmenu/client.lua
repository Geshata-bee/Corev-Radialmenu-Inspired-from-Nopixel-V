local open = false
local custom -- menu opened by another resource through exports.corev_radial:Open

local function sound(name)
    if Config.Sounds and Config.Sound[name] then
        PlaySoundFrontend(-1, Config.Sound[name], Config.SoundSet, true)
    end
end

local function notify(msg)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandThefeedPostTicker(false, false)
end

local EMOTES = {
    wave    = { 'anim@mp_player_intcelebrationmale@wave', 'wave', 48 },
    dance   = { 'anim@amb@nightclub@dancers@solomun_entourage@', 'mi_dance_facedj_17_v1_female^1', 1 },
    cross   = { 'amb@world_human_hang_out_street@female_arms_crossed@base', 'base', 49 },
    handsup = { 'missminuteman_1ig_2', 'handsup_base', 49 },
    salute  = { 'anim@mp_player_intuppersalute', 'idle_a', 49 },
    shake   = { 'mp_common', 'givetake1_a', 48 },
    sit     = { scenario = 'WORLD_HUMAN_PICNIC' },
    smoke   = { scenario = 'WORLD_HUMAN_SMOKING' },
}

local function emote(name)
    local ped, e = PlayerPedId(), EMOTES[name]
    if not e then return end
    if IsPedInAnyVehicle(ped, false) or IsEntityDead(ped) then return notify('You cannot do that right now') end
    ClearPedTasks(ped)
    if e.scenario then return TaskStartScenarioInPlace(ped, e.scenario, 0, true) end
    RequestAnimDict(e[1])
    local timeout = GetGameTimer() + 3000
    while not HasAnimDictLoaded(e[1]) do
        if GetGameTimer() > timeout then return notify('Animation failed to load') end
        Wait(10)
    end
    TaskPlayAnim(ped, e[1], e[2], 8.0, -8.0, -1, e[3], 0.0, false, false, false)
    RemoveAnimDict(e[1])
end

local function nearestPlayer()
    local me, best, dist = PlayerPedId(), nil, 3.0
    for _, id in ipairs(GetActivePlayers()) do
        local ped = GetPlayerPed(id)
        local d = #(GetEntityCoords(ped) - GetEntityCoords(me))
        if ped ~= me and d < dist then best, dist = id, d end
    end
    if not best then notify('No player nearby') end
    return best
end

local function health(ped, who)
    local hp = math.max(0, GetEntityHealth(ped) - 100) / math.max(1, GetEntityMaxHealth(ped) - 100)
    notify(('%s: health %d%%, armor %d%%'):format(who, math.floor(hp * 100 + 0.5), GetPedArmour(ped)))
end

-- current vehicle, or the closest one within 4m (locked ones are refused)
local function vehicle()
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    if veh ~= 0 then return veh end
    local best, dist = nil, 4.0
    for _, v in ipairs(GetGamePool('CVehicle')) do
        local d = #(GetEntityCoords(v) - GetEntityCoords(ped))
        if d < dist then best, dist = v, d end
    end
    if not best then notify('No vehicle nearby')
    elseif GetVehicleDoorLockStatus(best) >= 2 then notify('Vehicle is locked')
    else return best end
end

local function control(veh)
    local timeout = GetGameTimer() + 500
    while not NetworkHasControlOfEntity(veh) and GetGameTimer() < timeout do
        NetworkRequestControlOfEntity(veh)
        Wait(0)
    end
    return NetworkHasControlOfEntity(veh)
end

local windowsDown = {}
local ACTIONS = {
    emote = emote,
    stop = function() ClearPedTasks(PlayerPedId()) end,
    healthSelf = function() health(PlayerPedId(), 'You') end,
    healthNear = function()
        local p = nearestPlayer()
        if p then health(GetPlayerPed(p), GetPlayerName(p)) end
    end,
    playerId = function()
        local p = nearestPlayer()
        if p then notify(('%s, ID %d'):format(GetPlayerName(p), GetPlayerServerId(p))) end
    end,
    greet = function(kind)
        local p = nearestPlayer()
        if not p then return end
        TaskTurnPedToFaceEntity(PlayerPedId(), GetPlayerPed(p), 800)
        Wait(800)
        emote(kind)
    end,
    engine = function()
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)
        if veh == 0 or GetPedInVehicleSeat(veh, -1) ~= ped then return notify('You need to be the driver') end
        SetVehicleEngineOn(veh, not GetIsVehicleEngineRunning(veh), false, true)
    end,
    door = function(index)
        local veh = vehicle()
        if not veh or not control(veh) then return end
        if GetVehicleDoorAngleRatio(veh, index) > 0.1 then SetVehicleDoorShut(veh, index, false)
        else SetVehicleDoorOpen(veh, index, false, false) end
    end,
    window = function()
        local veh = vehicle()
        if not veh or not control(veh) then return end
        windowsDown[veh] = not windowsDown[veh]
        if windowsDown[veh] then RollDownWindow(veh, 0) else RollUpWindow(veh, 0) end
    end,
}

-- true when an entry hands over to another resource that is running
local function external(item)
    return item.resource and GetResourceState(item.resource) == 'started'
end

local function menuItems()
    if custom then return custom.items end
    local list = {}
    for i, item in ipairs(Config.Items) do
        list[i] = external(item) and { label = item.label, icon = item.icon } or item
    end
    return list
end

local function setOpen(state, silent)
    if open == state then return end
    open = state
    if not silent then sound(state and 'open' or 'close') end
    SetNuiFocus(state, state)
    SendNUIMessage({ action = state and 'open' or 'close', items = menuItems(),
        title = custom and custom.title or Config.Title,
        start = custom and custom.start or 0 })
    if not state then custom = nil end
end

exports('Open', function(title, items, cb, start)
    if open or IsNuiFocused() or IsPauseMenuActive() then return false end
    custom = { title = title, items = items, cb = cb, start = start }
    setOpen(true)
    return true
end)

RegisterCommand('corev_radial', function()
    if IsPauseMenuActive() or IsNuiFocused() and not open then return end
    setOpen(not open)
end, false)
RegisterKeyMapping('corev_radial', 'Open radial menu', 'keyboard', Config.Key)

RegisterNUICallback('close', function(_, cb) setOpen(false) cb('ok') end)

RegisterNUICallback('hover', function(_, cb)
    if open then sound('hover') end
    cb('ok')
end)

RegisterNUICallback('nav', function(data, cb)
    if open then sound(data.back and 'close' or 'select') end
    cb('ok')
end)

RegisterNUICallback('select', function(data, cb)
    local menu = custom
    setOpen(false, true)
    sound('select')
    cb('ok')
    if menu then return menu.cb(data.path) end
    local list, item = Config.Items, nil
    for _, i in ipairs(data.path) do
        item = list and list[i]
        list = item and item.items
    end
    if not item then return end
    if external(item) then return exports[item.resource]:OpenMenu() end
    if item.action and ACTIONS[item.action] then ACTIONS[item.action](item.arg) end
    if item.event then TriggerEvent(item.event, item.arg) end
    if item.command then ExecuteCommand(item.command) end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and open then SetNuiFocus(false, false) end
end)
