local MODEL = 'western_tribute'
local prop = nil

local function msg(text)
    print('[denkmal] ' .. text)
    TriggerEvent('chat:addMessage', { args = { 'Denkmal', text } })
end

local function weg()
    if prop and DoesEntityExist(prop) then
        SetEntityAsMissionEntity(prop, true, true)
        DeleteEntity(prop)
    end
    prop = nil
end

RegisterCommand('denkmaltest', function()
    weg()
    local hash = GetHashKey(MODEL)

    if not IsModelInCdimage(hash) or not IsModelValid(hash) then
        msg('FEHLER .ytyp: Modell ist nicht registriert. Pruefe stream/' .. MODEL .. '.ytyp und data_file im fxmanifest.')
        return
    end

    RequestModel(hash, false)
    local ende = GetGameTimer() + 10000
    while not HasModelLoaded(hash) do
        if GetGameTimer() > ende then
            msg('FEHLER .ydr: Modell ist registriert, laedt aber nicht. Pruefe stream/' .. MODEL .. '.ydr (und .ytd).')
            return
        end
        Wait(50)
    end

    local ped = PlayerPedId()
    local p = GetOffsetFromEntityInWorldCoords(ped, 0.0, 4.0, 0.0)
    prop = CreateObject(hash, p.x, p.y, p.z, false, false, false)
    if not prop or prop == 0 then
        msg('FEHLER: Objekt konnte nicht erzeugt werden.')
        return
    end
    SetEntityHeading(prop, GetEntityHeading(ped))
    PlaceObjectOnGroundProperly(prop)
    FreezeEntityPosition(prop, true)
    SetModelAsNoLongerNeeded(hash)
    msg('Denkmal aufgestellt. Entfernen mit denkmalweg')
end, false)

RegisterCommand('denkmalweg', function()
    weg()
    msg('Denkmal entfernt.')
end, false)

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() then weg() end
end)
