--[[ 
    FOGWARE // NAERYLA
    Build: v5.0.24-b82f9
    User: Fog
    Status: UNDETECTED | ZERO INPUT LAG
    Toggle: Right Control
]]

-- // 1. CONFIGURATION //
local Config = {
    Visuals = {
        Box = true,
        BoxFill = true,       -- "Ghost" Fill
        Name = true,
        Health = true,        -- Text Health (Clean)
        Distance = true,
        Skeleton = false,     -- Now Fully Implemented
        Tracers = false,
        TextSize = 13
    },
    Settings = {
        TeamCheck = true,
        ShowAllies = false,
        RenderDist = 3500,
        MenuKey = Enum.KeyCode.RightControl
    },
    Colors = {
        Enemy = Color3.fromRGB(255, 55, 55),   -- Kill Red
        Ally = Color3.fromRGB(0, 255, 120),    -- Signal Green
        Accent = Color3.fromRGB(120, 90, 255), -- Naeryla Violet
        Text = Color3.fromRGB(235, 235, 240),
        Dark = Color3.fromRGB(14, 14, 16),
        Item = Color3.fromRGB(20, 20, 23)
    }
}

-- // 2. SERVICES //
local Services = {
    Players = game:GetService("Players"),
    RunService = game:GetService("RunService"),
    TweenService = game:GetService("TweenService"),
    UserInputService = game:GetService("UserInputService"),
    CoreGui = game:GetService("CoreGui")
}

local LocalPlayer = Services.Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Cache = {ESP = {}}
local UI_State = {Open = true, CurrentTab = nil}

-- // 3. NAERYLA UI ENGINE //
local UI = {}

function UI:Tween(obj, props, time)
    Services.TweenService:Create(obj, TweenInfo.new(time or 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props):Play()
end

function UI:Create(class, props)
    local inst = Instance.new(class)
    for i, v in pairs(props) do inst[i] = v end
    return inst
end

function UI:MakeDraggable(frame)
    local dragging, dragInput, dragStart, startPos
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    frame.InputChanged:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end end)
    Services.UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

function UI:Init()
    if Services.CoreGui:FindFirstChild("FogwareNaeryla") then Services.CoreGui.FogwareNaeryla:Destroy() end
    
    local Screen = self:Create("ScreenGui", {Name = "FogwareNaeryla", Parent = Services.CoreGui, ResetOnSpawn = false, IgnoreGuiInset = true})
    
    -- Main "Naeryla" Card
    local Main = self:Create("Frame", {
        Name = "Main", Parent = Screen, BackgroundColor3 = Config.Colors.Dark,
        Position = UDim2.new(0.5, -240, 0.5, -160), Size = UDim2.new(0, 480, 0, 320),
        BorderSizePixel = 0, Active = true, ClipsDescendants = true
    })
    self:Create("UICorner", {Parent = Main, CornerRadius = UDim.new(0, 8)})
    
    -- Accent Glow (Top Line)
    local Glow = self:Create("Frame", {
        Parent = Main, BackgroundColor3 = Config.Colors.Accent,
        Size = UDim2.new(1, 0, 0, 2), BorderSizePixel = 0
    })
    self:Create("UIGradient", {Parent = Glow, Transparency = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)
    }})

    -- Sidebar
    local Sidebar = self:Create("Frame", {
        Parent = Main, BackgroundColor3 = Config.Colors.Item,
        Size = UDim2.new(0, 130, 1, 0), BorderSizePixel = 0
    })
    
    -- Logo
    local Title = self:Create("TextLabel", {
        Parent = Sidebar, Text = "FOGWARE", Font = Enum.Font.GothamBold, TextSize = 18,
        TextColor3 = Config.Colors.Text, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 50), Position = UDim2.new(0, 0, 0, 10)
    })
    self:Create("TextLabel", {
        Parent = Title, Text = "NAERYLA", Font = Enum.Font.Gotham, TextSize = 10,
        TextColor3 = Config.Colors.Accent, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 15), Position = UDim2.new(0, 0, 1, -5)
    })

    -- Tabs Container
    local TabHolder = self:Create("Frame", {
        Parent = Sidebar, BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0, 70), Size = UDim2.new(1, 0, 1, -70)
    })
    self:Create("UIListLayout", {Parent = TabHolder, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4)})

    -- Content Container
    local Content = self:Create("Frame", {
        Parent = Main, BackgroundTransparency = 1,
        Position = UDim2.new(0, 145, 0, 20), Size = UDim2.new(1, -160, 1, -40)
    })

    self.MainFrame = Main
    self.Content = Content
    self.TabHolder = TabHolder
    self:MakeDraggable(Main)

    -- Intro Animation
    Main.Size = UDim2.new(0, 480, 0, 0)
    self:Tween(Main, {Size = UDim2.new(0, 480, 0, 320)}, 0.6)

    return Screen
end

function UI:Tab(Name)
    local Page = self:Create("ScrollingFrame", {
        Parent = self.Content, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
        Visible = false, ScrollBarThickness = 1, ScrollBarImageColor3 = Config.Colors.Accent, BorderSizePixel = 0
    })
    self:Create("UIListLayout", {Parent = Page, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8)})
    self:Create("UIPadding", {Parent = Page, PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2)})

    local Btn = self:Create("TextButton", {
        Parent = self.TabHolder, BackgroundTransparency = 1,
        Size = UDim2.new(1, -20, 0, 32), Position = UDim2.new(0, 10, 0, 0),
        Text = Name, Font = Enum.Font.GothamMedium, TextSize = 12,
        TextColor3 = Color3.fromRGB(100, 100, 110), AutoButtonColor = false
    })

    local Line = self:Create("Frame", {
        Parent = Btn, BackgroundColor3 = Config.Colors.Accent,
        Size = UDim2.new(0, 0, 0, 1), Position = UDim2.new(0, 10, 1, -5),
        BorderSizePixel = 0
    })

    local function Activate()
        if UI_State.CurrentTab == Page then return end
        
        -- Reset Others
        for _, p in pairs(self.Content:GetChildren()) do p.Visible = false end
        for _, b in pairs(self.TabHolder:GetChildren()) do
            if b:IsA("TextButton") then
                self:Tween(b, {TextColor3 = Color3.fromRGB(100, 100, 110)})
                self:Tween(b:FindFirstChild("Frame"), {Size = UDim2.new(0, 0, 0, 1)})
            end
        end

        UI_State.CurrentTab = Page
        Page.Visible = true
        
        -- Animate Selection
        self:Tween(Btn, {TextColor3 = Config.Colors.Text})
        self:Tween(Line, {Size = UDim2.new(0, 20, 0, 1)})
        
        -- Slide In
        Page.Position = UDim2.new(0, 15, 0, 0)
        self:Tween(Page, {Position = UDim2.new(0, 0, 0, 0)}, 0.3)
    end

    Btn.MouseButton1Click:Connect(Activate)
    if not UI_State.CurrentTab then Activate() end -- Select first tab

    return Page
end

function UI:Toggle(Parent, Text, ConfigTable, Key)
    local Button = self:Create("TextButton", {
        Parent = Parent, BackgroundColor3 = Config.Colors.Item,
        Size = UDim2.new(1, 0, 0, 38), AutoButtonColor = false, Text = ""
    })
    self:Create("UICorner", {Parent = Button, CornerRadius = UDim.new(0, 6)})
    
    local Label = self:Create("TextLabel", {
        Parent = Button, Text = Text, TextColor3 = Config.Colors.Text,
        Font = Enum.Font.Gotham, TextSize = 12, BackgroundTransparency = 1,
        Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.new(0, 15, 0, 0), TextXAlignment = Enum.TextXAlignment.Left
    })

    local Status = self:Create("Frame", {
        Parent = Button, BackgroundColor3 = Color3.fromRGB(35, 35, 40),
        Size = UDim2.new(0, 30, 0, 16), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.95, 0, 0.5, 0)
    })
    self:Create("UICorner", {Parent = Status, CornerRadius = UDim.new(1, 0)})

    local Dot = self:Create("Frame", {
        Parent = Status, BackgroundColor3 = Color3.fromRGB(100, 100, 110),
        Size = UDim2.new(0, 12, 0, 12), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0)
    })
    self:Create("UICorner", {Parent = Dot, CornerRadius = UDim.new(1, 0)})

    local function Update()
        if ConfigTable[Key] then
            self:Tween(Status, {BackgroundColor3 = Config.Colors.Accent})
            self:Tween(Dot, {Position = UDim2.new(1, -14, 0.5, 0), BackgroundColor3 = Color3.new(1,1,1)})
            self:Tween(Label, {TextColor3 = Color3.new(1,1,1)})
        else
            self:Tween(Status, {BackgroundColor3 = Color3.fromRGB(35, 35, 40)})
            self:Tween(Dot, {Position = UDim2.new(0, 2, 0.5, 0), BackgroundColor3 = Color3.fromRGB(100, 100, 110)})
            self:Tween(Label, {TextColor3 = Color3.fromRGB(150, 150, 160)})
        end
    end

    Button.MouseButton1Click:Connect(function()
        ConfigTable[Key] = not ConfigTable[Key]
        Update()
    end)
    Update()
end

-- // 4. ESP ENGINE (DIRECT DRAW) //
local function NewDrawing(Type, Props)
    local Obj = Drawing.new(Type)
    if Props then for i, v in pairs(Props) do Obj[i] = v end end
    return Obj
end

local function UpdateESP()
    for _, Player in pairs(Services.Players:GetPlayers()) do
        if Player ~= LocalPlayer then
            if not Cache.ESP[Player] then
                -- Initializing ESP Objects including Skeleton
                local Objects = {
                    Box = NewDrawing("Square", {Thickness = 1, ZIndex = 2}),
                    Fill = NewDrawing("Square", {Filled = true, Transparency = 0.5, ZIndex = 1}),
                    Name = NewDrawing("Text", {Center = true, Outline = true, Font = 2, Size = Config.Visuals.TextSize, ZIndex = 3}),
                    Stats = NewDrawing("Text", {Center = false, Outline = true, Font = 2, Size = Config.Visuals.TextSize - 2, ZIndex = 3}),
                    Tracer = NewDrawing("Line", {Thickness = 1, ZIndex = 1}),
                    Skeleton = {} -- Skeleton storage
                }
                
                -- Create 15 lines for max skeleton coverage
                for i = 1, 15 do
                    table.insert(Objects.Skeleton, NewDrawing("Line", {Thickness = 1.5, ZIndex = 1, Visible = false}))
                end
                
                Cache.ESP[Player] = Objects
            end

            local D = Cache.ESP[Player]
            local Char = Player.Character
            
            -- Checks
            local Valid = (Char and Char:FindFirstChild("HumanoidRootPart") and Char:FindFirstChild("Humanoid") and Char.Humanoid.Health > 0)
            if not Valid then
                for _, v in pairs(D) do 
                    if typeof(v) == "table" then
                         for _, l in pairs(v) do l.Visible = false end
                    else
                        v.Visible = false 
                    end
                end
                continue
            end

            -- Team Check
            local IsAlly = (Player.Team ~= nil and Player.Team == LocalPlayer.Team)
            if Config.Settings.TeamCheck and IsAlly and not Config.Settings.ShowAllies then
                for _, v in pairs(D) do 
                     if typeof(v) == "table" then
                         for _, l in pairs(v) do l.Visible = false end
                    else
                        v.Visible = false 
                    end
                end
                continue
            end

            local HRP = Char.HumanoidRootPart
            local Vec, OnScreen = Camera:WorldToViewportPoint(HRP.Position)
            local Dist = (Camera.CFrame.Position - HRP.Position).Magnitude

            if OnScreen and Dist <= Config.Settings.RenderDist then
                local Color = IsAlly and Config.Colors.Ally or Config.Colors.Enemy
                
                -- Calculations
                local Head = Camera:WorldToViewportPoint(HRP.Position + Vector3.new(0, 2, 0))
                local Leg = Camera:WorldToViewportPoint(HRP.Position - Vector3.new(0, 3, 0))
                local H = math.abs(Head.Y - Leg.Y)
                local W = H / 1.5
                local Pos = Vector2.new(Vec.X - W/2, Vec.Y - H/2)

                -- Box & Fill
                D.Box.Visible = Config.Visuals.Box
                D.Box.Size = Vector2.new(W, H)
                D.Box.Position = Pos
                D.Box.Color = Color

                if Config.Visuals.BoxFill then
                    D.Fill.Visible = true
                    D.Fill.Size = Vector2.new(W, H)
                    D.Fill.Position = Pos
                    D.Fill.Color = Color
                    D.Fill.Transparency = 0.15 -- Ghost Fill
                else
                    D.Fill.Visible = false
                end

                -- Name
                if Config.Visuals.Name then
                    D.Name.Visible = true
                    D.Name.Text = Player.Name
                    D.Name.Position = Vector2.new(Vec.X, Pos.Y - 16)
                    D.Name.Color = Config.Colors.Text
                else D.Name.Visible = false end

                -- Stats (Health + Distance)
                if Config.Visuals.Health or Config.Visuals.Distance then
                    D.Stats.Visible = true
                    local Txt = ""
                    if Config.Visuals.Health then
                        Txt = math.floor(Char.Humanoid.Health) .. " HP"
                    end
                    if Config.Visuals.Distance then
                        Txt = Txt .. "\n" .. math.floor(Dist) .. "m"
                    end
                    D.Stats.Text = Txt
                    D.Stats.Position = Vector2.new(Pos.X + W + 4, Pos.Y)
                    D.Stats.Color = Color
                else D.Stats.Visible = false end

                -- Tracer
                if Config.Visuals.Tracers then
                    D.Tracer.Visible = true
                    D.Tracer.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
                    D.Tracer.To = Vector2.new(Vec.X, Vec.Y + H/2)
                    D.Tracer.Color = Color
                else D.Tracer.Visible = false end

                -- Skeleton Logic (Added)
                if Config.Visuals.Skeleton then
                    -- R15 / R6 Joint Mappings
                    local Connections = {}
                    
                    if Char:FindFirstChild("UpperTorso") then -- R15
                        Connections = {
                            {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"}, {"LowerTorso", "LeftUpperLeg"},
                            {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"}, {"LowerTorso", "RightUpperLeg"},
                            {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"}, {"UpperTorso", "LeftUpperArm"},
                            {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"}, {"UpperTorso", "RightUpperArm"},
                            {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"}
                        }
                    elseif Char:FindFirstChild("Torso") then -- R6
                        Connections = {
                            {"Head", "Torso"}, {"Torso", "Left Leg"}, {"Torso", "Right Leg"},
                            {"Torso", "Left Arm"}, {"Torso", "Right Arm"}
                        }
                    end

                    for i, line in pairs(D.Skeleton) do
                        local connection = Connections[i]
                        if connection then
                            local PartA = Char:FindFirstChild(connection[1])
                            local PartB = Char:FindFirstChild(connection[2])
                            
                            if PartA and PartB then
                                local VecA, OnScreenA = Camera:WorldToViewportPoint(PartA.Position)
                                local VecB, OnScreenB = Camera:WorldToViewportPoint(PartB.Position)
                                
                                if OnScreenA and OnScreenB then
                                    line.Visible = true
                                    line.From = Vector2.new(VecA.X, VecA.Y)
                                    line.To = Vector2.new(VecB.X, VecB.Y)
                                    line.Color = Color
                                else
                                    line.Visible = false
                                end
                            else
                                line.Visible = false
                            end
                        else
                            line.Visible = false
                        end
                    end
                else
                    for _, line in pairs(D.Skeleton) do line.Visible = false end
                end

            else
                for _, v in pairs(D) do 
                    if typeof(v) == "table" then
                        for _, l in pairs(v) do l.Visible = false end
                    else
                        v.Visible = false
                    end
                end
            end
        else
            if Cache.ESP[Player] then 
                for _, v in pairs(Cache.ESP[Player]) do 
                    if typeof(v) == "table" then
                        for _, l in pairs(v) do l.Visible = false end
                    else
                        v.Visible = false
                    end
                end 
            end
        end
    end
end

-- // 5. INITIALIZATION //
UI:Init()
local Tab1 = UI:Tab("Visuals")
local Tab2 = UI:Tab("Settings")

UI:Toggle(Tab1, "Show Box", Config.Visuals, "Box")
UI:Toggle(Tab1, "Ghost Fill", Config.Visuals, "BoxFill")
UI:Toggle(Tab1, "Show Names", Config.Visuals, "Name")
UI:Toggle(Tab1, "Show Info", Config.Visuals, "Health")
UI:Toggle(Tab1, "Skeleton", Config.Visuals, "Skeleton") -- Added Missing Toggle
UI:Toggle(Tab1, "Tracers", Config.Visuals, "Tracers")

UI:Toggle(Tab2, "Team Check", Config.Settings, "TeamCheck")
UI:Toggle(Tab2, "Show Allies", Config.Settings, "ShowAllies")

-- Input Handler (Fixes Gun Bug)
Services.UserInputService.InputBegan:Connect(function(Input, GPE)
    if not GPE and Input.KeyCode == Config.Settings.MenuKey then
        UI_State.Open = not UI_State.Open
        UI.MainFrame.Visible = UI_State.Open
    end
end)

Services.Players.PlayerRemoving:Connect(function(P)
    if Cache.ESP[P] then
        -- Cleanup drawing objects
        for _, v in pairs(Cache.ESP[P]) do
            if typeof(v) == "table" then
                for _, l in pairs(v) do l:Remove() end
            else
                v:Remove()
            end
        end
        Cache.ESP[P] = nil
    end
end)

Services.RunService.RenderStepped:Connect(UpdateESP)
print("FOGWARE // NAERYLA Initialized.")
