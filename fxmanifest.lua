fx_version 'cerulean'
game 'gta5'

name 'dps_vehiclekeys'
author 'DPS Enhanced. A build of qbx_vehiclekeys by the Qbox Project.'
description 'Vehicle keys for Qbox on FiveM for GTAV Enhanced. A key is a real item: whoever holds it can drive. A build of qbx_vehiclekeys.'
repository 'https://github.com/DPS-Enhanced/dps_vehiclekeys'
-- The version of qbx_vehiclekeys this is built on.
version '1.0.3'
-- The version of the DPS work on top of it.
dps_version '0.1.0'
license 'GPL-3.0-or-later'

ox_lib 'locale'

shared_scripts {
    '@ox_lib/init.lua',
    '@qbx_core/modules/lib.lua',
    -- Offers every function under this resource's name and under qbx_vehiclekeys.
    'shared/expose.lua',
    'shared/types.lua',
    'shared/vehicle-config.lua',
    'bridge/qb/shared.lua',
}

client_scripts {
    '@qbx_core/modules/playerdata.lua',
    'client/functions.lua',
    'client/searchkeys.lua',
    'client/keyfob.lua',
    'client/main.lua',
    'client/autolock.lua',
    'client/carjack.lua',
    'bridge/qb/client.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/version.lua',
    -- The key as an item. Loaded before keys.lua, which uses it.
    'server/keyitem.lua',
    'server/keys.lua',
    'server/main.lua',
    'server/commands.lua',
    'bridge/qb/server.lua',
}

files {
    'locales/*.json',
    'config/client.lua',
    'config/shared.lua',
    'config/keyitem.lua',
}

lua54 'yes'
use_experimental_fxv2_oal 'yes'

-- This resource takes the place of qbx_vehiclekeys, and of qb-vehiclekeys before it. Do not run
-- either next to it.
provide 'qbx_vehiclekeys'
provide 'qb-vehiclekeys'
