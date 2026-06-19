-- ==============================================
-- SENZX CHEAT V2.0 | DENGAN ANGKA PENGATURAN
-- ✅ Geser slider → angka langsung terlihat
-- ✅ Nama fitur tetap ada
-- ✅ Tab Info hanya: Developer: @SenzxMods
-- ✅ Noclip aman tidak jalan sendiri
-- ==============================================

-- Layanan Roblox
local Services = {
    Players = game:GetService("Players"),
    RunService = game:GetService("RunService"),
    Camera = workspace.CurrentCamera,
    TweenService = game:GetService("TweenService"),
    Workspace = workspace,
    UserInputService = game:GetService("UserInputService")
}

-- Pemain Lokal
local LocalPlayer = Services.Players.LocalPlayer
if not LocalPlayer then return end
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 20)
if not PlayerGui then return end

-- Variabel Karakter
local Character, Humanoid, HRP
local function InitCharacter(c)
    if not c then return end
    Character = c
    Humanoid = c:WaitForChild("Humanoid", 20)
    HRP = c:WaitForChild("HumanoidRootPart", 20)
end
if LocalPlayer.Character then InitCharacter(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(InitCharacter)

-- Drawing API
local Drawing = getgenv().Drawing or Drawing
if not Drawing or not Drawing.new then
    Drawing = {
        new = function(type)
            return {
                Visible = false, Color = Color3.new(1,1,1), Transparency = 1,
                Thickness = 1, Size = Vector2.new(), Position = Vector2.new(),
                From = Vector2.new(), To = Vector2.new(), Radius = 0,
                Remove = function(self) self.Visible = false end
            }
        end
    }
end

-- Warna Tetap
local Theme = {
    Sidebar = Color3.new(0.12, 0.12, 0.14),
    MainBg = Color3.new(0.95, 0.95, 0.95),
    Transparency = 0.15,
    Text = Color3.new(0.1, 0.1, 0.1),
    SwitchOn = Color3.new(0.25, 0.8, 0.35),
    SwitchOff = Color3.new(0.65, 0.65, 0.65),
    SwitchKnob = Color3.new(1, 1, 1),
    ESP = Color3.new(1, 1, 1),
    FOV = Color3.new(1, 0, 0)
}

-- Pengaturan
local Settings = {
    MenuOpen = true,
    Aimbot = {Enabled = false, FOV = 250, MaxDistance = 3500, ShowFOV = false},
    Visuals = {Box = false, Line = false, Cache = {}},
    Misc = {TeleportKill = false, KillDistance = 5, Noclip = false}
}

-- Fungsi aman untuk menempatkan GUI
local function SafeParent(gui)
    pcall(function()
        if syn and syn.protect_gui then
            syn.protect_gui(gui)
            gui.Parent = game.CoreGui
        elseif gethui then
            gui.Parent = gethui()
        else
            gui.Parent = game.CoreGui
        end
    end)
end

-- Konversi posisi
local function WorldToScreen(worldPos)
    local screenPos = Services.Camera:WorldToViewportPoint(worldPos)
    return Vector2.new(screenPos.X, screenPos.Y), screenPos.Z > 0
end

-- Cek pandangan
local function IsVisible(targetHead)
    if not Character or not targetHead then return false end
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {Character}
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    local result = Services.Workspace:Raycast(Services.Camera.CFrame.Position, (targetHead.Position - Services.Camera.CFrame.Position) * 1000, rayParams)
    return not result or result.Instance:IsDescendantOf(targetHead.Parent)
end

-- Noclip (tanpa jatuh/bergerak sendiri)
local originalCanCollide = {}
local function RunNoclip()
    if not Character or not Humanoid or not HRP then return end

    if Settings.Misc.Noclip then
        if next(originalCanCollide) == nil then
            for _, part in ipairs(Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    originalCanCollide[part] = part.CanCollide
                end
            end
        end
        Humanoid.AutoRotate = true
        Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        HRP.CanCollide = false
        for _, part in ipairs(Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    else
        Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
        Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
        HRP.CanCollide = true
        for part, collide in pairs(originalCanCollide) do
            if part and part:IsDescendantOf(Character) then part.CanCollide = collide end
        end
        table.clear(originalCanCollide)
    end
end

-- Aimbot
local FOVCircle = Drawing.new("Circle")
FOVCircle.Color = Theme.FOV
FOVCircle.Thickness = 1
FOVCircle.Transparency = 0.6

local function GetAimbotTarget()
    if not Settings.Aimbot.Enabled or not HRP then return nil end
    local screenCenter = Vector2.new(Services.Camera.ViewportSize.X/2, Services.Camera.ViewportSize.Y/2)
    local best, minDiff = nil, math.huge
    for _, plr in ipairs(Services.Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        local c = plr.Character
        if not c or not c:FindFirstChild("Humanoid") or c.Humanoid.Health <= 0 then continue end
        local head = c:FindFirstChild("Head")
        local root = c:FindFirstChild("HumanoidRootPart")
        if not head or not root then continue end
        local dist = (HRP.Position - root.Position).Magnitude
        if dist > Settings.Aimbot.MaxDistance then continue end
        local sp, vis = WorldToScreen(head.Position)
        if not vis then continue end
        local diff = (sp - screenCenter).Magnitude
        if diff > Settings.Aimbot.FOV then continue end
        if not IsVisible(head) then continue end
        if diff < minDiff then minDiff = diff; best = head end
    end
    return best
end

local function RunAimbot()
    local t = GetAimbotTarget()
    if t then Services.Camera.CFrame = CFrame.new(Services.Camera.CFrame.Position, t.Position) end
end

-- Teleport Kill
local function GetClosestTarget()
    if not HRP then return nil end
    local closest, minDist = nil, math.huge
    for _, plr in ipairs(Services.Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        local c = plr.Character
        if not c or not c:FindFirstChild("Humanoid") or c.Humanoid.Health <= 0 then continue end
        local root = c:FindFirstChild("HumanoidRootPart")
        if not root then continue end
        local dist = (HRP.Position - root.Position).Magnitude
        if dist < minDist then minDist = dist; closest = root end
    end
    return closest
end

local function RunTeleportKill()
    if not Settings.Misc.TeleportKill or not HRP then return end
    local target = GetClosestTarget()
    if target then HRP.CFrame = CFrame.new(target.Position - target.CFrame.LookVector * Settings.Misc.KillDistance, target.Position) end
end

-- ESP
local function UpdateESP()
    local sw, sh = Services.Camera.ViewportSize.X, Services.Camera.ViewportSize.Y
    FOVCircle.Visible = Settings.Aimbot.ShowFOV
    if FOVCircle.Visible then FOVCircle.Position = Vector2.new(sw/2, sh/2); FOVCircle.Radius = Settings.Aimbot.FOV end

    for p, d in pairs(Settings.Visuals.Cache) do
        if not p or not p:IsDescendantOf(Services.Players) then
            if d.Box then d.Box:Remove() end
            if d.Line then d.Line:Remove() end
            Settings.Visuals.Cache[p] = nil
        end
    end

    if not Settings.Visuals.Box and not Settings.Visuals.Line then
        for _,d in pairs(Settings.Visuals.Cache) do d.Box.Visible = false; d.Line.Visible = false end
        return
    end

    for _, plr in ipairs(Services.Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        local c = plr.Character
        if not c or not c:FindFirstChild("Humanoid") or c.Humanoid.Health <= 0 then
            if Settings.Visuals.Cache[plr] then Settings.Visuals.Cache[plr].Box.Visible = false end
            continue
        end
        local head = c:FindFirstChild("Head")
        local root = c:FindFirstChild("HumanoidRootPart")
        if not head or not root then continue end
        local hSp, vis = WorldToScreen(head.Position)
        local rSp = WorldToScreen(root.Position)
        if not vis then
            if Settings.Visuals.Cache[plr] then Settings.Visuals.Cache[plr].Box.Visible = false end
            continue
        end

        if not Settings.Visuals.Cache[plr] then
            Settings.Visuals.Cache[plr] = {
                Box = Drawing.new("Square"),
                Line = Drawing.new("Line")
            }
            Settings.Visuals.Cache[plr].Box.Color = Theme.ESP
            Settings.Visuals.Cache[plr].Box.Thickness = 1.5
            Settings.Visuals.Cache[plr].Line.Color = Theme.ESP
            Settings.Visuals.Cache[plr].Line.Thickness = 1.8
        end

        local esp = Settings.Visuals.Cache[plr]
        esp.Box.Visible = Settings.Visuals.Box
        esp.Line.Visible = Settings.Visuals.Line
        if esp.Box.Visible then
            local h = math.abs(hSp.Y - rSp.Y) * 2.1
            esp.Box.Size = Vector2.new(h*0.55, h)
            esp.Box.Position = Vector2.new(hSp.X - h*0.275, hSp.Y)
        end
        if esp.Line.Visible then
            esp.Line.From = Vector2.new(sw/2, sh)
            esp.Line.To = hSp
        end
    end
end

-- ==============================================
-- UI
-- ==============================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SENZX_CHEAT_UI"
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
SafeParent(ScreenGui)

-- Tombol Mengambang
local FloatingBtn = Instance.new("TextButton")
FloatingBtn.Size = UDim2.new(0, 38, 0, 38)
FloatingBtn.Position = UDim2.new(0, 10, 0.5, -19)
FloatingBtn.BackgroundColor3 = Theme.MainBg
FloatingBtn.BackgroundTransparency = 0.15
FloatingBtn.Text = "☰"
FloatingBtn.Font = Enum.Font.GothamBold
FloatingBtn.TextSize = 18
FloatingBtn.TextColor3 = Theme.Text
FloatingBtn.BorderSizePixel = 0
Instance.new("UICorner", FloatingBtn).CornerRadius = UDim.new(0, 8)
FloatingBtn.Parent = ScreenGui

-- Frame Utama
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 320, 0, 280)
MainFrame.Position = UDim2.new(0, 55, 0.5, -140)
MainFrame.BackgroundColor3 = Theme.MainBg
MainFrame.BackgroundTransparency = Theme.Transparency
MainFrame.BorderSizePixel = 0
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)
MainFrame.Visible = true
MainFrame.Parent = ScreenGui

-- Judul
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -10, 0, 30)
Title.Position = UDim2.new(0, 5, 0, 2)
Title.BackgroundTransparency = 1
Title.Text = "SENZX CHEAT"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15
Title.TextColor3 = Theme.Text
Title.TextXAlignment = Enum.TextXAlignment.Center
Title.Parent = MainFrame

-- Area Geser
local DragArea = Instance.new("Frame")
DragArea.Size = UDim2.new(1, 0, 0, 32)
DragArea.BackgroundTransparency = 1
DragArea.Parent = MainFrame

local dragStart, startPos
DragArea.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragStart = i.Position
        startPos = MainFrame.Position
    end
end)
DragArea.InputChanged:Connect(function(i)
    if dragStart then
        local d = i.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
DragArea.InputEnded:Connect(function() dragStart = nil end)

-- Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 90, 1, -32)
Sidebar.Position = UDim2.new(0, 0, 0, 32)
Sidebar.BackgroundColor3 = Theme.Sidebar
Sidebar.BackgroundTransparency = 0.2
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)
Sidebar.Parent = MainFrame

-- Konten
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -100, 1, -36)
Content.Position = UDim2.new(0, 95, 0, 34)
Content.BackgroundTransparency = 1
Content.Parent = MainFrame

-- Fungsi Buat Switch (DENGAN NAMA FITUR)
local function CreateSwitch(yPos, label, path1, path2)
    local cont = Instance.new("Frame")
    cont.Size = UDim2.new(1, -10, 0, 32)
    cont.Position = UDim2.new(0, 5, 0, yPos)
    cont.BackgroundTransparency = 1
    cont.Parent = Content

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.65, 0, 1, 0)
    lbl.Position = UDim2.new(0, 0, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 13
    lbl.TextColor3 = Theme.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = cont

    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(0, 40, 0, 20)
    bg.Position = UDim2.new(1, -40, 0.5, -10)
    bg.BackgroundColor3 = Settings[path1][path2] and Theme.SwitchOn or Theme.SwitchOff
    bg.BackgroundTransparency = 0.15
    Instance.new("UICorner", bg).CornerRadius = UDim.new(1, 0)
    bg.Parent = cont

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = Settings[path1][path2] and UDim2.new(0, 22, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
    knob.BackgroundColor3 = Theme.SwitchKnob
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    knob.Parent = bg

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = bg

    btn.MouseButton1Click:Connect(function()
        local new = not Settings[path1][path2]
        Services.TweenService:Create(bg, TweenInfo.new(0.15), {BackgroundColor3 = new and Theme.SwitchOn or Theme.SwitchOff}):Play()
        Services.TweenService:Create(knob, TweenInfo.new(0.15), {Position = new and UDim2.new(0, 22, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)}):Play()
        Settings[path1][path2] = new
    end)
end

-- Fungsi Buat Slider (DENGAN ANGKA NILAI)
local function CreateSlider(yPos, label, min, max, path1, path2)
    local cont = Instance.new("Frame")
    cont.Size = UDim2.new(1, -10, 0, 42)
    cont.Position = UDim2.new(0, 5, 0, yPos)
    cont.BackgroundTransparency = 1
    cont.Parent = Content

    -- Label + Angka
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 18)
    lbl.Position = UDim2.new(0, 0, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label .. ": " .. Settings[path1][path2]
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 12
    lbl.TextColor3 = Theme.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = cont

    -- Latar Slider
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 0, 10)
    bg.Position = UDim2.new(0, 0, 0, 25)
    bg.BackgroundColor3 = Color3.new(0.7, 0.7, 0.7)
    bg.BackgroundTransparency = 0.2
    Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 5)
    bg.Parent = cont

    -- Isi Slider
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((Settings[path1][path2] - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 5)
    fill.Parent = bg

    -- Geser & Update Angka
    local function UpdateValue(input)
        local rel = math.clamp((input.Position.X - bg.AbsolutePosition.X) / bg.AbsoluteSize.X, 0, 1)
        local val = math.floor(min + rel * (max - min))
        Settings[path1][path2] = val
        fill.Size = UDim2.new(rel, 0, 1, 0)
        lbl.Text = label .. ": " .. val
    end

    bg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            UpdateValue(input)
        end
    end)

    bg.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            UpdateValue(input)
        end
    end)
end

-- Isi Tab
local function LoadAimbot()
    Content:ClearAllChildren()
    CreateSwitch(5, "Aimbot Aktif", "Aimbot", "Enabled")
    CreateSwitch(45, "Tampilkan FOV", "Aimbot", "ShowFOV")
    CreateSlider(85, "Ukuran FOV", 20, 500, "Aimbot", "FOV")
    CreateSlider(140, "Jarak Maks", 100, 3500, "Aimbot", "MaxDistance")
end

local function LoadVisual()
    Content:ClearAllChildren()
    CreateSwitch(5, "ESP Kotak", "Visuals", "Box")
    CreateSwitch(45, "ESP Garis", "Visuals", "Line")
end

local function LoadMisc()
    Content:ClearAllChildren()
    CreateSwitch(5, "Noclip", "Misc", "Noclip")
    CreateSwitch(45, "Teleport Kill", "Misc", "TeleportKill")
    CreateSlider(85, "Jarak Teleport", 2, 15, "Misc", "KillDistance")
end

local function LoadInfo()
    Content:ClearAllChildren()
    local lbl = Instance.new("TextLabel", Content)
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = "Developer: @SenzxMods"
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 14
    lbl.TextColor3 = Theme.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Center
    lbl.TextYAlignment = Enum.TextYAlignment.Center
end

-- Tombol Tab
local function CreateTab(name, y)
    local btn = Instance.new("TextButton", Sidebar)
    btn.Size = UDim2.new(0.9, 0, 0, 32)
    btn.Position = UDim2.new(0.05, 0, 0, y)
    btn.BackgroundColor3 = Color3.new(0.2, 0.2, 0.25)
    btn.BackgroundTransparency = 0.15
    btn.Text = name
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.TextColor3 = Color3.new(1, 1, 1)
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    return btn
end

local tabAimbot = CreateTab("Aimbot", 10)
local tabVisual = CreateTab("Visual", 48)
local tabMisc = CreateTab("Misc", 86)
local tabInfo = CreateTab("Info", 124)

tabAimbot.MouseButton1Click:Connect(LoadAimbot)
tabVisual.MouseButton1Click:Connect(LoadVisual)
tabMisc.MouseButton1Click:Connect(LoadMisc)
tabInfo.MouseButton1Click:Connect(LoadInfo)

LoadAimbot()

-- Buka/Tutup Menu
FloatingBtn.MouseButton1Click:Connect(function()
    Settings.MenuOpen = not Settings.MenuOpen
    MainFrame.Visible = Settings.MenuOpen
end)

-- Ketuk 4 Jari Sembunyi/Tampil
Services.UserInputService.TouchTapInWorld:Connect(function(_, touches)
    if #touches == 4 then
        Settings.MenuOpen = not Settings.MenuOpen
        MainFrame.Visible = Settings.MenuOpen
        FloatingBtn.Visible = Settings.MenuOpen
    end
end)

-- Jalankan Semua Sistem
Services.RunService:BindToRenderStep("AimbotLogic", Enum.RenderPriority.Camera.Value + 1, RunAimbot)
Services.RunService:BindToRenderStep("TeleportLogic", Enum.RenderPriority.Camera.Value + 2, RunTeleportKill)
Services.RunService:BindToRenderStep("NoclipLogic", Enum.RenderPriority.Camera.Value + 3, RunNoclip)
Services.RunService:BindToRenderStep("ESPLogic", Enum.RenderPriority.Camera.Value + 4, UpdateESP)