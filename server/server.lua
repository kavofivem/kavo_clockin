-- Clock In System Server Script
-- Watermark: Soft1vy / Leah's Workshop

local playerClockData = {}

-- Initialize player data on join
AddEventHandler('playerJoining', function()
    local playerId = source
    if playerClockData[playerId] == nil then
        playerClockData[playerId] = {
            isClockedIn = false,
            clockInTime = nil,
            totalHours = 0,
            sessionHours = 0,
            clockHistory = {}
        }
    end
end)

-- Clean up on player drop
AddEventHandler('playerDropped', function()
    local playerId = source
    if playerClockData[playerId] and playerClockData[playerId].isClockedIn then
        -- Auto clock out player when they disconnect
        playerClockData[playerId].isClockedIn = false
    end
end)

-- Handle clock in request
RegisterNetEvent('clockin:clockIn')
AddEventHandler('clockin:clockIn', function()
    local playerId = source
    if playerClockData[playerId] == nil then
        playerClockData[playerId] = {
            isClockedIn = false,
            clockInTime = nil,
            totalHours = 0,
            sessionHours = 0,
            clockHistory = {}
        }
    end
    
    if playerClockData[playerId].isClockedIn then
        TriggerClientEvent('chat:addMessage', playerId, {
            args = {'SYSTEM', Config.Messages.alreadyClockedIn},
            color = {255, 0, 0}
        })
        TriggerClientEvent('clockin:alreadyClocked', playerId)
        return
    end
    
    playerClockData[playerId].isClockedIn = true
    playerClockData[playerId].clockInTime = os.time()
    playerClockData[playerId].sessionHours = 0
    
    local formattedTime = os.date("%H:%M:%S", playerClockData[playerId].clockInTime)
    TriggerClientEvent('clockin:notifyClockIn', playerId, formattedTime)
    
    table.insert(playerClockData[playerId].clockHistory, {
        clockInTime = playerClockData[playerId].clockInTime,
        clockOutTime = nil,
        hours = 0
    })
end)

-- Handle clock out request
RegisterNetEvent('clockin:clockOut')
AddEventHandler('clockin:clockOut', function()
    local playerId = source
    if playerClockData[playerId] == nil then
        playerClockData[playerId] = {
            isClockedIn = false,
            clockInTime = nil,
            totalHours = 0,
            sessionHours = 0,
            clockHistory = {}
        }
    end
    
    if not playerClockData[playerId].isClockedIn then
        TriggerClientEvent('chat:addMessage', playerId, {
            args = {'SYSTEM', Config.Messages.notClockedIn},
            color = {255, 0, 0}
        })
        TriggerClientEvent('clockin:notClockedIn', playerId)
        return
    end
    
    local clockOutTime = os.time()
    local hoursWorked = (clockOutTime - playerClockData[playerId].clockInTime) / 3600
    
    playerClockData[playerId].isClockedIn = false
    playerClockData[playerId].totalHours = playerClockData[playerId].totalHours + hoursWorked
    playerClockData[playerId].sessionHours = hoursWorked
    
    -- Update last history entry
    if #playerClockData[playerId].clockHistory > 0 then
        playerClockData[playerId].clockHistory[#playerClockData[playerId].clockHistory].clockOutTime = clockOutTime
        playerClockData[playerId].clockHistory[#playerClockData[playerId].clockHistory].hours = hoursWorked
    end
    
    local formattedTime = os.date("%H:%M:%S", clockOutTime)
    TriggerClientEvent('clockin:notifyClockOut', playerId, formattedTime)
end)

-- Handle check time request
RegisterNetEvent('clockin:checkTime')
AddEventHandler('clockin:checkTime', function()
    local playerId = source
    if playerClockData[playerId] == nil then
        playerClockData[playerId] = {
            isClockedIn = false,
            clockInTime = nil,
            totalHours = 0,
            sessionHours = 0,
            clockHistory = {}
        }
    end
    
    local data = {
        totalHours = playerClockData[playerId].totalHours,
        isClockedIn = playerClockData[playerId].isClockedIn,
        clockHistory = playerClockData[playerId].clockHistory
    }
    
    TriggerClientEvent('clockin:displayClockTime', playerId, data)
end)

-- Get player clock status
RegisterNetEvent('clockin:getStatus')
AddEventHandler('clockin:getStatus', function()
    local playerId = source
    if playerClockData[playerId] == nil then
        playerClockData[playerId] = {
            isClockedIn = false,
            clockInTime = nil,
            totalHours = 0,
            sessionHours = 0,
            clockHistory = {}
        }
    end
    
    TriggerClientEvent('clockin:statusReturned', playerId, playerClockData[playerId].isClockedIn)
end)
