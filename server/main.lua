local QBCore = exports['qb-core']:GetCoreObject()

local function doesPayphoneNumberExist(num)
    local amount = MySQL.prepare.await('SELECT `number` FROM `cain_payphones` WHERE `number` = ?', { num })
    print(num)
    return num
end

local function getPayphoneNumber(strCoords)
    local num = MySQL.prepare.await('SELECT `number` FROM `cain_payphones` WHERE `coords` = ?', { strCoords })
    return num
end

local function getPhoneBoothLocation(number)
    local location = MySQL.prepare.await('SELECT `coords` FROM `cain_payphones` WHERE `number` = ?', { number })
    if location then
        local x, y, z = location:match("([^,]+),([^,]+),([^,]+)")
        local newLoc = vector3(tonumber(x), tonumber(y),tonumber(z))
        return newLoc
    else
        return location
    end
end

local function GenerateCallId(caller, target)
    local CallId = math.ceil(((tonumber(caller) + tonumber(target)) / 100 * 1))
    return CallId
end

RegisterNetEvent('cain-payphone:server:getPayphoneNumber', function(strCoords, coords)
    local src = source
    local num = getPayphoneNumber(strCoords)
    if num == nil then
        if Config.HookUpEnabled == true then
            local newNum = math.random(1000000000, 9999999999)
            local amount = doesPayphoneNumberExist(newNum)
            while amount == 0 do
                newNum = math.random(1000000000, 9999999999)
                amount = doesPayphoneNumberExist(newNum)
            end
            --set number, put new number
            MySQL.update.await('INSERT INTO `cain_payphones` (`number`, `coords`) VALUES (?, ?);', {newNum, strCoords})
            num = newNum
        else
            local xPlayer = QBCore.Functions.GetPlayer(src)
            QBCore.Functions.Notify(src, "Payphone not hooked up. Need to contact the phone company...", "error")
            return
        end
    end


    TriggerClientEvent('cain-payphone:client:setupPayphone', src, num, coords)
end)

RegisterNetEvent('cain-payphone:server:testCheckNumber', function(TargetData)
    local Target = QBCore.Functions.GetPlayerByPhone(tostring(TargetData.number))
end)

RegisterNetEvent('cain-payphone:server:getTargetInfo', function(number2, fromNumber2, prison)
    local src = source
    local caller = QBCore.Functions.GetPlayer(src)
    local player = QBCore.Functions.GetPlayerByPhone(number2)
    local coords1
    if player then
        local name = player.PlayerData.charinfo.firstname.." "..player.PlayerData.charinfo.lastname
        local id = player.PlayerData.citizenid
        coords1 = getPhoneBoothLocation(fromNumber2)
        if prison == false then
            caller.Functions.RemoveItem("quarter", 1)
            TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items["quarter"], "remove", 1)
        end
        TriggerClientEvent('cain-payphone:client:getTargetInfo', src, name, id, number2, fromNumber2, coords1)
    else
        coords1 = getPhoneBoothLocation(fromNumber2)
        local coords2 = getPhoneBoothLocation(number2)
        if prison == false then
            caller.Functions.RemoveItem("quarter", 1)
            TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items["quarter"], "remove", 1)
        end
        if coords2 then
            local TargetData = {name = number2, citizenid = "XXXXXX", number = number2, fromNumber = fromNumber2, originalNumber = caller.PlayerData.charinfo.phone, isPayphone = true, coords = coords1}
            --local CallId = GenerateCallId(TargetData.fromNumber, TargetData.number)
            TriggerClientEvent('cain-payphone:client:callContactWithTarget', src, TargetData)
            --TriggerEvent('cain-payphone:server:CallPayphoneContact', TargetData, CallId, coords, false, src)
        else
            QBCore.Functions.Notify(src, "No answer...", 'error')
        end
    end
end)

RegisterNetEvent("cain-payphone:server:connectPayphone", function(coords)
    local newNum = math.random(1000000000, 9999999999)
    local amount = doesPayphoneNumberExist(newNum)
    while amount > 0 do
        newNum = math.random(1000000000, 9999999999)
        amount = doesPayphoneNumberExist(newNum)
    end

end)