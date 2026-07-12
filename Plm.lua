-- // MURDER MYSTERY 2 - ULTIMATE SCRIPT v3.0 //
-- // КАСТОМ ВЕРСИЯ С БАЛЛОНЧИКОМ //

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

-- // НАСТРОЙКИ //
local Settings = {
    Invisible = false,
    Speed = 16,
    ESP = false,
    NoClip = false,
    GodMode = false,
    SprayPaint = false
}

local currentSpeed = 16
local invisConnection = nil
local espConnections = {}
local godModeConnection = nil

-- // ФУНКЦИЯ НЕВИДИМОСТИ (ПОЛНЫЙ ФИКС) //
local function ToggleInvisibility(state)
    local char = player.Character
    if not char then return end
    
    if state then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("MeshPart") then
                part.Transparency = 1
            end
            if part:IsA("Accessory") then
                part.Handle.Transparency = 1
            end
            if part:IsA("Decal") or part:IsA("Texture") then
                part.Transparency = 1
            end
        end
        
        local function hideTool(tool)
            if tool:IsA("Tool") then
                for _, part in ipairs(tool:GetDescendants()) do
                    if part:IsA("BasePart") or part:IsA("MeshPart") then
                        part.Transparency = 1
                    end
                end
            end
        end
        
        for _, child in ipairs(char:GetChildren()) do
            hideTool(child)
        end
        
        local backpack = player:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                hideTool(tool)
            end
        end
        
        local head = char:FindFirstChild("Head")
        if head then
            local billboard = head:FindFirstChild("BillboardGui")
            if billboard then
                billboard.Enabled = false
            end
            for _, gui in ipairs(head:GetChildren()) do
                if gui:IsA("SurfaceGui") or gui:IsA("BillboardGui") then
                    gui.Enabled = false
                end
            end
        end
    else
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("MeshPart") then
                part.Transparency = 0
            end
            if part:IsA("Accessory") then
                part.Handle.Transparency = 0
            end
            if part:IsA("Decal") or part:IsA("Texture") then
                part.Transparency = 0
            end
        end
        
        local function showTool(tool)
            if tool:IsA("Tool") then
                for _, part in ipairs(tool:GetDescendants()) do
                    if part:IsA("BasePart") or part:IsA("MeshPart") then
                        part.Transparency = 0
                    end
                end
            end
        end
        
        for _, child in ipairs(char:GetChildren()) do
            showTool(child)
        end
        
        local backpack = player:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                showTool(tool)
            end
        end
        
        local head = char:FindFirstChild("Head")
        if head then
            local billboard = head:FindFirstChild("BillboardGui")
            if billboard then
                billboard.Enabled = true
            end
            for _, gui in ipairs(head:GetChildren()) do
                if gui:IsA("SurfaceGui") or gui:IsA("BillboardGui") then
                    gui.Enabled = true
                end
            end
        end
    end
end

-- // ФУНКЦИЯ ESP (ОПРЕДЕЛЕНИЕ РОЛЕЙ) //
local function ToggleESP(state)
    for _, conn in ipairs(espConnections) do
        conn:Disconnect()
    end
    espConnections = {}
    
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local oldHighlight = plr.Character:FindFirstChild("ESP_Highlight")
            if oldHighlight then
                oldHighlight:Destroy()
            end
        end
    end
    
    if not state then return end
    
    local function getPlayerRole(plr)
        local char = plr.Character
        if not char then return "innocent" end
        
        for _, child in ipairs(char:GetChildren()) do
            if child:IsA("Tool") then
                local toolName = child.Name:lower()
                if toolName:find("gun") or toolName:find("пистолет") or toolName:find("револьвер") then
                    return "sheriff"
                elseif toolName:find("knife") or toolName:find("нож") or toolName:find("кинжал") then
                    return "murderer"
                end
            end
        end
        
        local backpack = plr:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                local toolName = tool.Name:lower()
                if toolName:find("gun") or toolName:find("пистолет") or toolName:find("револьвер") then
                    return "sheriff"
                elseif toolName:find("knife") or toolName:find("нож") or toolName:find("кинжал") then
                    return "murderer"
                end
            end
        end
        
        return "innocent"
    end
    
    local function createESP(targetPlayer)
        if targetPlayer == player then return end
        
        local function applyESP()
            local char = targetPlayer.Character
            if not char then return end
            
            local oldHighlight = char:FindFirstChild("ESP_Highlight")
            if oldHighlight then
                oldHighlight:Destroy()
            end
            
            local role = getPlayerRole(targetPlayer)
            
            local highlight = Instance.new("Highlight")
            highlight.Name = "ESP_Highlight"
            highlight.FillTransparency = 0.4
            highlight.OutlineTransparency = 0.2
            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            
            if role == "sheriff" then
                highlight.FillColor = Color3.fromRGB(0, 100, 255)
            elseif role == "murderer" then
                highlight.FillColor = Color3.fromRGB(255, 0, 0)
            else
                highlight.FillColor = Color3.fromRGB(0, 255, 0)
            end
            
            highlight.Parent = char
        end
        
        applyESP()
        
        local conn1 = targetPlayer.CharacterAdded:Connect(function(newChar)
            wait(0.3)
            if Settings.ESP then
                applyESP()
            end
        end)
        table.insert(espConnections, conn1)
        
        local conn2 = targetPlayer.Backpack.ChildAdded:Connect(function()
            wait(0.1)
            if Settings.ESP then
                applyESP()
            end
        end)
        table.insert(espConnections, conn2)
    end
    
    for _, plr in ipairs(Players:GetPlayers()) do
        createESP(plr)
    end
    
    local conn = Players.PlayerAdded:Connect(function(plr)
        wait(0.5)
        if Settings.ESP then
            createESP(plr)
        end
    end)
    table.insert(espConnections, conn)
end

-- // ФУНКЦИЯ СКОРОСТИ //
local function UpdateSpeed()
    local char = player.Character
    if not char then return end
    
    local humanoid = char:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = currentSpeed
    end
end

-- // ФУНКЦИЯ БЕССМЕРТИЯ //
local function ToggleGodMode(state)
    if godModeConnection then
        godModeConnection:Disconnect()
        godModeConnection = nil
    end
    
    if not state then return end
    
    godModeConnection = RunService.Heartbeat:Connect(function()
        local char = player.Character
        if not char then return end
        
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.Health = humanoid.MaxHealth
        end
    end)
end

-- // ФУНКЦИЯ БАЛЛОНЧИКА С КРАСКОЙ //
local sprayConnections = {}
local currentColor = Color3.fromRGB(255, 0, 0) -- Начальный цвет красный
local sprayColors = {
    Color3.fromRGB(255, 0, 0),     -- Красный
    Color3.fromRGB(0, 255, 0),     -- Зеленый
    Color3.fromRGB(0, 0, 255),     -- Синий
    Color3.fromRGB(255, 255, 0),   -- Желтый
    Color3.fromRGB(255, 0, 255),   -- Пурпурный
    Color3.fromRGB(0, 255, 255),   -- Бирюзовый
    Color3.fromRGB(255, 255, 255), -- Белый
    Color3.fromRGB(0, 0, 0)        -- Черный
}
local currentColorIndex = 1

local function CreateSprayTool()
    local backpack = player:FindFirstChild("Backpack")
    if not backpack then return end
    
    -- Проверяем, есть ли уже баллончик
    if backpack:FindFirstChild("SprayCan") or (player.Character and player.Character:FindFirstChild("SprayCan")) then
        return
    end
    
    -- Создаем инструмент баллончика
    local sprayTool = Instance.new("Tool")
    sprayTool.Name = "SprayCan"
    sprayTool.RequiresHandle = true
    sprayTool.ToolTip = "Баллончик с краской (Нажми E для смены цвета)"
    
    -- Создаем ручку инструмента
    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.5, 1.5, 0.5)
    handle.Shape = Enum.PartType.Cylinder
    handle.BrickColor = BrickColor.new("Bright red")
    handle.Material = Enum.Material.SmoothPlastic
    handle.Parent = sprayTool
    
    -- Создаем насадку
    local nozzle = Instance.new("Part")
    nozzle.Name = "Nozzle"
    nozzle.Size = Vector3.new(0.2, 0.3, 0.2)
    nozzle.Shape = Enum.PartType.Cylinder
    nozzle.BrickColor = BrickColor.new("Dark stone grey")
    nozzle.Material = Enum.Material.Metal
    nozzle.Position = Vector3.new(0, 1, 0)
    nozzle.Parent = handle
    
    local weld = Instance.new("Weld")
    weld.Part0 = handle
    weld.Part1 = nozzle
    weld.C0 = CFrame.new(0, 1, 0)
    weld.Parent = handle
    
    sprayTool.Parent = backpack
    
    -- Функция рисования
    local function sprayPaint()
        if not Settings.SprayPaint then return end
        
        local char = player.Character
        if not char then return end
        
        local tool = char:FindFirstChild("SprayCan")
        if not tool then return end
        
        local handlePart = tool:FindFirstChild("Handle")
        if not handlePart then return end
        
        -- Создаем луч из насадки баллончика
        local rayOrigin = handlePart.Position + handlePart.CFrame.UpVector * 1.5
        local rayDirection = handlePart.CFrame.UpVector * 15
        
        local raycastParams = RaycastParams.new()
        raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
        raycastParams.FilterDescendantsInstances = {char}
        
        local raycastResult = Workspace:Raycast(rayOrigin, rayDirection, raycastParams)
        
        if raycastResult then
            local hitPart = raycastResult.Instance
            local hitPosition = raycastResult.Position
            local hitNormal = raycastResult.Normal
            
            -- Создаем декаль на месте попадания
            local decal = Instance.new("Decal")
            decal.Texture = "rbxassetid://0" -- Пустая текстура для цвета
            decal.Face = Enum.NormalId.Front
            decal.Color3 = currentColor
            decal.Transparency = 0.2
            
            -- Определяем, на какую грань попали
            local relativePos = hitPart.CFrame:PointToObjectSpace(hitPosition)
            local absX = math.abs(relativePos.X)
            local absY = math.abs(relativePos.Y)
            local absZ = math.abs(relativePos.Z)
            
            if absX > absY and absX > absZ then
                decal.Face = relativePos.X > 0 and Enum.NormalId.Right or Enum.NormalId.Left
            elseif absY > absX and absY > absZ then
                decal.Face = relativePos.Y > 0 and Enum.NormalId.Top or Enum.NormalId.Bottom
            else
                decal.Face = relativePos.Z > 0 and Enum.NormalId.Back or Enum.NormalId.Front
            end
            
            decal.Parent = hitPart
            
            -- Создаем частицы для эффекта
            local spray = Instance.new("Part")
            spray.Size = Vector3.new(0.1, 0.1, 0.1)
            spray.Shape = Enum.PartType.Ball
            spray.Position = hitPosition + hitNormal * 0.1
            spray.Anchored = true
            spray.CanCollide = false
            spray.Color = currentColor
            spray.Material = Enum.Material.Neon
            spray.Transparency = 0.5
            spray.Parent = Workspace
            
            -- Удаляем частицу через время
            spawn(function()
                for i = 1, 10 do
                    spray.Transparency = spray.Transparency + 0.05
                    spray.Size = spray.Size * 0.9
                    wait(0.05)
                end
                spray:Destroy()
            end)
        end
    end
    
    -- Активация при использовании
    sprayTool.Activated:Connect(function()
        Settings.SprayPaint = true
        while Settings.SprayPaint and sprayTool.Parent == (player.Character or backpack) do
            sprayPaint()
            wait(0.05)
        end
    end)
    
    sprayTool.Deactivated:Connect(function()
        Settings.SprayPaint = false
    end)
    
    -- Смена цвета по нажатию E
    local function onKeyPress(input)
        if input.KeyCode == Enum.KeyCode.E and (player.Character and player.Character:FindFirstChild("SprayCan") or backpack:FindFirstChild("SprayCan")) then
            currentColorIndex = currentColorIndex % #sprayColors + 1
            currentColor = sprayColors[currentColorIndex]
            
            -- Обновляем цвет ручки
            if handle then
                handle.BrickColor = BrickColor.new(currentColor)
            end
        end
    end
    
    local keyConnection = UserInputService.InputBegan:Connect(onKeyPress)
    table.insert(sprayConnections, keyConnection)
end

-- // СОЗДАНИЕ МЕНЮ //
local function CreateMenu()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "UltimateMenu"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = player.PlayerGui
    
    local background = Instance.new("Frame")
    background.Size = UDim2.new(1, 0, 1, 0)
    background.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    background.BackgroundTransparency = 1
    background.ZIndex = 1
    background.Parent = screenGui
    
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 55, 0, 55)
    toggleBtn.Position = UDim2.new(0, 15, 0.5, -100)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    toggleBtn.BackgroundTransparency = 0.15
    toggleBtn.BorderSizePixel = 0
    toggleBtn.Text = "⚡"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 215, 0)
    toggleBtn.TextScaled = true
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.ZIndex = 10
    toggleBtn.Parent = screenGui
    
    local mainPanel = Instance.new("Frame")
    mainPanel.Size = UDim2.new(0, 220, 0, 420)
    mainPanel.Position = UDim2.new(0, -230, 0.5, -210)
    mainPanel.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
    mainPanel.BackgroundTransparency = 0.08
    mainPanel.BorderSizePixel = 0
    mainPanel.ZIndex = 9
    mainPanel.Parent = screenGui
    
    local titleFrame = Instance.new("Frame")
    titleFrame.Size = UDim2.new(1, 0, 0, 55)
    titleFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    titleFrame.BackgroundTransparency = 0.2
    titleFrame.BorderSizePixel = 0
    titleFrame.ZIndex = 9
    titleFrame.Parent = mainPanel
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 1, 0)
    title.BackgroundTransparency = 1
    title.Text = "⚡ ULTIMATE ⚡"
    title.TextColor3 = Color3.fromRGB(255, 215, 0)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBlack
    title.ZIndex = 10
    title.Parent = titleFrame
    
    local scrollingFrame = Instance.new("ScrollingFrame")
    scrollingFrame.Size = UDim2.new(1, 0, 1, -60)
    scrollingFrame.Position = UDim2.new(0, 0, 0, 60)
    scrollingFrame.BackgroundTransparency = 1
    scrollingFrame.BorderSizePixel = 0
    scrollingFrame.ScrollBarThickness = 3
    scrollingFrame.ScrollBarImageColor3 = Color3.fromRGB(255, 215, 0)
    scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 500)
    scrollingFrame.ZIndex = 9
    scrollingFrame.Parent = mainPanel
    
    local function createButton(icon, name, yPos, parent)
        local btnFrame = Instance.new("Frame")
        btnFrame.Size = UDim2.new(0.85, 0, 0, 45)
        btnFrame.Position = UDim2.new(0.075, 0, 0, yPos)
        btnFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
        btnFrame.BackgroundTransparency = 0.3
        btnFrame.BorderSizePixel = 0
        btnFrame.ZIndex = 9
        btnFrame.Parent = parent
        
        local iconLabel = Instance.new("TextLabel")
        iconLabel.Size = UDim2.new(0, 35, 1, 0)
        iconLabel.BackgroundTransparency = 1
        iconLabel.Text = icon
        iconLabel.TextSize = 20
        iconLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        iconLabel.Font = Enum.Font.GothamBold
        iconLabel.ZIndex = 10
        iconLabel.Parent = btnFrame
        
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, -40, 1, 0)
        nameLabel.Position = UDim2.new(0, 40, 0, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = name
        nameLabel.TextSize = 14
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.Font = Enum.Font.GothamSemibold
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.ZIndex = 10
        nameLabel.Parent = btnFrame
        
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(1, 0, 1, 0)
        button.BackgroundTransparency = 1
        button.Text = ""
        button.ZIndex = 11
        button.Parent = btnFrame
        
        button.MouseEnter:Connect(function()
            TweenService:Create(btnFrame, TweenInfo.new(0.2), {BackgroundTransparency = 0.1}):Play()
        end)
        button.MouseLeave:Connect(function()
            TweenService:Create(btnFrame, TweenInfo.new(0.2), {BackgroundTransparency = 0.3}):Play()
        end)
        
        return button, nameLabel
    end
    
    local yPos = 10
    
    -- Невидимость
    local invisBtn, invisLabel = createButton("👻", "НЕВИДИМОСТЬ [ВЫКЛ]", yPos, scrollingFrame)
    invisBtn.MouseButton1Click:Connect(function()
        Settings.Invisible = not Settings.Invisible
        ToggleInvisibility(Settings.Invisible)
        
        if Settings.Invisible then
            invisLabel.Text = "НЕВИДИМОСТЬ [ВКЛ]"
            if invisConnection then invisConnection:Disconnect() end
            invisConnection = RunService.Heartbeat:Connect(function()
                if Settings.Invisible and player.Character then
                    ToggleInvisibility(true)
                end
            end)
        else
            invisLabel.Text = "НЕВИДИМОСТЬ [ВЫКЛ]"
            if invisConnection then
                invisConnection:Disconnect()
                invisConnection = nil
            end
        end
    end)
    yPos = yPos + 55
    
    -- ESP
    local espBtn, espLabel = createButton("👁️", "ESP [ВЫКЛ]", yPos, scrollingFrame)
    espBtn.MouseButton1Click:Connect(function()
        Settings.ESP = not Settings.ESP
        espLabel.Text = Settings.ESP and "ESP [ВКЛ]" or "ESP [ВЫКЛ]"
        ToggleESP(Settings.ESP)
    end)
    yPos = yPos + 55
    
    -- Баллончик
    local sprayBtn, sprayLabel = createButton("🎨", "БАЛЛОНЧИК [ВЫДАТЬ]", yPos, scrollingFrame)
    sprayBtn.MouseButton1Click:Connect(function()
        CreateSprayTool()
        sprayLabel.Text = "БАЛЛОНЧИК [ВЫДАН]"
        wait(1)
        sprayLabel.Text = "БАЛЛОНЧИК (E - цвет)"
    end)
    yPos = yPos + 55
    
    -- Ноклип
    local noclipBtn, noclipLabel = createButton("🔓", "НОКЛИП [ВЫКЛ]", yPos, scrollingFrame)
    noclipBtn.MouseButton1Click:Connect(function()
        Settings.NoClip = not Settings.NoClip
        noclipLabel.Text = Settings.NoClip and "НОКЛИП [ВКЛ]" or "НОКЛИП [ВЫКЛ]"
    end)
    yPos = yPos + 55
    
    -- Скорость
    local speedBtn, speedLabel = createButton("⚡", "СКОРОСТЬ: 16", yPos, scrollingFrame)
    speedBtn.MouseButton1Click:Connect(function()
        currentSpeed = currentSpeed + 4
        if currentSpeed > 100 then currentSpeed = 16 end
        speedLabel.Text = "СКОРОСТЬ: " .. currentSpeed
        UpdateSpeed()
    end)
    yPos = yPos + 55
    
    -- Бессмертие
    local godBtn, godLabel = createButton("🛡️", "БЕССМЕРТИЕ [ВЫКЛ]", yPos, scrollingFrame)
    godBtn.MouseButton1Click:Connect(function()
        Settings.GodMode = not Settings.GodMode
        godLabel.Text = Settings.GodMode and "БЕССМЕРТИЕ [ВКЛ]" or "БЕССМЕРТИЕ [ВЫКЛ]"
        ToggleGodMode(Settings.GodMode)
    end)
    yPos = yPos + 70
    
    -- Выход
    local exitFrame = Instance.new("Frame")
    exitFrame.Size = UDim2.new(0.85, 0, 0, 45)
    exitFrame.Position = UDim2.new(0.075, 0, 0, yPos)
    exitFrame.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
    exitFrame.BackgroundTransparency = 0.3
    exitFrame.BorderSizePixel = 0
    exitFrame.ZIndex = 9
    exitFrame.Parent = scrollingFrame
    
    local exitIcon = Instance.new("TextLabel")
    exitIcon.Size = UDim2.new(0, 35, 1, 0)
    exitIcon.BackgroundTransparency = 1
    exitIcon.Text = "❌"
    exitIcon.TextSize = 20
    exitIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
    exitIcon.Font = Enum.Font.GothamBold
    exitIcon.ZIndex = 10
    exitIcon.Parent = exitFrame
    
    local exitLabel = Instance.new("TextLabel")
    exitLabel.Size = UDim2.new(1, -40, 1, 0)
    exitLabel.Position = UDim2.new(0, 40, 0, 0)
    exitLabel.BackgroundTransparency = 1
    exitLabel.Text = "ВЫКЛЮЧИТЬ ВСЁ"
    exitLabel.TextSize = 14
    exitLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    exitLabel.Font = Enum.Font.GothamBold
    exitLabel.TextXAlignment = Enum.TextXAlignment.Left
    exitLabel.ZIndex = 10
    exitLabel.Parent = exitFrame
    
    local exitBtn = Instance.new("TextButton")
    exitBtn.Size = UDim2.new(1, 0, 1, 0)
    exitBtn.BackgroundTransparency = 1
    exitBtn.Text = ""
    exitBtn.ZIndex = 11
    exitBtn.Parent = exitFrame
    
    exitBtn.MouseButton1Click:Connect(function()
        Settings.Invisible = false
        Settings.ESP = false
        Settings.NoClip = false
        Settings.GodMode = false
        Settings.SprayPaint = false
        
        if invisConnection then invisConnection:Disconnect() end
        if godModeConnection then godModeConnection:Disconnect() end
        for _, conn in ipairs(sprayConnections) do
            conn:Disconnect()
        end
        sprayConnections = {}
        
        ToggleInvisibility(false)
        ToggleESP(false)
        ToggleGodMode(false)
        
        screenGui:Destroy()
    end)
    
    exitBtn.MouseEnter:Connect(function()
        TweenService:Create(exitFrame, TweenInfo.new(0.2), {BackgroundTransparency = 0.1}):Play()
    end)
    exitBtn.MouseLeave:Connect(function()
        TweenService:Create(exitFrame, TweenInfo.new(0.2), {BackgroundTransparency = 0.3}):Play()
    end)
    
    scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, yPos + 60)
    
    -- Анимации
    local menuOpen = false
    local tweenOpen = TweenService:Create(mainPanel, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 15, 0.5, -210)
    })
    local tweenClose = TweenService:Create(mainPanel, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Position = UDim2.new(0, -230, 0.5, -210)
    })
    local bgFadeIn = TweenService:Create(background, TweenInfo.new(0.3), {BackgroundTransparency = 0.7})
    local bgFadeOut = TweenService:Create(background, TweenInfo.new(0.3), {BackgroundTransparency = 1})
    
    toggleBtn.MouseButton1Click:Connect(function()
        menuOpen = not menuOpen
        if menuOpen then
            tweenOpen:Play()
            bgFadeIn:Play()
        else
            tweenClose:Play()
            bgFadeOut:Play()
        end
    end)
    
    background.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and menuOpen then
            menuOpen = false
            tweenClose:Play()
            bgFadeOut:Play()
        end
    end)
    
    -- Перетаскивание
    local dragging = false
    local dragStart = Vector2.new(0, 0)
    
    toggleBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = Vector2.new(input.Position.X - toggleBtn.AbsolutePosition.X, input.Position.Y - toggleBtn.AbsolutePosition.Y)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        dragging = false
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            toggleBtn.Position = UDim2.new(0, input.Position.X - dragStart.X, 0, input.Position.Y - dragStart.Y)
            if menuOpen then
                mainPanel.Position = UDim2.new(0, input.Position.X - dragStart.X + 70, 0, input.Position.Y - dragStart.Y)
            end
        end
    end)
end

-- // ОСНОВНОЙ ЦИКЛ //
RunService.RenderStepped:Connect(function()
    local char = player.Character
    if not char then return end
    
    -- Ноклип
    if Settings.NoClip then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
    
    -- Обновление скорости
    UpdateSpeed()
end)

-- // ОБРАБОТЧИК ПЕРЕРОЖДЕНИЯ //
player.CharacterAdded:Connect(function(char)
    wait(0.5)
    if Settings.Invisible then
        ToggleInvisibility(true)
    end
    if Settings.GodMode then
        ToggleGodMode(true)
    end
    UpdateSpeed()
    
    -- Пересоздаем баллончик при возрождении
    local backpack = player:FindFirstChild("Backpack")
    if backpack and not backpack:FindFirstChild("SprayCan") then
        wait(1)
        CreateSprayTool()
    end
end)

-- Запуск
CreateMenu()
print("✅ ULTIMATE SCRIPT V3.0 ЗАГРУЖЕН!")
