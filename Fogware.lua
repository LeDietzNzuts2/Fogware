--[[
    FOGWARE // SPECTRE v5.0 (Refined Edition)
    Theme: Obsidian / Clean
    Generated for: Fog_User
]]

local Services = {
    Players = game:GetService("Players"),
    RunService = game:GetService("RunService"),
    TweenService = game:GetService("TweenService"),
    UserInputService = game:GetService("UserInputService"),
    CoreGui = game:GetService("CoreGui")
}

local LocalPlayer = Services.Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- // CONFIGURATION //
local Config = {
    Visuals = {
        Master = true,
        Box = true,
        BoxFill = false,
        Name = true,
        Health = true,
        Distance = true,
        Tracers = false,
        TextSize = 13,
        RenderDist = 3500
    },
    Settings = {
        TeamCheck = true,
        ShowAllies = false,
        MenuKey = Enum.KeyCode.RightControl
    },
    Colors = {
        Theme = {
            Background = Color3.fromRGB(10, 10, 12),
            Sidebar = Color3.fromRGB(14, 14, 16),
            Element = Color3.fromRGB(20, 20, 22),
            Text = Color3.fromRGB(240, 240, 240),
            TextDim = Color3.fromRGB(120, 120, 130),
            Accent = Color3.fromRGB(255, 255, 255), -- Monochrome accent
            Border = Color3.fromRGB(40, 40, 45)
        },
        ESP = {
            Enemy = Color3.fromRGB(255, 50, 50),
            Ally = Color3.fromRGB(0, 255, 120),
            Fill = Color3.fromRGB(255, 255, 255)
        }
    }
}

-- // UI LIBRARY //
local Library = {}
local UI_State = { Open = true, Tabs = {}, CurrentTab = nil }

function Library:Tween(obj, props, time)
    local info = TweenInfo.new(time or 0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    Services.TweenService:Create(obj, info, props):Play()
end

function Library:Validate(defaults, options)
    for i, v in pairs(defaults) do
        if options[i] == nil then options[i] = v end
    end
    return options
end

function Library:CreateWindow(title)
    if Services.CoreGui:FindFirstChild("SpectreUI") then Services.CoreGui.SpectreUI:Destroy() end

    local Screen = Instance.new("ScreenGui")
    Screen.Name = "SpectreUI"
    Screen.Parent = Services.CoreGui
    Screen.IgnoreGuiInset = true

    -- Main Container
    local Main = Instance.new("Frame")
    Main.Name = "Main"
    Main.Size = UDim2.fromOffset(700, 450)
    Main.Position = UDim2.fromScale(0.5, 0.5)
    Main.AnchorPoint = Vector2.new(0.5, 0.5)
    Main.BackgroundColor3 = Config.Colors.Theme.Background
    Main.BorderSizePixel = 0
    Main.ClipsDescendants = true
    Main.Parent = Screen

    -- Styling
    local UICorner = Instance.new("UICorner", Main)
    UICorner.CornerRadius = UDim.new(0, 10)
    
    local UIStroke = Instance.new("UIStroke", Main)
    UIStroke.Color = Config.Colors.Theme.Border
    UIStroke.Thickness = 1

    -- Sidebar
    local Sidebar = Instance.new("Frame")
    Sidebar.Name = "Sidebar"
    Sidebar.Size = UDim2.new(0, 200, 1, 0)
    Sidebar.BackgroundColor3 = Config.Colors.Theme.Sidebar
    Sidebar.BorderSizePixel = 0
    Sidebar.Parent = Main

    local SidebarBorder = Instance.new("Frame")
    SidebarBorder.Size = UDim2.new(0, 1, 1, 0)
    SidebarBorder.Position = UDim2.new(1, 0, 0, 0)
    SidebarBorder.BackgroundColor3 = Config.Colors.Theme.Border
    SidebarBorder.BorderSizePixel = 0
    SidebarBorder.Parent = Sidebar

    -- Title
    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Text = title
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.TextSize = 20
    TitleLabel.TextColor3 = Config.Colors.Theme.Accent
    TitleLabel.Size = UDim2.new(1, -40, 0, 60)
    TitleLabel.Position = UDim2.new(0, 20, 0, 0)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.Parent = Sidebar

    local Version = Instance.new("TextLabel")
    Version.Text = "v5.0"
    Version.Font = Enum.Font.Gotham
    Version.TextSize = 11
    Version.TextColor3 = Config.Colors.Theme.TextDim
    Version.Position = UDim2.new(0, 20, 0, 35)
    Version.Size = UDim2.new(0, 50, 0, 15)
    Version.BackgroundTransparency = 1
    Version.TextXAlignment = Enum.TextXAlignment.Left
    Version.Parent = Sidebar

    -- User Profile (Bottom Left)
    local Profile = Instance.new("Frame")
    Profile.Size = UDim2.new(1, 0, 0, 60)
    Profile.Position = UDim2.new(0, 0, 1, -60)
    Profile.BackgroundTransparency = 1
    Profile.Parent = Sidebar

    local Avatar = Instance.new("ImageLabel")
    Avatar.Size = UDim2.fromOffset(32, 32)
    Avatar.Position = UDim2.new(0, 20, 0.5, -16)
    Avatar.BackgroundColor3 = Config.Colors.Theme.Element
    Avatar.Image = Services.Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
    Avatar.Parent = Profile
    
    local AvCorner = Instance.new("UICorner", Avatar)
    AvCorner.CornerRadius = UDim.new(0, 6)

    local UserTxt = Instance.new("TextLabel")
    UserTxt.Text = LocalPlayer.Name
    UserTxt.Font = Enum.Font.GothamMedium
    UserTxt.TextSize = 12
    UserTxt.TextColor3 = Config.Colors.Theme.Text
    UserTxt.BackgroundTransparency = 1
    UserTxt.Position = UDim2.new(0, 62, 0.5, -8)
    UserTxt.Size = UDim2.new(0, 100, 0, 16)
    UserTxt.TextXAlignment = Enum.TextXAlignment.Left
    UserTxt.Parent = Profile

    -- Tab Container
    local TabContainer = Instance.new("Frame")
    TabContainer.Size = UDim2.new(1, 0, 1, -140)
    TabContainer.Position = UDim2.new(0, 0, 0, 70)
    TabContainer.BackgroundTransparency = 1
    TabContainer.Parent = Sidebar

    local TabList = Instance.new("UIListLayout", TabContainer)
    TabList.SortOrder = Enum.SortOrder.LayoutOrder
    TabList.Padding = UDim.new(0, 5)

    -- Content Area
    local Content = Instance.new("Frame")
    Content.Name = "Content"
    Content.Size = UDim2.new(1, -200, 1, 0)
    Content.Position = UDim2.new(0, 200, 0, 0)
    Content.BackgroundTransparency = 1
    Content.Parent = Main

    -- Dragging
    local Dragging, DragInput, DragStart, StartPos
    local function Update(input)
        local delta = input.Position - DragStart
        Main.Position = UDim2.new(StartPos.X.Scale, StartPos.X.Offset + delta.X, StartPos.Y.Scale, StartPos.Y.Offset + delta.Y)
    end
    Sidebar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            Dragging = true; DragStart = input.Position; StartPos = Main.Position
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then Dragging = false end end)
        end
    end)
    Sidebar.InputChanged:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then DragInput = input end end)
    Services.UserInputService.InputChanged:Connect(function(input) if input == DragInput and Dragging then Update(input) end end)

    -- Toggle UI Keybind
    Services.UserInputService.InputBegan:Connect(function(input, gpe)
        if not gpe and input.KeyCode == Config.Settings.MenuKey then
            UI_State.Open = not UI_State.Open
            Main.Visible = UI_State.Open
        end
    end)

    return {Main = Main, Tabs = TabContainer, Content = Content, Library = self}
end

function Library:Tab(window, name, icon)
    local TabButton = Instance.new("TextButton")
    TabButton.Size = UDim2.new(1, -20, 0, 40)
    TabButton.BackgroundTransparency = 1
    TabButton.Text = ""
    TabButton.Parent = window.Tabs
    
    -- Positioning for padding
    local Padding = Instance.new("UIPadding", TabButton)
    Padding.PaddingLeft = UDim.new(0, 20)

    local Icon = Instance.new("ImageLabel")
    Icon.Size = UDim2.fromOffset(20, 20)
    Icon.Position = UDim2.new(0, 0, 0.5, -10)
    Icon.BackgroundTransparency = 1
    Icon.Image = icon or ""
    Icon.ImageColor3 = Config.Colors.Theme.TextDim
    Icon.Parent = TabButton

    local Title = Instance.new("TextLabel")
    Title.Text = name
    Title.Font = Enum.Font.GothamMedium
    Title.TextSize = 13
    Title.TextColor3 = Config.Colors.Theme.TextDim
    Title.BackgroundTransparency = 1
    Title.Position = UDim2.new(0, 30, 0, 0)
    Title.Size = UDim2.new(1, -30, 1, 0)
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = TabButton

    local Indicator = Instance.new("Frame")
    Indicator.Size = UDim2.new(0, 3, 0.6, 0)
    Indicator.Position = UDim2.new(0, -20, 0.2, 0)
    Indicator.BackgroundColor3 = Config.Colors.Theme.Accent
    Indicator.BackgroundTransparency = 1
    Indicator.Parent = TabButton
    
    local IndicatorCorner = Instance.new("UICorner", Indicator)
    IndicatorCorner.CornerRadius = UDim.new(0, 2)

    -- Tab Content Frame
    local Page = Instance.new("ScrollingFrame")
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.BackgroundTransparency = 1
    Page.ScrollBarThickness = 2
    Page.ScrollBarImageColor3 = Config.Colors.Theme.Border
    Page.Visible = false
    Page.Parent = window.Content
    
    local PageLayout = Instance.new("UIListLayout", Page)
    PageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    PageLayout.Padding = UDim.new(0, 8)
    
    local PagePad = Instance.new("UIPadding", Page)
    PagePad.PaddingTop = UDim.new(0, 25)
    PagePad.PaddingLeft = UDim.new(0, 25)
    PagePad.PaddingRight = UDim.new(0, 25)

    -- Header in Page
    local PageHeader = Instance.new("TextLabel")
    PageHeader.Text = name .. " Configuration"
    PageHeader.Font = Enum.Font.GothamBold
    PageHeader.TextSize = 22
    PageHeader.TextColor3 = Config.Colors.Theme.Text
    PageHeader.BackgroundTransparency = 1
    PageHeader.Size = UDim2.new(1, 0, 0, 40)
    PageHeader.TextXAlignment = Enum.TextXAlignment.Left
    PageHeader.Parent = Page

    -- Activate Logic
    TabButton.MouseButton1Click:Connect(function()
        -- Reset all
        for _, btn in pairs(window.Tabs:GetChildren()) do
            if btn:IsA("TextButton") then
                Library:Tween(btn:FindFirstChild("TextLabel"), {TextColor3 = Config.Colors.Theme.TextDim})
                Library:Tween(btn:FindFirstChild("ImageLabel"), {ImageColor3 = Config.Colors.Theme.TextDim})
                Library:Tween(btn:FindFirstChild("Frame"), {BackgroundTransparency = 1})
            end
        end
        for _, pg in pairs(window.Content:GetChildren()) do pg.Visible = false end
        
        -- Activate current
        Library:Tween(Title, {TextColor3 = Config.Colors.Theme.Text})
        Library:Tween(Icon, {ImageColor3 = Config.Colors.Theme.Text})
        Library:Tween(Indicator, {BackgroundTransparency = 0})
        Page.Visible = true
    end)

    -- Select first tab default
    if not UI_State.CurrentTab then
        UI_State.CurrentTab = Page
        Page.Visible = true
        Title.TextColor3 = Config.Colors.Theme.Text
        Icon.ImageColor3 = Config.Colors.Theme.Text
        Indicator.BackgroundTransparency = 0
    end

    return Page
end

function Library:Toggle(parent, text, configTable, configKey)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, 0, 0, 45)
    Button.BackgroundColor3 = Config.Colors.Theme.Element
    Button.AutoButtonColor = false
    Button.Text = ""
    Button.Parent = parent
    
    local Corner = Instance.new("UICorner", Button)
    Corner.CornerRadius = UDim.new(0, 8)

    local Stroke = Instance.new("UIStroke", Button)
    Stroke.Color = Config.Colors.Theme.Border
    Stroke.Thickness = 1
    Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    local Label = Instance.new("TextLabel")
    Label.Text = text
    Label.Font = Enum.Font.GothamMedium
    Label.TextSize = 13
    Label.TextColor3 = Config.Colors.Theme.Text
    Label.BackgroundTransparency = 1
    Label.Size = UDim2.new(1, -60, 1, 0)
    Label.Position = UDim2.new(0, 15, 0, 0)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Button

    -- Switch Graphic
    local Switch = Instance.new("Frame")
    Switch.Size = UDim2.fromOffset(40, 20)
    Switch.Position = UDim2.new(1, -55, 0.5, -10)
    Switch.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    Switch.Parent = Button
    
    local SwCorner = Instance.new("UICorner", Switch)
    SwCorner.CornerRadius = UDim.new(1, 0)

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.fromOffset(16, 16)
    Knob.Position = UDim2.new(0, 2, 0.5, -8)
    Knob.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    Knob.Parent = Switch
    
    local KnobCorner = Instance.new("UICorner", Knob)
    KnobCorner.CornerRadius = UDim.new(1, 0)

    local function Update()
        if configTable[configKey] then
            Library:Tween(Switch, {BackgroundColor3 = Config.Colors.Theme.Accent})
            Library:Tween(Knob, {Position = UDim2.new(1, -18, 0.5, -8), BackgroundColor3 = Color3.fromRGB(0, 0, 0)})
        else
            Library:Tween(Switch, {BackgroundColor3 = Color3.fromRGB(30, 30, 35)})
            Library:Tween(Knob, {Position = UDim2.new(0, 2, 0.5, -8), BackgroundColor3 = Color3.fromRGB(100, 100, 100)})
        end
    end

    Button.MouseButton1Click:Connect(function()
        configTable[configKey] = not configTable[configKey]
        Update()
    end)
    Update()
    return Button
end

function Library:Slider(parent, text, min, max, default, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 60)
    Frame.BackgroundColor3 = Config.Colors.Theme.Element
    Frame.Parent = parent
    
    local Corner = Instance.new("UICorner", Frame)
    Corner.CornerRadius = UDim.new(0, 8)
    local Stroke = Instance.new("UIStroke", Frame)
    Stroke.Color = Config.Colors.Theme.Border
    Stroke.Thickness = 1

    local Label = Instance.new("TextLabel")
    Label.Text = text
    Label.Font = Enum.Font.GothamMedium
    Label.TextSize = 13
    Label.TextColor3 = Config.Colors.Theme.Text
    Label.BackgroundTransparency = 1
    Label.Position = UDim2.new(0, 15, 0, 10)
    Label.Size = UDim2.new(1, -30, 0, 20)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local ValueLabel = Instance.new("TextLabel")
    ValueLabel.Text = tostring(default)
    ValueLabel.Font = Enum.Font.Gotham
    ValueLabel.TextSize = 13
    ValueLabel.TextColor3 = Config.Colors.Theme.TextDim
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.Position = UDim2.new(1, -50, 0, 10)
    ValueLabel.Size = UDim2.new(0, 35, 0, 20)
    ValueLabel.TextXAlignment = Enum.TextXAlignment.Right
    ValueLabel.Parent = Frame

    local SliderBar = Instance.new("Frame")
    SliderBar.Size = UDim2.new(1, -30, 0, 4)
    SliderBar.Position = UDim2.new(0, 15, 0, 40)
    SliderBar.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    SliderBar.BorderSizePixel = 0
    SliderBar.Parent = Frame
    
    local BarCorner = Instance.new("UICorner", SliderBar)
    BarCorner.CornerRadius = UDim.new(1, 0)

    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new(0, 0, 1, 0)
    Fill.BackgroundColor3 = Config.Colors.Theme.Accent
    Fill.BorderSizePixel = 0
    Fill.Parent = SliderBar
    
    local FillCorner = Instance.new("UICorner", Fill)
    FillCorner.CornerRadius = UDim.new(1, 0)

    local function Update(input)
        local SizeX = math.clamp((input.Position.X - SliderBar.AbsolutePosition.X) / SliderBar.AbsoluteSize.X, 0, 1)
        local Value = math.floor(min + ((max - min) * SizeX))
        Fill.Size = UDim2.new(SizeX, 0, 1, 0)
        ValueLabel.Text = tostring(Value)
        if callback then callback(Value) end
    end

    SliderBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local dragging = true
            Update(input)
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
            local moveConn = Services.UserInputService.InputChanged:Connect(function(inp)
                if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
                    Update(inp)
                end
            end)
        end
    end)
    
    -- Set Initial
    local percent = (default - min) / (max - min)
    Fill.Size = UDim2.new(percent, 0, 1, 0)
end

-- // INITIALIZE UI //
local Window = Library:CreateWindow("SPECTRE")
local VisualsTab = Library:Tab(Window, "Visuals", "rbxassetid://6034226307") -- Search icon
local AimbotTab = Library:Tab(Window, "Aimbot", "rbxassetid://6034226315") -- Target icon
local SettingsTab = Library:Tab(Window, "Settings", "rbxassetid://6031280882") -- Cog icon

-- Visuals
Library:Toggle(VisualsTab, "Enabled Master", Config.Visuals, "Master")
Library:Toggle(VisualsTab, "Box ESP", Config.Visuals, "Box")
Library:Toggle(VisualsTab, "Ghost Fill", Config.Visuals, "BoxFill")
Library:Toggle(VisualsTab, "Name ESP", Config.Visuals, "Name")
Library:Toggle(VisualsTab, "Health Text", Config.Visuals, "Health")
Library:Slider(VisualsTab, "Render Distance", 100, 5000, 3500, function(v) Config.Visuals.RenderDist = v end)

-- Settings
Library:Toggle(SettingsTab, "Team Check", Config.Settings, "TeamCheck")
Library:Toggle(SettingsTab, "Show Allies", Config.Settings, "ShowAllies")

-- // LOGIC //
local function NewDrawing(Type, Props)
    local Obj = Drawing.new(Type)
    if Props then for i, v in pairs(Props) do Obj[i] = v end end
    return Obj
end

local Cache = {ESP = {}}

Services.RunService.RenderStepped:Connect(function()
    for _, Player in pairs(Services.Players:GetPlayers()) do
        if Player ~= LocalPlayer then
            if not Cache.ESP[Player] then
                Cache.ESP[Player] = {
                    Box = NewDrawing("Square", {Thickness = 1, ZIndex = 2}),
                    Fill = NewDrawing("Square", {Filled = true, ZIndex = 1}),
                    Name = NewDrawing("Text", {Center = true, Outline = true, Font = 2, Size = 13, ZIndex = 3}),
                    Stats = NewDrawing("Text", {Center = false, Outline = true, Font = 2, Size = 11, ZIndex = 3})
                }
            end

            local D = Cache.ESP[Player]
            local Char = Player.Character
            
            -- Checks
            local Valid = (Char and Char:FindFirstChild("HumanoidRootPart") and Char:FindFirstChild("Humanoid") and Char.Humanoid.Health > 0)
            local IsAlly = (Player.Team ~= nil and Player.Team == LocalPlayer.Team)
            local Show = Config.Visuals.Master and Valid
            
            if Config.Settings.TeamCheck and IsAlly and not Config.Settings.ShowAllies then Show = false end

            if Show then
                local HRP = Char.HumanoidRootPart
                local Vec, OnScreen = Camera:WorldToViewportPoint(HRP.Position)
                local Dist = (Camera.CFrame.Position - HRP.Position).Magnitude

                if OnScreen and Dist <= Config.Visuals.RenderDist then
                    local Head = Camera:WorldToViewportPoint(HRP.Position + Vector3.new(0, 2, 0))
                    local Leg = Camera:WorldToViewportPoint(HRP.Position - Vector3.new(0, 3, 0))
                    local H = math.abs(Head.Y - Leg.Y)
                    local W = H / 1.5
                    local Pos = Vector2.new(Vec.X - W/2, Vec.Y - H/2)
                    local Color = IsAlly and Config.Colors.ESP.Ally or Config.Colors.ESP.Enemy

                    -- Box
                    D.Box.Visible = Config.Visuals.Box
                    D.Box.Size = Vector2.new(W, H)
                    D.Box.Position = Pos
                    D.Box.Color = Color

                    -- Fill
                    D.Fill.Visible = Config.Visuals.BoxFill
                    D.Fill.Size = Vector2.new(W, H)
                    D.Fill.Position = Pos
                    D.Fill.Color = Config.Colors.ESP.Fill
                    D.Fill.Transparency = 0.2

                    -- Name
                    D.Name.Visible = Config.Visuals.Name
                    D.Name.Text = Player.Name
                    D.Name.Position = Vector2.new(Vec.X, Pos.Y - 15)
                    D.Name.Color = Color3.new(1,1,1)

                    -- Stats
                    D.Stats.Visible = Config.Visuals.Health
                    D.Stats.Text = math.floor(Char.Humanoid.Health) .. " HP"
                    D.Stats.Position = Vector2.new(Pos.X + W + 4, Pos.Y)
                    D.Stats.Color = Color3.new(0,1,0.5)
                else
                    for _, v in pairs(D) do v.Visible = false end
                end
            else
                for _, v in pairs(D) do v.Visible = false end
            end
        elseif Cache.ESP[Player] then
            for _, v in pairs(Cache.ESP[Player]) do v.Visible = false end
        end
    end
end)

Services.Players.PlayerRemoving:Connect(function(P)
    if Cache.ESP[P] then
        for _, v in pairs(Cache.ESP[P]) do v:Remove() end
        Cache.ESP[P] = nil
    end
end)

print("SPECTRE v5.0 Loaded.")
