# dps_vehiclekeys

Vehicle keys for Qbox on FiveM for GTAV Enhanced, where **a key is a real item**.

## Credit

This is a build of [qbx_vehiclekeys](https://github.com/Qbox-project/qbx_vehiclekeys) by the Qbox
Project, version 1.0.3. Their work is the base of this resource, and it is licensed GPL-3.0, as
this resource is. Everything below "What qbx_vehiclekeys does" is their README, kept as it was.

## What is different here

- **A key is an item in your inventory**, with the vehicle's plate on it. In qbx_vehiclekeys a
  key is a line in a hidden list that nobody can see or hold.
- **Whoever holds the key can lock, unlock and drive.** Hand the item to a friend and they can
  drive the car. Lose it and you cannot.
- **Hotwiring makes no key.** You can drive what you hotwired, but you have nothing to keep and
  nothing to hand over.
- **Finding the keys, taking them from a driver, or getting in a running car does give you the
  key**, because you now hold it.
- **An owner can always get a key to their own vehicle.** If they hold none, touching the
  vehicle gives them one.
- **A key for a vehicle spawned a moment ago waits for its plate.** Straight after a spawn the
  server can read the plate before the game has set it, and gets eight blank characters. The key
  waits up to 2 seconds for the real plate. If it still has none, you get the hidden key instead,
  so you can always drive what you were given. A blank plate is never stamped on a key.
- **A vehicle you are put into starts once its key arrives.** A spawner puts you at the wheel a
  moment before the key reaches your pockets. In that moment the engine is held off, and the
  game is told not to start it again by itself. In qbx_vehiclekeys the vehicle then stayed dead
  until you found the engine key. Here the engine starts as soon as the key arrives.
- **A held engine says why in the server log.** When the engine is kept off because you have no
  keys, or the engine button is refused, a line goes to the server log through `dps_core`: the
  plate as the game reads it, whether a key item for that plate is held, how many key items are
  held, and whether there is a hidden key. A second line says when the engine was let go and
  why. Without `dps_core` nothing is written.
- It answers to the name `qbx_vehiclekeys`, so a script that calls
  `exports.qbx_vehiclekeys:GiveKeys(...)` needs no change.

- **Picking a door and hotwiring are real mini games.** With
  [dps_minigames](https://github.com/DPS-Enhanced/dps_minigames) running, a locked door is its
  lockpick (tension, the pin that binds, strain) and an ignition is its hotwire (the wires, then
  the spark). How hard each is follows the vehicle: `game = 'easy' | 'medium' | 'hard'` on each
  skill check in `config/client.lua`. Without dps_minigames, or with `game` taken out, it is the
  plain skill check, as before.
- **Traffic police cars cannot be stolen.** The game's own police cars (`police`, `police2`,
  `police3`, `sheriff`, `sheriff2`, `polmav`) cannot be lockpicked, carjacked or hotwired. They
  hold no keys to find, and sitting in one with its engine running gives no key. Set in
  `config/shared.lua` under `models`. Their trunk can still be robbed: see "Cop car trunks" in
  dps_police.

Not yet seen in game.

## Install

1. Put this folder in `resources/[dps]/`.
2. Do not run `qbx_vehiclekeys` or `qb-vehiclekeys` as well. This resource answers to both names.
3. `ensure dps_vehiclekeys` in `server.cfg`. It must start after `ox_lib`, `qbx_core` and
   `oxmysql`, because it loads files from all three.
4. Add the key item to `ox_inventory/data/items.lua`:

```lua
['vehiclekey'] = {
    label = 'Vehicle key',
    weight = 20,
    stack = false,
    close = true,
    description = 'A key to a vehicle. Whoever holds it can drive.',
},
```

5. Put a picture named `vehiclekey.png` in `ox_inventory/web/images/`.

Needs `ox_lib`, `oxmysql`, `qbx_core` 1.20.0 or newer, `qbx_vehicles` to know who owns a
vehicle, and `ox_inventory` for the key item.
Without `ox_inventory`, or with `enabled = false` in `config/keyitem.lua`, keys go back to being
the hidden list.

## Settings for the key item

In `config/keyitem.lua`:

| Setting | What it changes |
|---|---|
| `enabled` | `true`: a key is an item. `false`: keys are the hidden list, as in qbx_vehiclekeys |
| `name` | The item's name in `ox_inventory`. `vehiclekey` |

## Convars

Two settings are read from `server.cfg`, not from the config files.

| Convar | Default | What it does |
|---|---|---|
| `qbx_vehiclekeys:enableBridge` | `true` | With any other value the three files in `bridge/qb` do not load, so the old qb-vehiclekeys exports and events are not offered. The server and the player's game both read it. |
| `dps_vehiclekeys-debug` | `0` | Set to `1` to turn on debug lines for the timed job that clears the keys kept for players who have left. The name is the resource's folder name with `-debug` on the end. |

## Keys and commands

| Key or command | What it does |
|---|---|
| **L** | Lock or unlock the nearest vehicle, if you have its keys |
| **H** | Search for the keys, in the driver seat of a vehicle you have no keys to |
| **G** | Engine on and off, in the driver seat. The game keeps a key choice once it has seen the binding, so a player who joined before 0.1.2 may have to set it in Settings, Key Bindings, FiveM |
| `/givekeys [id]` | Give a key to the nearest vehicle to that player. No id: everyone in the vehicle with you, or the closest player. You must have keys yourself, and you keep yours |
| `/addkeys [id]` | The same for admins on duty, with no keys needed |

## For other scripts

The same calls as qbx_vehiclekeys, under either name:

```lua
exports.dps_vehiclekeys:GiveKeys(source, vehicle)        -- server: puts a key item in the inventory
exports.dps_vehiclekeys:RemoveKeys(source, vehicle)      -- server: takes one away
exports.dps_vehiclekeys:HasKeys(source, vehicle)         -- server
exports.dps_vehiclekeys:HasKeys(vehicle)                 -- client
exports.dps_vehiclekeys:SetLockState(vehicle, 'lock')    -- server: 'lock' or 'unlock'
exports.dps_vehiclekeys:IsPlayerNearVehicle(source, vehicle) -- server
```

`GiveKeys` takes a fourth value, `temporary`. With `true` it makes no item, which is what
hotwiring uses.

---

# What qbx_vehiclekeys does
An advanced customizable vehicle key system for the Qbox framework

# Features

## Backwards Compatibility with qb-vehiclekeys
All exports and events from qb-vehiclekeys will continue to work with qbx_vehiclekeys. However, we still recommend using the qbx_vehiclekey exports as they use less resources.

## General
- Players can obtain keys when entering a running vehicle (configurable)
- Vehicles can keep their engine running after exiting (configurable)
- World spawn vehicles have a random initial lock state (configurable)
- Exports to give/remove keys
- Vehicle lock status synced between clients
- Animations for all activities to increase immersion, including a special animation to play when toggling the engine!
- Players reconnecting will have the same keys that they had when they disconnected/crashed. The timeout for how long they can be disconnected and still get the same keys is configurable.

## Players Transfering Keys
- Players can give keys to the closest player or passengers in their vehicle via command
- Admins can also give keys
- Owners of vehicles always have keys to their own vehicles

## Shared Job Vehicles
- Jobs can share vehicles, letting emergency workers all have keys to emergency vehicles for example
- Autolock supported so that players don't need to remember to lock their vehicles when exiting (configurable)

## Highly Customizable
Apply config to all vehicles, or choose a specific vehicle type, class, category, or model to apply settings to. This allows for different minigame difficulties dependent on the vehicle, or exempt certain vehicles from hotwiring, etc.

## Criminal Actions

### Carjacking
Point a weapon at an NPC driver to force them to stop, put their hands up, exit the vehicle, and run away, giving you keys. Only weapons on the configurable allow list work for carjacking.

### Lockpicking
Use lockpicks with ox_lib skill minigames to unlock vehicle doors.

### Hotwiring
Use lockpicks when in the driver seat to get keys to the vehicle.

### Searching For Keys
Search for the keys when in the driver seat to get keys to the vehicle.

### Police Alerts
Alerts police when a vehicle is being broken into, or stolen.
- Lower chance to alert at night (configurable)
- cooldown to prevent spam (configurable)


## 🔧 Lockpick Item Configuration (ox_inventory)
Add the following to your `ox_inventory/data/items.lua` to ensure both lockpick types work correctly:

```lua
['lockpick'] = {
        label = 'Lockpick',
        weight = 50,
        stack = true,
        close = true,
        client = {
            event = 'lockpicks:UseLockpick',
            args = false,  -- IMPORTANT: pass false (not nil) so we go down the normal path
        },
    },

    ['advancedlockpick'] = {
        label = 'Advanced Lockpick',
        weight = 50,
        stack = true,
        close = true,
        client = {
            event = 'lockpicks:UseLockpick',
            args = true,   -- Advanced path
        },
    },
```
