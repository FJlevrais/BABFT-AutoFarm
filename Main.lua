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
getgenv().AntiAFK = true -- Enabled by default

-- Feature States
getgenv().AutoBuyLoop = false
getgenv().SpeedRunMode = false
getgenv().PlatformVisible = false
getgenv().PlatformColor = Color3.fromRGB(35, 37, 43) -- Adjusted to a clean dark gray slate
getgenv().PlatformTexture = false
getgenv().TargetPlayerName = ""

getgenv().SelectedChest = "Rare Chest"
getgenv().ChestQuantity = 1

-- Pricing structures 
local CHEST_PRICES = {
    ["Common Chest"] = 5,
    ["Uncommon Chest"] = 15,
    ["Rare Chest"] = 40,
    ["Epic Chest"] = 100,
    ["Legendary Chest"] = 250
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
   Name = "BABFT AutoFarm V2",
   LoadingTitle = "Loading Advanced Features...",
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

        if not getgenv().FarmPart then getgenv().FarmPart = nil end

        local function startAutoFarm()
            while getgenv().AF do
                local boatStages = workspace:FindFirstChild("BoatStages")
                local claimGoldRemote = workspace:FindFirstChild("ClaimRiverResultsGold")

                if getgenv().UseGoal then
                    local dataFolder = player:FindFirstChild("Data")
                    if dataFolder and dataFolder:FindFirstChild("Gold") then
                        local currentGold = dataFolder.Gold.Value
                        if currentGold >= getgenv().GoldGoal then
                            getgenv().AF = false
                            break
                        end
                    end
                end

                local character = player.Character or player.CharacterAdded:Wait()
                local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 5)
                if not humanoidRootPart then task.wait(0.5) continue end

                if getgenv().SpeedRunMode then
                    for _, part in ipairs(character:GetChildren()) do
                        if part:IsA("BasePart") then
                            part.Massless = true
                        end
                    end
                end

                if not getgenv().FarmPart or not getgenv().FarmPart.Parent then
                    local newPart = Instance.new("Part")
                    newPart.Size = Vector3.new(12, 1, 12)
                    newPart.Transparency = getgenv().PlatformVisible and 0 or 1
                    newPart.Color = getgenv().PlatformColor
                    newPart.CanCollide = true
                    newPart.Anchored = true
                    newPart.Parent = workspace
                    
                    if getgenv().PlatformTexture then
                        local tex = Instance.new("Texture")
                        tex.Texture = "rbxassetid://13110397577"
                        tex.Face = Enum.NormalId.Top
                        tex.Parent = newPart
                    end
                    getgenv().FarmPart = newPart
                end

                for iteration = 1, 5 do
                    if not getgenv().AF then break end
                    if not humanoidRootPart or not humanoidRootPart.Parent then break end

                    local dynamicWait = getgenv().SpeedRunMode and 3 or getgenv().TPDelay

                    if iteration == 5 then
                        if boatStages and boatStages:FindFirstChild("NormalStages") and boatStages.NormalStages:FindFirstChild("TheEnd") then
                            local goldenChest = boatStages.NormalStages.TheEnd:FindFirstChild("GoldenChest")
                            local trigger = goldenChest and goldenChest:FindFirstChild("Trigger")
                            
                            if trigger then
                                humanoidRootPart.CFrame = trigger.CFrame + Vector3.new(0, 2, 0)
                                task.wait(0.1)
                                firetouchinterest(humanoidRootPart, trigger, 0)
                                task.wait(0.1)
                                firetouchinterest(humanoidRootPart, trigger, 1)
                            else
                                humanoidRootPart.CFrame = CFrame.new(-51, 65, 984 + (iteration - 1) * 770)
                            end
                        else
                            humanoidRootPart.CFrame = CFrame.new(-51, 65, 984 + (iteration - 1) * 770)
                        end
                        
                        if claimGoldRemote then
                            task.delay(0.2, function() if claimGoldRemote.Parent then claimGoldRemote:FireServer() end end)
                        end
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
                    
                    task.wait(dynamicWait)
                    if iteration == 1 then task.wait(dynamicWait * 0.5) end
                    if iteration ~= 4 and claimGoldRemote and claimGoldRemote.Parent then 
                        claimGoldRemote:FireServer() 
                    end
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
   Range = {3, 10},
   Increment = 1,
   Suffix = "Sec",
   CurrentValue = 3,
   Flag = "StageWaitTimeSliderFlag",
   Callback = function(Value) getgenv().TPDelay = Value end,
})

local AdvancedSection = MainTab:CreateSection("Advanced Optimizations")

local SpeedRunToggle = MainTab:CreateToggle({
   Name = "Speed Run Mode / Max Optimization",
   CurrentValue = false,
   Flag = "SpeedRunToggleFlag",
   Callback = function(Value)
        getgenv().SpeedRunMode = Value
        if Value then
            Rayfield:Notify({ Title = "Speedrun Active", Content = "Wait delay clamped to 3s. Physics optimizations enabled.", Duration = 3 })
        end
   end,
})

local MainSectionGoal = MainTab:CreateSection("Target Settings")

local GoldGoalInput = MainTab:CreateInput({
   Name = "Custom Gold Goal",
   PlaceholderText = "Enter amount (e.g., 5000)...",
   RemoveTextAfterFocusLost = false,
   Flag = "GoldGoalInputFlag",
   Callback = function(Text)
        local num = tonumber(Text)
        if num then getgenv().GoldGoal = num end
   end,
})

local GoalToggle = MainTab:CreateToggle({
   Name = "Enable Gold Goal Check",
   CurrentValue = false,
   Flag = "EnableGoalToggleFlag",
   Callback = function(Value) getgenv().UseGoal = Value end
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

local AutoBuyLoopToggle = MainTab:CreateToggle({
   Name = "Auto-Buy Chests Loop (Continuous)",
   CurrentValue = false,
   Flag = "AutoBuyLoopToggleFlag",
   Callback = function(Value)
        getgenv().AutoBuyLoop = Value
        if Value then
            task.spawn(function()
                while getgenv().AutoBuyLoop do
                    local shopFunction = workspace:FindFirstChild("ItemBoughtFromShop")
                    local dataFolder = Players.LocalPlayer:FindFirstChild("Data")
                    if shopFunction and dataFolder and dataFolder:FindFirstChild("Gold") then
                        local currentGold = dataFolder.Gold.Value
                        local itemPrice = CHEST_PRICES[getgenv().SelectedChest] or 0
                        local totalCost = itemPrice * getgenv().ChestQuantity
                        
                        if currentGold >= totalCost and totalCost > 0 then
                            pcall(function() 
                                shopFunction:InvokeServer(getgenv().SelectedChest, getgenv().ChestQuantity) 
                            end)
                        end
                    end
                    task.wait(2)
                end
            end)
        end
   end,
})

local BuyChestToggle = MainTab:CreateToggle({
   Name = "Purchase Selected Quantity Once",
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
                        pcall(function() shopFunction:InvokeServer(getgenv().SelectedChest, getgenv().ChestQuantity) end)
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
        end
   end,
})

local TestButton = WebhookTab:CreateButton({
   Name = "Test Webhook Connection",
   Callback = function()
        if getgenv().WebhookURL ~= "" then
            sendWebhook("🔄 Test Notification", "Your Roblox script has connected to Discord successfully!", 16761095)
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

local AntiGriefSection = UtilTab:CreateSection("Player Teleports")

local PlayerTargetInput = UtilTab:CreateInput({
   Name = "Target Player Name",
   PlaceholderText = "Enter user...",
   RemoveTextAfterFocusLost = false,
   Flag = "TargetPlayerInputFlag",
   Callback = function(Text)
        getgenv().TargetPlayerName = Text
   end,
})

local TeleportToPlayerButton = UtilTab:CreateButton({
   Name = "Teleport to Target Player",
   Callback = function()
        if getgenv().TargetPlayerName == "" then return end
        for _, p in ipairs(Players:GetPlayers()) do
            if string.find(string.lower(p.Name), string.lower(getgenv().TargetPlayerName)) or string.find(string.lower(p.DisplayName), string.lower(getgenv().TargetPlayerName)) then
                local myChar = Players.LocalPlayer.Character
                local targetChar = p.Character
                if myChar and targetChar and targetChar:FindFirstChild("HumanoidRootPart") and myChar:FindFirstChild("HumanoidRootPart") then
                    myChar.HumanoidRootPart.CFrame = targetChar.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
                    Rayfield:Notify({ Title = "Teleported", Content = "Moved to " .. p.Name, Duration = 2 })
                    break
                end
            end
        end
   end,
})

local CustomPlatformSection = UtilTab:CreateSection("Custom Platform Controls")

local ViewPlatformToggle = UtilTab:CreateToggle({
   Name = "Make Platform Visible",
   CurrentValue = false,
   Flag = "ViewPlatformToggleFlag",
   Callback = function(Value)
        getgenv().PlatformVisible = Value
        if getgenv().FarmPart and getgenv().FarmPart.Parent then
            getgenv().FarmPart.Transparency = Value and 0 or 1
        end
   end,
})

local TexturePlatformToggle = UtilTab:CreateToggle({
   Name = "Apply Grid Texture to Platform",
   CurrentValue = false,
   Flag = "TexturePlatformToggleFlag",
   Callback = function(Value)
        getgenv().PlatformTexture = Value
        if getgenv().FarmPart and getgenv().FarmPart.Parent then
            local oldTex = getgenv().FarmPart:FindFirstChildOfClass("Texture")
            if oldTex then oldTex:Destroy() end
            if Value then
                local tex = Instance.new("Texture")
                tex.Texture = "rbxassetid://13110397577"
                tex.Face = Enum.NormalId.Top
                tex.Parent = getgenv().FarmPart
            end
        end
   end,
})

local ColorPlatformDropdown = UtilTab:CreateDropdown({
   Name = "Platform Neon Tint Color",
   Options = {"Dark Slate Gray", "Vibrant Cyan", "Lime Green", "Electric Pink", "Crimson Red", "Deep Purple", "Gold", "Pure White"},
   CurrentOption = {"Dark Slate Gray"},
   MultipleOptions = false,
   Flag = "ColorPlatformDropdownFlag",
   Callback = function(Option)
        local choice = Option[1]
        if choice == "Dark Slate Gray" then getgenv().PlatformColor = Color3.fromRGB(35, 37, 43)
        elseif choice == "Vibrant Cyan" then getgenv().PlatformColor = Color3.fromRGB(0, 230, 255)
        elseif choice == "Lime Green" then getgenv().PlatformColor = Color3.fromRGB(50, 255, 50)
        elseif choice == "Electric Pink" then getgenv().PlatformColor = Color3.fromRGB(255, 20, 147)
        elseif choice == "Crimson Red" then getgenv().PlatformColor = Color3.fromRGB(200, 0, 0)
        elseif choice == "Deep Purple" then getgenv().PlatformColor = Color3.fromRGB(130, 0, 255)
        elseif choice == "Gold" then getgenv().PlatformColor = Color3.fromRGB(255, 200, 0)
        elseif choice == "Pure White" then getgenv().PlatformColor = Color3.fromRGB(255, 255, 255)
        end
        if getgenv().FarmPart and getgenv().FarmPart.Parent then
            getgenv().FarmPart.Color = getgenv().PlatformColor
            getgenv().FarmPart.Material = choice == "Dark Slate Gray" and Enum.Material.Plastic or Enum.Material.Neon
        end
   end,
})

local ServerSection = UtilTab:CreateSection("Server Management")

local RejoinButton = UtilTab:CreateButton({
   Name = "Rejoin Current Server",
   Callback = function()
        local ts = game:GetService("TeleportService")
        local p = Players.LocalPlayer
        if #Players:GetPlayers() <= 1 then ts:Teleport(game.PlaceId, p) else ts:TeleportToPlaceInstance(game.PlaceId, game.JobId, p) end
   end,
})

local AntiAFKSection = UtilTab:CreateSection("Anti-Disconnect Protection")

local AntiAFKToggle = UtilTab:CreateToggle({
   Name = "Enable Anti-AFK Disconnect",
   CurrentValue = true,
   Flag = "AntiAFKToggleFlag",
   Callback = function(Value) getgenv().AntiAFK = Value end,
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
   end,
})

Rayfield:Notify({
   Title = "Script Loaded Successfully",
   Content = "All advanced systems active.",
   Duration = 4,
   Image = 4483362458,
})
