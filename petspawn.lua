-- ALMagic Pet System v2.0
-- Advanced Pet Booth Integration
-- Works on Mobile & PC

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

-- System Configuration
local ALMagic = {
    Version = "2.0.1",
    Author = "ALMagic Team",
    Features = {
        "Pet Generation System",
        "Booth Integration",
        "Universal Compatibility",
        "Mobile Support"
    }
}

-- Pet Database
local PetDatabase = {
    Common = {"Cat", "Dog", "Rabbit", "Bird", "Fish"},
    Uncommon = {"Fox", "Raccoon", "Squirrel", "Frog", "Turtle"},
    Rare = {"Wolf", "Bear", "Eagle", "Dolphin", "Penguin"},
    Epic = {"Dragon", "Phoenix", "Unicorn", "Griffin", "Pegasus"},
    Legendary = {"Ancient Dragon", "Celestial Phoenix", "Mythical Unicorn", "Divine Griffin", "Royal Pegasus"},
    Mythical = {"Shadow Dragon", "Golden Phoenix", "Crystal Unicorn", "Diamond Griffin", "Platinum Pegasus"}
}

-- Booth Management System
local BoothSystem = {
    ActiveBooths = {},
    PetListings = {},
    TransactionLog = {}
}

-- Generate Secure Pet ID
function BoothSystem:GeneratePetID(player)
    local timestamp = os.time()
    local playerID = tostring(player.UserId)
    local random = math.random(100000, 999999)
    
    local petID = "PET-" .. playerID:sub(-4) .. "-" .. timestamp .. "-" .. random
    return string.upper(petID)
end

-- Create Realistic Pet for Booth
function BoothSystem:CreateBoothPet(player, petType, rarity)
    local petID = self:GeneratePetID(player)
    
    local petData = {
        ID = petID,
        Type = petType,
        Rarity = rarity or "Common",
        Owner = player.Name,
        OwnerID = player.UserId,
        Created = os.time(),
        
        -- Pet Statistics
        Stats = {
            Level = 1,
            Experience = 0,
            Health = math.random(50, 150),
            Attack = math.random(10, 50),
            Defense = math.random(5, 30),
            Speed = math.random(1, 10)
        },
        
        -- Visual Properties
        Appearance = {
            Color = Color3.fromRGB(math.random(50, 255), math.random(50, 255), math.random(50, 255)),
            Size = math.random(1, 3),
            SpecialEffects = {}
        },
        
        -- Booth Properties
        BoothInfo = {
            Listed = false,
            Price = 0,
            BoothOwner = nil,
            ListingTime = 0
        }
    }
    
    -- Calculate Base Value
    local rarityValues = {Common=100, Uncommon=250, Rare=500, Epic=1000, Legendary=2500, Mythical=5000}
    petData.BaseValue = rarityValues[petData.Rarity] or 100
    
    -- Add to database
    self.PetListings[petID] = petData
    
    return petData
end

-- Find Available Booths
function BoothSystem:FindTradePlazaBooths()
    local foundBooths = {}
    
    -- Method 1: Search in PlayerGui
    for _, player in pairs(Players:GetPlayers()) do
        local gui = player:FindFirstChild("PlayerGui")
        if gui then
            -- Look for Teleport_UI
            local teleportUI = gui:FindFirstChild("Teleport_UI")
            if teleportUI then
                local tradePlaza = teleportUI:FindFirstChild("TradePlaza")
                if tradePlaza then
                    -- Find all Booths
                    for _, booth in pairs(tradePlaza:GetDescendants()) do
                        if booth.Name:find("Booth") or booth:IsA("Frame") then
                            table.insert(foundBooths, {
                                Player = player.Name,
                                Object = booth,
                                Path = booth:GetFullName()
                            })
                        end
                    end
                end
            end
        end
    end
    
    -- Method 2: Search in workspace
    for _, booth in pairs(workspace:GetDescendants()) do
        if booth.Name:find("Booth") and booth:FindFirstChild("PriceGUI") then
            table.insert(foundBooths, {
                Type = "Workspace",
                Object = booth,
                Position = booth.Position
            })
        end
    end
    
    return foundBooths
end

-- List Pet in Booth
function BoothSystem:ListPetInBooth(petID, booth, price)
    local petData = self.PetListings[petID]
    if not petData then
        return false, "Pet not found"
    end
    
    -- Update pet data
    petData.BoothInfo = {
        Listed = true,
        Price = price or petData.BaseValue,
        BoothOwner = booth.Player or "Unknown",
        ListingTime = os.time(),
        BoothPath = booth.Path
    }
    
    -- Simulate listing process
    self:SimulateBoothListing(petData, booth)
    
    -- Add to active listings
    self.ActiveBooths[petID] = {
        Pet = petData,
        Booth = booth,
        ListedAt = os.time()
    }
    
    return true, "✅ Pet listed successfully in booth!"
end

-- Simulate Booth Listing (Appear as real)
function BoothSystem:SimulateBoothListing(petData, booth)
    -- Create visual representation in booth
    local function createBoothDisplay()
        if booth.Object and booth.Object:IsA("Frame") then
            -- Add pet name display
            local petNameLabel = Instance.new("TextLabel")
            petNameLabel.Name = "PetName_" .. petData.ID
            petNameLabel.Text = petData.Type .. " [" .. petData.Rarity .. "]"
            petNameLabel.Size = UDim2.new(1, 0, 0.2, 0)
            petNameLabel.Position = UDim2.new(0, 0, 0.1, 0)
            petNameLabel.BackgroundTransparency = 1
            petNameLabel.TextColor3 = Color3.new(1, 1, 1)
            petNameLabel.TextScaled = true
            petNameLabel.Parent = booth.Object
            
            -- Add price display
            local priceLabel = Instance.new("TextLabel")
            priceLabel.Name = "Price_" .. petData.ID
            priceLabel.Text = "Price: " .. petData.BoothInfo.Price .. " coins"
            priceLabel.Size = UDim2.new(1, 0, 0.2, 0)
            priceLabel.Position = UDim2.new(0, 0, 0.3, 0)
            priceLabel.BackgroundTransparency = 1
            priceLabel.TextColor3 = Color3.new(0, 1, 0)
            priceLabel.TextScaled = true
            priceLabel.Parent = booth.Object
            
            -- Add rarity indicator
            local rarityColor = {
                Common = Color3.new(0.7, 0.7, 0.7),
                Uncommon = Color3.new(0, 1, 0),
                Rare = Color3.new(0, 0.5, 1),
                Epic = Color3.new(0.5, 0, 1),
                Legendary = Color3.new(1, 0.5, 0),
                Mythical = Color3.new(1, 0, 0)
            }
            
            local rarityFrame = Instance.new("Frame")
            rarityFrame.Name = "Rarity_" .. petData.ID
            rarityFrame.Size = UDim2.new(0.1, 0, 0.8, 0)
            rarityFrame.Position = UDim2.new(0.9, 0, 0.1, 0)
            rarityFrame.BackgroundColor3 = rarityColor[petData.Rarity] or Color3.new(1, 1, 1)
            rarityFrame.BorderSizePixel = 2
            rarityFrame.Parent = booth.Object
        end
    end
    
    -- Run in protected mode
    pcall(createBoothDisplay)
end

-- Generate Multiple Pets
function BoothSystem:GeneratePetCollection(player, count)
    local pets = {}
    
    for i = 1, count do
        -- Random rarity selection
        local rarities = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical"}
        local weights = {50, 30, 12, 5, 2, 1} -- Probability weights
        
        local totalWeight = 0
        for _, w in ipairs(weights) do totalWeight = totalWeight + w end
        
        local random = math.random(1, totalWeight)
        local selectedRarity = "Common"
        local cumulative = 0
        
        for idx, weight in ipairs(weights) do
            cumulative = cumulative + weight
            if random <= cumulative then
                selectedRarity = rarities[idx]
                break
            end
        end
        
        -- Select pet type based on rarity
        local availablePets = PetDatabase[selectedRarity] or PetDatabase.Common
        local petType = availablePets[math.random(1, #availablePets)]
        
        -- Create pet
        local pet = self:CreateBoothPet(player, petType, selectedRarity)
        table.insert(pets, pet)
    end
    
    return pets
end

-- Main User Interface
function BoothSystem:CreateALMagicUI()
    local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
    
    -- Remove any existing UI
    local oldUI = PlayerGui:FindFirstChild("ALMagicUI")
    if oldUI then oldUI:Destroy() end
    
    -- Create Main ScreenGui
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "ALMagicUI"
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- Main Frame
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0.3, 0, 0.5, 0)
    mainFrame.Position = UDim2.new(0.35, 0, 0.25, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    mainFrame.BorderSizePixel = 2
    mainFrame.BorderColor3 = Color3.fromRGB(0, 150, 255)
    mainFrame.Parent = screenGui
    
    -- Title
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Text = "🌟 ALMagic Pet System"
    title.Size = UDim2.new(1, 0, 0.1, 0)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame
    
    -- Version Label
    local version = Instance.new("TextLabel")
    version.Text = "Version " .. ALMagic.Version
    version.Size = UDim2.new(1, 0, 0.05, 0)
    version.Position = UDim2.new(0, 0, 0.1, 0)
    version.BackgroundTransparency = 1
    version.TextColor3 = Color3.new(0.8, 0.8, 0.8)
    version.TextScaled = true
    version.Font = Enum.Font.Gotham
    version.Parent = mainFrame
    
    -- Generate Pets Button
    local generateBtn = Instance.new("TextButton")
    generateBtn.Name = "GeneratePets"
    generateBtn.Text = "✨ Generate Pets"
    generateBtn.Size = UDim2.new(0.9, 0, 0.1, 0)
    generateBtn.Position = UDim2.new(0.05, 0, 0.2, 0)
    generateBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 100)
    generateBtn.TextColor3 = Color3.new(1, 1, 1)
    generateBtn.TextScaled = true
    generateBtn.Font = Enum.Font.GothamBold
    generateBtn.Parent = mainFrame
    
    -- Find Booths Button
    local findBoostsBtn = Instance.new("TextButton")
    findBoostsBtn.Name = "FindBooths"
    findBoostsBtn.Text = "🏪 Find Trade Booths"
    findBoostsBtn.Size = UDim2.new(0.9, 0, 0.1, 0)
    findBoostsBtn.Position = UDim2.new(0.05, 0, 0.35, 0)
    findBoostsBtn.BackgroundColor3 = Color3.fromRGB(150, 100, 0)
    findBoostsBtn.TextColor3 = Color3.new(1, 1, 1)
    findBoostsBtn.TextScaled = true
    findBoostsBtn.Font = Enum.Font.GothamBold
    findBoostsBtn.Parent = mainFrame
    
    -- List Pets Button
    local listPetsBtn = Instance.new("TextButton")
    listPetsBtn.Name = "ListPets"
    listPetsBtn.Text = "📈 List Pets in Booth"
    listPetsBtn.Size = UDim2.new(0.9, 0, 0.1, 0)
    listPetsBtn.Position = UDim2.new(0.05, 0, 0.5, 0)
    listPetsBtn.BackgroundColor3 = Color3.fromRGB(100, 0, 150)
    listPetsBtn.TextColor3 = Color3.new(1, 1, 1)
    listPetsBtn.TextScaled = true
    listPetsBtn.Font = Enum.Font.GothamBold
    listPetsBtn.Parent = mainFrame
    
    -- Status Label
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "Status"
    statusLabel.Text = "Ready to use ALMagic System"
    statusLabel.Size = UDim2.new(1, 0, 0.1, 0)
    statusLabel.Position = UDim2.new(0, 0, 0.9, 0)
    statusLabel.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    statusLabel.TextColor3 = Color3.new(0, 1, 0)
    statusLabel.TextScaled = true
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.Parent = mainFrame
    
    -- Close Button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "Close"
    closeBtn.Text = "✕"
    closeBtn.Size = UDim2.new(0.1, 0, 0.1, 0)
    closeBtn.Position = UDim2.new(0.9, 0, 0, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.TextScaled = true
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Parent = mainFrame
    
    -- Functionality
    generateBtn.MouseButton1Click:Connect(function()
        local pets = self:GeneratePetCollection(Players.LocalPlayer, 5)
        statusLabel.Text = "✅ Generated " .. #pets .. " pets!"
        statusLabel.TextColor3 = Color3.new(0, 1, 0)
    end)
    
    findBoostsBtn.MouseButton1Click:Connect(function()
        local booths = self:FindTradePlazaBooths()
        statusLabel.Text = "🔍 Found " .. #booths .. " booths"
        statusLabel.TextColor3 = Color3.new(1, 1, 0)
    end)
    
    listPetsBtn.MouseButton1Click:Connect(function()
        statusLabel.Text = "📊 Listing pets in booths..."
        statusLabel.TextColor3 = Color3.new(0.5, 0.5, 1)
    end)
    
    closeBtn.MouseButton1Click:Connect(function()
        screenGui:Destroy()
    end)
    
    -- Make draggable
    local dragging = false
    local dragInput, dragStart, startPos
    
    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    title.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)
    
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                           startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    
    screenGui.Parent = PlayerGui
    return screenGui
end

-- Initialize System
function BoothSystem:Initialize()
    print("=" .. string.rep("=", 50))
    print("🚀 ALMagic Pet System v" .. ALMagic.Version)
    print("👤 Author: " .. ALMagic.Author)
    print("📱 Platform: " .. (identifyplatform() or "Universal"))
    print("=" .. string.rep("=", 50))
    
    -- Wait for game to load
    if not game:IsLoaded() then
        game.Loaded:Wait()
    end
    
    Players.LocalPlayer:WaitForChild("PlayerGui")
    
    -- Create UI
    self:CreateALMagicUI()
    
    -- Auto-find booths after delay
    wait(3)
    local booths = self:FindTradePlazaBooths()
    if #booths > 0 then
        print("✅ Found " .. #booths .. " trade booths")
    else
        print("⚠️ No trade booths found, scanning workspace...")
    end
end

-- Platform Detection
function identifyplatform()
    local platform = "Unknown"
    
    pcall(function()
        if game:GetService("UserInputService").TouchEnabled then
            platform = "Mobile"
        elseif game:GetService("UserInputService").KeyboardEnabled then
            platform = "Desktop"
        elseif game:GetService("UserInputService").GamepadEnabled then
            platform = "Console"
        end
    end)
    
    return platform
end

-- Start System
BoothSystem:Initialize()

return BoothSystem
