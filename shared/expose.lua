-- DPS Enhanced: this resource is the DPS build of qbx_vehiclekeys and answers to that name.
--
-- "provide" in the manifest covers starting the resource and finding its files. It does not
-- cover one script calling another's functions: those are events named after the resource. So
-- every function offered here is offered twice, once under this resource's own name and once
-- under the old one. A script that says exports.qbx_vehiclekeys:GiveKeys(...) keeps working.

local OLD_NAME <const> = 'qbx_vehiclekeys'

---Offers a function to other resources, under this resource's name and the old one.
---@param name string
---@param fn function
function Expose(name, fn)
    exports(name, fn)

    if GetCurrentResourceName() ~= OLD_NAME then
        AddEventHandler(('__cfx_export_%s_%s'):format(OLD_NAME, name), function(setCallback)
            setCallback(fn)
        end)
    end
end
