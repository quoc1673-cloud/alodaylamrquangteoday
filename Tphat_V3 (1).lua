local Players       = game:GetService("Players")
local RunService    = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService  = game:GetService("TweenService")
local Lighting      = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local lp            = Players.LocalPlayer
local camera        = workspace.CurrentCamera

-- =============================================
-- // INTRO
-- =============================================
local screenGui = Instance.new("ScreenGui", game.CoreGui)
screenGui.Name = "TphatMain"
screenGui.DisplayOrder = 999
screenGui.ResetOnSpawn = false

local introLabel = Instance.new("TextLabel", screenGui)
introLabel.Size = UDim2.new(1, 0, 1, 0)
introLabel.BackgroundTransparency = 1
introLabel.Text = "Bà Su thích chơi game này"
introLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
introLabel.TextSize = 1
introLabel.Font = Enum.Font.SpecialElite
introLabel.TextTransparency = 1
task.spawn(function()
    for i = 1, 50 do introLabel.TextSize = i introLabel.TextTransparency = 1-(i/50) task.wait(0.01) end
    task.wait(1)
    for i = 1, 50 do introLabel.TextTransparency = i/50 task.wait(0.01) end
    introLabel:Destroy()
end)

-- =============================================
-- // UI LIBRARY
-- =============================================
local Library = loadstring(game:HttpGet('https://gist.githubusercontent.com/MjContiga1/6e2c779299e9bf3d3f9edb5bff97b2fb/raw/29b9f1cc215ad4e583271d1ad229f34c921553a8/Lib%2520ui%2520test.lua'))()
local window = Library:Window('Tphat')

-- =============================================
-- // MINIMIZE BUTTON
-- =============================================
local isMinimized = false
local libraryGui  = nil

local minGui = Instance.new("ScreenGui", game.CoreGui)
minGui.Name = "TphatMinimize"
minGui.DisplayOrder = 1001
minGui.ResetOnSpawn = false

local minBtn = Instance.new("TextButton", minGui)
minBtn.Size = UDim2.new(0, 36, 0, 36)
minBtn.Position = UDim2.new(0, 8, 0, 8)
minBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
minBtn.BackgroundTransparency = 0.1
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Text = "—"
minBtn.TextSize = 18
minBtn.Font = Enum.Font.GothamBold
minBtn.BorderSizePixel = 0
minBtn.Active = true
minBtn.Draggable = true
minBtn.ZIndex = 10
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 10)
local minStroke = Instance.new("UIStroke", minBtn)
minStroke.Color = Color3.fromRGB(80, 80, 80)
minStroke.Thickness = 1.5

local tooltip = Instance.new("TextLabel", minGui)
tooltip.Size = UDim2.new(0, 115, 0, 22)
tooltip.Position = UDim2.new(0, 50, 0, 15)
tooltip.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
tooltip.BackgroundTransparency = 0.5
tooltip.TextColor3 = Color3.fromRGB(200, 200, 200)
tooltip.Text = "Thu gọn UI"
tooltip.TextSize = 11
tooltip.Font = Enum.Font.Gotham
tooltip.BorderSizePixel = 0
tooltip.TextXAlignment = Enum.TextXAlignment.Left
tooltip.Visible = false
Instance.new("UICorner", tooltip).CornerRadius = UDim.new(0, 6)
Instance.new("UIPadding", tooltip).PaddingLeft = UDim.new(0, 6)

minBtn.MouseEnter:Connect(function()
    tooltip.Text = isMinimized and "Mở rộng UI" or "Thu gọn UI"
    tooltip.Visible = true
end)
minBtn.MouseLeave:Connect(function() tooltip.Visible = false end)

task.delay(0.5, function()
    for _, gui in pairs(game.CoreGui:GetChildren()) do
        if gui:IsA("ScreenGui") and not gui.Name:find("Tphat") and gui.Name ~= "RobloxGui" then
            libraryGui = gui
        end
    end
end)

local function setLibraryVisible(visible)
    if libraryGui then
        libraryGui.Enabled = visible
    else
        for _, gui in pairs(game.CoreGui:GetChildren()) do
            if gui:IsA("ScreenGui") and not gui.Name:find("Tphat")
            and gui.Name ~= "RobloxGui" and gui.Name ~= "RobloxLoadingGui" then
                gui.Enabled = visible
            end
        end
    end
end

minBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad)
    if isMinimized then
        minBtn.Text = "□"
        minStroke.Color = Color3.fromRGB(100, 200, 255)
        TweenService:Create(minBtn, tweenInfo, { BackgroundColor3 = Color3.fromRGB(0, 80, 160) }):Play()
        setLibraryVisible(false)
    else
        minBtn.Text = "—"
        minStroke.Color = Color3.fromRGB(80, 80, 80)
        TweenService:Create(minBtn, tweenInfo, { BackgroundColor3 = Color3.fromRGB(20, 20, 20) }):Play()
        setLibraryVisible(true)
    end
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        minBtn.MouseButton1Click:Fire()
    end
end)

-- =============================================
-- // TABS
-- =============================================
local espTab    = window:Tab('ESP')
local hbTab     = window:Tab('Hitbox')
local farmTab   = window:Tab('Tree Farm')
local bringTab  = window:Tab('Bring Items')
local lpTab     = window:Tab('Local Player')
local miscTab   = window:Tab('Misc')

-- =============================================
-- // STATE & SETTINGS
-- =============================================
local espSettings   = { Cultist=false, WolfBear=false, Deer=false, Owl=false, LostChild=false, Fuels=false, Foods=false, Chests=false }
local hbSize        = 2
local hbEnabled     = false
local infJump       = false
local noclipConn    = nil
local highlightCount = 0
local MAX_HIGHLIGHTS = 40
local showDistanceESP = true
local treeFarmEnabled = false

-- Danh sách tên quái vật chuẩn xác
local MobsLists = {
    Cultist = {"Cultist", "Darkstring Cultist", "Shadow Cultist"},
    WolfBear = {"Alpha Wolf", "Bear", "Mossy Wolf", "Wolf", "Arctic Fox"},
    Deer = {"Deer"},
    Owl = {"Owl"},
    LostChild = {"Lost Child", "Lost Child2", "Lost Child3"}
}

-- Danh sách rương chuẩn xác
local ChestsList = {
    "Item Chest", "Item Chest2", "Item Chest3", "Item Chest4", "Item Chest5", "Item Chest6",
    "StoneChest", "StoneChest1", "StoneChest2", "Stronghold Diamond Chest", "Mossy Chest"
}

-- Hàm check tên trong list
local function isNameInList(name, list)
    for _, v in pairs(list) do
        if name == v then return true end
    end
    return false
end

-- =============================================
-- // NOTIFY
-- =============================================
local function notify(title, text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title, Text = text, Duration = 2
        })
    end)
end

-- =============================================
-- // ESP CORE (Tối ưu không lag)
-- =============================================
local function createESP(obj, color, nameText, isWarning, dist)
    if obj:FindFirstChild("Tphat_ESP") then
        local bb = obj:FindFirstChild("Tphat_Tag")
        if bb and showDistanceESP then
            local lbl = bb:FindFirstChildOfClass("TextLabel")
            if lbl then
                local pre = isWarning and "⚠️ " or ""
                local ds = dist and (" ["..math.floor(dist).."m]") or ""
                lbl.Text = pre..nameText..ds
            end
        end
        return
    end
    if highlightCount >= MAX_HIGHLIGHTS then return end
    highlightCount += 1

    local highlight = Instance.new("Highlight")
    highlight.Name = "Tphat_ESP"
    highlight.FillColor = color
    highlight.OutlineColor = Color3.new(1,1,1)
    highlight.FillTransparency = 0.5
    highlight.Parent = obj

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "Tphat_Tag"
    billboard.Adornee = obj
    billboard.Size = UDim2.new(0, 120, 0, 25)
    billboard.StudsOffset = Vector3.new(0, 2, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = obj

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, 0, 1, 0)
    local pre = isWarning and "⚠️ " or ""
    local ds = dist and (" ["..math.floor(dist).."m]") or ""
    label.Text = pre..nameText..ds
    label.TextColor3 = isWarning and Color3.fromRGB(255,0,0) or color
    label.TextStrokeTransparency = 0.5
    label.TextSize = 10
    label.Font = Enum.Font.SourceSansBold
    label.Parent = billboard

    task.spawn(function()
        while obj and obj.Parent and highlight and highlight.Parent do
            local hum = obj:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health <= 0 then break end
            task.wait(1)
        end
        pcall(function() highlight:Destroy() end)
        pcall(function() billboard:Destroy() end)
        highlightCount = math.max(0, highlightCount - 1)
    end)
end

local function clearESP(categoryList)
    for _, v in pairs(workspace:GetDescendants()) do
        if (v.Name == "Tphat_ESP" or v.Name == "Tphat_Tag") then
            local p = v.Parent
            if p and isNameInList(p.Name, categoryList) then v:Destroy() end
        end
    end
end

local function clearESPString(str)
    for _, v in pairs(workspace:GetDescendants()) do
        if (v.Name == "Tphat_ESP" or v.Name == "Tphat_Tag") then
            local p = v.Parent
            if p and p.Name:lower():find(str:lower()) then v:Destroy() end
        end
    end
end

-- =============================================
-- // LOOP ESP + HITBOX (Chỉ quét workspace.Characters)
-- =============================================
task.spawn(function()
    while true do
        pcall(function()
            local char = lp.Character
            if not (char and char:FindFirstChild("HumanoidRootPart")) then return end
            local myPos = char.HumanoidRootPart.Position

            local charFolder = workspace:FindFirstChild("Characters")
            if charFolder then
                for _, v in pairs(charFolder:GetChildren()) do
                    if v == char then continue end
                    if not v:IsA("Model") then continue end

                    local hrp = v:FindFirstChild("HumanoidRootPart")
                        or v:FindFirstChild("RootPart")
                        or v.PrimaryPart
                        or v:FindFirstChildWhichIsA("BasePart")
                    if not hrp then continue end

                    local hum = v:FindFirstChildOfClass("Humanoid")
                    local isAlive = (hum == nil) or (hum.Health > 0)
                    if not isAlive then continue end

                    local dist = (myPos - hrp.Position).Magnitude
                    if dist > 400 then continue end

                    -- Logic ESP Quái chính xác 100%
                    if espSettings.Cultist and isNameInList(v.Name, MobsLists.Cultist) then
                        createESP(v, Color3.fromRGB(255,0,0), v.Name, false, dist)
                    elseif espSettings.WolfBear and isNameInList(v.Name, MobsLists.WolfBear) then
                        createESP(v, Color3.fromRGB(170,0,255), v.Name, false, dist)
                    elseif espSettings.Deer and isNameInList(v.Name, MobsLists.Deer) then
                        createESP(v, Color3.fromRGB(0,255,0), v.Name, false, dist)
                    elseif espSettings.Owl and isNameInList(v.Name, MobsLists.Owl) then
                        createESP(v, Color3.fromRGB(255,165,0), v.Name, false, dist)
                    elseif espSettings.LostChild and isNameInList(v.Name, MobsLists.LostChild) then
                        createESP(v, Color3.fromRGB(0, 255, 255), v.Name, true, dist)
                    end

                    -- =============================================
                    -- HITBOX 3D (Đánh được từ trên trời / dưới đất)
                    -- =============================================
                    if not isNameInList(v.Name, MobsLists.LostChild) then -- Bỏ qua ma không có hitbox
                        local realHRP = v:FindFirstChild("HumanoidRootPart")
                        if realHRP then
                            if hbEnabled then
                                -- Mở rộng đều 3 trục (X, Y, Z) để chém được từ mọi góc
                                local targetSize = Vector3.new(hbSize, hbSize, hbSize)
                                
                                if realHRP.Size ~= targetSize then
                                    realHRP.Size = targetSize
                                    realHRP.Transparency = 1 
                                    realHRP.CanCollide = false
                                    realHRP.CastShadow = false 
                                    pcall(function() realHRP.Massless = true end)
                                end
                                
                                local hbTag = realHRP:FindFirstChild("Tphat_HBTag")
                                if not hbTag then
                                    hbTag = Instance.new("BillboardGui")
                                    hbTag.Name = "Tphat_HBTag"
                                    hbTag.Size = UDim2.new(0, 100, 0, 20)
                                    hbTag.StudsOffset = Vector3.new(0, 4, 0) 
                                    hbTag.AlwaysOnTop = true
                                    
                                    local lbl = Instance.new("TextLabel", hbTag)
                                    lbl.Name = "TextLabel"
                                    lbl.BackgroundTransparency = 1
                                    lbl.Size = UDim2.new(1, 0, 1, 0)
                                    lbl.TextColor3 = Color3.fromRGB(255, 150, 255)
                                    lbl.TextStrokeTransparency = 0.2
                                    lbl.TextSize = 11
                                    lbl.Font = Enum.Font.SourceSansBold
                                    
                                    hbTag.Parent = realHRP
                                end
                                if hbTag:FindFirstChild("TextLabel") then
                                    hbTag.TextLabel.Text = "Hitbox: " .. tostring(hbSize)
                                end
                            else
                                if realHRP.Size.X > 5 then
                                    realHRP.Size = Vector3.new(2, 2, 1) 
                                    pcall(function() realHRP.Massless = false end)
                                end
                                local hbTag = realHRP:FindFirstChild("Tphat_HBTag")
                                if hbTag then hbTag:Destroy() end
                            end
                        end
                    end
                end
            end
        end)
        task.wait(1)
    end
end)

-- =============================================
-- // LOOP ESP ITEMS & CHESTS (Chỉ quét workspace.Items)
-- =============================================
task.spawn(function()
    while true do
        pcall(function()
            local itemsFolder = workspace:FindFirstChild("Items")
            if itemsFolder then
                for _, v in pairs(itemsFolder:GetChildren()) do
                    local n = v.Name:lower()
                    -- Nhiên liệu & Đồ ăn
                    if espSettings.Fuels and (n:find("coal") or n:find("gas") or n:find("fuel") or n:find("oil") or n:find("log")) then
                        createESP(v, Color3.fromRGB(255,255,0), v.Name, false, nil)
                    elseif espSettings.Foods and (n:find("morsel") or n:find("steak") or n:find("meat")) then
                        createESP(v, Color3.fromRGB(255,100,0), v.Name, false, nil)
                    end
                    
                    -- Rương chính xác 100%
                    if espSettings.Chests and isNameInList(v.Name, ChestsList) then
                        createESP(v, Color3.fromRGB(255, 215, 0), v.Name, false, nil)
                    end
                end
            end
        end)
        task.wait(1.5)
    end
end)

-- =============================================
-- // ESP TOGGLES
-- =============================================
espTab:Toggle('Cultist (Đồ tể)', false, function(state)
    espSettings.Cultist = state
    if not state then clearESP(MobsLists.Cultist) end
end)
espTab:Toggle('Wolf & Bear (Thú dữ)', false, function(state)
    espSettings.WolfBear = state
    if not state then clearESP(MobsLists.WolfBear) end
end)
espTab:Toggle('Deer (Nai)', false, function(state)
    espSettings.Deer = state
    if not state then clearESP(MobsLists.Deer) end
end)
espTab:Toggle('Owl (Cú)', false, function(state)
    espSettings.Owl = state
    if not state then clearESP(MobsLists.Owl) end
end)
espTab:Toggle('Lost Child (Bóng ma)', false, function(state)
    espSettings.LostChild = state
    if not state then clearESP(MobsLists.LostChild) end
end)
espTab:Toggle('Fuels (Than, Xăng, Củi)', false, function(state)
    espSettings.Fuels = state
    if not state then clearESPString("Coal") clearESPString("Fuel") clearESPString("Log") clearESPString("Gas") end
end)
espTab:Toggle('Foods (Thịt, Steak)', false, function(state)
    espSettings.Foods = state
    if not state then clearESPString("Morsel") clearESPString("Steak") end
end)
espTab:Toggle('All Chests (Rương)', false, function(state)
    espSettings.Chests = state
    if not state then clearESP(ChestsList) end
end)
espTab:Toggle('Hiện khoảng cách', true, function(state)
    showDistanceESP = state
end)

-- =============================================
-- // HITBOX TOGGLES
-- =============================================
hbTab:Toggle("Enable Hitbox", false, function(state) hbEnabled = state end)
hbTab:Slider("Hitbox Size", 1, 200, 2, function(val) hbSize = val end) -- Đã nâng lên 200

-- =============================================
-- // TREE FARM (Fix siêu chống kẹt)
-- =============================================
local ignoredTrees = {}

farmTab:Toggle('Auto Tree Farm', false, function(state)
    treeFarmEnabled = state
    notify("Farm", "Auto Tree Farm: "..(state and "ON ✅" or "OFF ❌"))
end)

task.spawn(function()
    while true do
        pcall(function()
            if not treeFarmEnabled then return end
            local char = lp.Character
            if not (char and char:FindFirstChild("HumanoidRootPart")) then return end
            local myPos = char.HumanoidRootPart.Position

            local nearestTree = nil
            local minDistance = math.huge

            local foliage = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Foliage")
            if foliage then
                for _, v in pairs(foliage:GetChildren()) do
                    if v.Name == "Small Tree" then
                        local trunk = v:FindFirstChild("Trunk")
                        
                        -- CƠ CHẾ KIỂM TRA NGHIÊM NGẶT: Phải có part Trunk vật lý, không tàng hình, không bị ném đi đâu xa (0,0,0)
                        local isIgnored = ignoredTrees[v] and (os.time() < ignoredTrees[v])
                        local isValidPart = trunk and trunk:IsA("BasePart") and trunk.Transparency < 1
                        
                        if isValidPart and not isIgnored then
                            -- Check xem tọa độ thân cây có bị lỗi rớt xuống hư không không
                            if trunk.Position.Magnitude > 10 then 
                                local dist = (trunk.Position - myPos).Magnitude
                                if dist < minDistance then
                                    minDistance = dist
                                    nearestTree = v
                                end
                            end
                        end
                    end
                end
            end

            if nearestTree then
                local currentTrunk = nearestTree:FindFirstChild("Trunk")
                if currentTrunk then
                    char.HumanoidRootPart.CFrame = currentTrunk.CFrame * CFrame.new(0, 0, 3)
                    task.wait(0.2)

                    local elapsed = 0
                    local vim = game:GetService("VirtualInputManager")

                    while nearestTree and nearestTree.Parent and treeFarmEnabled and elapsed < 10 do
                        local checkTrunk = nearestTree:FindFirstChild("Trunk")
                        if not checkTrunk or checkTrunk.Transparency >= 1 then break end

                        pcall(function()
                            vim:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                            task.wait(0.05)
                            vim:SendMouseButtonEvent(0, 0, 0, false, game, 0)
                        end)

                        pcall(function()
                            local tool = char:FindFirstChildOfClass("Tool")
                            if tool then
                                local trunkPos = checkTrunk.Position
                                char.HumanoidRootPart.CFrame = CFrame.lookAt(char.HumanoidRootPart.Position, trunkPos)
                                for _, obj in pairs(tool:GetDescendants()) do
                                    if obj:IsA("RemoteEvent") then
                                        pcall(function() obj:FireServer(trunkPos) end)
                                    end
                                end
                            end
                        end)

                        task.wait(0.3)
                        elapsed += 0.35
                    end

                    -- Khóa cây 120s dù có thành công hay kẹt
                    ignoredTrees[nearestTree] = os.time() + 120
                    task.wait(0.3)
                end
            end
        end)
        task.wait(0.5)
    end
end)

-- =============================================
-- // AUTO FARM FOOD (Thỏ, Sói, Hươu)
-- =============================================
local foodFarmEnabled = false

farmTab:Toggle('Auto Farm Food (Thỏ/Sói/Hươu)', false, function(state)
    foodFarmEnabled = state
    notify("Farm", "Auto Farm Food: "..(state and "ON ✅" or "OFF ❌"))
end)

task.spawn(function()
    while true do
        pcall(function()
            if not foodFarmEnabled then return end
            local char = lp.Character
            if not (char and char:FindFirstChild("HumanoidRootPart")) then return end
            local myPos = char.HumanoidRootPart.Position

            local target    = nil
            local targetHRP = nil
            local targetHum = nil
            local nearestDist = math.huge

            local charFolder = workspace:FindFirstChild("Characters")
            if charFolder then
                for _, v in pairs(charFolder:GetChildren()) do
                    if v.Name == "Bunny" and v:IsA("Model") then
                        local hrp = v:FindFirstChild("HumanoidRootPart") or v:FindFirstChild("RootPart")
                        local hum = v:FindFirstChildOfClass("Humanoid")
                        local alive = (hum == nil) or (hum.Health > 0)
                        if hrp and alive then
                            local dist = (myPos - hrp.Position).Magnitude
                            if dist < nearestDist then
                                nearestDist = dist
                                target    = v
                                targetHRP = hrp
                                targetHum = hum
                            end
                        end
                    end
                end
            end
            if not target then return end

            pcall(function()
                targetHRP.Size = Vector3.new(8, 8, 8)
                targetHRP.Transparency = 0.7
                targetHRP.CanCollide = false
            end)

            char.HumanoidRootPart.CFrame = CFrame.new(targetHRP.Position + Vector3.new(0, 0.5, 2), targetHRP.Position)

            local elapsed   = 0
            local TIMEOUT   = 7  
            local CHASE_DIST = 5 

            while elapsed < TIMEOUT and foodFarmEnabled do
                if not (target and target.Parent) then break end
                if targetHum and targetHum.Health <= 0 then break end

                local c = lp.Character
                if not (c and c:FindFirstChild("HumanoidRootPart")) then break end

                local myCurrentPos = c.HumanoidRootPart.Position
                local bunnyPos     = targetHRP.Position
                local gap          = (myCurrentPos - bunnyPos).Magnitude

                if gap > CHASE_DIST then
                    c.HumanoidRootPart.CFrame = CFrame.new(bunnyPos + Vector3.new(0, 0.5, 2), bunnyPos)
                end

                pcall(function()
                    c.HumanoidRootPart.CFrame = CFrame.lookAt(c.HumanoidRootPart.Position, bunnyPos)
                end)

                pcall(function()
                    local vim = game:GetService("VirtualInputManager")
                    vim:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                    task.wait(0.04)
                    vim:SendMouseButtonEvent(0, 0, 0, false, game, 0)
                end)

                pcall(function()
                    local tool = c:FindFirstChildOfClass("Tool")
                    if tool then
                        for _, obj in pairs(tool:GetDescendants()) do
                            if obj:IsA("RemoteEvent") then
                                pcall(function() obj:FireServer(bunnyPos) end)
                            end
                        end
                    end
                end)

                task.wait(0.3)
                elapsed += 0.3
            end
            task.wait(0.6)
        end)
        task.wait(0.1)
    end
end)

-- =============================================
-- // BRING ITEMS (Server Replicated - Mọi người đều lấy được)
-- =============================================
local function bring(list)
    pcall(function()
        local char = lp.Character
        if not (char and char:FindFirstChild("HumanoidRootPart")) then return end
        local hrpCFrame = char.HumanoidRootPart.CFrame
        local remote = ReplicatedStorage:FindFirstChild("RequestStartDraggingItem", true)
        
        local count = 0
        local itemsFolder = workspace:FindFirstChild("Items")
        if itemsFolder then
            for _, v in pairs(itemsFolder:GetChildren()) do
                local n = v.Name:lower()
                for _, m in pairs(list) do
                    if n:find(m:lower()) then
                        local part = v:IsA("BasePart") and v or v:FindFirstChildWhichIsA("BasePart", true)
                        if part then
                            -- Tản đồ vật ra xung quanh để không bị kẹt vào nhau
                            local offsetX = math.random(-4, 4)
                            local offsetZ = math.random(-4, 4)
                            
                            -- Đưa vật phẩm về và triệt tiêu động năng để nó rơi yên tại chỗ
                            part.CFrame = hrpCFrame * CFrame.new(offsetX, 0.5, offsetZ)
                            part.Velocity = Vector3.new(0,0,0)
                            
                            -- Gửi tín hiệu đến Server để Client khác cũng tương tác được
                            if remote then 
                                task.spawn(function() remote:FireServer(v) end) 
                            end
                            count += 1
                        end
                    end
                end
            end
        end
        notify("Bring", "Đã kéo "..count.." vật phẩm! Ai cũng lấy được.")
    end)
end

bringTab:Button('Bring Logs', function() bring({"log"}) end)
bringTab:Button('Bring Fuels', function() bring({"coal", "fuel canister", "log", "chair"}) end)
bringTab:Button('Bring Food', function() bring({"morsel", "steak", "meat"}) end)
bringTab:Button('Bring Medical', function() bring({"medkit", "bandage"}) end)
bringTab:Button('Bring Metal', function() bring({"bolt", "sheet metal", "ufo junk", "ufo component", "broken fan", "old radio", "broken microwave", "tyre", "metal chair", "old car engine", "washing machine", "cultist experiment", "cultist prototype", "ufo scrap"}) end)

-- =============================================
-- // LOCAL PLAYER
-- =============================================
lpTab:Toggle("Noclip", false, function(state)
    if state then
        noclipConn = RunService.Stepped:Connect(function()
            local char = lp.Character
            if char then
                for _, v in pairs(char:GetDescendants()) do
                    if v:IsA("BasePart") and v.CanCollide then v.CanCollide = false end
                end
            end
        end)
    else
        if noclipConn then noclipConn:Disconnect() noclipConn = nil end
    end
end)

-- =============================================
-- // TELEPORT (LeftAlt + Click / Mobile Button)
-- =============================================
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local shiftTpEnabled = false
local mobileTpMode   = false
local mouse = lp:GetMouse()

local mobileGui = Instance.new("ScreenGui", game.CoreGui)
mobileGui.Name = "TphatMobileTP"
mobileGui.DisplayOrder = 999
mobileGui.ResetOnSpawn = false
mobileGui.Enabled = false

local tpBtn = Instance.new("TextButton", mobileGui)
tpBtn.Size = UDim2.new(0, 70, 0, 70)
tpBtn.Position = UDim2.new(1, -85, 0.5, -35)
tpBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
tpBtn.BackgroundTransparency = 0.2
tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
tpBtn.Text = "⚡TP"
tpBtn.TextSize = 16
tpBtn.Font = Enum.Font.GothamBold
tpBtn.BorderSizePixel = 0
tpBtn.Active = true
tpBtn.Draggable = true
Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 14)
local tpStroke = Instance.new("UIStroke", tpBtn)
tpStroke.Color = Color3.fromRGB(100, 200, 255)
tpStroke.Thickness = 2

local stateLabel = Instance.new("TextLabel", mobileGui)
stateLabel.Size = UDim2.new(0, 150, 0, 22)
stateLabel.Position = UDim2.new(1, -160, 0.5, 42)
stateLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
stateLabel.BackgroundTransparency = 0.4
stateLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
stateLabel.Text = "Tap nút → tap vị trí"
stateLabel.TextSize = 11
stateLabel.Font = Enum.Font.Gotham
stateLabel.BorderSizePixel = 0
Instance.new("UICorner", stateLabel).CornerRadius = UDim.new(0, 8)

local function doTeleport(pos)
    pcall(function()
        local char = lp.Character
        if char then char:MoveTo(pos) end
    end)
end

local function resetMobileBtn()
    mobileTpMode = false
    tpBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    tpStroke.Color = Color3.fromRGB(100, 200, 255)
    tpBtn.Text = "⚡TP"
    stateLabel.Text = "Tap nút → tap vị trí"
    stateLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
end

tpBtn.MouseButton1Click:Connect(function()
    if not shiftTpEnabled then return end
    mobileTpMode = not mobileTpMode
    if mobileTpMode then
        tpBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 200)
        tpStroke.Color = Color3.fromRGB(255, 255, 100)
        tpBtn.Text = "🎯TAP"
        stateLabel.Text = "Tap vị trí để TP!"
        stateLabel.TextColor3 = Color3.fromRGB(255, 230, 50)
    else
        resetMobileBtn()
    end
end)

UserInputService.TouchTapInWorld:Connect(function(pos, processed)
    if not shiftTpEnabled or not mobileTpMode or processed then return end
    pcall(function()
        local unitRay = camera:ScreenPointToRay(pos.X, pos.Y)
        local result = workspace:Raycast(unitRay.Origin, unitRay.Direction * 1000)
        if result then doTeleport(result.Position) resetMobileBtn() end
    end)
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp or not shiftTpEnabled or isMobile then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1
    and UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) then
        doTeleport(mouse.Hit.p)
    end
end)

lpTab:Toggle("⚡ Teleport", false, function(state)
    shiftTpEnabled = state
    if isMobile then
        mobileGui.Enabled = state
        resetMobileBtn()
        notify("Teleport", state and "ON ✅ Nhấn ⚡TP → tap vị trí" or "OFF ❌")
    else
        notify("Teleport", state and "ON ✅ LeftAlt + Click để TP" or "OFF ❌")
    end
end)

-- =============================================
-- // MISC
-- =============================================
miscTab:Button('Teleport to SpawnLocation', function()
    pcall(function()
        local spawnLoc = workspace.Map.SpawnLocation
        if spawnLoc then lp.Character:MoveTo(spawnLoc.Position) end
    end)
end)

miscTab:Toggle('☀️ Fullbright + Clear Fog', false, function(state)
    pcall(function()
        if state then
            for _, v in pairs(Lighting:GetChildren()) do
                if v:IsA("Atmosphere")
                or v:IsA("ColorCorrectionEffect")
                or v:IsA("BloomEffect")
                or v:IsA("BlurEffect")
                or v:IsA("SunRaysEffect")
                or v:IsA("DepthOfFieldEffect") then
                    v:Destroy()
                end
            end
            if workspace.Map:FindFirstChild("Boundaries") then
                workspace.Map.Boundaries:Destroy()
            end
            Lighting.Brightness    = 2
            Lighting.ClockTime     = 14
            Lighting.GlobalShadows = false
            Lighting.FogEnd        = 100000
            Lighting.FogStart      = 100000
        else
            Lighting.Brightness    = 1
            Lighting.ClockTime     = 14
            Lighting.GlobalShadows = true
            Lighting.FogEnd        = 100000
            Lighting.FogStart      = 0
        end
        notify("Misc", "Fullbright + Clear Fog: "..(state and "ON ✅" or "OFF ❌"))
    end)
end)

-- =============================================
-- // FLY GUI V3 by XNEO (Giữ nguyên gốc)
-- =============================================
local main = Instance.new("ScreenGui")
local Frame = Instance.new("Frame")
local up = Instance.new("TextButton")
local down = Instance.new("TextButton")
local onof = Instance.new("TextButton")
local TextLabel = Instance.new("TextLabel")
local plus = Instance.new("TextButton")
local speed = Instance.new("TextLabel")
local mine = Instance.new("TextButton")
local closebutton = Instance.new("TextButton")
local mini = Instance.new("TextButton")
local mini2 = Instance.new("TextButton")

main.Name = "main"
main.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
main.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
main.ResetOnSpawn = false

Frame.Parent = main
Frame.BackgroundColor3 = Color3.fromRGB(163, 255, 137)
Frame.BorderColor3 = Color3.fromRGB(103, 221, 213)
Frame.Position = UDim2.new(0.100320168, 0, 0.379746825, 0)
Frame.Size = UDim2.new(0, 190, 0, 57)

up.Name = "up"
up.Parent = Frame
up.BackgroundColor3 = Color3.fromRGB(79, 255, 152)
up.Size = UDim2.new(0, 44, 0, 28)
up.Font = Enum.Font.SourceSans
up.Text = "UP"
up.TextColor3 = Color3.fromRGB(0, 0, 0)
up.TextSize = 14.000

down.Name = "down"
down.Parent = Frame
down.BackgroundColor3 = Color3.fromRGB(215, 255, 121)
down.Position = UDim2.new(0, 0, 0.491228074, 0)
down.Size = UDim2.new(0, 44, 0, 28)
down.Font = Enum.Font.SourceSans
down.Text = "DOWN"
down.TextColor3 = Color3.fromRGB(0, 0, 0)
down.TextSize = 14.000

onof.Name = "onof"
onof.Parent = Frame
onof.BackgroundColor3 = Color3.fromRGB(255, 249, 74)
onof.Position = UDim2.new(0.702823281, 0, 0.491228074, 0)
onof.Size = UDim2.new(0, 56, 0, 28)
onof.Font = Enum.Font.SourceSans
onof.Text = "fly"
onof.TextColor3 = Color3.fromRGB(0, 0, 0)
onof.TextSize = 14.000

TextLabel.Parent = Frame
TextLabel.BackgroundColor3 = Color3.fromRGB(242, 60, 255)
TextLabel.Position = UDim2.new(0.469327301, 0, 0, 0)
TextLabel.Size = UDim2.new(0, 100, 0, 28)
TextLabel.Font = Enum.Font.SourceSans
TextLabel.Text = "BAY NHƯ CHIM"
TextLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
TextLabel.TextScaled = true
TextLabel.TextSize = 14.000
TextLabel.TextWrapped = true

plus.Name = "plus"
plus.Parent = Frame
plus.BackgroundColor3 = Color3.fromRGB(133, 145, 255)
plus.Position = UDim2.new(0.231578946, 0, 0, 0)
plus.Size = UDim2.new(0, 45, 0, 28)
plus.Font = Enum.Font.SourceSans
plus.Text = "+"
plus.TextColor3 = Color3.fromRGB(0, 0, 0)
plus.TextScaled = true
plus.TextSize = 14.000
plus.TextWrapped = true

speed.Name = "speed"
speed.Parent = Frame
speed.BackgroundColor3 = Color3.fromRGB(255, 85, 0)
speed.Position = UDim2.new(0.468421042, 0, 0.491228074, 0)
speed.Size = UDim2.new(0, 44, 0, 28)
speed.Font = Enum.Font.SourceSans
speed.Text = "1"
speed.TextColor3 = Color3.fromRGB(0, 0, 0)
speed.TextScaled = true
speed.TextSize = 14.000
speed.TextWrapped = true

mine.Name = "mine"
mine.Parent = Frame
mine.BackgroundColor3 = Color3.fromRGB(123, 255, 247)
mine.Position = UDim2.new(0.231578946, 0, 0.491228074, 0)
mine.Size = UDim2.new(0, 45, 0, 29)
mine.Font = Enum.Font.SourceSans
mine.Text = "-"
mine.TextColor3 = Color3.fromRGB(0, 0, 0)
mine.TextScaled = true
mine.TextSize = 14.000
mine.TextWrapped = true

closebutton.Name = "Close"
closebutton.Parent = main.Frame
closebutton.BackgroundColor3 = Color3.fromRGB(225, 25, 0)
closebutton.Font = "SourceSans"
closebutton.Size = UDim2.new(0, 45, 0, 28)
closebutton.Text = "X"
closebutton.TextSize = 30
closebutton.Position =  UDim2.new(0, 0, -1, 27)

mini.Name = "minimize"
mini.Parent = main.Frame
mini.BackgroundColor3 = Color3.fromRGB(192, 150, 230)
mini.Font = "SourceSans"
mini.Size = UDim2.new(0, 45, 0, 28)
mini.Text = "-"
mini.TextSize = 40
mini.Position = UDim2.new(0, 44, -1, 27)

mini2.Name = "minimize2"
mini2.Parent = main.Frame
mini2.BackgroundColor3 = Color3.fromRGB(192, 150, 230)
mini2.Font = "SourceSans"
mini2.Size = UDim2.new(0, 45, 0, 28)
mini2.Text = "+"
mini2.TextSize = 40
mini2.Position = UDim2.new(0, 44, -1, 57)
mini2.Visible = false

speeds = 1

local speaker = game:GetService("Players").LocalPlayer

local chr = game.Players.LocalPlayer.Character
local hum = chr and chr:FindFirstChildWhichIsA("Humanoid")

nowe = false

game:GetService("StarterGui"):SetCore("SendNotification", { 
	Title = "FLY GUI V3";
	Text = "BY XNEO";
	Icon = "rbxthumb://type=Asset&id=5107182114&w=150&h=150"})
Duration = 5;

Frame.Active = true -- main = gui
Frame.Draggable = true

onof.MouseButton1Down:connect(function()

	if nowe == true then
		nowe = false

		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Flying,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Freefall,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Landed,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Running,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.RunningNoPhysics,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.StrafingNoPhysics,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming,true)
		speaker.Character.Humanoid:ChangeState(Enum.HumanoidStateType.RunningNoPhysics)
	else 
		nowe = true



		for i = 1, speeds do
			spawn(function()

				local hb = game:GetService("RunService").Heartbeat	


				tpwalking = true
				local chr = game.Players.LocalPlayer.Character
				local hum = chr and chr:FindFirstChildWhichIsA("Humanoid")
				while tpwalking and hb:Wait() and chr and hum and hum.Parent do
					if hum.MoveDirection.Magnitude > 0 then
						chr:TranslateBy(hum.MoveDirection)
					end
				end

			end)
		end
		game.Players.LocalPlayer.Character.Animate.Disabled = true
		local Char = game.Players.LocalPlayer.Character
		local Hum = Char:FindFirstChildOfClass("Humanoid") or Char:FindFirstChildOfClass("AnimationController")

		for i,v in next, Hum:GetPlayingAnimationTracks() do
			v:AdjustSpeed(0)
		end
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Flying,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Freefall,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Landed,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Running,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.RunningNoPhysics,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.StrafingNoPhysics,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming,false)
		speaker.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Swimming)
	end




	if game:GetService("Players").LocalPlayer.Character:FindFirstChildOfClass("Humanoid").RigType == Enum.HumanoidRigType.R6 then



		local plr = game.Players.LocalPlayer
		local torso = plr.Character.Torso
		local flying = true
		local deb = true
		local ctrl = {f = 0, b = 0, l = 0, r = 0}
		local lastctrl = {f = 0, b = 0, l = 0, r = 0}
		local maxspeed = 50
		local speed = 0


		local bg = Instance.new("BodyGyro", torso)
		bg.P = 9e4
		bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
		bg.cframe = torso.CFrame
		local bv = Instance.new("BodyVelocity", torso)
		bv.velocity = Vector3.new(0,0.1,0)
		bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
		if nowe == true then
			plr.Character.Humanoid.PlatformStand = true
		end
		while nowe == true or game:GetService("Players").LocalPlayer.Character.Humanoid.Health == 0 do
			game:GetService("RunService").RenderStepped:Wait()

			if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
				speed = speed+.5+(speed/maxspeed)
				if speed > maxspeed then
					speed = maxspeed
				end
			elseif not (ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0) and speed ~= 0 then
				speed = speed-1
				if speed < 0 then
					speed = 0
				end
			end
			if (ctrl.l + ctrl.r) ~= 0 or (ctrl.f + ctrl.b) ~= 0 then
				bv.velocity = ((game.Workspace.CurrentCamera.CoordinateFrame.lookVector * (ctrl.f+ctrl.b)) + ((game.Workspace.CurrentCamera.CoordinateFrame * CFrame.new(ctrl.l+ctrl.r,(ctrl.f+ctrl.b)*.2,0).p) - game.Workspace.CurrentCamera.CoordinateFrame.p))*speed
				lastctrl = {f = ctrl.f, b = ctrl.b, l = ctrl.l, r = ctrl.r}
			elseif (ctrl.l + ctrl.r) == 0 and (ctrl.f + ctrl.b) == 0 and speed ~= 0 then
				bv.velocity = ((game.Workspace.CurrentCamera.CoordinateFrame.lookVector * (lastctrl.f+lastctrl.b)) + ((game.Workspace.CurrentCamera.CoordinateFrame * CFrame.new(lastctrl.l+lastctrl.r,(lastctrl.f+lastctrl.b)*.2,0).p) - game.Workspace.CurrentCamera.CoordinateFrame.p))*speed
			else
				bv.velocity = Vector3.new(0,0,0)
			end
			--	game.Players.LocalPlayer.Character.Animate.Disabled = true
			bg.cframe = game.Workspace.CurrentCamera.CoordinateFrame * CFrame.Angles(-math.rad((ctrl.f+ctrl.b)*50*speed/maxspeed),0,0)
		end
		ctrl = {f = 0, b = 0, l = 0, r = 0}
		lastctrl = {f = 0, b = 0, l = 0, r = 0}
		speed = 0
		bg:Destroy()
		bv:Destroy()
		plr.Character.Humanoid.PlatformStand = false
		game.Players.LocalPlayer.Character.Animate.Disabled = false
		tpwalking = false




	else
		local plr = game.Players.LocalPlayer
		local UpperTorso = plr.Character.UpperTorso
		local flying = true
		local deb = true
		local ctrl = {f = 0, b = 0, l = 0, r = 0}
		local lastctrl = {f = 0, b = 0, l = 0, r = 0}
		local maxspeed = 50
		local speed = 0


		local bg = Instance.new("BodyGyro", UpperTorso)
		bg.P = 9e4
		bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
		bg.cframe = UpperTorso.CFrame
		local bv = Instance.new("BodyVelocity", UpperTorso)
		bv.velocity = Vector3.new(0,0.1,0)
		bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
		if nowe == true then
			plr.Character.Humanoid.PlatformStand = true
		end
		while nowe == true or game:GetService("Players").LocalPlayer.Character.Humanoid.Health == 0 do
			wait()

			if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
				speed = speed+.5+(speed/maxspeed)
				if speed > maxspeed then
					speed = maxspeed
				end
			elseif not (ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0) and speed ~= 0 then
				speed = speed-1
				if speed < 0 then
					speed = 0
				end
			end
			if (ctrl.l + ctrl.r) ~= 0 or (ctrl.f + ctrl.b) ~= 0 then
				bv.velocity = ((game.Workspace.CurrentCamera.CoordinateFrame.lookVector * (ctrl.f+ctrl.b)) + ((game.Workspace.CurrentCamera.CoordinateFrame * CFrame.new(ctrl.l+ctrl.r,(ctrl.f+ctrl.b)*.2,0).p) - game.Workspace.CurrentCamera.CoordinateFrame.p))*speed
				lastctrl = {f = ctrl.f, b = ctrl.b, l = ctrl.l, r = ctrl.r}
			elseif (ctrl.l + ctrl.r) == 0 and (ctrl.f + ctrl.b) == 0 and speed ~= 0 then
				bv.velocity = ((game.Workspace.CurrentCamera.CoordinateFrame.lookVector * (lastctrl.f+lastctrl.b)) + ((game.Workspace.CurrentCamera.CoordinateFrame * CFrame.new(lastctrl.l+lastctrl.r,(lastctrl.f+lastctrl.b)*.2,0).p) - game.Workspace.CurrentCamera.CoordinateFrame.p))*speed
			else
				bv.velocity = Vector3.new(0,0,0)
			end

			bg.cframe = game.Workspace.CurrentCamera.CoordinateFrame * CFrame.Angles(-math.rad((ctrl.f+ctrl.b)*50*speed/maxspeed),0,0)
		end
		ctrl = {f = 0, b = 0, l = 0, r = 0}
		lastctrl = {f = 0, b = 0, l = 0, r = 0}
		speed = 0
		bg:Destroy()
		bv:Destroy()
		plr.Character.Humanoid.PlatformStand = false
		game.Players.LocalPlayer.Character.Animate.Disabled = false
		tpwalking = false



	end





end)

local tis

up.MouseButton1Down:connect(function()
	tis = up.MouseEnter:connect(function()
		while tis do
			wait()
			game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0,1,0)
		end
	end)
end)

up.MouseLeave:connect(function()
	if tis then
		tis:Disconnect()
		tis = nil
	end
end)

local dis

down.MouseButton1Down:connect(function()
	dis = down.MouseEnter:connect(function()
		while dis do
			wait()
			game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0,-1,0)
		end
	end)
end)

down.MouseLeave:connect(function()
	if dis then
		dis:Disconnect()
		dis = nil
	end
end)


game:GetService("Players").LocalPlayer.CharacterAdded:Connect(function(char)
	wait(0.7)
	game.Players.LocalPlayer.Character.Humanoid.PlatformStand = false
	game.Players.LocalPlayer.Character.Animate.Disabled = false

end)


plus.MouseButton1Down:connect(function()
	speeds = speeds + 1
	speed.Text = speeds
	if nowe == true then


		tpwalking = false
		for i = 1, speeds do
			spawn(function()

				local hb = game:GetService("RunService").Heartbeat	


				tpwalking = true
				local chr = game.Players.LocalPlayer.Character
				local hum = chr and chr:FindFirstChildWhichIsA("Humanoid")
				while tpwalking and hb:Wait() and chr and hum and hum.Parent do
					if hum.MoveDirection.Magnitude > 0 then
						chr:TranslateBy(hum.MoveDirection)
					end
				end

			end)
		end
	end
end)
mine.MouseButton1Down:connect(function()
	if speeds == 1 then
		speed.Text = 'cannot be less than 1'
		wait(1)
		speed.Text = speeds
	else
		speeds = speeds - 1
		speed.Text = speeds
		if nowe == true then
			tpwalking = false
			for i = 1, speeds do
				spawn(function()

					local hb = game:GetService("RunService").Heartbeat	


					tpwalking = true
					local chr = game.Players.LocalPlayer.Character
					local hum = chr and chr:FindFirstChildWhichIsA("Humanoid")
					while tpwalking and hb:Wait() and chr and hum and hum.Parent do
						if hum.MoveDirection.Magnitude > 0 then
							chr:TranslateBy(hum.MoveDirection)
						end
					end

				end)
			end
		end
	end
end)

closebutton.MouseButton1Click:Connect(function()
	main:Destroy()
end)

mini.MouseButton1Click:Connect(function()
	up.Visible = false
	down.Visible = false
	onof.Visible = false
	plus.Visible = false
	speed.Visible = false
	mine.Visible = false
	mini.Visible = false
	mini2.Visible = true
	main.Frame.BackgroundTransparency = 1
	closebutton.Position =  UDim2.new(0, 0, -1, 57)
end)

mini2.MouseButton1Click:Connect(function()
	up.Visible = true
	down.Visible = true
	onof.Visible = true
	plus.Visible = true
	speed.Visible = true
	mine.Visible = true
	mini.Visible = true
	mini2.Visible = false
	main.Frame.BackgroundTransparency = 0 
	closebutton.Position =  UDim2.new(0, 0, -1, 27)
end)