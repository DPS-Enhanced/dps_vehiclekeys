-- DPS Enhanced: the key as an item, server side. See config/keyitem.lua for what it is.
--
-- The server is the only place a key item is made or taken away. A player's own game can ask
-- "do I hold a key for this plate" (client/functions.lua), but it cannot make one.

local keyItem = require 'config.keyitem'

---True when keys are items on this server and the inventory is there to hold them.
---@return boolean
function KeyItemsOn()
    return keyItem.enabled and GetResourceState('ox_inventory') == 'started'
end

-- How long a new key waits for a just-spawned vehicle's plate to arrive.
local PLATE_WAIT_MS <const> = 2000

---The vehicle's plate, or nil when it has none yet. In the moment after a spawn the server
---reads the plate before the game has set it, and gets eight zero bytes back. That is not
---an empty string, so it is cleaned here: zero bytes and spaces only means no plate.
---@param vehicle number
---@return string?
local function plateOf(vehicle)
    local plate = qbx.getVehiclePlate(vehicle)
    if type(plate) ~= 'string' then return nil end

    plate = plate:gsub('\0', ''):match('^%s*(.-)%s*$')
    if plate == '' then return nil end
    return plate
end

---What goes on the key: the plate that it opens, and a line saying which vehicle that is.
---@param vehicle number
---@return table? metadata nil when the vehicle has no plate to put on a key
local function keyFor(vehicle)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return nil end

    local plate = plateOf(vehicle)
    if not plate then return nil end

    -- The vehicle's name, when qbx_core knows the model. A key for an unknown model still works.
    local ok, known = pcall(function() return exports.qbx_core:GetVehiclesByHash(GetEntityModel(vehicle)) end)
    local name = ok and type(known) == 'table' and known.name and ((known.brand and (known.brand .. ' ') or '') .. known.name) or nil

    return { plate = plate, description = name and ('%s, plate %s'):format(name, plate) or ('Plate %s'):format(plate) }
end

---How many keys for this vehicle the player holds.
---@param source number
---@param vehicle number
---@return integer
local function keysHeld(source, vehicle)
    local key = keyFor(vehicle)
    if not key then return 0 end

    local ok, count = pcall(function()
        return exports.ox_inventory:GetItemCount(source, keyItem.name, { plate = key.plate })
    end)

    return ok and tonumber(count) or 0
end

---@param source number
---@param vehicle number
---@return boolean
function HasKeyItem(source, vehicle)
    return KeyItemsOn() and keysHeld(source, vehicle) > 0
end

---Puts a key for this vehicle in the player's inventory. A player who already holds one is
---not given a second.
---@param source number
---@param vehicle number
---@return boolean held true when the player holds a key for it afterwards
function AddKeyItem(source, vehicle)
    if not KeyItemsOn() then return false end

    -- A vehicle spawned a moment ago may not have its plate yet. Wait for it, a short while,
    -- rather than stamp a key that opens nothing. No plate in time: false, and GiveKeys
    -- gives the hidden key instead, so the player can still drive.
    local key = keyFor(vehicle)
    local waited = 0
    while not key and waited < PLATE_WAIT_MS and DoesEntityExist(vehicle) do
        Wait(100)
        waited = waited + 100
        key = keyFor(vehicle)
    end
    if not key then return false end
    if keysHeld(source, vehicle) > 0 then return true end

    local ok, added = pcall(function()
        return exports.ox_inventory:AddItem(source, keyItem.name, 1, key)
    end)

    return ok and added == true
end

---Takes one key for this vehicle out of the player's inventory.
---@param source number
---@param vehicle number
---@return boolean taken
function RemoveKeyItem(source, vehicle)
    if not KeyItemsOn() then return false end

    local key = keyFor(vehicle)
    if not key or keysHeld(source, vehicle) < 1 then return false end

    local ok, removed = pcall(function()
        return exports.ox_inventory:RemoveItem(source, keyItem.name, 1, { plate = key.plate })
    end)

    return ok and removed == true
end
