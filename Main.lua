local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

-- Configuration Files
local CONFIG_FILE = "WebhookConfig.json"

-- Global Settings Setup
getgenv().WebhookURL = ""
getgenv().GoldGoal = 5000 
getgenv().UseGoal = false 
getgenv().AF = false
getgenv().TPDelay = 3 
getgenv().AntiAFK = false

getgenv().SelectedChest = "Rare Chest"
getgenv().ChestQuantity = 1

getgenv().SelectedBlock = "Ice Pack"
getgenv().BlockQuantity = 1

-- Pricing structures 
local CHEST_PRICES = {
    ["Common Chest"] = 5,
    ["Uncommon Chest"] = 15,
    ["Rare Chest"] = 40,
    ["Epic Chest"] = 100,
    ["Legendary Chest"] = 250
}

local BLOCK_PRICES = {
    ["Wood Pack"] = 5, ["Fabric Pack"] = 10, ["Hinge"] = 10, ["Ice Pack"] = 15, ["Stone Pack"] = 15,
    ["Spring"] = 15, ["Plastic Pack"] = 20, ["Piston"] = 20, ["Wheel"] = 25, ["Glass Pack"] = 25,
    ["Metal Pack"] = 30, ["Servo"] = 40, ["Spikes Pack"] = 40, ["Harpoon"] = 50, ["Legacy Car Wheel"] = 50,
    ["Fireworks Pack"] = 60, ["Magnet"] = 75, ["Titanium Pack"] = 100, ["Cannons Pack"] = 120, ["Gold Pack"] = 150,
    ["Pilot Seat"] = 150, ["Neon Pack"] = 200, ["Boat Motor"] = 250, ["Portal"] = 250, ["Shield Gen"] = 300,
    ["Jetpack"] = 350, ["Turbine"] = 400
}

-- Function to load saved Webhook URL
local function loadWebhookConfig()
    if isfile and isfile(CONFIG_FILE) then
        local success, data = pcall(function()
            return HttpService:JSONDecode(readfile(CONFIG_FILE))
        end)
        if success and data and data.WebhookURL then
            getgenv().WebhookURL = data.WebhookURL
            return data.WebhookURL
        end
    end
    return ""
end

-- Function to save Webhook URL
local function saveWebhookConfig(url)
    if writefile then
        local data = { WebhookURL = url }
        writefile(CONFIG_FILE, HttpService:JSONEncode(data))
    end
end

local savedWebhook = loadWebhookConfig()

local Window = Rayfield:CreateWindow({
   Name = "BABFT AutoFarm",
   LoadingTitle = "Loading...",
   LoadingSubtitle = "by FJlevrais",
   ConfigurationSaving = { Enabled = false },
   Discord = { Enabled = false, Invite = "", RememberJoins = true },
   KeySystem = false
})

local MainTab = Window:CreateTab("Main", 4483362458)
local WebhookTab = Window:CreateTab("Webhook", 4483362458)
local UtilTab = Window:CreateTab("Utilities", 4483362458)

-- Function to send Discord webhook
local function sendWebhook(title, description, color)
    if getgenv().WebhookURL == "" or not string.match(getgenv().WebhookURL, "discord.com/api/webhooks") then return end
    local player = Players.LocalPlayer
    local headers = {["Content-Type"] = "application/json"}
    local data = {
        ["embeds"] = {{
            ["title"] = title,
            ["description"] = description,
            ["color"] = color or 16761095,
            ["footer"] = { ["text"] = "Auto Farm Logger | " .. os.date("%X") },
            ["thumbnail"] = { ["url"] = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. player.UserId .. "&width=150&height=150&format=png" }
        }}
    }
    local json = HttpService:JSONEncode(data)
    local request = syn and syn.request or http and http.request or http_request or request
    if request then
        pcall(function() request({ Url = getgenv().WebhookURL, Method = "POST", Headers = headers, Body = json }) end)
    end
end

-- =============================================================================
-- MAIN TAB CONTENTS
-- =============================================================================
local MainSection = MainTab:CreateSection("Farming Controls")

local AutoFarmToggle = MainTab:CreateToggle({
   Name = "Auto Farm (Build A Boat)",
   CurrentValue = false,
   Flag = "AutoFarmToggleFlag",
   Callback = function(Value)
        getgenv().AF = Value
        local player = Players.LocalPlayer
        local boatStages = workspace:FindFirstChild("BoatStages")
        local claimGoldRemote = workspace:FindFirstChild("ClaimRiverResultsGold")

        if not getgenv().FarmPart then getgenv().FarmPart = nil end

        local function startAutoFarm()
            while getgenv().AF do
                if getgenv().UseGoal then
                    local dataFolder = player:FindFirstChild("Data")
                    if dataFolder and dataFolder:FindFirstChild("Gold") then
                        local currentGold = dataFolder.Gold.Value
                        if currentGold >= getgenv().GoldGoal then
                            getgenv().AF = false
                            if getgenv().WebhookURL ~= "" and string.match(getgenv().WebhookURL, "discord.com/api/webhooks") then
                                task.spawn(function()
                                    sendWebhook("🎯 Gold Goal Reached!", "**Player:** " .. player.Name .. "\n**Target Goal:** " .. tostring(getgenv().GoldGoal) .. " Gold\n**Current Balance:** " .. tostring(currentGold) .. " Gold\n*Auto Farm has automatically paused.*", 65280)
                                end)
                            end
                            Rayfield:Notify({ Title = "Goal Reached", Content = "Target gold milestone hit! Auto-farm paused.", Duration = 5, Image = 4483362458 })
                            break
                        end
                    end
                end

                local character = player.Character or player.CharacterAdded:Wait()
                local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 5)
                if not humanoidRootPart then task.wait(0.5) continue end

                if not getgenv().FarmPart or not getgenv().FarmPart.Parent then
                    local newPart = Instance.new("Part")
                    newPart.Size = Vector3.new(10, 1, 10)
                    newPart.Transparency = 1
                    newPart.CanCollide = true
                    newPart.Anchored = true
                    newPart.Parent = workspace
                    getgenv().FarmPart = newPart
                end

                for iteration = 1, 5 do
                    if not getgenv().AF then break end
                    if iteration == 5 then
                        if boatStages and boatStages:FindFirstChild("NormalStages") then
                            firetouchinterest(humanoidRootPart, boatStages.NormalStages.TheEnd.GoldenChest.Trigger, 0)
                        end
                        if claimGoldRemote then
                            task.delay(0.5, function() claimGoldRemote:FireServer() end)
                        end
                        humanoidRootPart.CFrame = CFrame.new(-51, 65, 984 + (iteration - 1) * 770)
                    else
                        if iteration == 1 then
                            humanoidRootPart.CFrame = CFrame.new(160.16104125976562, 29.595888137817383, 973.813720703125)
                        else
                            humanoidRootPart.CFrame = CFrame.new(-51, 65, 984 + (iteration - 1) * 770)
                        end
                    end
                    if getgenv().FarmPart and getgenv().FarmPart.Parent then
                        getgenv().FarmPart.Position = humanoidRootPart.Position - Vector3.new(0, 2, 0)
                    end
                    task.wait(getgenv().TPDelay)
                    if iteration == 1 then task.wait(getgenv().TPDelay * 0.5) end
                    if iteration ~= 4 and claimGoldRemote then claimGoldRemote:FireServer() end
                end
                task.wait(0.5)
            end
            if getgenv().FarmPart then getgenv().FarmPart:Destroy() getgenv().FarmPart = nil end
        end
        if Value then task.spawn(startAutoFarm) end
   end,
})

local DelaySlider = MainTab:CreateSlider({
   Name = "Stage Wait Time (Seconds)",
   Range = {1, 10},
   Increment = 1,
   Suffix = "Sec",
   CurrentValue = 3,
   Flag = "StageWaitTimeSliderFlag",
   Callback = function(Value) getgenv().TPDelay = Value end,
})

local MainSectionGoal = MainTab:CreateSection("Target Settings")

local GoldGoalInput = MainTab:CreateInput({
   Name = "Custom Gold Goal",
   PlaceholderText = "Enter amount (e.g., 5000)...",
   RemoveTextAfterFocusLost = false,
   Flag = "GoldGoalInputFlag",
   Callback = function(Text)
        local num = tonumber(Text)
        if num then
            getgenv().GoldGoal = num
            Rayfield:Notify({ Title = "Goal Updated", Content = "Target set to " .. tostring(num) .. " Gold.", Duration = 2, Image = 4483362458 })
        end
   end,
})

local GoalToggle = MainTab:CreateToggle({
   Name = "Enable Gold Goal Check",
   CurrentValue = false,
   Flag = "EnableGoalToggleFlag",
   Callback = function(Value) getgenv().UseGoal = Value end,
})

-- =============================================================================
-- AUTO SHOP CHESTS
-- =============================================================================
local AutoBuyChestsSection = MainTab:CreateSection("Auto Buy Chests")

local ChestDropdown = MainTab:CreateDropdown({
   Name = "Select Chest Type",
   Options = {"Common Chest", "Uncommon Chest", "Rare Chest", "Epic Chest", "Legendary Chest"},
   CurrentOption = {"Rare Chest"},
   MultipleOptions = false,
   Flag = "ChestDropdownFlag",
   Callback = function(Option) getgenv().SelectedChest = Option[1] end,
})

local ChestQuantitySlider = MainTab:CreateSlider({
   Name = "Chest Purchase Quantity",
   Range = {1, 100},
   Increment = 1,
   Suffix = "Chests",
   CurrentValue = 1,
   Flag = "ChestQuantitySliderFlag",
   Callback = function(Value) getgenv().ChestQuantity = Value end,
})

local BuyChestToggle = MainTab:CreateToggle({
   Name = "Purchase Selected Quantity (Chests)",
   CurrentValue = false,
   Flag = "SelectedChestToggleFlag",
   Callback = function(Value)
        if Value then
            local shopFunction = workspace:WaitForChild("ItemBoughtFromShop", 5)
            if shopFunction then
                local dataFolder = Players.LocalPlayer:FindFirstChild("Data")
                if dataFolder and dataFolder:FindFirstChild("Gold") then
                    local playerGold = dataFolder.Gold.Value
                    local itemPrice = CHEST_PRICES[getgenv().SelectedChest] or 0
                    local totalCost = itemPrice * getgenv().ChestQuantity
                    
                    if playerGold >= totalCost then
                        pcall(function() 
                            shopFunction:InvokeServer(getgenv().SelectedChest, getgenv().ChestQuantity) 
                        end)
                        Rayfield:Notify({
                            Title = "Purchase Completed",
                            Content = "Successfully ordered " .. tostring(getgenv().ChestQuantity) .. "x " .. getgenv().SelectedChest,
                            Duration = 3,
                            Image = 4483362458
                        })
                    else
                        local maxAffordable = math.floor(playerGold / itemPrice)
                        Rayfield:Notify({
                            Title = "Too Expensive!",
                            Content = "Need " .. tostring(totalCost) .. " Gold. Max you can buy: " .. tostring(maxAffordable),
                            Duration = 4,
                            Image = 4483362458
                        })
                    end
                end
            end
            task.spawn(function()
                task.wait(0.1)
                local toggleObj = Rayfield.Flags["SelectedChestToggleFlag"]
                if toggleObj then toggleObj:Set(false) end
            end)
        end
   end,
})

-- =============================================================================
-- AUTO SHOP BLOCKS (RUNS IDENTICAL TO THE CHEST LOOP FUNCTION)
-- =============================================================================
local AutoBuyBlocksSection = MainTab:CreateSection("Auto Buy Shop Items & Blocks")

local BlockDropdown = MainTab:CreateDropdown({
   Name = "Select Shop Item / Block Pack",
   Options = {
       "Wood Pack", "Fabric Pack", "Hinge", "Ice Pack", "Stone Pack",
       "Spring", "Plastic Pack", "Piston", "Wheel", "Glass Pack",
       "Metal Pack", "Servo", "Spikes Pack", "Harpoon", "Legacy Car Wheel",
       "Fireworks Pack", "Magnet", "Titanium Pack", "Cannons Pack", "Gold Pack",
       "Pilot Seat", "Neon Pack", "Boat Motor", "Portal", "Shield Gen",
       "Jetpack", "Turbine"
   },
   CurrentOption = {"Ice Pack"},
   MultipleOptions = false,
   Flag = "BlockDropdownFlag",
   Callback = function(Option) getgenv().SelectedBlock = Option[1] end,
})

local BlockQuantitySlider = MainTab:CreateSlider({
   Name = "Item Purchase Quantity",
   Range = {1, 100},
   Increment = 1,
   Suffix = "Packs",
   CurrentValue = 1,
   Flag = "BlockQuantitySliderFlag",
   Callback = function(Value) getgenv().BlockQuantity = Value end,
})

local BuyBlockToggle = MainTab:CreateToggle({
   Name = "Purchase Selected Quantity (Items)",
   CurrentValue = false,
   Flag = "SelectedBlockToggleFlag",
   Callback = function(Value)
        if Value then
            local shopFunction = workspace:WaitForChild("ItemBoughtFromShop", 5)
            if shopFunction then
                local dataFolder = Players.LocalPlayer:FindFirstChild("Data")
                if dataFolder and dataFolder:FindFirstChild("Gold") then
                    local playerGold = dataFolder.Gold.Value
                    local itemPrice = BLOCK_PRICES[getgenv().SelectedBlock] or 0
                    local totalCost = itemPrice * getgenv().BlockQuantity
                    
                    if playerGold >= totalCost then
                        pcall(function() 
                            shopFunction:InvokeServer(getgenv().SelectedBlock, getgenv().BlockQuantity) 
                        end)
                        Rayfield:Notify({
                            Title = "Purchase Completed",
                            Content = "Successfully ordered " .. tostring(getgenv().BlockQuantity) .. "x " .. getgenv().SelectedBlock,
                            Duration = 3,
                            Image = 4483362458
                        })
                    else
                        local maxAffordable = math.floor(playerGold / itemPrice)
                        Rayfield:Notify({
                            Title = "Too Expensive!",
                            Content = "Need " .. tostring(totalCost) .. " Gold. Max you can buy: " .. tostring(maxAffordable),
                            Duration = 4,
                            Image = 4483362458
                        })
                    end
                end
            end
            task.spawn(function()
                task.wait(0.1)
                local toggleObj = Rayfield.Flags["SelectedBlockToggleFlag"]
                if toggleObj then toggleObj:Set(false) end
            end)
        end
   end,
})

-- =============================================================================
-- WEBHOOK TAB CONTENTS
-- =============================================================================
local WebhookSection = WebhookTab:CreateSection("Discord Integration")

local WebhookInput = WebhookTab:CreateInput({
   Name = "Discord Webhook URL",
   PlaceholderText = "Paste URL here...",
   RemoveTextAfterFocusLost = false,
   Flag = "WebhookInputFlag",
   Callback = function(Text)
        if Text and Text ~= "" then
            getgenv().WebhookURL = Text
            saveWebhookConfig(Text)
            Rayfield:Notify({ Title = "Config Saved", Content = "Webhook saved into WebhookConfig.json!", Duration = 2, Image = 4483362458 })
        end
   end,
})

local TestButton = WebhookTab:CreateButton({
   Name = "Test Webhook Connection",
   Callback = function()
        if getgenv().WebhookURL ~= "" then
            sendWebhook("🔄 Test Notification", "Your Roblox script has connected to Discord successfully!", 16761095)
            Rayfield:Notify({ Title = "Webhook Sent", Content = "Check your Discord server for the test message.", Duration = 3, Image = 4483362458 })
        else
            Rayfield:Notify({ Title = "Error", Content = "Please paste a valid webhook URL first!", Duration = 3, Image = 4483362458 })
        end
   end,
})

if savedWebhook ~= "" then
    task.spawn(function()
        task.wait(1)
        WebhookInput:Set(savedWebhook)
    end)
end

-- =============================================================================
-- UTILITIES TAB CONTENTS
-- =============================================================================
local UtilSection = UtilTab:CreateSection("Player Modifiers")

local SpeedSlider = UtilTab:CreateSlider({
   Name = "WalkSpeed",
   Range = {16, 100},
   Increment = 1,
   Suffix = "Sps",
   CurrentValue = 16,
   Flag = "WalkSpeedSliderFlag",
   Callback = function(Value)
        local char = Players.LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then char.Humanoid.WalkSpeed = Value end
   end,
})

local JumpSlider = UtilTab:CreateSlider({
   Name = "JumpPower",
   Range = {50, 200},
   Increment = 1,
   Suffix = "Power",
   CurrentValue = 50,
   Flag = "JumpPowerSliderFlag",
   Callback = function(Value)
        local char = Players.LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then char.Humanoid.JumpPower = Value end
   end,
})

local ServerSection = UtilTab:CreateSection("Server Management")

local RejoinButton = UtilTab:CreateButton({
   Name = "Rejoin Current Server",
   Callback = function()
        local ts = game:GetService("TeleportService")
        local p = Players.LocalPlayer
        sendWebhook("🚪 Player Rejoining", "**Player:** " .. p.Name .. " is reconnecting to the server.", 16711680)
        if #Players:GetPlayers() <= 1 then ts:Teleport(game.PlaceId, p) else ts:TeleportToPlaceInstance(game.PlaceId, game.JobId, p) end
   end,
})

local AntiAFKSection = UtilTab:CreateSection("Anti-Disconnect Protection")

local AntiAFKToggle = UtilTab:CreateToggle({
   Name = "Enable Anti-AFK Disconnect",
   CurrentValue = false,
   Flag = "AntiAFKToggleFlag",
   Callback = function(Value)
        getgenv().AntiAFK = Value
        if Value then Rayfield:Notify({ Title = "Anti-AFK Active", Content = "Disconnection protection is now operational.", Duration = 2, Image = 4483362458 }) end
   end,
})

task.spawn(function()
    local VirtualUser = game:GetService("VirtualUser")
    Players.LocalPlayer.Idled:Connect(function()
        if getgenv().AntiAFK then
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0,0))
        end
    end)
end)

local CleanButton = UtilTab:CreateButton({
   Name = "Emergency Clean Platforms",
   Callback = function()
        if getgenv().FarmPart then getgenv().FarmPart:Destroy() getgenv().FarmPart = nil end
        Rayfield:Notify({ Title = "Clean Complete", Content = "All isolated farm components purged from workspace.", Duration = 2, Image = 4483362458 })
   end,
})

Rayfield:Notify({
   Title = "Script Loaded Successfully",
   Content = "All features modified by FJlevrais.",
   Duration = 4,
   Image = 4483362458,
})
