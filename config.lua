-- Clock In System Client Script
-- Watermark: Soft1vy / Leah's Workshop
local UIOpen = false
local playerCoords = vector3(0, 0, 0)
local currentScreen = 'login' -- login, main, checktime

-- Helper function to get timezone-based greeting
function getTimeBasedGreeting()
    local hour = GetClockHours()
    if hour >= 5 and hour < 12 then
        return "Good Morning"
    elseif hour >= 12 and hour < 17 then
        return "Good Afternoon"
    elseif hour >= 17 and hour < 21 then
        return "Good Evening"
    else
        return "Good Night"
    end
end

-- Notification function
function ShowNotification(title, message, type)
    TriggerEvent('chat:addMessage', {
        args = {title, message},
        color = type == 'success' and {0, 255, 0} or {255, 0, 0}
    })
end

-- Show help text
function ShowHelpText(text)
    BeginTextCommandDisplayHelp("STRING")
    AddTextComponentString(text)
    EndTextCommandDisplayHelp(0, false, true, -1)
end

-- Main loop to draw marker and check distance
Citizen.CreateThread(function()
    print("^2Clock In System Started - Location: " .. Config.ActiveLocation .. "^7")
    while true do
        Wait(0)
       
        local coordsConfig = Config.ClockInLocation
        local playerCoords = GetEntityCoords(PlayerPedId())
        local distance = #(playerCoords - coordsConfig.coords)
       
        -- Always draw marker (for debugging)
        DrawMarker(
            Config.MarkerType,
            coordsConfig.coords.x,
            coordsConfig.coords.y,
            coordsConfig.coords.z - 1.0,
            0.0, 0.0, 0.0,
            0.0, 0.0, 0.0,
            Config.MarkerScale.x,
            Config.MarkerScale.y,
            Config.MarkerScale.z,
            Config.MarkerColor.r,
            Config.MarkerColor.g,
            Config.MarkerColor.b,
            Config.MarkerColor.a,
            false, true, 2, false, nil, nil, false
        )
       
        -- Show help text when in range
        if distance < Config.InteractionDistance then
            ShowHelpText(Config.Messages.pressE)
           
            -- Handle E key press
            if IsControlJustReleased(0, 38) then -- E key
                OpenTabletUI()
            end
        end
    end
end)

-- Open Tablet UI
function OpenTabletUI()
    if UIOpen then
        print("^1[Leah_Clockin] UI Already Open^7")
        return
    end
   
    print("^2[Leah_Clockin] Opening Tablet UI^7")
    UIOpen = true
    currentScreen = 'login'
   
    -- Send player data to UI
    local playerName = GetPlayerName(PlayerId())
    local greeting = getTimeBasedGreeting()
    local currentHour = GetClockHours()
    local currentMinute = GetClockMinutes()
    local currentTime = string.format("%02d:%02d:00", currentHour, currentMinute)
   
    print("^3[Leah_Clockin] Player: " .. playerName .. " | Greeting: " .. greeting .. "^7")
   
    TriggerEvent('clockin:uiOpened')
    SendNUIMessage({
        action = 'openUI',
        playerName = playerName,
        greeting = greeting,
        currentTime = currentTime
    })
   
    print("^3[Leah_Clockin] NUI Message Sent^7")
    SetNuiFocus(true, true)
    print("^3[Leah_Clockin] NUI Focus Set^7")
end

-- Close Tablet UI
function CloseTabletUI()
    if not UIOpen then return end
    UIOpen = false
   
    SendNUIMessage({
        action = 'closeUI'
    })
    
    Citizen.Wait(100)  -- Small delay helps FiveM properly release focus in many cases
    
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)  -- Critical for preventing stuck cursor / locked camera
end

-- Handle NUI close callback (for JS Escape key)
RegisterNUICallback('closeUI', function(data, cb)
    CloseTabletUI()
    cb('ok')
end)

-- NUI Callback for UI actions
RegisterNUICallback('action', function(data, cb)
    if data.action == 'clockIn' then
        TriggerServerEvent('clockin:clockIn')
        CloseTabletUI()
    elseif data.action == 'clockOut' then
        TriggerServerEvent('clockin:clockOut')
        CloseTabletUI()
    elseif data.action == 'checkTime' then
        TriggerServerEvent('clockin:checkTime')
        currentScreen = 'checktime'
    elseif data.action == 'goBack' then
        currentScreen = 'main'
        SendNUIMessage({
            action = 'showScreen',
            screen = 'main'
        })
    elseif data.action == 'logout' then
        CloseTabletUI()
    elseif data.action == 'loginClick' then
        -- Show login animation
        SendNUIMessage({
            action = 'showLoginAnimation'
        })
        Wait(2500) -- Wait for login animation
        TriggerServerEvent('clockin:getStatus')
    end
   
    cb('ok')
end)

-- Callback from server: Clock in notification
RegisterNetEvent('clockin:notifyClockIn')
AddEventHandler('clockin:notifyClockIn', function(time)
    ShowNotification('SYSTEM', Config.Messages.clockedIn:format(time), 'success')
end)

-- Callback from server: Clock out notification
RegisterNetEvent('clockin:notifyClockOut')
AddEventHandler('clockin:notifyClockOut', function(time)
    ShowNotification('SYSTEM', Config.Messages.clockedOut:format(time), 'success')
end)

-- Callback from server: Already clocked in
RegisterNetEvent('clockin:alreadyClocked')
AddEventHandler('clockin:alreadyClocked', function()
    SendNUIMessage({
        action = 'showError',
        message = Config.Messages.alreadyClockedIn
    })
end)

-- Callback from server: Not clocked in
RegisterNetEvent('clockin:notClockedIn')
AddEventHandler('clockin:notClockedIn', function()
    SendNUIMessage({
        action = 'showError',
        message = Config.Messages.notClockedIn
    })
end)

-- Callback from server: Display clock time
RegisterNetEvent('clockin:displayClockTime')
AddEventHandler('clockin:displayClockTime', function(data)
    SendNUIMessage({
        action = 'showClockTime',
        totalHours = string.format("%.2f", data.totalHours),
        isClockedIn = data.isClockedIn,
        clockHistory = data.clockHistory
    })
end)

-- Callback from server: Status returned
RegisterNetEvent('clockin:statusReturned')
AddEventHandler('clockin:statusReturned', function(isClockedIn)
    if isClockedIn then
        SendNUIMessage({
            action = 'showMainScreen',
            isClockedIn = true
        })
    else
        SendNUIMessage({
            action = 'showMainScreen',
            isClockedIn = false
        })
    end
end)

-- Handle escape key to close UI
Citizen.CreateThread(function()
    while true do
        Wait(0)
        if UIOpen and IsControlJustReleased(0, 322) then -- ESC key
            CloseTabletUI()
        end
    end
end)