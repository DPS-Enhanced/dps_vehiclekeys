-- DPS Enhanced: the key as an item.
--
-- In qbx_vehiclekeys a key is a line in a hidden list on the player. Nobody can see it, hold it
-- or hand it over. Here a key is a real item in the inventory, with the vehicle's plate on it.
-- Whoever holds the item can lock, unlock and drive that vehicle. Hand the item to a friend and
-- they can drive it. Lose it and you cannot.
--
-- A hotwired vehicle gives no item. It is yours only until the server forgets it, as before.
return {
    -- false: keys go back to being the hidden list, as in qbx_vehiclekeys.
    enabled = true,

    -- The item's name in ox_inventory. It must exist in ox_inventory/data/items.lua. See the README.
    name = 'vehiclekey',
}
