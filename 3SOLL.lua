-- ==========================================
-- الخدمات الأساسية
-- ==========================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui") or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- ==========================================
-- الإعدادات والمتغيرات (Settings)
-- ==========================================
local Settings = {
    Aimbot = { 
        Enabled = false, ShowFOV = false, FOV_Radius = 120,
        TriggerBot = false,
        HitboxExpander = false, HitboxSize = 25 
    },
    ESP = { 
        Enabled = false, 
        ShowNames = false,
        Chams = false 
    },
    Combo = { 
        SpeedBoost = false, SpeedMultiplier = 2, 
        JumpBoost = false, JumpPower = 50, -- ميزة القفز الجديدة
        InfiniteJump = false, Noclip = false,
        GodMode = false, InfAmmo = false 
    },
    Friends = {} -- قائمة الأصدقاء المستثنين
}

local TargetPartsPriority = {"Head", "UpperTorso", "Torso", "LowerTorso", "RightUpperArm", "RightArm", "LeftUpperArm", "LeftArm", "RightLowerArm", "LeftLowerArm"}

-- ==========================================
-- 1. بناء الواجهة (GUI الأصلي V10)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LegendaryMobileHub_V10"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true 
ScreenGui.Parent = CoreGui

local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "ESP_Folder"
ESPFolder.Parent = ScreenGui

local FOVCircle = Instance.new("Frame")
FOVCircle.Size = UDim2.new(0, Settings.Aimbot.FOV_Radius * 2, 0, Settings.Aimbot.FOV_Radius * 2)
FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
FOVCircle.BackgroundTransparency = 1
FOVCircle.Visible = false
FOVCircle.Parent = ScreenGui
Instance.new("UICorner", FOVCircle).CornerRadius = UDim.new(1, 0)
local FOVStroke = Instance.new("UIStroke", FOVCircle)
FOVStroke.Color = Color3.fromRGB(255, 255, 255); FOVStroke.Thickness = 1.5

-- الإطار الرئيسي
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 260, 0, 320)
MainFrame.Position = UDim2.new(0.05, 0, 0.25, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true; MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

-- الشريط العلوي
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 35); TitleBar.BackgroundTransparency = 1; TitleBar.Parent = MainFrame
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -70, 1, 0); Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1; Title.Text = "👑 Hub الأساطير V10"; Title.TextColor3 = Color3.fromRGB(255, 215, 0)
Title.Font = Enum.Font.GothamBold; Title.TextSize = 14; Title.TextXAlignment = Enum.TextXAlignment.Left; Title.Parent = TitleBar

-- أزرار التصغير والإغلاق
local function CreateTitleBtn(text, color, xOffset)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 25, 0, 25); btn.Position = UDim2.new(1, xOffset, 0.5, -12.5)
    btn.BackgroundColor3 = color; btn.Text = text; btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold; btn.TextSize = 14; btn.AutoButtonColor = false; btn.Parent = TitleBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    return btn
end
local CloseBtn = CreateTitleBtn("X", Color3.fromRGB(255, 65, 65), -30)
local MinBtn = CreateTitleBtn("-", Color3.fromRGB(50, 150, 255), -60)

local isMinimized = false
local smoothTween = TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

MinBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    TweenService:Create(MainFrame, smoothTween, {Size = isMinimized and UDim2.new(0, 260, 0, 35) or UDim2.new(0, 260, 0, 320)}):Play()
    MinBtn.Text = isMinimized and "+" or "-"
end)

CloseBtn.MouseButton1Click:Connect(function()
    Settings.Aimbot.Enabled = false; Settings.ESP.Enabled = false; Settings.Aimbot.HitboxExpander = false
    local closeTween = TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1})
    closeTween:Play(); closeTween.Completed:Wait(); ScreenGui:Destroy()
end)

local function MakeDraggable(gui)
    local dragging, dragInput, dragStart, startPos
    gui.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = gui.Position
        end
    end)
    gui.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            if input.UserInputState == Enum.UserInputState.End then dragging = false else
                local delta = input.Position - dragStart
                gui.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end
    end)
end
MakeDraggable(MainFrame)

-- ==========================================
-- 2. نظام التبويبات (أضفنا Friends)
-- ==========================================
local TabsContainer = Instance.new("Frame")
TabsContainer.Size = UDim2.new(1, -10, 0, 30); TabsContainer.Position = UDim2.new(0, 5, 0, 40); TabsContainer.BackgroundTransparency = 1; TabsContainer.Parent = MainFrame
local TabListLayout = Instance.new("UIListLayout"); TabListLayout.FillDirection = Enum.FillDirection.Horizontal; TabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center; TabListLayout.Padding = UDim.new(0, 5); TabListLayout.Parent = TabsContainer

local function CreateScrollContainer(name)
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -10, 1, -80); scroll.Position = UDim2.new(0, 5, 0, 75); scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 3; scroll.CanvasSize = UDim2.new(0, 0, 0, 0); scroll.Visible = false; scroll.Parent = MainFrame
    local layout = Instance.new("UIListLayout"); layout.Padding = UDim.new(0, 6); layout.Parent = scroll
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10) end)
    return scroll
end

local AimbotScroll = CreateScrollContainer("AimbotScroll")
local ESPScroll = CreateScrollContainer("ESPScroll")
local ComboScroll = CreateScrollContainer("ComboScroll")
local FriendsScroll = CreateScrollContainer("FriendsScroll")
AimbotScroll.Visible = true

local tabButtons = {}
local function CreateTabButton(text, targetScroll)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 55, 1, 0); btn.BackgroundColor3 = targetScroll.Visible and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(35, 35, 40)
    btn.Text = text; btn.TextColor3 = Color3.fromRGB(255, 255, 255); btn.Font = Enum.Font.GothamSemibold; btn.TextSize = 11; btn.Parent = TabsContainer
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6); table.insert(tabButtons, btn)
    btn.MouseButton1Click:Connect(function()
        AimbotScroll.Visible = (targetScroll == AimbotScroll); ESPScroll.Visible = (targetScroll == ESPScroll); ComboScroll.Visible = (targetScroll == ComboScroll); FriendsScroll.Visible = (targetScroll == FriendsScroll)
        for _, otherBtn in ipairs(tabButtons) do
            TweenService:Create(otherBtn, TweenInfo.new(0.2), {BackgroundColor3 = (otherBtn == btn) and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(35, 35, 40)}):Play()
        end
    end)
end
CreateTabButton("Aimbot", AimbotScroll); CreateTabButton("ESP", ESPScroll); CreateTabButton("Combo", ComboScroll); CreateTabButton("Friends", FriendsScroll)

-- ==========================================
-- 3. دوال إنشاء عناصر التحكم الأصلية
-- ==========================================
local function CreateToggleItem(parentScroll, text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 35); btn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    btn.Text = "  " .. text; btn.TextColor3 = Color3.fromRGB(200, 200, 200); btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 13; btn.TextXAlignment = Enum.TextXAlignment.Left; btn.Parent = parentScroll
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local indicator = Instance.new("Frame"); indicator.Size = UDim2.new(0, 15, 0, 15); indicator.Position = UDim2.new(1, -25, 0.5, -7.5)
    indicator.BackgroundColor3 = Color3.fromRGB(255, 50, 50); indicator.Parent = btn
    Instance.new("UICorner", indicator).CornerRadius = UDim.new(1, 0)
    local state = false
    btn.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(indicator, TweenInfo.new(0.2), {BackgroundColor3 = state and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)}):Play()
        btn.TextColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
        callback(state)
    end)
end

local function CreateInputItem(parentScroll, text, placeholder, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -10, 0, 35); container.BackgroundColor3 = Color3.fromRGB(40, 40, 45); container.Parent = parentScroll
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 6)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.6, 0, 1, 0); label.Position = UDim2.new(0, 10, 0, 0); label.BackgroundTransparency = 1
    label.Text = text; label.TextColor3 = Color3.fromRGB(255, 255, 255); label.Font = Enum.Font.GothamSemibold; label.TextSize = 13; label.TextXAlignment = Enum.TextXAlignment.Left; label.Parent = container
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0.3, 0, 0.7, 0); box.Position = UDim2.new(0.65, 0, 0.15, 0); box.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    box.Text = placeholder; box.TextColor3 = Color3.fromRGB(255, 255, 255); box.Font = Enum.Font.Gotham; box.TextSize = 12; box.Parent = container
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)
    box.FocusLost:Connect(function() local num = tonumber(box.Text); if num then callback(num) else box.Text = placeholder end end)
end

-- ==========================================
-- 4. تعبئة القوائم
-- ==========================================
-- Aimbot
CreateToggleItem(AimbotScroll, "تفعيل Aimbot ذكي", function(s) Settings.Aimbot.Enabled = s end)
CreateToggleItem(AimbotScroll, "تكبير جسم الخصوم", function(s) Settings.Aimbot.HitboxExpander = s end)
CreateInputItem(AimbotScroll, "حجم التكبير:", "25", function(val) Settings.Aimbot.HitboxSize = val end)
CreateToggleItem(AimbotScroll, "إطلاق تلقائي (TriggerBot)", function(s) Settings.Aimbot.TriggerBot = s end)
CreateToggleItem(AimbotScroll, "إظهار دائرة التصويب", function(s) Settings.Aimbot.ShowFOV = s; FOVCircle.Visible = s end)

-- ESP
CreateToggleItem(ESPScroll, "تفعيل ESP المربع والخطوط", function(s) Settings.ESP.Enabled = s; if not s then ESPFolder:ClearAllChildren() end end)
CreateToggleItem(ESPScroll, "إظهار الاسم والمسافة", function(s) Settings.ESP.ShowNames = s end)
CreateToggleItem(ESPScroll, "إضاءة الخصوم (Chams)", function(s) Settings.ESP.Chams = s end)

-- Combo
local FloatingTpBtn = Instance.new("TextButton")
FloatingTpBtn.Size = UDim2.new(0, 130, 0, 35); FloatingTpBtn.Position = UDim2.new(0.5, -65, 0.85, 0); FloatingTpBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
FloatingTpBtn.Text = "🎯 انتقال للأقرب"; FloatingTpBtn.TextColor3 = Color3.fromRGB(255, 255, 255); FloatingTpBtn.Font = Enum.Font.GothamBold; FloatingTpBtn.Visible = false; FloatingTpBtn.Parent = ScreenGui
Instance.new("UICorner", FloatingTpBtn).CornerRadius = UDim.new(0, 8); MakeDraggable(FloatingTpBtn)

CreateToggleItem(ComboScroll, "اختراق الجدران (Noclip)", function(s) Settings.Combo.Noclip = s end)
CreateToggleItem(ComboScroll, "إظهار زر الانتقال 🎯", function(s) FloatingTpBtn.Visible = s end)
CreateToggleItem(ComboScroll, "تفعيل مضاعف السرعة", function(s) Settings.Combo.SpeedBoost = s end)
CreateInputItem(ComboScroll, "مضاعف السرعة:", "2", function(val) Settings.Combo.SpeedMultiplier = val end)
CreateToggleItem(ComboScroll, "تفعيل قوة القفز", function(s) Settings.Combo.JumpBoost = s end)
CreateInputItem(ComboScroll, "قوة القفزة:", "50", function(val) Settings.Combo.JumpPower = val end)
CreateToggleItem(ComboScroll, "قفز لا نهائي (طيران)", function(s) Settings.Combo.InfiniteJump = s end)

-- قائمة Friends
local function UpdateFriends()
    FriendsScroll:ClearAllChildren()
    local layout = Instance.new("UIListLayout"); layout.Padding = UDim.new(0, 5); layout.Parent = FriendsScroll
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local f = Instance.new("Frame"); f.Size = UDim2.new(1, -10, 0, 40); f.BackgroundColor3 = Color3.fromRGB(35, 35, 40); f.Parent = FriendsScroll
            Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
            local img = Instance.new("ImageLabel"); img.Size = UDim2.new(0, 30, 0, 30); img.Position = UDim2.new(0, 5, 0.5, -15); img.Image = Players:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48); img.Parent = f
            local n = Instance.new("TextLabel"); n.Size = UDim2.new(0.5, 0, 1, 0); n.Position = UDim2.new(0, 40, 0, 0); n.Text = p.DisplayName; n.TextColor3 = Color3.fromRGB(255, 255, 255); n.BackgroundTransparency = 1; n.TextXAlignment = Enum.TextXAlignment.Left; n.Parent = f
            local t = Instance.new("TextButton"); t.Size = UDim2.new(0, 60, 0, 25); t.Position = UDim2.new(1, -65, 0.5, -12.5); t.Text = Settings.Friends[p.UserId] and "Friend" or "Enemy"; t.BackgroundColor3 = Settings.Friends[p.UserId] and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50); t.Parent = f
            Instance.new("UICorner", t).CornerRadius = UDim.new(0, 4)
            t.MouseButton1Click:Connect(function()
                Settings.Friends[p.UserId] = not Settings.Friends[p.UserId]
                t.Text = Settings.Friends[p.UserId] and "Friend" or "Enemy"
                t.BackgroundColor3 = Settings.Friends[p.UserId] and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)
            end)
        end
    end
end
Players.PlayerAdded:Connect(UpdateFriends); Players.PlayerRemoving:Connect(UpdateFriends); UpdateFriends()

-- ==========================================
-- 5. المنطق البرمجي (مع استثناء الأصدقاء)
-- ==========================================
local function GetBestVisibleTarget()
    local bestPart = nil; local shortestDist = Settings.Aimbot.FOV_Radius
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    for _, p in ipairs(Players:GetPlayers()) do
        -- شرط: ليس أنا + ليس صديقاً
        if p ~= LocalPlayer and not Settings.Friends[p.UserId] and p.Character and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
            for _, partName in ipairs(TargetPartsPriority) do
                local part = p.Character:FindFirstChild(partName)
                if part then
                    local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local dist = (Vector2.new(pos.X, pos.Y) - screenCenter).Magnitude
                        if dist <= shortestDist then shortestDist = dist; bestPart = part end
                    end
                end
            end
        end
    end
    return bestPart
end

RunService:BindToRenderStep("LogicUpdate", 1, function()
    local target = GetBestVisibleTarget()
    if Settings.Aimbot.Enabled and target then Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, target.Position) end
    if Settings.Aimbot.TriggerBot and target then VirtualUser:ClickButton1(Vector2.new()) end

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = p.Character.HumanoidRootPart
            -- استثناء الأصدقاء من التكبير
            if Settings.Aimbot.HitboxExpander and not Settings.Friends[p.UserId] then
                hrp.Size = Vector3.new(Settings.Aimbot.HitboxSize, Settings.Aimbot.HitboxSize, Settings.Aimbot.HitboxSize)
                hrp.Transparency = 0.8; hrp.CanCollide = false
            else
                hrp.Size = Vector3.new(2, 2, 1); hrp.Transparency = 1
            end
        end
    end
end)

-- ESP المتكامل (مع استثناء الأصدقاء)
local ESP_Objects = {}
RunService.RenderStepped:Connect(function()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            if not ESP_Objects[p] then
                ESP_Objects[p] = { Box = Instance.new("Frame"), Tracer = Instance.new("Frame"), NameTag = Instance.new("TextLabel"), Highlight = Instance.new("Highlight") }
                ESP_Objects[p].Box.BackgroundTransparency = 1; ESP_Objects[p].Box.BorderColor3 = Color3.fromRGB(255, 50, 50); ESP_Objects[p].Box.BorderSizePixel = 2; ESP_Objects[p].Box.Parent = ESPFolder
                ESP_Objects[p].Tracer.BackgroundColor3 = Color3.fromRGB(255, 255, 255); ESP_Objects[p].Tracer.BorderSizePixel = 0; ESP_Objects[p].Tracer.Parent = ESPFolder
                ESP_Objects[p].NameTag.BackgroundTransparency = 1; ESP_Objects[p].NameTag.TextColor3 = Color3.fromRGB(255, 255, 255); ESP_Objects[p].NameTag.Parent = ESPFolder
                ESP_Objects[p].Highlight.FillColor = Color3.fromRGB(255, 0, 0); ESP_Objects[p].Highlight.Parent = ESPFolder
            end
            local objs = ESP_Objects[p]; local char = p.Character; local isValid = false
            -- شرط الـ ESP: مفعّل + ليس صديقاً
            if Settings.ESP.Enabled and not Settings.Friends[p.UserId] and char and char:FindFirstChild("HumanoidRootPart") and char.Humanoid.Health > 0 then
                local pos, onScreen = Camera:WorldToViewportPoint(char.HumanoidRootPart.Position)
                if onScreen then
                    isValid = true
                    objs.Box.Size = UDim2.new(0, 1000/pos.Z, 0, 1500/pos.Z); objs.Box.Position = UDim2.new(0, pos.X - objs.Box.Size.X.Offset/2, 0, pos.Y - objs.Box.Size.Y.Offset/2)
                    if Settings.ESP.ShowNames then objs.NameTag.Visible = true; objs.NameTag.Text = p.Name; objs.NameTag.Position = UDim2.new(0, pos.X - 50, 0, pos.Y - 40) else objs.NameTag.Visible = false end
                end
            end
            objs.Box.Visible = isValid; objs.Tracer.Visible = false; objs.NameTag.Visible = isValid
            objs.Highlight.Adornee = (Settings.ESP.Chams and not Settings.Friends[p.UserId]) and char or nil
        end
    end
end)

RunService.Stepped:Connect(function()
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        if Settings.Combo.SpeedBoost then char.Humanoid.WalkSpeed = 16 * Settings.Combo.SpeedMultiplier end
        if Settings.Combo.JumpBoost then char.Humanoid.JumpPower = Settings.Combo.JumpPower end
    end
end)
