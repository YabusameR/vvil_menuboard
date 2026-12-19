-- Registers the phone app and opens the same screen as a window with the command
local RES = GetCurrentResourceName()

local function closeUi()
    SetNuiFocus(false, false)
    SendNUIMessage({ type = 'close' })
end
RegisterNUICallback('close', function(_, cb) closeUi() cb(true) end)

RegisterNUICallback('call', function(d, cb)
    if type(d) ~= 'table' or not Config.App.calls[d.fn] then return cb({ ok = false }) end
    local a, b = lib.callback.await(('%s:%s'):format(RES, d.fn), false, table.unpack(d.args or {}))
    cb({ ok = true, a = a, b = b })
end)

local function registerApp()
    if not Config.App.phone or GetResourceState('sky_phone') ~= 'started' then return end
    local ok, err = pcall(function()
        return exports.sky_phone:AddCustomApp({
            id = RES, name = Config.App.name, description = Config.App.description,
            developer = 'Virtual Village', category = Config.App.category,
            ui = ('https://cfx-nui-%s/html/index.html?mode=phone&lang=%s'):format(RES, Config.Locale),
            icon = ('https://cfx-nui-%s/html/icon.svg'):format(RES),
            defaultInstalled = true, removable = true,
        })
    end)
    if not ok then print(('[%s] could not add the phone app: %s'):format(RES, err)) end
end
CreateThread(function() Wait(3000) registerApp() end)
AddEventHandler('onClientResourceStart', function(res) if res == 'sky_phone' then SetTimeout(3000, registerApp) end end)

if Config.App.command then
    RegisterCommand(Config.App.command, function()
        SetNuiFocus(true, true)
        SendNUIMessage({ type = 'open', lang = Config.Locale })
    end, false)
    TriggerEvent('chat:addSuggestion', '/' .. Config.App.command, Config.App.description)
end
AddEventHandler('onResourceStop', function(res) if res == RES then SetNuiFocus(false, false) end end)
