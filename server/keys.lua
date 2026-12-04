local config = require 'config.server'
local debug = GetConvarInt(('%s-debug'):format(GetCurrentResourceName()), 0) == 1

---@alias CitizenId string
---@alias SessionId integer
---@type table<CitizenId, table<SessionId, boolean>>
local loggedOutKeys = {} ---holds key status for some time after player logs out (Prevents frustration by crashing the client)

---@alias LogoutTime integer
---@type table<CitizenId, LogoutTime>
local logedOutTime = {} ---Life timestamp of the keys of a character who has logged out

---Gets Citizen Id based on source
---@param source number ID of the player
---@return string? citizenid The player CitizenID, nil otherwise.
local function getCitizenId(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return end

    return player.PlayerData.citizenid
end

RegisterNetEvent('QBCore:Server:OnPlayerLoaded', function()
    local src = source
    local citizenId = getCitizenId(src)
    if not citizenId then return end
    if loggedOutKeys[citizenId] then
        Player(src).state:set('keysList', loggedOutKeys[citizenId], true)
        loggedOutKeys[citizenId] = nil
        logedOutTime[citizenId] = nil
    end
end)

local function onPlayerUnload(src)
    local citizenId = getCitizenId(src)
    if not citizenId then return end
    loggedOutKeys[citizenId] = Player(src).state.keysList
    logedOutTime[citizenId] = os.time()
end

RegisterNetEvent('QBCore:Server:OnPlayerUnload', onPlayerUnload)

AddEventHandler('playerDropped', function()
    onPlayerUnload(source)
end)

---Removes old keys from server memory
lib.cron.new('*/'..config.runClearCronMinutes ..' * * * *', function ()
    local time = os.time()
    local seconds = config.runClearCronMinutes * 60
    for citizenId, lifetime in pairs(logedOutTime) do
        if lifetime + seconds < time then
            loggedOutKeys[citizenId] = nil
            logedOutTime[citizenId] = nil
        end
    end
end, {debug = debug})

--- Removing the vehicle keys from the user
---@param source number ID of the player
---@param vehicle number
---@param skipNotification? boolean
function RemoveKeys(source, vehicle, skipNotification)
    local citizenid = getCitizenId(source)
    if not citizenid then return end

    -- DPS Enhanced: a key can be an item, a line in the list, or both. Take whichever is there.
    local tookItem = RemoveKeyItem(source, vehicle)

    local keys = Player(source).state.keysList
    local sessionId = Entity(vehicle).state.sessionId
    local tookFromList = keys ~= nil and keys[sessionId] ~= nil

    if tookFromList then
        keys[sessionId] = nil
        Player(source).state:set('keysList', keys, true)
    end

    if not tookItem and not tookFromList then return end

    TriggerClientEvent('qbx_vehiclekeys:client:OnLostKeys', source)
    if not skipNotification then
        exports.qbx_core:Notify(source, locale('notify.keys_removed'))
    end

    return true
end

Expose('RemoveKeys', RemoveKeys)

---@param source number
---@param vehicle number
---@param skipNotification? boolean
---@param temporary? boolean DPS Enhanced: true for a vehicle that was hotwired. No key item is made.
function GiveKeys(source, vehicle, skipNotification, temporary)
    local citizenid = getCitizenId(source)
    if not citizenid then return end

    -- DPS Enhanced: a real key is an item in the inventory, with the plate on it. If the item
    -- cannot be given (no inventory running, no room, items switched off), the key falls back
    -- to the hidden list below, so a player is never left without the key they were owed.
    if not temporary and KeyItemsOn() then
        if HasKeyItem(source, vehicle) then return end

        if AddKeyItem(source, vehicle) then
            if not skipNotification then
                exports.qbx_core:Notify(source, locale('notify.keys_taken'))
            end
            return true
        end
    end

    local sessionId = Entity(vehicle).state.sessionId or exports.qbx_core:CreateSessionId(vehicle)
    local keys = Player(source).state.keysList or {}
    if keys[sessionId] then return end

    keys[sessionId] = true

    Player(source).state:set('keysList', keys, true)
    if not skipNotification then
        exports.qbx_core:Notify(source, locale('notify.keys_taken'))
    end
    return true
end

Expose('GiveKeys', GiveKeys)

---@param src number
---@param vehicle number
---@return boolean
function HasKeys(src, vehicle)
    -- DPS Enhanced: whoever holds the key item has the keys.
    if HasKeyItem(src, vehicle) then return true end

    local keysList = Player(src).state.keysList
    if keysList then
        local sessionId = Entity(vehicle).state.sessionId
        if keysList[sessionId] then
            return true
        end
    end

    local owner = Entity(vehicle).state.owner
    if owner and getCitizenId(src) == owner then
        GiveKeys(src, vehicle)
        return true
    end

    return false
end

Expose('HasKeys', HasKeys)

---Checks whether the player's ped is close enough to a vehicle to legitimately request keys for it.
---Server-side key-grant events are triggered by the client, so without this check a player could
---grant themselves keys to any vehicle on the server by spoofing its network id.
---@param source number ID of the player
---@param vehicle number
---@return boolean
function IsPlayerNearVehicle(source, vehicle)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return false end
    local ped = GetPlayerPed(source)
    if ped == 0 then return false end
    return #(GetEntityCoords(ped) - GetEntityCoords(vehicle)) <= config.distanceToVehicle
end

Expose('IsPlayerNearVehicle', IsPlayerNearVehicle)

lib.callback.register('qbx_vehiclekeys:server:giveKeys', function(source, netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if not IsPlayerNearVehicle(source, vehicle) then return end
    GiveKeys(source, vehicle)
end)

AddStateBagChangeHandler('vehicleid', '', function(bagName, _, vehicleId)
    local vehicle = GetEntityFromStateBagName(bagName)
    if not vehicle or vehicle == 0 then return end
    local owner = exports.qbx_vehicles:GetPlayerVehicle(vehicleId)?.citizenid
    if not owner then return end
    Entity(vehicle).state:set('owner', owner, true)
end)
