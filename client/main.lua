local QBCore = exports['qb-core']:GetCoreObject()
local PlayerData = QBCore.Functions.GetPlayerData()
local phonebooths = Config.PayphoneModels
local isRinging = {}
local isOccupied = {}
local payPhoneData = {}

function round(x)
    return x>=0 and math.floor((x*100)+0.5)/100 or math.ceil((x*100)-0.5)/100
  end

local function trunc(num, digits)
    local newNum = round(num)
    local mult = 10^(digits)
    return math.modf(newNum*mult)/mult
end

local function openPayphone(entity)
    local coords = GetEntityCoords(entity)
    local newX = trunc(coords.x, 2)
    local newY = trunc(coords.y, 2)
    local newZ = trunc(coords.z, 2)
    local newCoords = vector3(newX, newY, newZ)
    local strCoords = tostring(newX)..","..tostring(newY)..","..tostring(newZ)
    print(tostring(strCoords))
    TriggerServerEvent('cain-payphone:server:getPayphoneNumber', strCoords, newCoords)
end

local function answerPayphone(entity)
    local coords = GetEntityCoords(entity)
    local newX = trunc(coords.x, 2)
    local newY = trunc(coords.y, 2)
    local newZ = trunc(coords.z, 2)
    
    local strCoords = tostring(newX)..","..tostring(newY)..","..tostring(newZ)
    TriggerServerEvent('cain-payphone:server:isPayphoneRinging', strCoords, GetPlayerServerId(PlayerId()))
end

RegisterNetEvent("cain-payphone:client:connectPayphone", function(coords)
    TriggerServerEvent("cain-payphone:server:connectPayphone", coords)
end)

RegisterNetEvent('cain-payphone:client:setupPayphone', function(number,coords)
    
    local street1, street2 = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local street1name = GetStreetNameFromHashKey(street1)
    local street2name = GetStreetNameFromHashKey(street2)
    local prison = (GetDistanceBetweenCoords(coords.x, coords.y, coords.z, Config.PrisonCenter.x, Config.PrisonCenter.y, Config.PrisonCenter.z, false) < Config.PrisonRadius)
    print(prison)
    if street2name ~= "" then
        title = street1name.." and "..street2name.." Payphone: "
    else
        title = street1name.." Payphone: " 
    end
    if number then 
        title = title..number
    else
        title = title.."Disconnected"
    end
    local input = exports['qb-input']:ShowInput({ 
        header = title, 
        submitText = "Call", 
        inputs = {
            {
                text = "XXXXXXXXXX", -- text you want to be displayed as a place holder
                name = "phonenumber", -- name of the input should be unique otherwise it might override
                type = "number", -- type of the input - number will not allow non-number characters in the field so only accepts 0-9
                isRequired = true, -- Optional [accepted values: true | false] but will submit the form if no value is inputted
                -- default = 1, -- Default number option, this is optional
            },
        },
    })
    if input then
        local num = tonumber(input.phonenumber)
        if num > 999999999 and num < 10000000000 then
            if num == Config.WeedGuyNumber then
                TriggerEvent('qb-drugs:client:associateLocation')
                return
            end
            
            if tostring(num) ~= tostring(number) then
                TriggerServerEvent('cain-payphone:server:getTargetInfo', tostring(num), tostring(number), prison)
            else
                QBCore.Functions.Notify("Busy signal...", "error")
            end
            
        end
    end
end)

exports['qb-target']:AddTargetModel(phonebooths, { -- This defines the models, can be a string or a table
options = {
    {
        num = 1,
        icon = "far fa-clipboard",
        label = "Use Payphone",
        action = function(entity)
            
            openPayphone(entity)
        end,
        --item = "quarter",
        canInteract = function(entity)
            local phoneCoords = GetEntityCoords(entity)
            if QBCore.Functions.HasItem("quarter") then
                if IsPedInAnyVehicle(GetPlayerPed(-1), false) == 1 then
                    return false
                else
                    return true
                end
            elseif GetDistanceBetweenCoords(phoneCoords.x, phoneCoords.y, phoneCoords.z, Config.PrisonCenter.x, Config.PrisonCenter.y, Config.PrisonCenter.z, false) < Config.PrisonRadius then
                if IsPedInAnyVehicle(GetPlayerPed(-1), false) == 1 then
                    return false
                else
                    return true
                end
            end
            return false
        end,
        --Add item to interact

    },
    {
        num = 2,
        icon = "far fa-clipboard",
        label = "Answer Payphone",
        action = function(entity)
            answerPayphone(entity)
        end,
        canInteract = function(entity)
            if IsPedInAnyVehicle(GetPlayerPed(-1), false) == 1 then
                return false
            else
                return true
            end
        end,
        --item = "quarter"
        --Add item to interact

    },
    },
    distance = 1.5
})


